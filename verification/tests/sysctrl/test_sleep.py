"""The sleep controller, rtl/sleep_ctrl.v (DS40002060A pp. 33-35): which clocks each mode
stops (Table 8-1), what wakes it (Table 8-2), and the four clocks the core is held after a
wake (DS p. 21). The requests are the bench's, as the peripherals would give them.

Wake by the watchdog (vector 8) and by the monitor (9) from standby and power-down, and
stopping the oscillator, are open rows (D9; O2, O5, O11): tests with 8 or 9 as the source in
those modes show the logic and say nothing about the row.
"""

import cocotb
from cocotb.triggers import RisingEdge, Timer
from sysctrl_bench import (ADC_NR, IDLE, MODES, POWER_DOWN, PRR, RESPONSE_CLOCKS, STANDBY, SMCR, VLMCSR, WDTCSR, bring_up,
                           edges, read, request, seen, sleep_now, store, wake_response, withdraw)

CLOCKS = ("clk_cpu", "clk_flash", "clk_io", "clk_adc", "clk_timer", "clk_conv")
# Which of these run in each mode (Table 8-1), with PRR clear.
RUNNING = {
    IDLE: {"clk_io", "clk_adc", "clk_timer", "clk_conv"},
    ADC_NR: {"clk_adc", "clk_conv"},
    STANDBY: set(),
    POWER_DOWN: set(),
}
# The vectors that wake each mode (Table 8-2), and some that must not. 8 and 9 are made in
# sysctrl: the watchdog and the monitor are asked for them in their own tests below.
WAKES = {IDLE: [1, 2, 3, 7, 10], ADC_NR: [1, 2, 10], STANDBY: [1, 2], POWER_DOWN: [1, 2]}
STAYS_ASLEEP = {IDLE: [], ADC_NR: [3, 7], STANDBY: [3, 7, 10], POWER_DOWN: [3, 7, 10]}


def edges_between(signal, times, start, end):
    return len([t for t in times if start < t <= end])


async def run(dut, clocks, cycles):
    """`cycles` rising edges of clk_sys, with the mean number of edges of each other clock."""
    counts = {name: [0] for name in clocks}
    tasks = []
    for name in clocks:
        async def count(signal=getattr(dut, name), counts=counts, name=name):
            while True:
                await RisingEdge(signal)
                counts[name][0] += 1
        tasks.append(cocotb.start_soon(count()))
    await RisingEdge(dut.clk_sys)
    await Timer(1, unit="ns")
    before = {name: counts[name][0] for name in clocks}
    await edges(dut, cycles)
    return {name: counts[name][0] - before[name] for name in clocks}


@cocotb.test()
@cocotb.parametrize(mode=list(MODES.values()))
async def test_each_mode_stops_its_clocks(dut, mode):
    """Table 8-1: clkCPU and clkFLASH stop in every mode, clkI/O outside idle, clkADC in
    standby and power-down. Only power-down asks the oscillator to stop."""
    await bring_up(dut)
    await sleep_now(dut, mode)
    assert dut.u_sysctrl.sleeping.value == 1
    assert dut.io_stopped.value == (mode != IDLE)
    assert dut.osc_enable.value == (mode != POWER_DOWN)
    await edges(dut, 3)             # the gates have closed after the first one
    got = await run(dut, CLOCKS, 8)
    for name in CLOCKS:
        expected = 8 if name in RUNNING[mode] else 0
        assert got[name] == expected, f"{name} in {MODES_KEY[mode]}: {got[name]} edges"


MODES_KEY = {v: k for k, v in MODES.items()}


@cocotb.test()
async def test_sleep_needs_se(dut):
    """SLEEP with SE clear asks for nothing (DS p. 35)."""
    await bring_up(dut)
    await sleep_now(dut, IDLE, se=False)
    assert dut.u_sysctrl.sleeping.value == 0
    assert dut.stall.value == 0
    await edges(dut, 3)
    assert dut.u_sysctrl.sleeping.value == 0


@cocotb.test()
@cocotb.parametrize(sm=[0b011, 0b101, 0b110, 0b111])
async def test_a_reserved_mode_does_not_sleep(dut, sm):
    """SM2:0 values that DS p. 35 reserves: SMCR keeps them, and SLEEP does nothing."""
    await bring_up(dut)
    await sleep_now(dut, sm)
    assert await read(dut, SMCR) == sm << 1 | 1
    assert dut.u_sysctrl.sleeping.value == 0
    assert dut.stall.value == 0


