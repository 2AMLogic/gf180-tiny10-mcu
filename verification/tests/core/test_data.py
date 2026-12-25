"""Loads, stores, stack transfers and I/O, run from program memory.

"DS" is the data sheet DS40002060A and "ISM" is the instruction set manual
DS40002198B. Pages for each instruction are in isa.py. After every instruction
Program.run() compares R16 to R31, SREG, the stack pointer, all of RAM and every
test register, and it checks the bus strobes in every clock. So a test names only
what an instruction changes, and anything else that changes fails it.
"""

import random

import cocotb
from cocotb.triggers import FallingEdge
from core_bench import INITIAL, Program, restart, start
from isa import ALU, DATA, OPEN_CLOCKS, asm
from model import BUS, FLAG_PORT, POINTERS, RAM, SPH, SPL, SREG, nvm_byte, program_byte
from prog_image import WORDS
from random_steps import add_random_alu, add_random_data

# How an instruction names its pointer, and how far it moves it.
WAYS = {"{}": 0, "{}+": 1, "-{}": -1}

# Clocks from RAM or I/O, and from program memory. DS p. 160 gives the ranges and
# DS p. 115 the reason for the longer count.
LD_CLOCKS = {"{}": (1, 2), "{}+": (2, OPEN_CLOCKS["LD+ from program memory"]), "-{}": (2, 3)}
ST_CLOCKS = {"{}": 1, "{}+": 1, "-{}": 2}  # DS p. 160

RESERVED = (0x0060, 0x00FF, 0x0145, 0x4400, 0x8000, 0xC000, 0xFFFF)  # DS p. 25

# The lock bits, the configuration byte, the calibration byte and the signature, with the
# reserved bytes between them (DS pp. 25, 116-118). All of 0x3F00 to 0x3FFF is read like
# the program: one clock more, as for any byte of the non-volatile memory (DS p. 115).
NVM = (0x3F00, 0x3F01, 0x3F02, 0x3F3F, 0x3F40, 0x3F41, 0x3F7F, 0x3F80, 0x3F81, 0x3FBF,
       0x3FC0, 0x3FC1, 0x3FC2, 0x3FC3, 0x3FC4, 0x3FFF)

TAIL = (0x3C96, 0xC35A)  # the last two words of the image, for loads near 0x43FF


def pair(pointer, address):
    """The registers of X, Y or Z when it holds this address."""
    return {POINTERS[pointer]: address & 0xFF, POINTERS[pointer] + 1: address >> 8}


def prepared(**kwargs):
    """A program that has given every register, and SREG, a value to protect."""
    program = Program(**kwargs)
    program.fill_registers()
    program.set_sreg(0xA5)
    return program


