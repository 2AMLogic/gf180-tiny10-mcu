"""What one instruction does, worked out with integer arithmetic.

execute() is a second derivation of the flag rules in the instruction set manual
(DS40002198B, pages in isa.py). The RTL works from the carries out of bits 3 and
7. Here H, C and V say that a sum is outside its range.

transfer() is the loads and stores, and flow() the jumps, skips, calls and returns.
"DS" is the data sheet DS40002060A.
"""

from isa import FLAGS, OPEN_CLOCKS
from prog_image import WORDS

# The data space, DS p. 25. The rest of it is reserved.
BUS = range(0x00, 0x3D)  # I/O addresses that have a test register in tb_core.v
SPL, SPH, SREG = 0x3D, 0x3E, 0x3F
RAM = range(0x40, 0x60)
NVM = range(0x3F00, 0x4000)  # the lock, configuration, calibration and signature bytes
PROGRAM = range(0x4000, 0x4400)
# The signature of nvm_regs.v, in address order from 0x3FC0. The value waits for O12.
SIGNATURE = (0xA5, 0x54, 0x10)

FLAG_PORT = 0x14  # the test register whose bits are cleared by writing 1
POINTERS = {"X": 26, "Y": 28, "Z": 30}  # the low byte, DS p. 18


def signed(value):
    return value - 256 if value > 127 else value


def arithmetic(a, b, carry=0, sign=1):
    """a + b + carry, or a - b - carry when sign is -1, and the flags H, C and V."""
    full = a + sign * (b + carry)
    return full % 256, {
        "H": a % 16 + sign * (b % 16 + carry) not in range(16),
        "C": full not in range(256),
        "V": signed(a) + sign * (signed(b) + carry) not in range(-128, 128),
    }


