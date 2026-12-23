"""NOP and the words that are not instructions yet. "DS" is DS40002060A."""

import random

import cocotb
from cocotb.triggers import FallingEdge
from core_bench import Program, restart, start
from isa import asm, decode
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
    """Of all 65536 words, only those that isa.py lists execute, and each is one instruction."""
    await start(dut, [NOP] * WORDS)
    for page in range(0, 1 << 16, WORDS):
        words = range(page, page + WORDS)
        await restart(dut, words)
        for word in words:
            await FallingEdge(dut.clk)
            matches = decode(word)
            assert len(matches) < 2, f"{word:#06x} is {matches}"
            assert dut.trace_valid.value == len(matches), f"{word:#06x} is {matches}"


@cocotb.test()
async def test_other_encodings_change_nothing(dut):
    """They take one clock each and leave R16 to R31 and SREG alone."""
    program = Program()
    program.fill_registers()
    program.set_sreg(0x5A)
    others = [word for word in range(1 << 16) if not decode(word)]
    for word in random.Random(0).sample(others, WORDS - len(program.steps)):
        program.add(f"{word:#06x}", word, executes=False)
    await program.run(dut)
