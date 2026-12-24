"""The watchdog timer, rtl/watchdog.v (DS40002060A pp. 40-43): the protection of WDE and WDP, the
interrupt and reset modes, WDTON, and WDR. The counter is on the watchdog clock, which the
bench runs at no particular phase to the system clock.

The watchdog and monitor wake from standby and power-down are open rows (D9; O2, O5): the
tests here show the logic and say nothing about the row.
"""

import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, Timer
from sysctrl_bench import RSTFLR, SYS, WDT, WDTCSR, bring_up, edges, read, seen, signature, store

WDIF, WDIE, WDP3, WDE = 0x80, 0x40, 0x20, 0x08
WDRF = 0x08


def byte(wde=0, wdp=0, wdie=0):
    return wdie << 6 | (wdp >> 3) << 5 | wde << 3 | wdp & 7


async def expires(dut, clocks):
    """Wait for at least `clocks` watchdog clocks, and for the time-out to reach clk_sys.

    The counter starts a clock of clk_sys and two of clk_wdt after the watchdog is enabled.
    """
    await Timer(clocks * WDT + 6 * SYS, unit="ns")


async def settles(dut, predicate, limit=4000):
    """Rising edges of clk_sys until the predicate holds."""
    for _ in range(limit):
        if predicate():
            return
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
    raise AssertionError("still not true")


@cocotb.test()
@cocotb.parametrize(wdton=[0, 1])
async def test_the_reset_value_and_wdton(dut, wdton):
    """WDTCSR reads 0 after reset, and WDE reads 1 when WDTON is set (DS pp. 41-42)."""
    await bring_up(dut, wdton=wdton)
    assert await read(dut, WDTCSR) == (WDE if wdton else 0)


@cocotb.test()
async def test_level_1_protects_only_the_clearing_of_wde(dut):
    """Safety level 1 (DS p. 41): WDE is set and the period changed freely; clearing WDE
    takes the signature."""
    await bring_up(dut)
    await store(dut, WDTCSR, byte(wde=1, wdp=9))
    assert await read(dut, WDTCSR) == byte(wde=1, wdp=9)
    await store(dut, WDTCSR, byte(wdp=5))
    assert await read(dut, WDTCSR) == byte(wde=1, wdp=5), "WDE was cleared without the signature"
    await signature(dut)
    await store(dut, WDTCSR, byte(wdp=5))
    assert await read(dut, WDTCSR) == byte(wdp=5)


@cocotb.test()
@cocotb.parametrize(clocks=[1, 4, 5])
async def test_the_signature_opens_wde_for_four_clocks(dut, clocks):
    await bring_up(dut)
    await store(dut, WDTCSR, byte(wde=1, wdp=9))
    await signature(dut)
    await edges(dut, clocks - 1)
    await store(dut, WDTCSR, byte(wdp=9))
    assert await read(dut, WDTCSR) == byte(wde=int(clocks > 4), wdp=9)


@cocotb.test()
async def test_level_2_protects_the_period(dut):
    """Safety level 2, WDTON set (DS p. 41): WDE always reads 1, and a new period takes the
    signature."""
    await bring_up(dut, wdton=1)
    await store(dut, WDTCSR, byte(wdp=9))
    assert await read(dut, WDTCSR) == byte(wde=1)
    await signature(dut)
    await store(dut, WDTCSR, byte(wdp=9))
    assert await read(dut, WDTCSR) == byte(wde=1, wdp=9)


@cocotb.test()
@cocotb.parametrize(phase=[0.0, 371.0, 900.0])
async def test_interrupt_mode(dut, phase):
    """WDE clear and WDIE set: a time-out sets WDIF and gives the request; serving the
    vector clears WDIF and leaves WDIE; nothing is reset (DS p. 41)."""
    await bring_up(dut, wdt_phase=phase)
    await store(dut, WDTCSR, byte(wdie=1))          # interrupt mode, 2K clocks
    for time_out in range(2):
        await expires(dut, 2048 * (time_out + 1))
        assert await read(dut, WDTCSR) == byte(wdie=1) | WDIF
        assert seen(dut, 8)
        assert dut.rst_n.value == 1
        dut.irq_ack.value = 1 << 7                       # the vector is served
        await edges(dut, 1)
        dut.irq_ack.value = 0
        assert await read(dut, WDTCSR) == byte(wdie=1)
        assert not seen(dut, 8)
    await Timer(2048 * WDT * 2, unit="ns")
    assert dut.rst_n.value == 1


