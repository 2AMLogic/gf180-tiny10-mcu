"""Interrupt entry, priority, return, and the instruction boundary at which they happen.

"DS" is the data sheet DS40002060A. Cocotb plays the peripherals: it raises a request
in a chosen clock and takes it away after the core acknowledges it. Program.run()
checks the acknowledge in every clock, so an entry that is one clock or one instruction
early or late fails.
"""

import random
from itertools import combinations

import cocotb
from cocotb.triggers import FallingEdge
from core_bench import NOP, Program, restart, start
from isa import DATA, OPEN_CLOCKS, asm
from model import SREG
from prog_image import WORDS
from random_steps import VECTORS, random_program

MAIN = 0x118  # the main program is above 0x100, so both bytes of its addresses matter
SREG_I = 0x80


def prepared(sreg, **kwargs):
    """A program that has jumped over the vectors and given everything a value to protect.

    The last instruction is SEI if `sreg` has I set, so one more has to run before an
    interrupt.
    """
    program = Program(**kwargs)
    program.add("RJMP", asm("RJMP", k=MAIN - 1), clocks=2, to=MAIN)
    program.fill_registers()
    program.set_sreg(sreg)
    assert program.pc == MAIN + 24
    return program


def reti(program, to):
    """RETI, which has to go to this address."""
    sp, sreg = program.sp + 2, program.sreg | SREG_I
    program.add("RETI", asm("RETI"), clocks=OPEN_CLOCKS["RETI"], to=to, sp=sp, sreg=sreg,
                one_more=True)  # fmt: skip


@cocotb.test()
@cocotb.parametrize(sreg=[0x80, 0xFF, 0xD5, 0xAA])
async def test_entry_and_return(dut, sreg):
    """Entry takes 4 clocks, stores the return address and clears I. RETI undoes it (DS pp. 19-21).

    The program is interrupted at 0x153, so the stack gets 0x53 and, below it, 0x01.
    """
    program = prepared(sreg)
    program.add("RJMP", asm("RJMP", k=0x152 - program.pc - 1), clocks=2, to=0x152)
    program.ldi(19, 0x55)
    program.request(1)
    program.interrupt(1)
    step = program.steps[-1]
    assert (step.clocks, step.pc, step.sp, step.sreg) == (4, 0x153, 0x5D, sreg & 0x7F)
    assert (step.mem[0x5F], step.mem[0x5E]) == (0x53, 0x01)
    # The jump at the vector is an instruction like any other (rtl/README.md).
    program.add("RJMP", asm("RJMP", k=0x40), clocks=2, to=0x042)
    program.ldi(20, 0x99)
    reti(program, 0x153)
    assert (program.sp, program.sreg) == (0x5F, sreg)
    program.ldi(21, 0x66)
    program.ldi(22, 0x77)
    await program.run(dut)


@cocotb.test()
async def test_every_vector(dut):
    """The ten vectors are at word addresses 0x001 to 0x00A (DS p. 45)."""
    program = prepared(SREG_I)
    for vector in range(1, 11):
        program.ldi(20, vector)
        program.request(vector)
        back = program.pc
        program.interrupt(vector)
        assert program.pc == vector
        reti(program, back)
        program.ldi(21, vector)
    await program.run(dut)


def served_in_turn(program, vectors):
    """Each request here is up. After each return, one instruction runs (DS p. 20)."""
    for vector in vectors:
        back = program.pc
        program.interrupt(vector)
        reti(program, back)
        program.ldi(16 + vector, vector)


@cocotb.test()
async def test_all_pending(dut):
    """Ten requests that come together are served from the lowest address up (DS pp. 20, 45)."""
    program = prepared(SREG_I)
    program.ldi(20, 0x00)
    program.request(*VECTORS)
    served_in_turn(program, range(1, 11))
    program.ldi(20, 0x01)
    # Again, in the opposite order of arrival, while I is clear.
    program.set_sreg(0x00)
    for vector in reversed(VECTORS):
        program.ldi(20, vector)
        program.request(vector)
    program.add("SEI", asm("SEI"), sreg=SREG_I)
    program.ldi(20, 0x02)
    served_in_turn(program, range(1, 11))
    program.ldi(20, 0x03)
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(sizes=[(1, 2, 3), (4,), (5,), (6,), (7, 8, 9, 10)])
async def test_priority(dut, sizes):
    """The lowest address wins in each of the 1023 sets of requests (DS p. 20)."""
    program = prepared(SREG_I)
    loop = program.pc
    for size in sizes:
        for vectors in combinations(VECTORS, size):
            program.ldi(20, 0x55)
            program.request(*vectors)
            program.interrupt(vectors[0])
            program.withdraw(*vectors[1:], clock=2)
            reti(program, loop + 1)
            program.add("RJMP", asm("RJMP", k=-2), clocks=2, to=loop)
    await program.run(dut)


