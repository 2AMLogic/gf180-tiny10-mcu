"""The register, ALU and status instructions, run from program memory.

The data sheet (DS40002060A pp. 159-160) says which flags each instruction
changes and that each takes one clock. The rules for the flag values are in the
instruction set manual (DS40002198B). Pages for each instruction are in isa.py.
"""

import random

import cocotb
from core_bench import Program
from isa import ALIASES, ENCODINGS, FLAGS, asm
from model import execute
from prog_image import WORDS

# Each vector is (carry and zero before, Rd, operand, result, flags after).
# The operand is Rr, K or a bit number. In the flag columns a capital is 1, a
# small letter is 0, and a letter that is missing means "either" before and
# "unchanged" after. The values were worked out by hand from the manual.
ADD = [
    ("", 0x12, 0x34, 0x46, "hsvnzc"),
    ("", 0x0F, 0x01, 0x10, "Hsvnzc"),
    ("", 0x7F, 0x01, 0x80, "HsVNzc"),
    ("", 0x80, 0x80, 0x00, "hSVnZC"),
    ("", 0xFF, 0x01, 0x00, "HsvnZC"),
    ("", 0xC0, 0xC0, 0x80, "hSvNzC"),
]
ADC = [  # sets Z normally, unlike SBC (ISM p. 24)
    ("c", 0x7F, 0x00, 0x7F, "hsvnzc"),
    ("C", 0x0F, 0x00, 0x10, "Hsvnzc"),
    ("C", 0x7F, 0x00, 0x80, "HsVNzc"),
    ("C", 0xFF, 0x00, 0x00, "HsvnZC"),
    ("C", 0x80, 0x7F, 0x00, "HsvnZC"),
    ("C", 0xFF, 0xFF, 0xFF, "HSvNzC"),
]
SUB = [
    ("", 0x34, 0x12, 0x22, "hsvnzc"),
    ("", 0x10, 0x01, 0x0F, "Hsvnzc"),
    ("", 0x00, 0x01, 0xFF, "HSvNzC"),
    ("", 0x80, 0x01, 0x7F, "HSVnzc"),
    ("", 0x7F, 0xFF, 0x80, "hsVNzC"),
    ("", 0x55, 0x55, 0x00, "hsvnZc"),
]
SBC = [  # a zero result keeps the old Z (ISM pp. 67, 117, 118)
    ("c", 0x34, 0x12, 0x22, "hsvnzc"),
    ("C", 0x34, 0x12, 0x21, "hsvnzc"),
    ("cz", 0x55, 0x55, 0x00, "hsvnzc"),
    ("cZ", 0x55, 0x55, 0x00, "hsvnZc"),
    ("Cz", 0x10, 0x0F, 0x00, "Hsvnzc"),
    ("CZ", 0x10, 0x0F, 0x00, "HsvnZc"),
    ("CZ", 0x00, 0xFF, 0x00, "HsvnZC"),
    ("C", 0x00, 0x00, 0xFF, "HSvNzC"),
    ("C", 0x80, 0x00, 0x7F, "HSVnzc"),
    ("C", 0x7F, 0xFF, 0x7F, "HsvnzC"),
]
AND = [
    ("", 0xF0, 0x3C, 0x30, "svnz"),
    ("", 0xF0, 0x0F, 0x00, "svnZ"),
    ("", 0xF0, 0x81, 0x80, "SvNz"),
]
OR = [
    ("", 0x05, 0x50, 0x55, "svnz"),
    ("", 0x00, 0x00, 0x00, "svnZ"),
    ("", 0x0F, 0x81, 0x8F, "SvNz"),
]


def unwritten(vectors):
    """The same flags, but Rd keeps its value."""
    return [(before, rd, operand, rd, after) for before, rd, operand, _, after in vectors]


