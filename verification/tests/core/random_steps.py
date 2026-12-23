"""Random instructions for Program, with the results that model.py works out."""

from isa import ALU, DATA, asm
from model import BUS, POINTERS, PROGRAM, RAM, SPH, SPL, execute


def add_random_alu(program, choose, mnemonic):
    # Half of the choices are R20, so an instruction often uses the last result.
    d, r = (choose.choice([20, choose.randrange(16, 32)]) for _ in range(2))
    number = choose.choice([choose.randrange(256), program.regs[d]])
    fields = {"d": d, "r": r, "K": number, "b": number % 8, "s": number % 8}
    operands = {letter: fields[letter] for letter in "drKbs" if letter in ALU[mnemonic][0]}
    operand = program.regs[r] if "r" in operands else next(reversed(operands.values()), None)
    rd, sreg = execute(mnemonic, program.regs[d], operand, program.sreg)
    changed = {d: rd} if "d" in operands else {}
    program.add(f"{mnemonic} {operands}", asm(mnemonic, **operands), changed, sreg)


def add_random_data(program, choose, mnemonic):
    """A load or store, after the instructions that give it a useful address."""
    kind, _, way = mnemonic.partition(" ")
    others = [n for n in range(16, 32) if not way or n - POINTERS[way.strip("+-")] not in (0, 1)]
    register = choose.choice([20, choose.choice(others)])
    fields = {
        "d": register,
        "r": register,
        "k": choose.choice([choose.choice(RAM), choose.randrange(0x40, 0xC0)]),
        "A": choose.randrange(32 if kind in ("SBI", "CBI") else 64),
        "b": choose.randrange(8),
    }
    operands = {letter: fields[letter] for letter in "drkAb" if letter in DATA[mnemonic][0]}

    if way:
        pointer = way.strip("+-")
        address = program.regs[POINTERS[pointer]] + 256 * program.regs[POINTERS[pointer] + 1]
        useful = address in RAM or address in BUS or address in written(program)
        if not useful or choose.random() < 0.3:
            places = [RAM, RAM, BUS, written(program), range(1 << 16), [0x3F, 0x40, 0x5F, 0x60]]
            program.point(pointer, choose.choice(choose.choice(places)))
        address = program.regs[POINTERS[pointer]] + 256 * program.regs[POINTERS[pointer] + 1]
        address -= way.startswith("-")
        if kind == "LD" and address in PROGRAM and address not in written(program):
            return  # this byte is not decided yet
    elif kind in ("PUSH", "POP") and not RAM.start < program.sp < RAM.stop - 1:
        for port, value in ((SPH, 0), (SPL, choose.choice(RAM[1:-1]))):
            program.ldi(20, value)
            program.add_data("OUT", A=port, r=20)
    program.add_data(mnemonic, **operands)


def written(program):
    """The addresses of the program bytes that are decided so far."""
    return PROGRAM[: 2 * len(program.steps)]