@cocotb.test()
@cocotb.parametrize(phase=[0.0, 371.0])
async def test_reset_mode(dut, phase):
    """WDE set: a time-out resets, sets WDRF, and WDE reads 1 while WDRF is set. Clearing
    WDRF lets WDE go back to what was written (DS pp. 40, 44)."""
    await bring_up(dut, wdt_phase=phase)
    await store(dut, WDTCSR, byte(wde=1, wdp=1))    # reset mode, 4K clocks
    assert dut.rst_n.value == 1
    await expires(dut, 4096)
    for _ in range(100):
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
        if dut.rst_n.value == 0:
            break
    assert dut.rst_n.value == 0, "no reset at the time-out"
    assert await read(dut, WDTCSR) & WDE, "WDE is not forced by WDRF"
    assert await read(dut, RSTFLR) == WDRF | 0x01        # WDRF, and PORF from the power-on
    # The reset restarts the counter, so the next time-out is a whole period after the release.
    dut.reset_pin_n.value = 1
    for _ in range(20000):
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
        if dut.rst_n.value == 1:
            break
    assert dut.rst_n.value == 1
    await FallingEdge(dut.clk_sys)
    await store(dut, RSTFLR, 0xFF & ~WDRF)
    assert await read(dut, WDTCSR) == 0, "WDE did not follow WDRF"


@cocotb.test()
@cocotb.parametrize(serve=[True, False])
async def test_interrupt_and_reset_mode(dut, serve):
    """WDE and WDIE both set: the first time-out is the interrupt. The next one resets,
    unless the vector was served and WDIE set again (DS p. 41). Serving the vector clears
    WDIE: the mode is then System Reset."""
    await bring_up(dut)
    await store(dut, WDTCSR, byte(wde=1, wdie=1))   # 2K clocks
    await expires(dut, 2048)
    assert await read(dut, WDTCSR) == byte(wde=1, wdie=1) | WDIF
    assert dut.rst_n.value == 1
    if serve:
        dut.irq_ack.value = 1 << 7
        await edges(dut, 1)
        dut.irq_ack.value = 0
        assert await read(dut, WDTCSR) == byte(wde=1), "serving the vector did not clear WDIE"
    await expires(dut, 2048)
    for _ in range(100):
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
        if dut.rst_n.value == 0:
            break
    assert dut.rst_n.value == 0, "the second time-out did not reset"
    assert await read(dut, RSTFLR) & WDRF


@cocotb.test()
async def test_wdton_forces_the_reset_mode(dut):
    """With WDTON set, a time-out resets although WDE was written 0 and WDIE 1 (DS p. 40)."""
    await bring_up(dut, wdton=1)
    assert await read(dut, WDTCSR) & WDE
    await store(dut, WDTCSR, byte(wde=0, wdie=1))
    assert await read(dut, WDTCSR) == byte(wdie=1) | WDE
    await expires(dut, 2048)
    for _ in range(100):
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
        if dut.rst_n.value == 0:
            break
    assert dut.rst_n.value == 0
    assert await read(dut, RSTFLR) & WDRF


@cocotb.test()
async def test_wdr_restarts_the_counter(dut):
    """A WDR before the time-out keeps the flag down; the time-out comes a period after the
    last one (DS p. 43). Two WDRs in one watchdog clock are one restart."""
    await bring_up(dut)
    await store(dut, WDTCSR, byte(wdie=1))          # interrupt mode, 2K clocks
    for _ in range(4):                                    # four times inside one period
        await Timer(400 * WDT, unit="ns")
        await FallingEdge(dut.clk_sys)
        dut.wdr.value = 1
        await edges(dut, 1)
        dut.wdr.value = 0
        assert await read(dut, WDTCSR) == byte(wdie=1), "WDIF set before the time-out"
    await settles(dut, lambda: dut.u_sysctrl.u_watchdog.wdif.value == 1)
    assert await read(dut, WDTCSR) == byte(wdie=1) | WDIF, "no time-out after the WDRs stopped"