@cocotb.test()
async def test_a_request_up_at_sleep_does_not_stop_the_clock(dut):
    """A request that is up when SLEEP executes wakes the core at once: the clock is not
    stopped, and the four clocks are added all the same."""
    await bring_up(dut)
    await request(dut, 4)
    await sleep_now(dut, POWER_DOWN)
    assert dut.u_sysctrl.sleeping.value == 0
    assert dut.stall.value == 1
    got = await run(dut, ("clk_cpu",), RESPONSE_CLOCKS + 1)
    assert got["clk_cpu"] == RESPONSE_CLOCKS + 1, "the core's clock was stopped"
    await edges(dut, RESPONSE_CLOCKS)
    assert dut.stall.value == 0
    await withdraw(dut, 4)


@cocotb.test()
@cocotb.parametrize(mode=list(MODES.values()))
async def test_each_mode_wakes_from_its_sources(dut, mode):
    """Table 8-2: after the wake the core is held for four clocks, then its clock is back."""
    await bring_up(dut)
    for vector in WAKES[mode]:
        await sleep_now(dut, mode)
        await edges(dut, 2)
        assert dut.u_sysctrl.sleeping.value == 1
        await request(dut, vector)
        assert await wake_response(dut) == RESPONSE_CLOCKS, f"vector {vector}"
        await edges(dut, 3)
        assert dut.u_sysctrl.sleeping.value == 0 and dut.stall.value == 0
        await withdraw(dut, vector)


@cocotb.test()
@cocotb.parametrize(mode=[ADC_NR, STANDBY, POWER_DOWN])
async def test_each_mode_stays_asleep_for_other_sources(dut, mode):
    """In ADC noise reduction the timer and comparator are stopped; in standby and power-down
    the ADC and the monitor are not wake sources (Table 8-2)."""
    await bring_up(dut)
    for vector in STAYS_ASLEEP[mode]:
        await sleep_now(dut, mode)
        await edges(dut, 2)
        await request(dut, vector)
        await edges(dut, 6)
        assert dut.u_sysctrl.sleeping.value == 1, f"vector {vector} woke {MODES_KEY[mode]}"
        await withdraw(dut, vector)
        await request(dut, WAKES[mode][0])     # a source of the mode ends the sleep
        await wake_response(dut)
        await withdraw(dut, WAKES[mode][0])
        await edges(dut, 2)


@cocotb.test()
@cocotb.parametrize(mode=list(MODES.values()))
async def test_the_monitor_wakes_idle_and_adc_noise_reduction_only(dut, mode):
    """Table 8-2: the monitor's interrupt wakes idle and ADC noise reduction. In standby and
    power-down it is no wake source; the request is there when the core wakes otherwise.
    Monitor wake is an open row (D9; O5)."""
    await bring_up(dut)
    await store(dut, VLMCSR, 0x43)                 # level 2, interrupt enabled
    await sleep_now(dut, mode)
    await edges(dut, 2)
    dut.vlm_trip.value = 0b010
    if mode in (IDLE, ADC_NR):
        assert await wake_response(dut) == RESPONSE_CLOCKS
        assert seen(dut, 9)
    else:
        await edges(dut, 6)
        assert dut.u_sysctrl.sleeping.value == 1, "the monitor woke the core"
        dut.vlm_trip.value = 0
        await edges(dut, 2)
        assert not seen(dut, 9)


@cocotb.test()
@cocotb.parametrize(mode=list(MODES.values()))
async def test_the_watchdog_interrupt_wakes_every_mode(dut, mode):
    """Table 8-2: the watchdog's interrupt wakes every mode. Watchdog wake is an open row
    (D9; O2)."""
    await bring_up(dut)
    await store(dut, WDTCSR, 0x40)                  # interrupt mode, WDIE only: 2K clocks
    await sleep_now(dut, mode)
    await edges(dut, 2)
    assert dut.u_sysctrl.sleeping.value == 1
    assert await wake_response(dut, limit=400) == RESPONSE_CLOCKS
    assert seen(dut, 8)
    dut.irq_ack.value = 1 << 7
    await edges(dut, 1)
    dut.irq_ack.value = 0
    assert not seen(dut, 8)


@cocotb.test()
async def test_prr_stops_the_timer_and_adc_clocks(dut):
    """PRR (DS p. 36): PRTIM0 stops the timer's clock and PRADC the ADC's, in the modes where
    clkI/O and clkADC run. The other clocks are not touched."""
    await bring_up(dut)
    for value, stopped in ((0x01, {"clk_timer"}), (0x02, {"clk_conv"}), (0x03, {"clk_timer", "clk_conv"})):
        await store(dut, PRR, value)
        assert await read(dut, PRR) == value
        got = await run(dut, CLOCKS, 8)
        for name in CLOCKS:
            assert got[name] == (0 if name in stopped else 8), f"PRR {value:#04x}: {name}"
