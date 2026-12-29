"""RET with the clock count that this build sets in rtl/control.v.

The count is open (DR-0003, O10), so the Makefile builds the core with 4, 5 and 6.
Only the latency may differ: the same two bytes are popped.
"""

import os

import cocotb
from cocotb.triggers import FallingEdge
from core_bench import start
from isa import asm
from prog_image import WORDS

NOP = asm("NOP")
STAY = asm("RJMP", k=-1)


@cocotb.test()
@cocotb.parametrize(call_at=[0, 0x100])  # the return address without and with bit 8
async def test_call_and_return(dut, call_at):
    program = [NOP] * WORDS
    if call_at:
        program[0] = asm("RJMP", k=call_at - 1)
    program[call_at] = asm("RCALL", k=1)
    program[call_at + 1] = STAY
    program[call_at + 2] = asm("RET")
    await start(dut, program)
    clocks = int(os.environ["EXPECTED_RET_CLOCKS"])
    assert int(dut.u_core.u_control.RET_CLOCKS.value) == clocks, "the override did not apply"
    ends = []  # (clock, address) of each instruction that completes
    for clock in range(24):
        await FallingEdge(dut.clk)
        if dut.trace_valid.value == 1:
            ends.append((clock, int(dut.trace_pc.value)))
    addresses = [pc for _, pc in ends]
    ret = addresses.index(call_at + 2)
    assert addresses[ret + 1 : ret + 4] == [call_at + 1] * 3, addresses
    assert ends[ret][0] - ends[ret - 1][0] == clocks
    assert int(dut.u_core.u_data.sp.value) == 0x005F
