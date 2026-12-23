"""Jumps, branches, skips, calls and returns, run from program memory.

"DS" is the data sheet DS40002060A and "ISM" is the instruction set manual
DS40002198B. Pages for each instruction are in isa.py. Program.run() checks the
address and the clocks of every instruction, and after each one the registers, SREG,
the stack pointer, RAM and every test register. The addresses here were worked out by
hand. test_random_programs compares longer programs with model.py.
"""

import random

import cocotb
from cocotb.triggers import FallingEdge
from core_bench import NOP, Program, restart, start
from isa import ALU, BRANCHES, DATA, ENCODINGS, FLOW, OPEN_CLOCKS, asm
from prog_image import WORDS
from random_steps import random_program

CALLS = {"RCALL": "RJMP", "ICALL": "IJMP"}  # and the jump that goes to the same place


def prepared(sreg=0xA5, **kwargs):
    """A program that has given every register, and SREG, a value to protect."""
    program = Program(**kwargs)
    program.fill_registers()
    program.set_sreg(sreg)
    return program


def go(program, address):
    """Jump there, if the program is not there already."""
    if program.pc != address:
        distance = address - program.pc - 1
        program.add("RJMP", asm("RJMP", k=distance), clocks=2, to=address)


def jump(program, mnemonic, to, **operands):
    """A jump or call, with what a call does to the stack (DS pp. 19, 159)."""
    change = {"clocks": 2}
    if mnemonic in CALLS:
        back = (program.pc + 1) % WORDS
        sp = program.sp
        change = {"clocks": 3, "sp": sp - 2, "mem": {sp: back & 0xFF, sp - 1: back >> 8}}
    program.add(f"{mnemonic} {operands}", asm(mnemonic, **operands), to=to, **change)


def mark(program):
    """An instruction that shows that the program got here."""
    program.ldi(16 + program.pc % 8, program.pc * 5 & 0xFF)


@cocotb.test()
@cocotb.parametrize(mnemonic=["RJMP", "RCALL"])
async def test_relative_jumps(dut, mnemonic):
    """Forward, backward, both ends of the range, and across the end of memory (DS p. 159).

    The range is -2048 to 2047, so the ends go around the 512 instructions four times.
    """
    program = prepared()
    for at, k, to in (
        (0x018, 5, 0x01E),
        (0x01F, 0xE0, 0x100),
        (0x101, -0x20, 0x0E2),
        (0x0E3, 0, 0x0E4),
        (0x0E5, 0x119, 0x1FF),
        (0x1FF, 0x40, 0x040),  # forward across the end, from the last address
        (0x041, -0x60, 0x1E2),  # backward across it
        (0x1E3, -2047, 0x1E5),
        (0x1E6, -2048, 0x1E7),
        (0x1E8, 0x680, 0x069),
    ):
        assert program.pc == at
        jump(program, mnemonic, to, k=k)
        if to != 0x1FF:
            mark(program)
    # The top of the range is one address back, which is the jump itself.
    for _ in range(3):
        jump(program, mnemonic, program.pc, k=2047)
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(mnemonic=["IJMP", "ICALL"])
async def test_indirect_jumps(dut, mnemonic):
    """To the address in Z. The PC has 9 bits, so the top 7 of Z are ignored (rtl/README.md)."""
    program = prepared()
    program.point("Y", 0x0155)  # the pointer that these two encodings would name in an LD
    for z, to in (
        (0x0123, 0x123),
        (0x00A5, 0x0A5),
        (0x01F0, 0x1F0),
        (0x0040, 0x040),
        (0x0260, 0x060),
        (0xFF80, 0x180),
        (0x81C1, 0x1C1),
    ):
        program.point("Z", z)
        jump(program, mnemonic, to)
        mark(program)
    await program.run(dut)


