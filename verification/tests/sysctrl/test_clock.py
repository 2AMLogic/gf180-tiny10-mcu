"""The clocks of rtl/clock_gen.v: the divide by 6, the select, the prescaler, and that
their writes need the signature (DS40002060A pp. 21, 28-29). Every switch is watched for a
pulse shorter than half a period of the fastest source, which is the shortest a clock of
this part ever has.
"""

import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, Timer
from cocotb.utils import get_sim_time
from sysctrl_bench import CLKI, CLKMSR, CLKPSR, OSC, PRR, SYS, WDT, bring_up, close, edges, read, signature, store

FASTEST_HALF = min(OSC * 6, CLKI, WDT) / 2   # ns: half a period of the fastest source
PERIODS = {0: SYS, 1: WDT * 8, 2: CLKI * 8}   # of clk_sys after reset, by CLKMSR


async def period(signal, n=4):
    """The mean period of a signal over n rising edges, in ns."""
    times = []
    for _ in range(n + 1):
        await RisingEdge(signal)
        times.append(get_sim_time(unit="ns"))
    return (times[-1] - times[0]) / n


async def pulses(signal, widths):
    """Record in `widths` the length of every high and every low time of a signal, as they come."""
    while True:
        await RisingEdge(signal)
        rose = get_sim_time(unit="ns")
        await FallingEdge(signal)
        widths.append(get_sim_time(unit="ns") - rose)
        fell = get_sim_time(unit="ns")
        await RisingEdge(signal)
        widths.append(get_sim_time(unit="ns") - fell)


@cocotb.test()
async def test_after_reset_the_oscillator_is_divided_by_48(dut):
    """CLKPSR is 3 and CLKMSR is 0: the oscillator, divided by 6 and then by 8 (DS p. 29)."""
    await bring_up(dut)
    assert await read(dut, CLKPSR) == 3
    assert await read(dut, CLKMSR) == 0
    assert await read(dut, PRR) == 0
    assert close(await period(dut.u_sysctrl.u_clock.clk_8m), OSC * 6)
    assert close(await period(dut.clk_sys), SYS)


@cocotb.test()
@cocotb.parametrize(clocks=[1, 2, 3, 4, 5, 8])
async def test_a_protected_write_needs_the_signature(dut, clocks):
    """CLKPSR and CLKMSR take a write in the four clocks after the signature, and not after."""
    await bring_up(dut)
    await store(dut, CLKPSR, 0)
    assert await read(dut, CLKPSR) == 3, "a write without the signature was taken"
    await signature(dut)
    await edges(dut, clocks - 1)
    await store(dut, CLKPSR, 0)
    expected = 0 if clocks <= 4 else 3
    assert await read(dut, CLKPSR) == expected
    assert close(await period(dut.clk_sys), SYS if clocks > 4 else SYS / 8)
    await store(dut, CLKMSR, 2)
    assert await read(dut, CLKMSR) == 0, "CLKMSR took a write without the signature"


@cocotb.test()
@cocotb.parametrize(source=[0, 1, 2])
async def test_the_select_switches_without_a_short_pulse(dut, source):
    """From the oscillator to CLKMSR = source, and back: the new rate, and no pulse shorter
    than half a period of the fastest source (DS pp. 28-29)."""
    await bring_up(dut)
    widths = []
    cocotb.start_soon(pulses(dut.clk_sys, widths))
    for target in (source, 0):
        await signature(dut)
        await store(dut, CLKMSR, target)
        assert await read(dut, CLKMSR) == target
        assert close(await period(dut.clk_sys), PERIODS[target])
    assert min(widths) >= FASTEST_HALF * 0.9, f"a pulse of {min(widths)} ns"


@cocotb.test()
async def test_the_reserved_source_is_not_taken(dut):
    """CLKMS 11 is reserved (DS p. 31): the write leaves the register as it was."""
    await bring_up(dut)
    await signature(dut)
    await store(dut, CLKMSR, 3)
    assert await read(dut, CLKMSR) == 0


@cocotb.test()
@cocotb.parametrize(divide=[0, 1, 3, 5, 8, 9, 15])
async def test_the_prescaler_switches_without_a_short_pulse(dut, divide):
    """CLKPSR divides by 2 ** CLKPS, from 1 to 256; 9 and above divide by 256. No switch
    makes a pulse shorter than one period of the clock before the prescaler (DS p. 29)."""
    await bring_up(dut)
    await signature(dut)
    await store(dut, CLKPSR, 0)
    widths = []
    cocotb.start_soon(pulses(dut.clk_sys, widths))
    for value in (divide, 8, divide, 0):
        await signature(dut)
        await store(dut, CLKPSR, value)
        assert await read(dut, CLKPSR) == value
        expected = OSC * 6 * 2 ** min(value, 8)
        # The tap changes at a falling edge at which both taps are low: that comes within
        # about one period of the slower of the two.
        await Timer(OSC * 6 * 2 ** max(value, 3) * 2, unit="ns")
        got = await period(dut.clk_sys, 2)
        assert close(got, expected), f"CLKPS {value}: a period of {got} ns"
    # This test selects the oscillator's symmetric divide-by-six clock.
    assert min(widths) >= OSC * 6 / 2 * 0.9, f"a pulse of {min(widths)} ns"


@cocotb.test()
async def test_clki_pulse_widths_reach_peripheral_clocks(dut):
    """CLKI /1 passes an asymmetric waveform to both clocks. /2 uses CLKI rising edges."""
    clki_high = CLKI / 4
    await bring_up(dut, clki_high=clki_high)
    await signature(dut)
    await store(dut, CLKMSR, 2)

    for tap, (high, low) in ((0, (clki_high, CLKI - clki_high)), (1, (CLKI, CLKI))):
        await signature(dut)
        await store(dut, CLKPSR, tap)
        await edges(dut, 4)
        conv_widths, io_widths = [], []
        conv = cocotb.start_soon(pulses(dut.clk_conv, conv_widths))
        io = cocotb.start_soon(pulses(dut.clk_io, io_widths))
        await edges(dut, 2)
        conv.cancel()
        io.cancel()
        assert conv_widths == [high, low], f"CLKPS {tap}: clk_conv had widths {conv_widths} ns"
        assert io_widths == [high, low], f"CLKPS {tap}: clk_io had widths {io_widths} ns"