VECTORS = {
    "ADD": ADD,
    "ADC": ADC,
    "SUB": SUB,
    "SUBI": SUB,
    "CP": unwritten(SUB),
    "CPI": unwritten(SUB),
    "SBC": SBC,
    "SBCI": SBC,
    "CPC": unwritten(SBC),
    "AND": AND,
    "ANDI": AND,
    "OR": OR,
    "ORI": OR,
    "SBR": OR,
    "CBR": [
        ("", 0xFF, 0x0F, 0xF0, "SvNz"),
        ("", 0x3C, 0xF0, 0x0C, "svnz"),
        ("", 0x3C, 0xFF, 0x00, "svnZ"),
    ],
    "EOR": [
        ("", 0x3C, 0x0F, 0x33, "svnz"),
        ("", 0xAA, 0xAA, 0x00, "svnZ"),
        ("", 0xFF, 0x0F, 0xF0, "SvNz"),
    ],
    "COM": [
        ("", 0x00, None, 0xFF, "SvNzC"),
        ("", 0xAA, None, 0x55, "svnzC"),
        ("", 0xFF, None, 0x00, "svnZC"),
    ],
    "NEG": [
        ("", 0x00, None, 0x00, "hsvnZc"),
        ("", 0x01, None, 0xFF, "HSvNzC"),
        ("", 0x10, None, 0xF0, "hSvNzC"),
        ("", 0x80, None, 0x80, "hsVNzC"),
        ("", 0xFF, None, 0x01, "HsvnzC"),
    ],
    "INC": [
        ("", 0x0F, None, 0x10, "svnz"),
        ("", 0x7F, None, 0x80, "sVNz"),
        ("", 0x80, None, 0x81, "SvNz"),
        ("", 0xFF, None, 0x00, "svnZ"),
    ],
    "DEC": [
        ("", 0x10, None, 0x0F, "svnz"),
        ("", 0x80, None, 0x7F, "SVnz"),
        ("", 0x00, None, 0xFF, "SvNz"),
        ("", 0x01, None, 0x00, "svnZ"),
    ],
    "LSL": [
        ("", 0x48, None, 0x90, "HsVNzc"),
        ("", 0x80, None, 0x00, "hSVnZC"),
        ("", 0xC1, None, 0x82, "hSvNzC"),
    ],
    "ROL": [
        ("c", 0x80, None, 0x00, "hSVnZC"),
        ("C", 0x80, None, 0x01, "hSVnzC"),
        ("C", 0x48, None, 0x91, "HsVNzc"),
        ("C", 0xC0, None, 0x81, "hSvNzC"),
    ],
    "LSR": [
        ("", 0x80, None, 0x40, "svnzc"),
        ("", 0x03, None, 0x01, "SVnzC"),
        ("", 0x01, None, 0x00, "SVnZC"),
        ("", 0x00, None, 0x00, "svnZc"),
    ],
    "ROR": [
        ("c", 0x80, None, 0x40, "svnzc"),
        ("C", 0x00, None, 0x80, "sVNzc"),
        ("C", 0x01, None, 0x80, "SvNzC"),
        ("c", 0x01, None, 0x00, "SVnZC"),
    ],
    "ASR": [
        ("", 0x02, None, 0x01, "svnzc"),
        ("", 0x80, None, 0xC0, "sVNzc"),
        ("", 0x81, None, 0xC0, "SvNzC"),
        ("", 0x01, None, 0x00, "SVnZC"),
    ],
    "TST": [
        ("", 0x01, None, 0x01, "svnz"),
        ("", 0x00, None, 0x00, "svnZ"),
        ("", 0x80, None, 0x80, "SvNz"),
    ],
    "CLR": [("", 0xA5, None, 0x00, "svnZ")],
    "SWAP": [("", 0xA5, None, 0x5A, ""), ("", 0x0F, None, 0xF0, "")],
    "MOV": [("", 0x00, 0xA5, 0xA5, ""), ("", 0xFF, 0x00, 0x00, "")],
    "LDI": [("", 0x00, 0xA5, 0xA5, ""), ("", 0xFF, 0x00, 0x00, "")],
    "SER": [("", 0x00, None, 0xFF, "")],
    "BST": [("", 1 << b, b, 1 << b, "T") for b in range(8)]
    + [("", 0xFF - (1 << b), b, 0xFF - (1 << b), "t") for b in range(8)],
    "BLD": [("T", 0x00, b, 1 << b, "") for b in range(8)]
    + [("t", 0xFF, b, 0xFF - (1 << b), "") for b in range(8)]
    + [("T", 0xFF, 4, 0xFF, ""), ("t", 0x00, 4, 0x00, "")],
}


def with_flags(sreg, flags):
    """SREG with the named flags set (capital) or cleared (small)."""
    for flag in flags:
        bit = 1 << 7 - FLAGS.index(flag.upper())
        sreg = sreg | bit if flag.isupper() else sreg & ~bit
    return sreg


def operand_letter(mnemonic):
    """The encoding letter that a vector's operand column fills, or None."""
    if mnemonic in ("SBR", "CBR"):
        return "K"
    if mnemonic in ALIASES:
        return None
    return next((c for c in "rKb" if c in ENCODINGS[mnemonic][0]), None)