# The flag that each one tests. A capital means that it branches if the flag is 1.
CONDITIONS = {
    "BREQ": "Z", "BRNE": "z", "BRCS": "C", "BRCC": "c", "BRSH": "c", "BRLO": "C",
    "BRMI": "N", "BRPL": "n", "BRGE": "s", "BRLT": "S", "BRHS": "H", "BRHC": "h",
    "BRTS": "T", "BRTC": "t", "BRVS": "V", "BRVC": "v", "BRIE": "I", "BRID": "i",
}  # fmt: skip


@cocotb.test()
@cocotb.parametrize(mnemonic=list(CONDITIONS))
async def test_branch_conditions(dut, mnemonic):
    """Taken and not taken, with all the other flags at 0 and at 1 (DS p. 159)."""
    flag = CONDITIONS[mnemonic]
    bit = 1 << 7 - "ITHSVNZC".index(flag.upper())
    program = prepared()
    for others in (0x00, 0xFF):
        for value in (others & ~bit, others | bit):
            program.set_sreg(value & 0xFF)
            word = asm(mnemonic, k=3)
            if bool(value & bit) == flag.isupper():
                program.add(f"{mnemonic} taken", word, clocks=2, to=program.pc + 4)
            else:
                program.add(f"{mnemonic} not taken", word, clocks=1)
            mark(program)
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(mnemonic=["BRBS", "BRBC"])
async def test_branch_range(dut, mnemonic):
    """-64 to 63, across the end of memory both ways, and the same distances not taken."""
    program = prepared(sreg=0x55)
    s, other = (0, 1) if mnemonic == "BRBS" else (1, 0)  # C is 1 and Z is 0
    for at, k, to in (
        (0x018, 63, 0x058),
        (0x100, -64, 0x0C1),
        (0x120, 0, 0x121),
        (0x130, 1, 0x132),
        (0x150, -5, 0x14C),
        (0x1E0, 63, 0x020),
        (0x030, -64, 0x1F1),
        (0x1FF, 0x3F, 0x03F),
    ):
        go(program, at)
        program.add(mnemonic, asm(mnemonic, s=s, k=k), clocks=2, to=to)
        mark(program)
    go(program, 0x180)
    for k in (63, -64, 0, 1, -1):
        program.add(f"{mnemonic} not taken", asm(mnemonic, s=other, k=k))
        mark(program)
    for _ in range(3):  # to itself
        program.add(mnemonic, asm(mnemonic, s=s, k=-1), clocks=2, to=program.pc)
    await program.run(dut)


def skip(program, skipped, mnemonic="SBRC", **operands):
    """A skip that is taken, over this instruction word. It takes 2 clocks (DS p. 159)."""
    operands = operands or {"r": 16, "b": 0}
    program.place((program.pc + 1) % WORDS, skipped)
    details = {"read": operands["A"], "bus_clock": 1} if "A" in operands else {}
    program.add(f"{mnemonic} {operands} taken", asm(mnemonic, **operands), clocks=2,
                to=(program.pc + 2) % WORDS, **details)  # fmt: skip


@cocotb.test()
@cocotb.parametrize(mnemonic=["CPSE", "SBRC", "SBRS", "SBIC", "SBIS"])
async def test_skip_conditions(dut, mnemonic):
    """Each skips if its own bit, or every bit for CPSE, says so (DS p. 159).

    SBIC and SBIS read their port once, in their first clock.
    """
    port = 0x0A
    program = prepared()
    for b in range(8):
        for value in (1 << b, 0xFF ^ 1 << b):
            program.ldi(20, value)
            if mnemonic == "CPSE":
                program.ldi(25, 0x00 if value == 1 << b else 0xFF)  # one bit is different
                cases = [({"d": 20, "r": 25}, False), ({"d": 25, "r": 25}, True)]
            elif "I" in mnemonic:
                program.add("OUT", asm("OUT", A=port, r=20), mem={port: value}, write=(port, 0xFF))
                cases = [({"A": port, "b": b}, (value >> b & 1) == (mnemonic == "SBIS"))]
            else:
                cases = [({"r": 20, "b": b}, (value >> b & 1) == (mnemonic == "SBRS"))]
            for operands, taken in cases:
                if taken:
                    skip(program, asm("LDI", d=22, K=0xEE), mnemonic, **operands)
                else:
                    read = {"read": port} if "A" in operands else {}
                    program.add(f"{mnemonic} not taken", asm(mnemonic, **operands), **read)
                    program.ldi(22, 0x80 | b)
        mark(program)
    program.ldi(20, 0x77)  # equal values in two registers
    program.ldi(25, 0x77)
    skip(program, asm("LDI", d=22, K=0xEE), "CPSE", d=20, r=25)
    mark(program)
    await program.run(dut)