def execute(mnemonic, rd, operand, sreg):
    """Rd and SREG after the instruction. The operand is Rr, K or a bit number."""
    carry, zero, t = (sreg >> bit & 1 for bit in (0, 1, 6))
    result = rd
    flags = {}  # those that change
    match mnemonic:
        case "ADD":
            result, flags = arithmetic(rd, operand)
        case "ADC":
            result, flags = arithmetic(rd, operand, carry)
        case "SUB" | "SUBI" | "CP" | "CPI":
            result, flags = arithmetic(rd, operand, sign=-1)
        case "SBC" | "SBCI" | "CPC":
            result, flags = arithmetic(rd, operand, carry, sign=-1)
        case "NEG":
            result, flags = arithmetic(0, rd, sign=-1)
        case "INC":
            result, flags = (rd + 1) % 256, {"V": rd == 127}
        case "DEC":
            result, flags = (rd - 1) % 256, {"V": rd == 128}
        case "AND" | "ANDI":
            result, flags = rd & operand, {"V": 0}
        case "OR" | "ORI":
            result, flags = rd | operand, {"V": 0}
        case "EOR":
            result, flags = rd ^ operand, {"V": 0}
        case "COM":
            result, flags = 255 - rd, {"V": 0, "C": 1}
        case "LSR" | "ROR" | "ASR":
            top = {"LSR": 0, "ROR": carry, "ASR": rd // 128}[mnemonic]
            result, flags = rd // 2 + 128 * top, {"C": rd % 2, "V": top != rd % 2}
        case "SWAP":
            result = rd % 16 * 16 + rd // 16
        case "MOV" | "LDI":
            result = operand
        case "BLD":
            result = rd & ~(1 << operand) | t << operand
        case "BST":
            flags = {"T": rd >> operand & 1}
        case "BSET":
            return rd, sreg | 1 << operand
        case "BCLR":
            return rd, sreg & ~(1 << operand)
        case "NOP":
            pass
        case _:
            raise ValueError(mnemonic)
    if "V" in flags:  # everything that sets V sets these from the result
        flags["N"] = result > 127
        flags["Z"] = result == 0 and (zero or mnemonic not in ("SBC", "SBCI", "CPC"))
        flags["S"] = flags["N"] != flags["V"]
    for flag, value in flags.items():
        bit = 1 << 7 - FLAGS.index(flag)
        sreg = sreg | bit if value else sreg & ~bit
    return (rd if mnemonic in ("CP", "CPI", "CPC") else result), sreg


def program_byte(image, address):
    """The byte that a load from the program window returns, even addresses low (DS p. 119)."""
    return image[(address - PROGRAM.start) // 2] >> 8 * (address % 2) & 0xFF


def nvm_byte(address):
    """What a load from 0x3F00 to 0x3FFF returns in tb_core.v, where nobody writes those
    registers: the lock bits read unlocked, the configuration and calibration bytes read
    erased, and the signature follows (DS pp. 25, 116-118). The rest is reserved."""
    if address in (0x3F00, 0x3F01, 0x3F40, 0x3F80):
        return 0xFF
    return SIGNATURE[address - 0x3FC0] if address in SIGNATURE_RANGE else 0


SIGNATURE_RANGE = range(0x3FC0, 0x3FC3)


def transfer(mnemonic, operands, state, image):
    """What a load or store does, as the keyword arguments of Program.add().

    `state` has the attributes regs, sreg, sp and mem of Program. `image` is the
    512 instructions.
    """
    kind, _, way = mnemonic.partition(" ")  # way is the pointer, with its + or -
    clocks = OPEN_CLOCKS.get(kind, 1)
    regs, change = {}, {}
    if way:
        low = POINTERS[way.strip("+-")]
        address = state.regs[low] + 256 * state.regs[low + 1]
        moved = (address + way.count("+") - way.count("-")) % 65536
        regs = {low: moved % 256, low + 1: moved // 256}
        if way.startswith("-"):
            address = moved
        clocks = 2 if "-" in way or mnemonic in ("LD X+", "LD Y+", "LD Z+") else 1
    elif kind == "PUSH":
        address, change["sp"] = state.sp, state.sp - 1
    elif kind == "POP":
        address = change["sp"] = state.sp + 1
    else:
        address = operands["k"] if "k" in operands else operands["A"]

    if kind in ("LD", "LDS", "POP", "IN"):
        if address in PROGRAM:
            value = program_byte(image, address)
            clocks = OPEN_CLOCKS["LD+ from program memory"] if "+" in way else clocks + 1
        elif address in NVM:
            # A byte of the non-volatile memory costs the same clock as one of the program
            # (DS p. 115), although it is in a register and not in the memory.
            value = nvm_byte(address)
            clocks = OPEN_CLOCKS["LD+ from program memory"] if "+" in way else clocks + 1
        elif address in BUS:
            value = state.mem[address]
            change["read"] = address
        elif address in RAM:
            value = state.mem[address]
        else:
            value = {SPL: state.sp % 256, SPH: state.sp // 256, SREG: state.sreg}.get(address, 0)
        regs[operands["d"]] = value
    else:
        if kind in ("SBI", "CBI"):
            mask, value = 1 << operands["b"], 0xFF if kind == "SBI" else 0x00
        else:
            mask, value = 0xFF, state.regs[operands["r"]]
        if address == SPL:
            change["sp"] = state.sp // 256 * 256 + value
        elif address == SPH:
            change["sp"] = value * 256 + state.sp % 256
        elif address == SREG:
            change["sreg"] = value
            change["one_more"] = value > 127
        elif address in RAM:
            change["mem"] = {address: value}
        elif address in BUS:
            old = state.mem[address]
            new = old & ~(mask & value) if address == FLAG_PORT else old & ~mask | mask & value
            change["mem"] = {address: new}
            change["write"] = (address, mask)
    return {"regs": regs, "clocks": clocks, **change}


def flow(mnemonic, operands, state):
    """What an instruction of FLOW does, likewise. `state` also has the attribute pc."""
    after = (state.pc + 1) % WORDS
    target, change = None, {}  # target is None if it goes on to the next instruction
    match mnemonic:
        case "RJMP" | "RCALL":
            target = after + operands["k"]
        case "IJMP" | "ICALL":
            target = state.regs[30] + 256 * state.regs[31]
        case "RET" | "RETI":
            target = 256 * state.mem[state.sp + 1] + state.mem[state.sp + 2]
            change["sp"] = state.sp + 2
            if mnemonic == "RETI":
                change |= {"sreg": state.sreg | 0x80, "one_more": True}
        case "BRBS" | "BRBC":
            if state.sreg >> operands["s"] & 1 == (mnemonic == "BRBS"):
                target = after + operands["k"]
        case "CPSE":
            if state.regs[operands["d"]] == state.regs[operands["r"]]:
                target = after + 1
        case "SBRC" | "SBRS" | "SBIC" | "SBIS":
            value = state.regs[operands["r"]] if "r" in operands else state.mem[operands["A"]]
            if value >> operands["b"] & 1 == mnemonic.endswith("S"):
                target = after + 1
            if "A" in operands:
                change |= {"read": operands["A"], "bus_clock": 1}
        case "BREAK" | "SLEEP" | "WDR":
            pass
        case _:
            raise ValueError(mnemonic)
    if mnemonic in ("RCALL", "ICALL"):
        change |= return_address(after, state.sp)
    if target is None:
        return {"clocks": 1, **change}
    clocks = 3 if mnemonic in ("RCALL", "ICALL") else OPEN_CLOCKS.get(mnemonic, 2)
    return {"clocks": clocks, "to": target % WORDS, **change}


def return_address(address, sp):
    """What storing a return address changes: the low byte goes to SP (rtl/README.md)."""
    return {"mem": {sp: address % 256, sp - 1: address // 256}, "sp": sp - 2}
