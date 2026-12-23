"""Random instructions for Program, with the results that model.py works out."""

from core_bench import Program
from isa import ALU, DATA, ENCODINGS, FLOW, asm
from model import BUS, POINTERS, PROGRAM, RAM, SPH, SPL, execute
from prog_image import WORDS


def add_random_alu(program, choose, mnemonic):
    # Half of the choices are R20, so an instruction often uses the last result.
    d, r = (choose.choice([20, choose.randrange(16, 32)]) for _ in range(2))
    number = choose.choice([choose.randrange(256), program.regs[d]])
    fields = {"d": d, "r": r, "K": number, "b": number % 8, "s": number % 8}
    operands = {letter: fields[letter] for letter in "drKbs" if letter in ALU[mnemonic][0]}
    operand = program.regs[r] if "r" in operands else next(reversed(operands.values()), None)
    rd, sreg = execute(mnemonic, program.regs[d], operand, program.sreg)
    changed = {d: rd} if "d" in operands else {}
    word = asm(mnemonic, **operands)
    program.add(f"{mnemonic} {operands}", word, changed, sreg, one_more=word == asm("SEI"))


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
        useful = address in RAM or address in BUS or is_written(program, address)
        if not useful or choose.random() < 0.3:
            places = [RAM, RAM, BUS, written(program), range(1 << 16), [0x3F, 0x40, 0x5F, 0x60]]
            program.point(pointer, choose.choice(choose.choice(places)))
        address = program.regs[POINTERS[pointer]] + 256 * program.regs[POINTERS[pointer] + 1]
        address -= way.startswith("-")
        if kind == "LD" and address in PROGRAM and not is_written(program, address):
            return  # this byte is not decided yet
    elif kind in ("PUSH", "POP") and not RAM.start < program.sp < RAM.stop - 1:
        for port, value in ((SPH, 0), (SPL, choose.choice(RAM[1:-1]))):
            program.ldi(20, value)
            program.add_data("OUT", A=port, r=20)
    program.add_data(mnemonic, **operands)


def written(program):
    """The addresses of the program bytes that are decided so far."""
    return [PROGRAM[2 * address + half] for address in program.words for half in (0, 1)]


def is_written(program, address):
    return address in PROGRAM and (address - PROGRAM.start) // 2 in program.words


VECTORS = range(1, 11)  # word addresses that belong to the interrupts, DS p. 45
ROOM = 12  # more instructions than any function here adds in a row


def places(program):
    """The addresses with room for ROOM instructions, where a jump can go.

    Those near the PC are left out, because the instructions before the jump go there.
    """
    found, free = [], 0
    for address in reversed(range(WORDS)):
        free = 0 if address in program.words or address in VECTORS else free + 1
        if free >= ROOM and abs(address - program.pc) >= ROOM:
            found.append(address)
    return found


def has_room(program):
    return program.pc not in VECTORS and all(
        program.pc + n < WORDS and program.pc + n not in program.words for n in range(ROOM)
    )


def move_stack(program, choose, first, last):
    """Make sure that SP is in this range."""
    if not first <= program.sp <= last:
        for port, value in ((SPH, 0), (SPL, choose.randrange(first, last + 1))):
            program.ldi(20, value)
            program.add_data("OUT", A=port, r=20)