@cocotb.test()
async def test_register_numbers_below_16(dut):
    """Numbers 0 to 15 select R16 to R31 here too (rtl/README.md)."""
    program = prepared()
    for n in range(16):
        program.ldi(16 + n, 0x01)
        skip(program, asm("SEI"), "SBRS", r=n, b=0)
        program.add("SBRC not taken", asm("SBRC", r=n, b=0))
        program.ldi(16 + (n + 1) % 16, 0x02)
        program.add("CPSE not taken", asm("CPSE", d=n, r=(n + 1) % 16))
        program.ldi(16 + (n + 1) % 16, 0x01)
        skip(program, asm("SEI"), "CPSE", d=n, r=(n + 1) % 16)
        program.ldi(16 + n, 0x80 | n)
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(mnemonic=["SBIC", "SBIS"])
async def test_skip_on_every_port(dut, mnemonic):
    """SBIC and SBIS reach I/O addresses 0x00 to 0x1F and use the bus as IN does (DS p. 26)."""
    program = prepared(mem={port: 1 << port % 8 for port in range(0x20)})
    for port in range(0x20):
        for b in (port % 8, (port + 3) % 8):
            operands = {"A": port, "b": b}
            if (b == port % 8) == (mnemonic == "SBIS"):
                skip(program, asm("OUT", A=port, r=16), mnemonic, **operands)
            else:
                program.add(f"{mnemonic} not taken", asm(mnemonic, **operands), read=port)
        mark(program)
    await program.run(dut)


# Instructions that would leave a mark if they ran. R16 bit 0 is 0, X is 0x0050,
# Y is 0x0010 and Z is 0x4001. Several would take more than one clock.
SIDE_EFFECTS = {
    "LDI": {"d": 20, "K": 0xEE},
    "SUB": {"d": 20, "r": 21},
    "BSET": {"s": 1},
    "SEI": {},
    "PUSH": {"r": 20},
    "POP": {"d": 20},
    "OUT": {"A": 0x20, "r": 20},
    "IN": {"d": 20, "A": 0x20},
    "SBI": {"A": 0x10, "b": 1},
    "CBI": {"A": 0x10, "b": 0},
    "STS": {"k": 0x44, "r": 20},
    "LD Z+": {"d": 20},
    "LD -Z": {"d": 20},
    "LD Y": {"d": 20},
    "ST X+": {"r": 20},
    "ST -Y": {"r": 20},
    "RJMP": {"k": 40},
    "IJMP": {},
    "RCALL": {"k": 40},
    "ICALL": {},
    "RET": {},
    "RETI": {},
    "SBRC": {"r": 16, "b": 0},
    "SBIC": {"A": 0x10, "b": 1},
    "BRBC": {"s": 1, "k": 20},
    "SLEEP": {},
}


@cocotb.test()
@cocotb.parametrize(skipped=list(SIDE_EFFECTS))
async def test_skipped_instruction_has_no_effect(dut, skipped):
    """It costs one clock, whatever it would have taken, and does nothing else (DS p. 159).

    Each kind of skip runs at an even and at an odd address.
    """
    program = prepared(sreg=0x00, mem={0x10: 0x01})
    for pointer, address in (("X", 0x0050), ("Y", 0x0010), ("Z", 0x4001)):
        program.point(pointer, address)
    word = asm(skipped, **SIDE_EFFECTS[skipped])
    for shift in range(2):
        for _ in range((program.pc + shift) % 2):
            program.add("NOP", NOP)
        for mnemonic, operands in (
            ("SBRC", {"r": 16, "b": 0}),
            ("SBRS", {"r": 16, "b": 1}),
            ("CPSE", {"d": 18, "r": 18}),
            ("SBIC", {"A": 0x10, "b": 1}),
            ("SBIS", {"A": 0x10, "b": 0}),
        ):
            skip(program, word, mnemonic, **operands)
            skip(program, word, mnemonic, **operands)  # and straight after a skip
            program.add("MOV", asm("MOV", d=24, r=20), {24: program.regs[20]})
            program.add("NOP", NOP)
    await program.run(dut)


