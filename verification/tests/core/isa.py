"""The instructions the core executes so far, and an assembler for them.

"DS" is the data sheet DS40002060A and "ISM" is the instruction set manual
DS40002198B. The DS page gives the clock count and the ISM page is where the
description starts.
"""

import re

FLAGS = "ITHSVNZC"  # SREG bits 7 to 0, DS p. 22

# mnemonic: (encoding, DS page, ISM page)
ENCODINGS = {
    "NOP": ("0000 0000 0000 0000", 160, 104),
    # Arithmetic
    "ADD": ("0000 11rd dddd rrrr", 159, 25),
    "ADC": ("0001 11rd dddd rrrr", 159, 24),
    "SUB": ("0001 10rd dddd rrrr", 159, 143),
    "SUBI": ("0101 KKKK dddd KKKK", 159, 144),
    "SBC": ("0000 10rd dddd rrrr", 159, 116),
    "SBCI": ("0100 KKKK dddd KKKK", 159, 117),
    "INC": ("1001 010d dddd 0011", 159, 83),
    "DEC": ("1001 010d dddd 1010", 159, 69),
    "NEG": ("1001 010d dddd 0001", 159, 103),
    # Logic
    "AND": ("0010 00rd dddd rrrr", 159, 27),
    "ANDI": ("0111 KKKK dddd KKKK", 159, 28),
    "OR": ("0010 10rd dddd rrrr", 159, 105),
    "ORI": ("0110 KKKK dddd KKKK", 159, 106),
    "EOR": ("0010 01rd dddd rrrr", 159, 75),
    "COM": ("1001 010d dddd 0000", 159, 64),
    # Compare
    "CP": ("0001 01rd dddd rrrr", 159, 65),
    "CPC": ("0000 01rd dddd rrrr", 159, 66),
    "CPI": ("0011 KKKK dddd KKKK", 159, 67),
    # Shift and swap
    "LSR": ("1001 010d dddd 0110", 159, 97),
    "ROR": ("1001 010d dddd 0111", 159, 115),
    "ASR": ("1001 010d dddd 0101", 159, 29),
    "SWAP": ("1001 010d dddd 0010", 159, 145),
    # Status and T bit
    "BSET": ("1001 0100 0sss 1000", 159, 52),
    "BCLR": ("1001 0100 1sss 1000", 159, 30),
    "BST": ("1111 101d dddd 0bbb", 160, 53),
    "BLD": ("1111 100d dddd 0bbb", 160, 31),
    # Move
    "MOV": ("0010 11rd dddd rrrr", 160, 98),
    "LDI": ("1110 KKKK dddd KKKK", 160, 92),
}

# Other names for encodings above: (the encoding, its operands, DS page, ISM page)
ALIASES = {
    "LSL": ("ADD", lambda d: {"d": d, "r": d}, 159, 96),
    "ROL": ("ADC", lambda d: {"d": d, "r": d}, 159, 114),
    "TST": ("AND", lambda d: {"d": d, "r": d}, 159, 146),
    "CLR": ("EOR", lambda d: {"d": d, "r": d}, 159, 60),
    "SBR": ("ORI", lambda d, K: {"d": d, "K": K}, 159, 122),
    "CBR": ("ANDI", lambda d, K: {"d": d, "K": 0xFF - K}, 159, 56),
    "SER": ("LDI", lambda d: {"d": d, "K": 0xFF}, 159, 128),
    "SEC": ("BSET", lambda: {"s": 0}, 160, 125),
    "SEZ": ("BSET", lambda: {"s": 1}, 160, 132),
    "SEN": ("BSET", lambda: {"s": 2}, 160, 128),
    "SEV": ("BSET", lambda: {"s": 3}, 160, 131),
    "SES": ("BSET", lambda: {"s": 4}, 160, 129),
    "SEH": ("BSET", lambda: {"s": 5}, 160, 126),
    "SET": ("BSET", lambda: {"s": 6}, 160, 130),
    "SEI": ("BSET", lambda: {"s": 7}, 160, 127),
    "CLC": ("BCLR", lambda: {"s": 0}, 160, 57),
    "CLZ": ("BCLR", lambda: {"s": 1}, 160, 63),
    "CLN": ("BCLR", lambda: {"s": 2}, 160, 59),
    "CLV": ("BCLR", lambda: {"s": 3}, 160, 62),
    "CLS": ("BCLR", lambda: {"s": 4}, 160, 61),
    "CLH": ("BCLR", lambda: {"s": 5}, 160, 57),
    "CLT": ("BCLR", lambda: {"s": 6}, 160, 62),
    "CLI": ("BCLR", lambda: {"s": 7}, 160, 58),
}


def asm(mnemonic, **operands):
    """The 16-bit word for one instruction, e.g. asm("ADD", d=16, r=31)."""
    if mnemonic in ALIASES:
        mnemonic, resolve, *_ = ALIASES[mnemonic]
        operands = resolve(**operands)
    pattern = ENCODINGS[mnemonic][0].replace(" ", "")
    assert set(operands) == set(re.sub("[01]", "", pattern)), f"{mnemonic} {operands}"
    word = int(re.sub("[^01]", "0", pattern), 2)
    for letter, value in operands.items():
        # Fill from the low end. The immediate forms have four d bits: R16 is 0.
        places = [15 - i for i, c in enumerate(pattern) if c == letter]
        for bit, place in enumerate(reversed(places)):
            word |= (value >> bit & 1) << place
    return word


def decode(word):
    """The mnemonics in ENCODINGS whose encoding covers this word."""
    bits = f"{word:016b}"
    return [name for name, pattern in _PATTERNS.items() if pattern.fullmatch(bits)]


_PATTERNS = {
    name: re.compile(re.sub("[^01]", ".", encoding.replace(" ", "")))
    for name, (encoding, *_) in ENCODINGS.items()
}
