"""Reset, rtl/reset_ctrl.v (DS40002060A pp. 30, 37-39, 44): the start-up time before the
release, each source and its flag, a reset with the clock stopped, and the flags' clearing.
"""

import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, Timer
from cocotb.utils import get_sim_time
from sysctrl_bench import (CLKMSR, CLKPSR, POWER_DOWN, RSTFLR, SYS, VLMCSR, WDT, bring_up, edges,
                           read, signature, sleep_now, store)

PORF, EXTRF, WDRF = 0x01, 0x02, 0x08
TIMEOUT_WDT, WAKE_CLOCKS = 8192, 21   # the defaults of reset_ctrl: T6 and Table 7-1


async def released(dut):
    """Wait for rst_n to rise, in at most two time-outs' worth of clk_sys edges."""
    for _ in range(20000):
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
        if dut.rst_n.value == 1:
            await FallingEdge(dut.clk_sys)
            return
    raise AssertionError("rst_n did not rise")


@cocotb.test()
async def test_power_on_releases_after_8192_watchdog_clocks_and_21_more(dut):
    """From the end of power-on reset: the time-out on the watchdog clock (T6), then 21
    system clocks (Table 7-1), and only PORF is set (DS p. 44)."""
    await bring_up(dut)
    assert await read(dut, RSTFLR) == PORF

    # Measure again, from the pin: the same time-out follows every source.
    await store(dut, RSTFLR, 0x00)
    assert await read(dut, RSTFLR) == 0
    wdt, after_done, timed_out = [], [], []

    async def record():
        while True:
            await RisingEdge(dut.clk_wdt)
            wdt.append(get_sim_time(unit="ns"))
            if dut.u_sysctrl.u_reset.tdone.value == 1 and not timed_out:
                timed_out.append(get_sim_time(unit="ns"))

    async def record_sys():
        while True:
            await RisingEdge(dut.clk_sys)
            if dut.u_sysctrl.u_reset.tdone.value == 1:
                after_done.append(get_sim_time(unit="ns"))

    cocotb.start_soon(record())
    cocotb.start_soon(record_sys())
    await FallingEdge(dut.clk_sys)
    dut.reset_pin_n.value = 0
    await edges(dut, 2)
    assert dut.rst_n.value == 0
    await Timer(4 * WDT, unit="ns")     # the last time-out's flag clears while the pin is low
    assert dut.u_sysctrl.u_reset.tdone.value == 0
    await FallingEdge(dut.clk_sys)
    wdt.clear()
    after_done.clear()
    timed_out.clear()
    dut.reset_pin_n.value = 1
    t0 = get_sim_time(unit="ns")
    await released(dut)
    # The count starts two system clocks after the pin, which is up to three periods of
    # clk_sys in watchdog clocks, and two watchdog clocks more for the crossing.
    before = len([t for t in wdt if t0 < t <= timed_out[0]])
    assert TIMEOUT_WDT + 2 <= before <= TIMEOUT_WDT + 3 * SYS / WDT + 6, f"{before} watchdog clocks"
    # Two of these carry tdone into the system clock domain; the rest are the wait of Table 7-1.
    assert WAKE_CLOCKS + 2 <= len(after_done) <= WAKE_CLOCKS + 4, f"{len(after_done)} system clocks"
    assert await read(dut, RSTFLR) == EXTRF


@cocotb.test()
async def test_reset_pin_with_the_clock_stopped(dut):
    """The RESET pin is understood with the clock stopped: the oscillator is asked to start,
    and at the first rising edge after that rst_n is low (DS p. 37)."""
    wdt_clock, osc_clock = await bring_up(dut)

    # Power-down asks the oscillator to stop, and here it does: no clock runs.
    await sleep_now(dut, POWER_DOWN)
    assert dut.osc_enable.value == 0
    await edges(dut, 2)                 # the gates close before the clock stops
    await FallingEdge(dut.clk_sys)
    osc_clock.stop()
    await Timer(20_000, unit="ns")
    assert dut.rst_n.value == 1
    assert dut.u_sysctrl.sleeping.value == 1

    # The pin asks for the oscillator again, before any clock.
    dut.reset_pin_n.value = 0
    await Timer(50, unit="ns")
    assert dut.osc_enable.value == 1, "the reset did not start the oscillator"
    assert dut.u_sysctrl.sleeping.value == 1, "the sleep ended before a clock"
    assert dut.clk_cpu.value != 1

    cocotb.clock.Clock(dut.clk_osc, 240.0, unit="ns").start()
    await RisingEdge(dut.clk_sys)
    await Timer(1, unit="ns")
    assert dut.rst_n.value == 0, "rst_n is not low after the first edge"
    await edges(dut, 1)                 # the sleep controller sees rst_n at the next edge
    assert dut.u_sysctrl.sleeping.value == 0
    await edges(dut, 3)
    assert dut.stall.value == 0
    assert dut.rst_n.value == 0
    dut.reset_pin_n.value = 1
    await released(dut)
    assert await read(dut, RSTFLR) == PORF | EXTRF