@cocotb.test()
async def test_skip_across_the_end_of_memory(dut):
    """From 0x1FE to 0x000, and from 0x1FF to 0x001."""
    for at in (0x1FE, 0x1FF):
        program = Program()
        program.place(0x000, asm("LDI", d=16, K=0x00))  # as the first instruction
        program.ldi(16, 0x00)
        program.ldi(17, 0x01)
        go(program, at)
        if at == 0x1FE:
            skip(program, asm("LDI", d=17, K=0xEE))
            program.ldi(16, 0x00)
        else:
            skip(program, asm("LDI", d=16, K=0x00))
        program.ldi(17, 0x01)
        await program.run(dut, reset=start if at == 0x1FE else restart)


@cocotb.test()
@cocotb.parametrize(call=["RCALL", "ICALL"], back=["RET", "RETI"])
async def test_call_and_return(dut, call, back):
    """The low byte of the return address goes to SP and the high byte below it.

    rtl/README.md has the source of that order. The call is at 0x122, so the bytes are
    0x23 and 0x01. RETI also sets I (DS p. 20).
    """
    program = prepared(sreg=0x25)
    program.point("Z", 0x00C0)
    go(program, 0x122)
    operands = {"k": 0x0C0 - 0x123} if call == "RCALL" else {}
    program.add(call, asm(call, **operands), clocks=3, to=0x0C0, sp=0x5D,
                mem={0x5F: 0x23, 0x5E: 0x01})  # fmt: skip
    # The subroutine uses the stack too.
    push, pop = ({"clocks": OPEN_CLOCKS[name]} for name in ("PUSH", "POP"))
    program.ldi(20, 0xC3)
    program.add("PUSH", asm("PUSH", r=20), mem={0x5D: 0xC3}, sp=0x5C, **push)
    program.add("POP", asm("POP", d=21), {21: 0xC3}, sp=0x5D, **pop)
    sreg = 0xA5 if back == "RETI" else 0x25
    program.add(back, asm(back), clocks=OPEN_CLOCKS[back], to=0x123, sp=0x5F, sreg=sreg)
    mark(program)
    # A program can read the two bytes back.
    program.add("RCALL", asm("RCALL", k=0), clocks=3, sp=0x5D, mem={0x5F: 0x25, 0x5E: 0x01})
    program.add("POP", asm("POP", d=22), {22: 0x01}, sp=0x5E, **pop)
    program.add("POP", asm("POP", d=23), {23: 0x25}, sp=0x5F, **pop)
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(back=["RET", "RETI"])
async def test_return_to_any_address(dut, back):
    """To an address that the program pushed. The top 7 bits are ignored (rtl/README.md)."""
    program = prepared(sreg=0x5A)
    push = {"clocks": OPEN_CLOCKS["PUSH"]}
    for high, low, to in (
        (0x01, 0xFF, 0x1FF),
        (0x00, 0x40, 0x040),
        (0x01, 0x40, 0x140),
        (0x00, 0xFE, 0x0FE),
        (0xFE, 0x80, 0x080),
        (0x81, 0x20, 0x120),
    ):
        program.ldi(20, low)
        program.ldi(21, high)
        sp = program.sp
        program.add("PUSH", asm("PUSH", r=20), mem={sp: low}, sp=sp - 1, **push)
        program.add("PUSH", asm("PUSH", r=21), mem={sp - 1: high}, sp=sp - 2, **push)
        sreg = 0xDA if back == "RETI" else None
        program.add(back, asm(back), clocks=OPEN_CLOCKS[back], to=to, sp=sp, sreg=sreg)
        if to == 0x1FF:
            go(program, 0x060)
        mark(program)
    await program.run(dut)


