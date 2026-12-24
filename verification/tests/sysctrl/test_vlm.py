"""The supply monitor's control and flag, rtl/vlm.v (DS40002060A pp. 38, 43-44). The
thresholds are the bench's: bit n of vlm_trip is high when the supply is below level n + 1.
The monitor wake from standby and power-down is an open row (D9; O5).
"""

import cocotb
from sysctrl_bench import POWER_DOWN, VLMCSR, bring_up, edges, read, seen, store

VLM, VLMIE, VLMF = 0x80, 0x08, 0x04


async def flag(dut):
    return await read(dut, VLMCSR)


@cocotb.test()
async def test_off_after_reset_and_until_enabled(dut):
    """VLMCSR reads 0. With the monitor off, nothing is flagged, whatever the input (DS p. 44)."""
    await bring_up(dut)
    assert await flag(dut) == 0
    dut.vlm_trip.value = 0b111
    await edges(dut, 3)
    assert await flag(dut) == 0
    assert dut.u_sysctrl.vlm_reset.value == 0


@cocotb.test()
@cocotb.parametrize(level=[0, 1, 2])
async def test_the_flag_follows_the_selected_level(dut, level):
    """VLMF follows the monitor's output of the selected level, one clock behind, while the
    monitor is on. The request needs VLMIE (DS pp. 43-44)."""
    await bring_up(dut)
    await store(dut, VLMCSR, VLM | level << 5)
    for trip in range(8):
        dut.vlm_trip.value = trip
        await edges(dut, 2)
        expected = VLM | level << 5 | (VLMF if trip >> level & 1 else 0)
        assert await flag(dut) == expected, f"vlm_trip {trip:03b}, level {level + 1}"
        assert not seen(dut, 9)
    await store(dut, VLMCSR, VLM | level << 5 | VLMIE)
    assert seen(dut, 9) == bool(await flag(dut) & VLMF)
    dut.vlm_trip.value = 0
    await edges(dut, 2)
    assert await flag(dut) == VLM | level << 5 | VLMIE
    assert not seen(dut, 9)


@cocotb.test()
async def test_writing_zero_clears_the_flag_for_a_clock(dut):
    """p. 38 says a 0 written to VLMF clears it; p. 43 calls the bit read-only. We build p. 38:
    with the supply low the flag is back in the next clock (rtl/README.md)."""
    await bring_up(dut)
    await store(dut, VLMCSR, VLM | 1 << 5)
    dut.vlm_trip.value = 0b010
    await edges(dut, 2)
    assert await flag(dut) & VLMF
    await store(dut, VLMCSR, VLM | 1 << 5)            # VLMF written 0
    assert await flag(dut) & VLMF == 0, "the write did not clear VLMF"
    await edges(dut, 1)
    assert await flag(dut) & VLMF, "VLMF did not come back while the supply is low"
    await store(dut, VLMCSR, VLM | 1 << 5 | VLMF)     # a 1 written changes nothing
    assert await flag(dut) & VLMF


@cocotb.test()
async def test_level_3_reads_low_and_level_1_never_trips(dut):
    """K13: at our supply, level 3 always reads low and level 1 never trips before the reset
    does. The bench gives those two outputs of the analog block; the logic shows them."""
    await bring_up(dut)
    dut.vlm_trip.value = 0b100                       # level 3 below the supply, level 1 not
    await store(dut, VLMCSR, VLM | 2 << 5)
    await edges(dut, 2)
    assert await flag(dut) & VLMF, "level 3 does not read low"
    await store(dut, VLMCSR, VLM)
    await edges(dut, 2)
    assert await flag(dut) & VLMF == 0, "level 1 tripped"
    assert dut.u_sysctrl.vlm_reset.value == 0