@cocotb.test()
@cocotb.parametrize(pointer=list(POINTERS), way=list(WAYS))
async def test_load_through_pointer(dut, pointer, way):
    """LD from each part of the data space, and its first and last bytes (DS pp. 24-26, 160)."""
    program = prepared(tail=TAIL)
    first = program.words[0]
    places = [(address, INITIAL[address], 0) for address in (0x40, 0x41, 0x5E, 0x5F)]
    places += [(address, INITIAL[address], 0) for address in (0x00, 0x14, 0x20, 0x3C)]
    places += [(0x4000, first & 0xFF, 1), (0x4001, first >> 8, 1)]
    places += [(0x43FC, 0x96, 1), (0x43FD, 0x3C, 1), (0x43FE, 0x5A, 1), (0x43FF, 0xC3, 1)]
    places += [(address, 0x00, 0) for address in RESERVED]
    places += [(address, nvm_byte(address), 1) for address in NVM]
    mnemonic = "LD " + way.format(pointer)
    for n, (address, value, column) in enumerate(places):
        d = 16 + n % 10  # R16 to R25, so never the pointer
        program.ldi(d, value ^ 0xFF)
        program.point(pointer, address + (way == "-{}") & 0xFFFF)
        program.add(
            f"{mnemonic} from {address:#06x}",
            asm(mnemonic, d=d),
            {d: value, **pair(pointer, address + (way == "{}+") & 0xFFFF)},
            clocks=LD_CLOCKS[way][column],
            read=address if address in BUS else None,
        )
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(pointer=list(POINTERS), way=list(WAYS))
async def test_load_nvm_bytes(dut, pointer, way):
    """LD from the lock bits, the configuration byte, the calibration byte and the signature after
    a session wrote the two registers (DS pp. 25, 116-118; DR-0004). The lock bits read unlocked
    and the reserved bytes 0. Each costs the clock of a program byte (DS p. 115)."""
    written = {0x3F40: 0xF9, 0x3F80: 0x6B}  # RSTDISBL programmed; a calibration byte
    program = prepared(tail=TAIL)
    places = [(address, written.get(address, nvm_byte(address)), 1) for address in NVM]
    mnemonic = "LD " + way.format(pointer)

    async def start_written(dut, image, mem):
        await start(dut, image, mem)
        dut.u_nvm.cfg.value = 0xF9
        dut.u_nvm.cal.value = 0x6B
        dut.u_nvm.cal_seen.value = 1

    for n, (address, value, column) in enumerate(places):
        d = 16 + n % 10
        program.ldi(d, value ^ 0xFF)
        program.point(pointer, address + (way == "-{}") & 0xFFFF)
        program.add(
            f"{mnemonic} from {address:#06x}",
            asm(mnemonic, d=d),
            {d: value, **pair(pointer, address + (way == "{}+") & 0xFFFF)},
            clocks=LD_CLOCKS[way][column],
        )
    await program.run(dut, reset=start_written)
    assert (int(dut.u_nvm.cfg.value), int(dut.u_nvm.cal.value)) == (0xF9, 0x6B), "a load changes nothing"