@cocotb.test()
async def test_nested_calls(dut):
    """16 calls fill RAM with return addresses, and 16 returns come back through them."""
    program = prepared()
    go(program, 0x0F0)
    sites = [0x0F0 + 16 * n - 7 * (n % 3) for n in range(16)]  # on both sides of 0x100
    returns = []
    for n, site in enumerate(sites):
        go(program, site)
        to = 0x030 + 8 * n
        returns.append((site + 1) % WORDS)
        jump(program, "RCALL", to, k=to - site - 1)
        mark(program)
    assert program.sp == 0x3F
    for n in reversed(range(16)):
        program.add("RET", asm("RET"), clocks=OPEN_CLOCKS["RET"], to=returns[n], sp=program.sp + 2)
        mark(program)
    await program.run(dut)


@cocotb.test()
async def test_call_at_the_end_of_memory(dut):
    """The return address of a call at 0x1FF is 0x000."""
    program = Program()
    program.ldi(16, 0x00)
    program.ldi(17, 0x01)
    go(program, 0x1FF)
    program.add("RCALL", asm("RCALL", k=0x80), clocks=3, to=0x080, sp=0x5D, mem={0x5F: 0, 0x5E: 0})
    program.add("RET", asm("RET"), clocks=OPEN_CLOCKS["RET"], to=0x000, sp=0x5F)
    program.ldi(16, 0x00)
    await program.run(dut)


@cocotb.test()
async def test_sleep_break_and_watchdog_reset(dut):
    """One clock each, and nothing in the CPU changes (DS p. 160).

    What they do to a peripheral is not built: see rtl/README.md.
    """
    program = prepared()
    for sreg in (0x00, 0xFF):
        program.set_sreg(sreg)
        for mnemonic in ("SLEEP", "BREAK", "WDR", "WDR", "SLEEP"):
            program.add(mnemonic, asm(mnemonic))
        mark(program)
    await program.run(dut)


@cocotb.test()
@cocotb.parametrize(clocks=range(1, 17))
async def test_reset_during_an_instruction(dut, clocks):
    """One clock of reset, at any point of a jump, skip, call or return, leaves nothing behind."""
    words = [asm("LDI", d=16, K=0x00), asm("LDI", d=17, K=0x01), asm("RCALL", k=2)]
    words += [asm("SBRC", r=16, b=0), asm("RJMP", k=-5), NOP, asm("RETI")]
    program = prepared()
    jump(program, "RCALL", program.pc + 2, k=1)
    program.add_flow("RETI")
    await start(dut, words + [NOP] * (WORDS - len(words)))
    for _ in range(clocks):
        await FallingEdge(dut.clk)

    async def one_clock_reset(dut, image, mem):
        await restart(dut, image, mem, clocks=1)

    await program.run(dut, reset=one_clock_reset)


@cocotb.test()
@cocotb.parametrize(seed=range(60))
async def test_random_programs(dut, seed):
    """Every instruction, in programs that jump all over the memory, compared with model.py."""
    await random_program(random.Random(seed)).run(dut)


@cocotb.test()
async def test_inventory(_):
    """These 16 encodings complete the instruction summary of DS pp. 159-160."""
    skips = {"CPSE", "SBRC", "SBRS", "SBIC", "SBIS"}
    others = {"IJMP", "RJMP", *CALLS, "RET", "RETI", "SLEEP", "BREAK", "WDR", "BRBS", "BRBC"}
    assert set(FLOW) == skips | others
    assert set(CONDITIONS) == set(BRANCHES)
    assert (len(FLOW), len(BRANCHES)) == (16, 18)
    assert (len(ALU), len(DATA), len(ENCODINGS)) == (29, 26, 71)
