"""The six clock counts on which the data sheet and the manual disagree.

"DS" is the data sheet DS40002060A and "ISM" is the instruction set manual
DS40002198B. rtl/README.md says why the core has the data sheet's counts. They are
open until the spec settles them, so they are listed apart from the other tests.
If one changes, change it in rtl/data_access.v, or in rtl/control.v for RET and RETI,
and in OPEN_CLOCKS in isa.py.
"""

import cocotb
from cocotb.triggers import FallingEdge
from core_bench import start
from isa import OPEN_CLOCKS, asm
from prog_image import WORDS

NOP = asm("NOP")
POINT_AT_PROGRAM = [asm("LDI", d=d, K=K) for d in (26, 28, 30) for d, K in ((d, 0), (d + 1, 0x40))]


async def clocks_of(dut, word, before=(*POINT_AT_PROGRAM, NOP)):
    """Clocks from the end of the instruction before `word` to the end of `word`."""
    await start(dut, [*before, word] + [NOP] * (WORDS - len(before) - 1))
    ends = {}
    for clock in range(2 * len(before) + 12):
        await FallingEdge(dut.clk)
        if dut.trace_valid.value == 1:
            ends[int(dut.trace_pc.value)] = clock
    pc = len(before)
    assert ends[pc + 1] == ends[pc] + 1, "the NOP after it takes one clock"
    return ends[pc] - ends[pc - 1]


@cocotb.test()
async def test_lds(dut):
    """DS p. 160 gives 1, ISM p. 95 gives 2."""
    assert await clocks_of(dut, asm("LDS", d=16, k=0x40)) == OPEN_CLOCKS["LDS"]


@cocotb.test()
async def test_push(dut):
    """DS p. 160 gives 2, ISM p. 110 gives 1."""
    assert await clocks_of(dut, asm("PUSH", r=16)) == OPEN_CLOCKS["PUSH"]


@cocotb.test()
async def test_pop(dut):
    """DS p. 160 gives 2, ISM p. 109 gives 3."""
    assert await clocks_of(dut, asm("POP", d=16)) == OPEN_CLOCKS["POP"]


@cocotb.test()
@cocotb.parametrize(pointer=["X", "Y", "Z"])
async def test_load_with_post_increment_from_program_memory(dut, pointer):
    """DS p. 160 gives 2. DS p. 115 adds a clock to it, and ISM pp. 88 to 92 allow 3."""
    clocks = await clocks_of(dut, asm(f"LD {pointer}+", d=16))
    assert clocks == OPEN_CLOCKS["LD+ from program memory"]


@cocotb.test()
@cocotb.parametrize(mnemonic=["RET", "RETI"])
async def test_return(dut, mnemonic):
    """DS p. 159 gives 4 for a 2-byte return address, and ISM pp. 112, 113 give 6."""
    # Push the address after the return, so that the NOP there runs next.
    before = [asm("LDI", d=16, K=5), asm("PUSH", r=16), asm("LDI", d=16, K=0), asm("PUSH", r=16)]
    assert await clocks_of(dut, asm(mnemonic), before) == OPEN_CLOCKS[mnemonic]