def distance(program, address):
    """k for a jump from here to there, the short way around the memory."""
    return (address - program.pc - 1 + WORDS // 2) % WORDS - WORDS // 2


def add_random_flow(program, choose, mnemonic, targets):
    """An instruction of FLOW, after those that it needs. A jump goes to one of `targets`."""
    fields = {"d": choose.randrange(16, 32), "r": choose.randrange(16, 32)}
    fields |= {"A": choose.randrange(32), "b": choose.randrange(8), "s": choose.randrange(8)}
    to = choose.choice(targets)
    if mnemonic in ("RCALL", "ICALL"):
        move_stack(program, choose, 0x41, 0x5F)
    if mnemonic in ("IJMP", "ICALL"):
        program.point("Z", to + WORDS * choose.randrange(128))
    elif mnemonic in ("RJMP", "RCALL"):
        # Any of the eight distances that go there
        fields["k"] = distance(program, to) % WORDS + WORDS * choose.randrange(-4, 4)
    elif mnemonic in ("RET", "RETI"):
        move_stack(program, choose, 0x42, 0x5D)
        high, low = program.mem[program.sp + 1], program.mem[program.sp + 2]
        if high % 2 * 256 + low not in targets:
            for value in (to % 256, to // 256 + 2 * choose.randrange(128)):
                program.ldi(20, value)
                program.add_data("PUSH", r=20)
    elif mnemonic in ("BRBS", "BRBC"):
        near = [k for k in (distance(program, there) for there in targets) if -64 <= k < 64]
        if (program.sreg >> fields["s"] & 1) == (mnemonic == "BRBS") and not near:
            mnemonic = "BRBC" if mnemonic == "BRBS" else "BRBS"
        taken = (program.sreg >> fields["s"] & 1) == (mnemonic == "BRBS")
        fields["k"] = choose.choice(near) if taken else choose.randrange(-64, 64)
    elif mnemonic == "CPSE" and choose.random() < 0.5:
        fields["r"] = fields["d"]
    pattern = FLOW[mnemonic][0]
    operands = {letter: fields[letter] for letter in "drAbsk" if letter in pattern}
    after = program.pc + 1
    program.add_flow(mnemonic, **operands)
    if program.pc == after + 1 and mnemonic[:2] in ("CP", "SB"):
        program.place(after, choose.choice(EXAMPLES))


# Something for a skip to skip: one word of each encoding, with every operand bit at 1.
EXAMPLES = [
    int("".join(bit if bit in "01" else "1" for bit in encoding.replace(" ", "")), 2)
    for encoding, *_ in ENCODINGS.values()
]


def random_program(choose, interrupts=False):
    """A program that fills most of the memory, with random interrupt requests on demand.

    An interrupt is served after the first instruction that ends with I set, a request
    up, and no need for one more instruction. Each vector is used once.
    """
    program = Program()
    program.add_flow("RJMP", k=VECTORS.stop - 1)
    program.fill_registers()
    unused, waiting = set(VECTORS) if interrupts else set(), set()
    while targets := places(program):
        if not has_room(program):
            program.add_flow("RJMP", k=distance(program, choose.choice(targets)))
        elif waiting and program.sp not in STACK:
            move_stack(program, choose, STACK.start, STACK.stop - 1)
        else:
            # Return early if requests wait, so that a program serves many of them.
            mnemonic = choose.choice(
                list(ENCODINGS) if not waiting or choose.random() < 0.7 else ["RETI"]
            )
            if mnemonic in ALU:
                add_random_alu(program, choose, mnemonic)
            elif mnemonic in DATA:
                add_random_data(program, choose, mnemonic)
            else:
                add_random_flow(program, choose, mnemonic, targets)
        change_requests(program, choose, unused, waiting)
        while waiting and program.sreg & 0x80 and program.one_more:
            add_random_alu(program, choose, choose.choice(list(ALU)))
        if waiting and program.sreg & 0x80:
            vector = min(waiting)
            program.interrupt(vector)
            waiting.remove(vector)
            change_requests(program, choose, unused, waiting)
    return program


STACK = range(0x41, 0x60)  # where SP leaves room for a return address


def change_requests(program, choose, unused, waiting):
    """Maybe raise some requests, or take one away, in some clock of the last step."""
    clock = choose.randrange(1, program.steps[-1].clocks + 1)
    if waiting and choose.random() < 0.02:
        vector = choose.choice(sorted(waiting))
        program.withdraw(vector, clock=clock)
        waiting.remove(vector)
        unused.add(vector)
    elif unused and program.sp in STACK and choose.random() < 0.08:
        vectors = choose.sample(sorted(unused), min(len(unused), choose.choice((1, 1, 2, 3))))
        program.request(*vectors, clock=clock)
        waiting.update(vectors)
        unused.difference_update(vectors)