@cocotb.test()
async def test_masked(dut):
    """Requests wait while I is clear, for any number of instructions (DS p. 20)."""
    program = prepared(0x7F)
    program.ldi(20, 0x00)
    program.request(4, 9)
    for n in range(20):
        program.ldi(20, n)
    program.add_flow("RCALL", k=0x20)
    program.add_flow("RET")
    program.set_sreg(0xFF)  # it ends with SEI
    program.ldi(20, 0xAA)
    served_in_turn(program, (4, 9))
    program.ldi(20, 0xBB)
    await program.run(dut)


# Instructions of every length: operands, clocks, and where they lead. That is an
# address from 0x0C0 up, or else a distance. example() has what they need.
EXAMPLES = {
    "LDI": ({"d": 20, "K": 0x3C}, 1, 1),
    "IN": ({"d": 20, "A": 0x20}, 1, 1),
    "SLEEP": ({}, 1, 1),
    "PUSH": ({"r": 20}, OPEN_CLOCKS["PUSH"], 1),
    "POP": ({"d": 20}, OPEN_CLOCKS["POP"], 1),
    "LD Z": ({"d": 20}, 2, 1),
    "LD Z+": ({"d": 20}, OPEN_CLOCKS["LD+ from program memory"], 1),
    "LD -Z": ({"d": 20}, 3, 1),
    "ST -Y": ({"r": 20}, 2, 1),
    "RJMP": ({"k": 6}, 2, 7),
    "IJMP": ({}, 2, 0x0C1),
    "RCALL": ({"k": 6}, 3, 7),
    "ICALL": ({}, 3, 0x0C1),
    "RET": ({}, OPEN_CLOCKS["RET"], 0x1C0),
    "BRBS": ({"s": 7, "k": 6}, 2, 7),
    "BRBC": ({"s": 7, "k": 6}, 1, 1),
    "SBRS": ({"r": 21, "b": 0}, 2, 2),
    "SBRC": ({"r": 21, "b": 0}, 1, 1),
    "SBIC": ({"A": 0x02, "b": 3}, 2, 2),
    "CPSE": ({"d": 21, "r": 21}, 2, 2),
}


def prepare_example(program):
    """Y in RAM, Z = 0x40C1 for loads and jumps, R21 = 1, and 0x01C0 on the stack."""
    program.place(0x060, 0xA5C3)  # the program word that the loads read
    program.point("Y", 0x0048)
    program.point("Z", 0x40C1)
    for value in (0xC0, 0x01):
        program.ldi(21, value)
        program.add_data("PUSH", r=21)


def example(program, mnemonic):
    """Append this instruction, and check that it leads to the address in the table."""
    operands, clocks, to = EXAMPLES[mnemonic]
    to = to if to >= 0x0C0 else program.pc + to
    if to == program.pc + 2:
        program.place(program.pc + 1, asm("SEI"))  # skipped, so it must not count
    if mnemonic == "LDI":
        program.ldi(operands["d"], operands["K"])
    elif mnemonic in DATA:
        program.add_data(mnemonic, **operands)
    else:
        program.add_flow(mnemonic, **operands)
    assert (program.steps[-1].clocks, program.pc) == (clocks, to)


@cocotb.test()
@cocotb.parametrize(mnemonic=list(EXAMPLES))
async def test_request_during_an_instruction(dut, mnemonic):
    """The instruction finishes first, whichever clock the request comes in (DS p. 21).

    The interrupt then returns to the instruction that would have been next. After a
    skip, that is the one after the skipped instruction.
    """
    for clock in range(1, EXAMPLES[mnemonic][1] + 1):
        program = prepared(SREG_I | 0x25, mem={0x02: 0x00})
        prepare_example(program)
        example(program, mnemonic)
        program.request(6, clock=clock)
        back = program.pc
        program.interrupt(6)
        reti(program, back)
        program.ldi(22, 0x5A)
        program.ldi(23, 0xA5)
        await program.run(dut, reset=start if clock == 1 else restart)