@cocotb.test()
@cocotb.parametrize(mnemonic=list(VECTORS), registers=[(16, 31), (31, 16)])
async def test_vectors(dut, mnemonic, registers):
    """Result, all eight SREG bits, the 15 other registers, and one clock each.

    Every vector runs with the flags it does not name at 0 and again at 1, and
    with R16 and R31 each as destination and as source.
    """
    d, r = registers
    letter = operand_letter(mnemonic)
    program = Program()
    program.fill_registers()
    for before, rd, operand, result, after in VECTORS[mnemonic]:
        for others in (0x00, 0xFF):
            program.ldi(d, rd)
            if letter == "r":
                program.ldi(r, operand)
            sreg = with_flags(others, before)
            program.set_sreg(sreg)
            operands = {"d": d}
            if letter:
                operands[letter] = r if letter == "r" else operand
            word = asm(mnemonic, **operands)
            program.add(f"{mnemonic} {operands}", word, {d: result}, with_flags(sreg, after))
    await program.run(dut)


@cocotb.test()
async def test_status_bit_instructions(dut):
    """Each SEx and CLx changes its own bit and no other, from all 0 and all 1."""
    program = Program()
    program.fill_registers()
    for flag in FLAGS:
        for mnemonic, after in ((f"SE{flag}", flag), (f"CL{flag}", flag.lower())):
            for before in (0x00, 0xFF):
                program.set_sreg(before)
                program.add(mnemonic, asm(mnemonic), sreg=with_flags(before, after))
    await program.run(dut)


@cocotb.test()
async def test_multi_byte_zero(dut):
    """After a 3-byte compare or subtract, Z is set only if every byte was zero."""
    program = Program()
    program.fill_registers()
    left = (0x02, 0x21, 0x31)  # low byte first
    # Differences of 1 do not borrow, so the bytes above the differing one are zero.
    for right in (left, (0x01, 0x21, 0x31), (0x02, 0x20, 0x31), (0x02, 0x21, 0x30)):
        for first, rest in (("CP", "CPC"), ("SUB", "SBC")):
            for d, value in enumerate(left + right, start=16):
                program.ldi(d, value)
            for i in range(3):
                mnemonic = rest if i else first
                changed = {16 + i: left[i] - right[i]} if first == "SUB" else {}
                sreg = with_flags(0, "Z" if left[: i + 1] == right[: i + 1] else "z")
                program.add(mnemonic, asm(mnemonic, d=16 + i, r=19 + i), changed, sreg)
    await program.run(dut)


@cocotb.test()
async def test_every_register_number(dut):
    """Numbers 0-15 select R16-R31, as destination and as source (rtl/README.md)."""
    program = Program()
    program.fill_registers()
    for number in range(32):
        d, r = number, 31 - number  # R16 and R31 are each read and written
        value = 0x80 | number
        program.ldi(16 + r % 16, value)
        program.add(f"MOV {d}, {r}", asm("MOV", d=d, r=r), {16 + d % 16: value})
        program.add(f"SWAP {d}", asm("SWAP", d=d), {16 + d % 16: (value << 4 | value >> 4) & 0xFF})
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(seed=range(40))
async def test_random_programs(dut, seed):
    """512 back-to-back instructions on all the registers, compared with model.py."""
    choose = random.Random(seed)
    program = Program()
    program.fill_registers()
    while len(program.steps) < WORDS:
        mnemonic = choose.choice(list(ENCODINGS))
        # Half of the choices are R20, so an instruction often uses the last result.
        d, r = (choose.choice([20, choose.randrange(16, 32)]) for _ in range(2))
        number = choose.choice([choose.randrange(256), program.regs[d]])
        fields = {"d": d, "r": r, "K": number, "b": number % 8, "s": number % 8}
        operands = {
            letter: fields[letter] for letter in "drKbs" if letter in ENCODINGS[mnemonic][0]
        }
        operand = program.regs[r] if "r" in operands else next(reversed(operands.values()), None)
        rd, sreg = execute(mnemonic, program.regs[d], operand, program.sreg)
        changed = {d: rd} if "d" in operands else {}
        program.add(f"{mnemonic} {operands}", asm(mnemonic, **operands), changed, sreg)
    await program.run(dut)


@cocotb.test()
async def test_inventory(_):
    """51 mnemonics are 28 encodings and 23 other names for them, and each one is tested."""
    encodings = set(ENCODINGS) - {"NOP"}
    assert (len(encodings), len(ALIASES)) == (28, 23)
    status = {"BSET", "BCLR"}  # in test_status_bit_instructions, by their other names
    status |= {name for name, (encoding, *_) in ALIASES.items() if encoding in status}
    assert set(VECTORS) | status == encodings | set(ALIASES)