@cocotb.test()
async def test_the_pin_is_no_reset_when_disabled(dut):
    """RSTDISBL: PB3 is not the reset pin (#32). The flag is not set either."""
    await bring_up(dut)
    dut.rst_disbl.value = 1
    dut.reset_pin_n.value = 0
    await edges(dut, 10)
    assert dut.rst_n.value == 1
    assert await read(dut, RSTFLR) == PORF


@cocotb.test()
async def test_a_source_in_the_time_out_starts_it_again(dut):
    """A reset that comes back inside the time-out restarts the count: the release is a
    whole time-out after the last one let go."""
    await bring_up(dut)
    await store(dut, RSTFLR, 0x00)
    count = []

    async def record():
        while True:
            await RisingEdge(dut.clk_wdt)
            count.append(get_sim_time(unit="ns"))

    cocotb.start_soon(record())
    dut.reset_pin_n.value = 0
    await edges(dut, 2)
    dut.reset_pin_n.value = 1
    await Timer(4000 * WDT, unit="ns")     # half the time-out
    dut.reset_pin_n.value = 0
    await edges(dut, 2)
    t0 = get_sim_time(unit="ns")
    dut.reset_pin_n.value = 1
    await released(dut)
    t1 = get_sim_time(unit="ns")
    assert len([t for t in count if t0 < t <= t1]) >= 8192 + 2


async def watchdog_clocks_to_release(dut, let_go):
    """Call let_go(), and count the watchdog clocks from there until rst_n rises."""
    count = []

    async def record():
        while True:
            await RisingEdge(dut.clk_wdt)
            count.append(None)

    task = cocotb.start_soon(record())
    let_go()
    await released(dut)
    task.cancel()
    return len(count)


@cocotb.test()
async def test_the_time_out_is_waited_whatever_the_flops_hold_at_power_up(dut):
    """Silicon powers up with any value in a flip-flop. With the flags of a finished
    time-out in place, power-on reset still has to make the whole count happen."""
    await bring_up(dut)
    reset_ctrl = dut.u_sysctrl.u_reset
    await FallingEdge(dut.clk_sys)
    reset_ctrl.done_s.value = 0b11
    reset_ctrl.hold_s.value = 0b00
    reset_ctrl.tdone.value = 1
    await Timer(1, unit="ns")
    dut.por_n.value = 0
    await Timer(3 * WDT, unit="ns")
    count = await watchdog_clocks_to_release(dut, lambda: setattr(dut.por_n, "value", 1))
    assert count >= TIMEOUT_WDT, f"released after {count} watchdog clocks"


@cocotb.test()
async def test_a_source_shorter_than_a_watchdog_clock_starts_the_time_out(dut):
    """With a system clock faster than the watchdog clock, a source seen for one system
    clock is over before the watchdog clock can sample it. The time-out still runs."""
    await bring_up(dut)
    await signature(dut)
    await store(dut, CLKPSR, 0)
    await signature(dut)
    await store(dut, CLKMSR, 2)                # CLKI, 300 ns
    await edges(dut, 20)
    # Just after a watchdog clock edge, so that no other comes during the pulse.
    await RisingEdge(dut.clk_wdt)
    await FallingEdge(dut.clk_sys)
    dut.reset_pin_n.value = 0
    await RisingEdge(dut.clk_sys)
    await Timer(1, unit="ns")
    count = await watchdog_clocks_to_release(
        dut, lambda: setattr(dut.reset_pin_n, "value", 1))
    assert count >= TIMEOUT_WDT, f"released after {count} watchdog clocks"


@cocotb.test()
async def test_flags_are_cleared_by_writing_zero_and_never_set(dut):
    """RSTFLR: a 0 written to a flag clears it; a 1 sets nothing (DS p. 44)."""
    await bring_up(dut)
    dut.reset_pin_n.value = 0
    await edges(dut, 2)
    dut.reset_pin_n.value = 1
    await released(dut)
    assert await read(dut, RSTFLR) == PORF | EXTRF
    await store(dut, RSTFLR, 0xFF)
    assert await read(dut, RSTFLR) == PORF | EXTRF
    await store(dut, RSTFLR, 0xFF & ~EXTRF)   # EXTRF written 0, PORF and the others 1
    assert await read(dut, RSTFLR) == PORF
    await store(dut, RSTFLR, 0x00)
    assert await read(dut, RSTFLR) == 0


@cocotb.test()
@cocotb.parametrize(level=[1, 2])
async def test_the_monitor_at_level_1_is_a_reset(dut, level):
    """Both settings of level 1 (VLM 001 and 010) reset when the analog input trips, made
    from the input alone. It is a power-on reset: PORF is set, the other flags are cleared,
    and VLMF is not set (DS pp. 43-44)."""
    await bring_up(dut)
    dut.reset_pin_n.value = 0
    await edges(dut, 2)
    dut.reset_pin_n.value = 1
    await released(dut)
    await store(dut, RSTFLR, EXTRF)          # PORF cleared, EXTRF kept
    assert await read(dut, RSTFLR) == EXTRF
    await store(dut, VLMCSR, level)
    assert dut.u_sysctrl.vlm_reset.value == 0
    dut.vlm_trip.value = 0b001
    await edges(dut, 2)
    assert dut.rst_n.value == 0
    dut.vlm_trip.value = 0
    await released(dut)
    assert await read(dut, RSTFLR) == PORF
    assert await read(dut, VLMCSR) == 0