def set_i(program, how):
    """Set I: by SEI, by a store to SREG, or by a RETI that goes to the next instruction."""
    if how == "SEI":
        program.add("SEI", asm("SEI"), sreg=program.sreg | SREG_I)
    elif how == "RETI":
        to = program.pc + 5
        for value in (to & 0xFF, to >> 8):
            program.ldi(20, value)
            program.add_data("PUSH", r=20)
        reti(program, to)
    else:
        program.point("X", SREG)
        program.ldi(20, SREG_I | 0x12)
        program.add(
            how, asm(how, r=20, **({"A": SREG} if how == "OUT" else {})), sreg=SREG_I | 0x12
        )


@cocotb.test()
@cocotb.parametrize(
    how=["SEI", "RETI", "OUT", "ST X"],
    following=["LDI", "SLEEP", "LD Z", "RCALL", "RET", "SBRS", "BRBS"],
)
async def test_one_more_instruction(dut, how, following):
    """After SEI and RETI, one instruction runs before a request is served (DS pp. 20, 21).

    The same after a store that sets I: see rtl/README.md. The instruction may be a long
    one, or SLEEP, as in the example on DS p. 21.
    """
    program = prepared(0x01)
    program.ldi(20, 0x00)
    program.request(3)
    prepare_example(program)
    set_i(program, how)
    example(program, following)
    served_in_turn(program, (3,))
    program.ldi(20, 0x79)
    await program.run(dut)


@cocotb.test()
async def test_one_more_instruction_each_time(dut):
    """SEI delays a request again if it follows SEI or RETI, and when I was already set."""
    program = prepared(0x00)
    program.ldi(20, 0x00)
    program.request(2, 7)
    for _ in range(3):
        program.add("SEI", asm("SEI"), sreg=SREG_I)
    program.ldi(20, 0x01)
    back = program.pc
    program.interrupt(2)
    reti(program, back)
    program.add("SEI", asm("SEI"))
    program.ldi(20, 0x02)
    served_in_turn(program, (7,))
    program.ldi(20, 0x03)
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(how=["CLI", "OUT", "ST X"])
async def test_request_with_cli(dut, how):
    """A request that comes in the clock of CLI is not served (DS p. 20), nor with a store.

    One that comes in the clock before is served first, and CLI runs after the return.
    """
    program = prepared(SREG_I | 0x01)
    program.point("X", SREG)
    program.ldi(20, 0x01)

    def clear_i():
        operands = {"CLI": {}, "OUT": {"A": SREG, "r": 20}, "ST X": {"r": 20}}[how]
        program.add(how, asm(how, **operands), sreg=0x01)

    clear_i()
    program.request(5)
    for n in range(5):
        program.ldi(21, n)
    program.add("SEI", asm("SEI"), sreg=SREG_I | 0x01)
    program.ldi(21, 0x55)
    served_in_turn(program, (5,))

    program.ldi(20, 0x01)
    program.request(8)
    back = program.pc
    program.interrupt(8)
    reti(program, back)
    clear_i()
    program.ldi(21, 0x66)
    program.ldi(21, 0x67)
    await program.run(dut)


@cocotb.test()
async def test_sei_then_cli(dut):
    """CLI is the one instruction that follows SEI, and then I is clear (DS pp. 20, 21)."""
    program = prepared(0x00)

    def sei():
        program.add("SEI", asm("SEI"), sreg=SREG_I)

    def cli():
        program.add("CLI", asm("CLI"), sreg=0x00)

    program.ldi(20, 0x00)
    program.request(1)  # it is up all the time
    for _ in range(3):
        sei()
        cli()
    program.withdraw(1)
    sei()
    program.request(1)  # it comes with SEI
    cli()
    program.ldi(20, 0x01)
    program.withdraw(1)
    sei()
    cli()
    program.request(1)  # it comes with CLI
    program.ldi(20, 0x02)
    program.ldi(20, 0x03)
    await program.run(dut)


