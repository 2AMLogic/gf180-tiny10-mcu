"""NOP on the core. "DS" is DS40002060A; "ISM" is the instruction set manual DS40002198B."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge
from prog_image import WORDS, load

NOP = 0x0000  # ISM pp. 104-105


async def start(dut, program):
    """Load, reset, and stop in the first clock out of reset, which only fetches."""
    Clock(dut.clk, 125, unit="ns").start()
    load(dut.u_prog, program)
    dut.rst_n.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.rst_n.value = 1
    await FallingEdge(dut.clk)
    assert dut.trace_valid.value == 0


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
    """Only NOP is decoded so far. Any one bit set makes a word something else."""
    others = [1 << bit for bit in range(16)]
    await start(dut, others + [NOP] * (WORDS - len(others)))
    for pc in range(len(others) + 2):
        await FallingEdge(dut.clk)
        assert dut.trace_valid.value == int(pc >= len(others)), f"at {pc:#05x}"
