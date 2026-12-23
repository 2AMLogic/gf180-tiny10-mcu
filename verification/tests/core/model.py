"""What one instruction does to Rd and SREG, worked out with integer arithmetic.

This is a second derivation of the flag rules in the instruction set manual
(DS40002198B, pages in isa.py). The RTL works from the carries out of bits 3 and
7. Here H, C and V say that a sum is outside its range.
"""

from isa import FLAGS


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