@cocotb.test()
async def test_request_taken_away(dut):
    """A request that is gone when the instruction ends is not served (DS p. 20).

    This is what happens if the instruction itself clears the flag or its enable bit.
    """
    program = prepared(SREG_I)
    program.point("Z", 0x4000)
    program.ldi(20, 0x00)
    program.request(2)  # up in the only clock of an instruction, gone in the next clock
    program.ldi(20, 0x01)
    program.withdraw(2)
    for clock in (1, 2):  # up in both clocks of an instruction, or only in the last
        program.add_data("LD Z", d=21)
        program.request(2, clock=clock)
        program.ldi(20, 0x10 + clock)
        program.withdraw(2)
    program.add_data("LD Z", d=21)  # up only in the first
    program.request(2, clock=1)
    program.withdraw(2, clock=2)
    program.ldi(20, 0x20)
    # The higher one goes away in time, so the lower one is served.
    program.add_data("LD Z", d=21)
    program.request(1, 9, clock=1)
    program.withdraw(1, clock=2)
    served_in_turn(program, (9,))
    program.ldi(20, 0x30)
    await program.run(dut)


@cocotb.test()
async def test_level_request(dut):
    """A request that stays up is served again, one instruction after each return (DS p. 20)."""
    program = prepared(SREG_I)
    program.ldi(20, 0x00)
    program.request(1, level=True)
    program.request(3)
    for n in range(4):  # vector 3 has to wait for it
        back = program.pc
        program.interrupt(1)
        if n == 3:
            program.withdraw(1, clock=3)
        reti(program, back)
        program.ldi(20, n)
    served_in_turn(program, (3,))
    program.ldi(20, 0x33)
    await program.run(dut)


@cocotb.test()
async def test_nested(dut):
    """A handler that sets I can be interrupted, also by a lower priority (DS p. 20)."""
    program = prepared(SREG_I)
    program.ldi(20, 0x00)
    program.request(5)
    backs = []
    for n, vector in enumerate((5, 9, 2, 10)):
        backs.append(program.pc)
        program.interrupt(vector)
        program.add_flow("RJMP", k=0x20 + 0x10 * n)
        program.add("SEI", asm("SEI"), sreg=SREG_I)
        if vector != 10:
            program.request((9, 2, 10)[n])
        program.ldi(20, vector)
    assert program.sp == 0x5F - 8
    for back in reversed(backs):
        reti(program, back)
    program.ldi(20, 0x01)
    await program.run(dut)


@cocotb.test()
async def test_request_during_entry(dut):
    """A higher request that comes during an entry does not change it, and is served next."""
    program = prepared(SREG_I)
    for clock in range(1, 5):
        program.ldi(20, clock)
        program.request(6)
        back = program.pc
        program.interrupt(6)
        program.request(1, clock=clock)
        reti(program, back)
        program.ldi(21, clock)
        served_in_turn(program, (1,))
        program.ldi(22, clock)
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(clocks=range(1, 16))
async def test_reset_during_an_interrupt(dut, clocks):
    """One clock of reset, at any point of an entry or a return, leaves nothing behind."""
    program = Program()
    program.add("RJMP", asm("RJMP", k=0x0F), clocks=2, to=0x010)
    program.ldi(16, 0x44)
    program.request(4)
    for n in range(6):
        program.ldi(17, n)
    program.add("SEI", asm("SEI"), sreg=SREG_I)
    program.ldi(16, 0x45)
    served_in_turn(program, (4,))
    program.ldi(16, 0x46)

    # Clocks 1 to 4 run RJMP, SEI and NOP. The entry is 5 to 8, then come RETI and NOP.
    entries = (5, 10 + OPEN_CLOCKS["RETI"])
    interrupted = [asm("RJMP", k=4), asm("RETI"), NOP, NOP, NOP, asm("SEI")]
    await start(dut, interrupted + [NOP] * (WORDS - len(interrupted)))
    dut.irq.value = 0b1
    for clock in range(1, clocks + 1):
        await FallingEdge(dut.clk)
        assert dut.irq_ack.value == (clock in entries)

    async def one_clock_reset(dut, image, mem):
        await restart(dut, image, mem, clocks=1)

    await program.run(dut, reset=one_clock_reset)


@cocotb.test()
@cocotb.parametrize(seed=range(80))
async def test_random_programs(dut, seed):
    """Every instruction, with requests at random clocks, compared with model.py."""
    program = random_program(random.Random(seed), interrupts=True)
    await program.run(dut)
