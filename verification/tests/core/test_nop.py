"""NOP and the words that are not instructions. "DS" is DS40002060A."""

import random

import cocotb
from cocotb.triggers import FallingEdge
from core_bench import Program, restart, start
from isa import ALU, FLOW, asm, decode
from prog_image import WORDS

NOP = asm("NOP")


@cocotb.test()
async def test_nop_takes_one_clock(dut):
    """Sequential NOPs execute one per clock from address 0 (DS pp. 37, 160)."""
    await start(dut, [NOP] * WORDS)
    for pc in range(WORDS):
        await FallingEdge(dut.clk)
        assert dut.trace_valid.value == 1, f"no instruction executed at {pc:#05x}"
        assert dut.trace_pc.value == pc


@cocotb.test()
async def test_other_encodings_are_not_reported_as_executed(dut):
    """Of all 65536 words, only those that isa.py lists execute, each once and in order.

    Any but the ALU instructions may take several clocks here, because the count depends
    on a pointer or a condition. test_data.py and test_flow.py check the exact counts.
    Every other word takes one.

    A jump would leave the order. It fetches its target in its last clock, so in that
    clock the test puts the address of the next word in place of the target.
    """
    await start(dut, [NOP] * WORDS)
    for number in range(16):  # a load needs a pointer with a known value
        dut.u_core.u_regs.regs[number].value = 0
    for page in range(0, 1 << 16, WORDS):
        words = range(page, page + WORDS)
        await restart(dut, words)
        for word in words:
            matches = decode(word)
            assert len(matches) < 2, f"{word:#06x} is {matches}"
            for _ in range(1 if not matches or matches[0] in ALU else 8):
                await FallingEdge(dut.clk)
                if dut.trace_valid.value == 1:
                    break
            assert dut.trace_valid.value == len(matches), f"{word:#06x} is {matches}"
            assert not matches or dut.trace_pc.value == word - page
            if matches and matches[0] in FLOW:
                dut.u_core.u_fetch.fetch_pc.value = (word - page + 1) % WORDS


@cocotb.test()
async def test_other_encodings_change_nothing(dut):
    """They take one clock each and leave the registers, SREG, SP, RAM and I/O alone."""
    program = Program()
    program.fill_registers()
    program.set_sreg(0x5A)
    others = [word for word in range(1 << 16) if not decode(word)]
    for word in random.Random(0).sample(others, WORDS - len(program.steps)):
        program.add(f"{word:#06x}", word, executes=False)
    await program.run(dut)
