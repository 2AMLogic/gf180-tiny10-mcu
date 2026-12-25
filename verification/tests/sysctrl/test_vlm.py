"""The supply monitor's control and flag, rtl/vlm.v (DS40002060A pp. 38, 43-44). The
thresholds are the bench's: bit n of vlm_trip is high when the supply is below level n + 1.
The monitor wake from standby and power-down is an open row (D9; O5).
"""

import cocotb
from sysctrl_bench import VLMCSR, bring_up, edges, read, seen, store

VLMF, VLMIE = 0x80, 0x40
LEVEL_2, LEVEL_3 = 0b011, 0b100          # VLM2:0, Table 9-4
TRIP_BIT = {LEVEL_2: 1, LEVEL_3: 2}


async def flag(dut):
    return await read(dut, VLMCSR)


@cocotb.test()
async def test_off_after_reset_and_until_enabled(dut):
    """VLMCSR reads 0. With the monitor off, nothing is flagged, whatever the input (DS p. 43)."""
    await bring_up(dut)
    assert await flag(dut) == 0
    dut.vlm_trip.value = 0b111
    await edges(dut, 3)
    assert await flag(dut) == 0
    assert dut.u_sysctrl.vlm_reset.value == 0


@cocotb.test()
@cocotb.parametrize(level=[LEVEL_2, LEVEL_3])
async def test_the_flag_follows_the_selected_level(dut, level):
    """VLMF follows the monitor's output of the selected level, one clock behind. The
    request needs VLMIE (DS pp. 43-44)."""
    await bring_up(dut)
    await store(dut, VLMCSR, level)
    for trip in (0b000, 0b010, 0b100, 0b110):    # level 1 stays above: it would reset nothing here
        dut.vlm_trip.value = trip
        await edges(dut, 2)
        expected = level | (VLMF if trip >> TRIP_BIT[level] & 1 else 0)
        assert await flag(dut) == expected, f"vlm_trip {trip:03b}, VLM {level}"
        assert not seen(dut, 9)
    await store(dut, VLMCSR, VLMF | VLMIE | level)
    assert seen(dut, 9)
    dut.vlm_trip.value = 0
    await edges(dut, 2)
    assert await flag(dut) == VLMIE | level
    assert not seen(dut, 9)


@cocotb.test()
async def test_writing_zero_clears_the_flag_for_a_clock(dut):
    """p. 38 says a 0 written to VLMF clears it; p. 43 calls the bit read-only. We build p. 38:
    with the supply low the flag is back in the next clock (rtl/README.md)."""
    await bring_up(dut)
    await store(dut, VLMCSR, LEVEL_2)
    dut.vlm_trip.value = 0b010
    await edges(dut, 2)
    assert await flag(dut) & VLMF
    await store(dut, VLMCSR, LEVEL_2)            # VLMF written 0
    assert await flag(dut) & VLMF == 0, "the write did not clear VLMF"
    await edges(dut, 1)
    assert await flag(dut) & VLMF, "VLMF did not come back while the supply is low"
    await store(dut, VLMCSR, VLMF | LEVEL_2)     # a 1 written changes nothing
    assert await flag(dut) & VLMF


@cocotb.test()
@cocotb.parametrize(level=[0b101, 0b110, 0b111])
async def test_a_level_that_is_not_allowed_does_nothing(dut, level):
    await bring_up(dut)
    await store(dut, VLMCSR, VLMIE | level)
    dut.vlm_trip.value = 0b111
    await edges(dut, 3)
    assert await flag(dut) == VLMIE | level
    assert dut.u_sysctrl.vlm_reset.value == 0
    assert dut.rst_n.value == 1