@cocotb.test()
@cocotb.parametrize(pointer=list(POINTERS), way=list(WAYS))
async def test_store_through_pointer(dut, pointer, way):
    """ST to each part of the data space. Outside RAM and I/O it has no effect (DS p. 24)."""
    program = prepared(tail=TAIL)
    mnemonic = "ST " + way.format(pointer)
    writable = (0x40, 0x41, 0x5E, 0x5F, 0x00, 0x20, 0x3C)
    window = (0x4000, 0x4001, 0x4045, 0x43FF)
    for n, address in enumerate((*writable, *window, *RESERVED, 0x3F00, 0x3F40, 0x3F80, 0x3FC0)):
        r = 16 + n % 10
        program.ldi(r, 0xC0 | n)
        program.point(pointer, address + (way == "-{}") & 0xFFFF)
        program.add(
            f"{mnemonic} to {address:#06x}",
            asm(mnemonic, r=r),
            pair(pointer, address + (way == "{}+") & 0xFFFF),
            clocks=ST_CLOCKS[way],
            mem={address: 0xC0 | n} if address in writable else {},
            write=(address, 0xFF) if address in BUS else None,
        )
    image = program.image()
    for address in window:  # the program still reads as it did
        program.point(pointer, address)
        value = program_byte(image, address)
        program.add("LD", asm(f"LD {pointer}", d=20), {20: value}, clocks=2)
    await program.run(dut)
    rows = [int(dut.u_prog.mem[row].value) for row in range(WORDS // 2)]
    words = [half for row in rows for half in (row & 0xFFFF, row >> 16)]
    assert words == program.image(), "a store changed the program"


@cocotb.test()
@cocotb.parametrize(pointer=list(POINTERS))
async def test_pointer_is_16_bits(dut, pointer):
    """The carry and the borrow reach the high byte, and the address wraps at 0xFFFF."""
    program = prepared()
    for before, way, after in (
        (0x00FF, "{}+", 0x0100),
        (0xFFFF, "{}+", 0x0000),
        (0x4100, "-{}", 0x40FF),
        (0x0000, "-{}", 0xFFFF),
    ):
        name = way.format(pointer)
        in_program = after == 0x40FF
        value = program_byte(program.image(), after) if in_program else 0x00
        clocks = LD_CLOCKS[way][in_program]
        program.point(pointer, before)
        program.add(f"LD {name}", asm(f"LD {name}", d=20), {20: value, **pair(pointer, after)},
                    clocks=clocks)  # fmt: skip
        program.point(pointer, before)
        program.add(f"ST {name}", asm(f"ST {name}", r=20), pair(pointer, after),
                    clocks=ST_CLOCKS[way])  # fmt: skip
    await program.run(dut)


@cocotb.test()
async def test_direct_addresses(dut):
    """STS and LDS at all 128 addresses that they reach, 0x40 to 0xBF (DS p. 24)."""
    program = prepared()
    for k in range(0x40, 0xC0):
        program.ldi(20, k ^ 0xFF)
        mem = {k: k ^ 0xFF} if k in RAM else {}
        program.add(f"STS {k:#04x}, R20", asm("STS", k=k, r=20), mem=mem)
    for k in range(0x40, 0xC0):
        d = 16 + k % 16
        value = k ^ 0xFF if k in RAM else 0x00
        program.add(f"LDS R{d}, {k:#04x}", asm("LDS", d=d, k=k), {d: value},
                    clocks=OPEN_CLOCKS["LDS"])  # fmt: skip
    await program.run(dut)


@cocotb.test()
async def test_in_and_out_at_every_port(dut):
    """OUT writes all eight bits of a port and IN reads them, at 0x00 to 0x3C (DS p. 24)."""
    program = prepared(mem={FLAG_PORT: 0x00})
    for port in BUS:
        r = 16 + port % 16
        value = program.regs[r] ^ port
        program.ldi(r, value)
        after = 0x00 if port == FLAG_PORT else value
        program.add(f"OUT {port:#04x}, R{r}", asm("OUT", A=port, r=r), mem={port: after},
                    write=(port, 0xFF))  # fmt: skip
    for port in BUS:
        d = 16 + port * 7 % 16
        program.add(f"IN R{d}, {port:#04x}", asm("IN", d=d, A=port), {d: program.mem[port]},
                    read=port)  # fmt: skip
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(mnemonic=["SBI", "CBI"])
async def test_bit_updates_at_every_port(dut, mnemonic):
    """SBI and CBI write only their own bit, at 0x00 to 0x1F, and do not read (DS p. 26)."""
    start_value = 0x00 if mnemonic == "SBI" else 0xFF
    ports = [port for port in range(0x20) if port != FLAG_PORT]
    program = prepared(mem=dict.fromkeys(ports, start_value))
    for port in ports:
        value = start_value
        for b in (3, 0, 7, 4, 1, 6, 2, 5):
            value ^= 1 << b
            program.add(f"{mnemonic} {port:#04x}, {b}", asm(mnemonic, A=port, b=b),
                        mem={port: value}, write=(port, 1 << b))  # fmt: skip
    await program.run(dut)


@cocotb.test()
async def test_bit_updates_keep_other_flags(dut):
    """On flags that are cleared by writing 1, SBI clears its own and CBI clears none (DS p. 26)."""
    program = prepared(mem={FLAG_PORT: 0xFF})
    flags = 0xFF
    for b in (3, 0, 7, 4, 1, 6, 2, 5):
        for other in range(8):
            program.add(f"CBI {other}", asm("CBI", A=FLAG_PORT, b=other),
                        write=(FLAG_PORT, 1 << other))  # fmt: skip
        flags &= ~(1 << b)
        program.add(f"SBI {b}", asm("SBI", A=FLAG_PORT, b=b), mem={FLAG_PORT: flags},
                    write=(FLAG_PORT, 1 << b))  # fmt: skip
    await program.run(dut)


@cocotb.test()
async def test_status_register_as_data(dut):
    """SREG reads and writes at I/O address 0x3F and data address 0x003F (DS pp. 22, 26)."""
    program = prepared()
    program.point("X", SREG)
    for value in (0x00, 0xFF, 0x5A, 0xA5, *(1 << bit for bit in range(8))):
        for write, read in (("OUT", "IN"), ("ST X", "LD X")):
            program.ldi(20, value)
            program.set_sreg(value ^ 0xFF)  # by BSET and BCLR
            operands = {"A": SREG} if write == "OUT" else {}
            program.add(write, asm(write, r=20, **operands), sreg=value)
            program.add(read, asm(read, d=21, **operands), {21: value})
    # Flags pass between OUT, IN and the ALU without a gap.
    program.ldi(20, 0x01)
    program.ldi(21, 0x7F)
    program.add("OUT SREG", asm("OUT", A=SREG, r=20), sreg=0x01)
    program.add("ADC R21, R20", asm("ADC", d=21, r=20), {21: 0x81}, sreg=0b00101100)  # H, V and N
    program.add("IN SREG", asm("IN", d=22, A=SREG), {22: 0b00101100})
    await program.run(dut)


@cocotb.test()
async def test_stack_pointer_as_data(dut):
    """SPL and SPH read and write by IN, OUT, LD and ST, all 16 bits (DS p. 22)."""
    program = prepared()
    for port, value in ((SPL, 0x5F), (SPH, 0x00)):  # from reset, DS pp. 22, 25
        program.add("IN", asm("IN", d=20, A=port), {20: value})
    program.point("X", SPL)
    program.point("Y", SPH)
    ways = [("OUT", "IN", "OUT", "IN"), ("ST X", "LD X", "ST Y", "LD Y")]
    ways += [("OUT", "LD X", "OUT", "LD Y"), ("ST X", "IN", "ST Y", "IN")]
    for low in (0xFF, 0x00, 0x5A, 0xA5, *(1 << bit for bit in range(8))):
        high = low ^ 0xFF
        for write_low, read_low, write_high, read_high in ways:
            for port, value, write, read, sp in (
                (SPL, low, write_low, read_low, program.sp & 0xFF00 | low),
                (SPH, high, write_high, read_high, high << 8 | low),
            ):
                program.ldi(20, value)
                port_of = {"IN": {"A": port}, "OUT": {"A": port}}
                program.add(write, asm(write, r=20, **port_of.get(write, {})), sp=sp)
                program.add(read, asm(read, d=21, **port_of.get(read, {})), {21: value})
    await program.run(dut)


@cocotb.test()
async def test_push_and_pop(dut):
    """PUSH stores, then SP goes down. POP moves SP up, then loads (ISM pp. 108, 109).

    From reset, 32 pushes fill RAM from its last byte to its first.
    """
    program = prepared()
    pushed = []
    for address in reversed(RAM):
        r = 16 + address * 5 % 16
        value = address * 3 & 0xFF
        program.ldi(r, value)
        program.add(f"PUSH R{r}", asm("PUSH", r=r), mem={address: value}, sp=address - 1,
                    clocks=OPEN_CLOCKS["PUSH"])  # fmt: skip
        pushed.append(value)
    for address in RAM:
        d = 16 + address * 3 % 16
        program.add(f"POP R{d}", asm("POP", d=d), {d: pushed.pop()}, sp=address,
                    clocks=OPEN_CLOCKS["POP"])  # fmt: skip
    # A program can move the stack.
    program.ldi(20, 0x47)
    program.add("OUT SPL", asm("OUT", A=SPL, r=20), sp=0x0047)
    program.add("PUSH R20", asm("PUSH", r=20), mem={0x47: 0x47}, sp=0x0046,
                clocks=OPEN_CLOCKS["PUSH"])  # fmt: skip
    program.add("POP R21", asm("POP", d=21), {21: 0x47}, sp=0x0047,
                clocks=OPEN_CLOCKS["POP"])  # fmt: skip
    # SP should stay above 0x40 (DS p. 19). Below it, PUSH and POP reach the I/O space.
    program.ldi(20, 0x20)
    program.add("OUT SPL", asm("OUT", A=SPL, r=20), sp=0x0020)
    program.add("PUSH R20", asm("PUSH", r=20), mem={0x20: 0x20}, sp=0x001F, write=(0x20, 0xFF),
                clocks=OPEN_CLOCKS["PUSH"])  # fmt: skip
    program.add("POP R22", asm("POP", d=22), {22: 0x20}, sp=0x0020, read=0x20,
                clocks=OPEN_CLOCKS["POP"])  # fmt: skip
    await program.run(dut)


@cocotb.test()
async def test_load_after_store(dut):
    """A load straight after a store to the same address reads the new byte."""
    program = prepared()
    program.point("X", 0x0050)
    program.point("Y", 0x0051)
    program.point("Z", 0x0010)
    bus = {"write": (0x10, 0xFF)}
    for n, (write, read, address, extra) in enumerate(
        (
            (("STS", {"k": 0x50}), ("LDS", {"k": 0x50}), 0x50, {}),
            (("STS", {"k": 0x50}), ("LD X", {}), 0x50, {}),
            (("ST X", {}), ("LDS", {"k": 0x50}), 0x50, {}),
            (("ST X", {}), ("LD X", {}), 0x50, {}),
            (("ST Y", {}), ("LD Y", {}), 0x51, {}),
            (("ST Z", {}), ("IN", {"A": 0x10}), 0x10, bus),
            (("OUT", {"A": 0x10}), ("LD Z", {}), 0x10, bus),
            (("OUT", {"A": 0x10}), ("IN", {"A": 0x10}), 0x10, bus),
        )
    ):
        value = 0x90 | n
        program.ldi(20, value)
        program.add(write[0], asm(write[0], r=20, **write[1]), mem={address: value}, **extra)
        program.add(read[0], asm(read[0], d=21, **read[1]), {21: value},
                    read=address if extra else None,
                    clocks=OPEN_CLOCKS.get(read[0], 1))  # fmt: skip
        program.add("MOV R22, R21", asm("MOV", d=22, r=21), {22: value})  # and the ALU has it
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(pointer=list(POINTERS))
async def test_load_after_pointer_change(dut, pointer):
    """A load straight after its pointer changes uses the new address, however it changed."""
    program = prepared(tail=(0x3C4E, 0), mem={0x55: 0x48, 0x10: 0x4A})
    low = POINTERS[pointer]
    plain = f"LD {pointer}"

    def load(address):
        program.add(plain, asm(plain, d=20), {20: program.mem[address]})

    program.point(pointer, 0x0043)
    load(0x43)
    program.ldi(low, 0x44)
    load(0x44)
    program.add("INC", asm("INC", d=low), {low: 0x45}, sreg=program.sreg & ~0x1E)
    load(0x45)
    program.add(f"{plain}+", asm(f"{plain}+", d=21), {21: program.mem[0x45], low: 0x46}, clocks=2)
    load(0x46)
    program.add(f"LD -{pointer}", asm(f"LD -{pointer}", d=21), {21: program.mem[0x45], low: 0x45},
                clocks=2)  # fmt: skip
    load(0x45)
    program.add("ST+", asm(f"ST {pointer}+", r=16), {low: 0x46}, mem={0x45: program.regs[16]})
    load(0x46)
    program.add("ST-", asm(f"ST -{pointer}", r=17), {low: 0x45}, mem={0x45: program.regs[17]},
                clocks=2)  # fmt: skip
    load(0x45)
    program.add("LDS", asm("LDS", d=low, k=0x55), {low: 0x48}, clocks=OPEN_CLOCKS["LDS"])
    load(0x48)
    program.add("IN", asm("IN", d=low, A=0x10), {low: 0x4A}, read=0x10)
    load(0x4A)
    program.ldi(22, 0x4C)
    program.add("PUSH", asm("PUSH", r=22), mem={0x5F: 0x4C}, sp=0x5E, clocks=OPEN_CLOCKS["PUSH"])
    program.add("POP", asm("POP", d=low), {low: 0x4C}, sp=0x5F, clocks=OPEN_CLOCKS["POP"])
    load(0x4C)
    # The low byte of the pointer comes from program memory, one clock late.
    other = "Y" if pointer != "Y" else "Z"
    program.point(other, 0x43FC)
    program.add(f"LD {other}", asm(f"LD {other}", d=low), {low: 0x4E}, clocks=2)
    load(0x4E)
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(before=[0, 1], pointer=list(POINTERS))
async def test_program_reads_across_a_memory_word(dut, before, pointer):
    """LD with post-increment from 0x4002 to 0x4005, while the core fetches (DS p. 115).

    0x4003 and 0x4004 are in different 32-bit words. `before` shifts the program by
    one instruction, so that each load is once in the low half of its own word and
    once in the high half. The loads and the instructions after them use the results.
    """
    program = prepared()
    first = program.image()
    for _ in range(before):
        program.add("NOP", asm("NOP"))
    program.point(pointer, 0x4002)
    values = [first[1] & 0xFF, first[1] >> 8, first[2] & 0xFF, first[2] >> 8]
    assert len(set(values)) == 4
    for n, value in enumerate(values):
        name = f"LD {pointer}+"
        program.add(name, asm(name, d=16 + n), {16 + n: value, **pair(pointer, 0x4003 + n)},
                    clocks=OPEN_CLOCKS["LD+ from program memory"])  # fmt: skip
        program.add("MOV", asm("MOV", d=20 + n, r=16 + n), {20 + n: value})
        program.add("SWAP", asm("SWAP", d=16 + n), {16 + n: value >> 4 | (value & 15) << 4})
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(page=range(4))
async def test_every_program_byte(dut, page):
    """LD Z+ reads all 1024 bytes at 0x4000 to 0x43FF, a quarter in each run (DS pp. 24, 25)."""
    tail = [random.Random(page).randrange(1 << 16) for _ in range(200)]
    image = [0] * WORDS
    for _ in range(2):  # once for the instructions, then again for the bytes they read
        program = prepared(tail=tail)
        base = 0x4000 + 0x100 * page
        program.point("Z", base)
        for address in range(base, base + 0x100):
            d = 16 + address % 14
            program.add(f"LD R{d}, Z+ from {address:#06x}", asm("LD Z+", d=d),
                        {d: program_byte(image, address), **pair("Z", address + 1)},
                        clocks=OPEN_CLOCKS["LD+ from program memory"])  # fmt: skip
        image = program.image()
    await program.run(dut)


@cocotb.test()
async def test_memory_interfaces(dut):
    """RAM answers in the clock of its address, program memory in the clock after it."""
    program = prepared(tail=TAIL)
    for pointer, address in (("X", 0x0045), ("Y", 0x005A), ("Z", 0x43FF)):
        program.point(pointer, address)
    before = len(program.steps)
    for d, pointer in enumerate(POINTERS, start=16):
        program.add_data(f"LD {pointer}", d=d)
    await start(dut, program.image(), program.initial)
    for _ in range(before):
        await FallingEdge(dut.clk)

    data, ram, store = dut.u_core.u_data, dut.u_core.u_data.u_ram, dut.u_prog
    for address in (0x45, 0x5A):  # two loads in a row, so an answer from the last clock shows
        await FallingEdge(dut.clk)
        assert data.addr.value == address
        assert ram.addr.value == address - 0x40
        assert ram.rdata.value == INITIAL[address]
        assert (data.load.value, data.load_data.value) == (1, INITIAL[address])
        assert dut.trace_valid.value == 1

    word = TAIL[1] << 16 | TAIL[0]
    await FallingEdge(dut.clk)  # the clock of the program address
    assert (store.CEN.value, store.A.value) == (0, 0x3FF // 4)
    assert store.Q.value != word
    assert (data.load.value, dut.trace_valid.value) == (0, 0)
    await FallingEdge(dut.clk)  # the clock of its data
    assert store.Q.value == word
    assert (data.load.value, data.load_data.value) == (1, 0xC3)
    assert dut.trace_valid.value == 1


@cocotb.test()
async def test_register_numbers_below_16(dut):
    """Numbers 0 to 15 select R16 to R31 here too (rtl/README.md)."""
    program = prepared()
    for n in range(16):
        value = 0x80 | n
        program.ldi(16 + n, value)
        program.add("PUSH", asm("PUSH", r=n), mem={0x5F: value}, sp=0x5E,
                    clocks=OPEN_CLOCKS["PUSH"])  # fmt: skip
        program.add("POP", asm("POP", d=15 - n), {31 - n: value}, sp=0x5F,
                    clocks=OPEN_CLOCKS["POP"])  # fmt: skip
        program.add("OUT", asm("OUT", A=0x20, r=15 - n), mem={0x20: value}, write=(0x20, 0xFF))
        program.add("IN", asm("IN", d=n, A=0x20), {16 + n: value}, read=0x20)
    for n in range(10):  # R16 to R25, so not the pointer
        program.point("X", 0x4B)
        program.add("ST X", asm("ST X", r=n), mem={0x4B: program.regs[16 + n]})
        program.add("LD X", asm("LD X", d=9 - n), {25 - n: program.regs[16 + n]})
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(clocks=range(1, 13))
async def test_reset_during_an_instruction(dut, clocks):
    """One clock of reset, at any point of a longer instruction, leaves nothing behind."""
    interrupted = [asm("PUSH", r=16), asm("POP", d=17), asm("LD -X", d=18), asm("LD Z+", d=19)]
    interrupted += [asm("OUT", A=SPL, r=20), asm("OUT", A=SREG, r=21)]
    program = prepared()
    program.add_data("PUSH", r=16)
    program.add_data("POP", d=17)
    # The registers keep their values through a reset, so give them some first.
    setup = [asm("LDI", d=d, K=value) for d, value in ((26, 0x50), (27, 0), (30, 0), (31, 0x40))]
    words = setup + interrupted
    await start(dut, words + [asm("NOP")] * (WORDS - len(words)))
    for _ in range(len(setup) + clocks):
        await FallingEdge(dut.clk)

    async def one_clock_reset(dut, image, mem):
        await restart(dut, image, mem, clocks=1)

    await program.run(dut, reset=one_clock_reset)


@cocotb.test()
@cocotb.parametrize(seed=range(60))
async def test_random_programs(dut, seed):
    """Loads, stores and ALU instructions back to back, compared with model.py."""
    choose = random.Random(seed)
    program = prepared()
    while len(program.steps) < WORDS - 8:
        mnemonic = choose.choice([*ALU, *DATA])
        add = add_random_data if mnemonic in DATA else add_random_alu
        add(program, choose, mnemonic)
    await program.run(dut)


@cocotb.test()
async def test_inventory(_):
    """The 26 encodings, each of which has a test above."""
    through_pointers = {
        f"{kind} {way.format(pointer)}"
        for kind in ("LD", "ST")
        for way in WAYS
        for pointer in POINTERS
    }
    others = {"LDS", "STS", "PUSH", "POP", "IN", "OUT", "SBI", "CBI"}
    assert set(DATA) == through_pointers | others
    assert len(DATA) == 26
