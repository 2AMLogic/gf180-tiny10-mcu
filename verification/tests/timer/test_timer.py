"""The 16-bit timer/counter 0 of rtl/timer.v, over the peripheral bus. "DS" is DS40002060A.

The timer is chapter 12 of the data sheet (pp. 62-88); its registers are on p. 157.
The bus is driven as the core drives it: a write is io_addr, io_wmask and io_wdata
for one clock, and store() is that clock. A read is io_read high for one clock
while io_addr holds the address, and load() is that clock: only then does a read of
a low byte copy the high byte into TEMP (DS p. 66). t0 and icp0 are the levels on
PB2 and PB1.

Clocks run from rising edge to rising edge. settled() returns just after one, when
the registers hold what it changed. A flag or an output that a compare match changes
changes at the edge that ends the cycle of the match, so it can be read in the cycle
after it (DS p. 68). With CS02:0 = 1 every clock is a timer clock.
"""

from itertools import groupby

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge, Timer

ICR0L, ICR0H, OCR0BL, OCR0BH, OCR0AL, OCR0AH, TCNT0L, TCNT0H = range(0x22, 0x2A)
TIFR0, TIMSK0, TCCR0C, TCCR0B, TCCR0A, GTCCR = 0x2A, 0x2B, 0x2C, 0x2D, 0x2E, 0x2F
NOWHERE = 0x30  # reserved, next to the timer's addresses (DS p. 157)
# WGM03:0, Table 12-5 (DS p. 83)
NORMAL, PC_8, PC_9, PC_10, CTC_OCRA, FP_8, FP_9, FP_10 = range(8)
PFC_ICR, PFC_OCRA, PC_ICR, PC_OCRA, CTC_ICR, RESERVED, FP_ICR, FP_OCRA = range(8, 16)
CONNECTED, TOGGLE, NON_INVERTED, INVERTED = 0b00, 0b01, 0b10, 0b11  # COM0x1:0 in a PWM mode
OFF, CLEAR, SET = 0b00, 0b10, 0b11  # COM0x1:0 in a non-PWM mode (DS p. 82)
STOPPED, CLK1, CLK8, CLK64, CLK256, CLK1024, FALLING, RISING = range(8)  # CS02:0, DS p. 84
TOV0, OCF0A, OCF0B, ICF0 = 0x01, 0x02, 0x04, 0x20  # TIFR0 (DS p. 87)
TOIE0, OCIE0A, OCIE0B, ICIE0 = 0x01, 0x02, 0x04, 0x20  # TIMSK0 (DS p. 86)
CAPTURE, OVERFLOW, COMPARE_A, COMPARE_B = 3, 4, 5, 6  # vectors: bits of irq and irq_ack (DS p. 45)
ICNC0, ICES0 = 0x80, 0x40  # TCCR0B (DS p. 83)
FOC0A, FOC0B = 0x80, 0x40  # TCCR0C (DS p. 84)
TSM, PSR = 0x80, 0x01  # GTCCR (DS p. 87)
ALL_FLAGS = TOV0 | OCF0A | OCF0B | ICF0
PERIOD = 125  # ns, as in the tests of the core
FAST_MODES = [(FP_8, 0xFF), (FP_9, 0x1FF), (FP_10, 0x3FF), (FP_ICR, 9), (FP_OCRA, 9)]
DUAL_MODES = [(PC_8, 0xFF), (PC_9, 0x1FF), (PC_10, 0x3FF), (PC_ICR, 9), (PC_OCRA, 9)]


def tccra(mode, com_a=CONNECTED, com_b=CONNECTED):
    return com_a << 6 | com_b << 4 | mode & 3


def tccrb(mode, cs=CLK1, icnc=0, ices=0):
    """icnc and ices are 0, or 1, or their bit ICNC0 and ICES0."""
    return (0x80 if icnc else 0) | (0x40 if ices else 0) | (mode & 0x0C) << 1 | cs


def req(*vectors):
    """irq and irq_ack, whose bit n is the vector at word address n, as the 4-bit values of the port."""
    return sum(1 << (vector - 3) for vector in vectors)


def runs(levels):
    """The runs of equal levels, in order: [(level, clocks), ...]."""
    return [(level, len(list(group))) for level, group in groupby(levels)]


def idle(dut):
    dut.io_addr.value = NOWHERE
    dut.io_wdata.value = 0xFF
    dut.io_wmask.value = 0


async def settled(dut):
    """Just after the next rising edge, when everything it changed can be read."""
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")


_clock_task = None  # the clock of the running test: cocotb ends its tasks with the test


async def release(dut):
    """Start the clock if the test has not got one, hold the reset for three clocks, and let it go."""
    global _clock_task
    if _clock_task is None or _clock_task.done():
        _clock_task = Clock(dut.clk, PERIOD, unit="ns").start()
    await ClockCycles(dut.clk, 3)
    await Timer(1, unit="ns")
    dut.rst_n.value = 1


async def start(dut):
    """From reset, with T0 and ICP0 low. Ends just after an edge, with rst_n high."""
    dut.t0.value = 0
    dut.icp0.value = 0
    dut.io_read.value = 0
    dut.irq_ack.value = 0
    idle(dut)
    dut.rst_n.value = 0
    await release(dut)


async def store(dut, address, byte, mask=0xFF):
    """A write of these bits of this byte, in the clock that follows. Ends just after its edge."""
    await FallingEdge(dut.clk)
    dut.io_addr.value = address
    dut.io_wdata.value = byte
    dut.io_wmask.value = mask
    await settled(dut)
    idle(dut)


async def read(dut, address):
    """What a read of this I/O address gives."""
    dut.io_addr.value = address
    await Timer(1, unit="ns")
    return int(dut.io_rdata.value)


async def load(dut, address):
    """What a read gives when the core makes it: io_read is high for one clock."""
    await FallingEdge(dut.clk)
    dut.io_addr.value = address
    dut.io_read.value = 1
    await Timer(1, unit="ns")
    byte = int(dut.io_rdata.value)
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    dut.io_read.value = 0
    return byte


async def write16(dut, low, value):
    """A 16-bit write: the high byte goes to TEMP first, the low byte completes it (DS p. 80)."""
    await store(dut, low + 1, value >> 8)
    await store(dut, low, value & 0xFF)


async def read16(dut, low):
    """A 16-bit read: the low byte first, which copies the high byte into TEMP (DS p. 80)."""
    return await load(dut, low) | await load(dut, low + 1) << 8


async def run_in(
    dut, mode, cs=CLK1, com_a=CONNECTED, com_b=CONNECTED, icnc=0, ices=0, count=0, icr=0
):
    """Select the mode with the clock stopped, set the counter and ICR0, and start the clock.
    The clock stops first, so no timer clock sees the mode bits half changed. Ends just after
    the edge of the write that starts the clock."""
    await store(dut, TCCR0B, tccrb(mode, STOPPED, icnc, ices))
    await store(dut, TCCR0A, tccra(mode, com_a, com_b))
    if icr:
        await write16(dut, ICR0L, icr)
    if count:
        await write16(dut, TCNT0L, count)
    await store(dut, TCCR0B, tccrb(mode, cs, icnc, ices))


async def watch(dut, clocks, *signals):
    """What the signals hold at each of the next `clocks` falling edges: one tuple per clock."""
    rows = []
    for _ in range(clocks):
        await FallingEdge(dut.clk)
        rows.append(tuple(int(signal.value) for signal in signals))
    return rows


async def outside(dut, signal, value):
    """The outside puts `value` on a pin, just after a rising edge (DS p. 65)."""
    await settled(dut)
    signal.value = value


# ---- registers, the counter and its clock ----


@cocotb.test()
async def test_reset_values(dut):
    """Every register reads 0 after a reset (DS pp. 81-87), and the outputs are 0 (DS p. 70)."""
    await start(dut)
    for address in range(ICR0L, GTCCR + 1):
        assert await read(dut, address) == 0, hex(address)
    assert await read(dut, NOWHERE) == 0, "a reserved address"
    assert (dut.oc0a.value, dut.oc0b.value) == (0, 0)
    assert (dut.oc0a_over.value, dut.oc0b_over.value) == (0, 0)
    assert dut.irq.value == 0 and dut.events.value == 0


@cocotb.test()
async def test_control_registers(dut):
    """The control registers keep what is written to their bits. The reserved bits read 0, and
    the FOC0x strobes read as zero (DS pp. 81-87)."""
    await start(dut)
    await store(dut, TCCR0A, 0xFF)
    assert await read(dut, TCCR0A) == 0xF3
    await store(dut, TCCR0B, 0xFF)
    assert await read(dut, TCCR0B) == 0xDF
    await store(dut, TIMSK0, 0xFF)
    assert await read(dut, TIMSK0) == 0x27
    await store(dut, TCCR0C, 0xFF)
    assert await read(dut, TCCR0C) == 0x00, "FOC0A and FOC0B are strobes"
    await store(dut, TCCR0A, 0xFF, mask=0x0F)  # SBI writes one bit: the others keep theirs
    assert await read(dut, TCCR0A) == 0xF3
    await store(dut, TCCR0A, 0x00, mask=0xC0)  # CBI clears the ones it names
    assert await read(dut, TCCR0A) == 0x33
    before = [await read(dut, address) for address in range(TIFR0, GTCCR + 1)]
    await store(dut, NOWHERE, 0xFF)
    await store(dut, 0x21, 0xFF)
    assert [await read(dut, address) for address in range(TIFR0, GTCCR + 1)] == before


@cocotb.test()
async def test_normal_mode(dut):
    """Mode 0: the counter counts up at each timer clock, from 0xFFFF to 0x0000, and TOV0 is set
    in the cycle in which the counter becomes zero (DS p. 71). A new value can be written any
    time, and the counter can be read as one 16-bit value while it runs."""
    await start(dut)
    await write16(dut, OCR0AL, 0x7777)  # out of the way: a match sets OCF0x
    await write16(dut, OCR0BL, 0x7777)
    await write16(dut, TCNT0L, 0xFFFD)
    await store(dut, TCCR0B, tccrb(NORMAL, CLK1))
    rows = await watch(dut, 6, dut.tcnt, dut.tifr)
    assert rows == [(0xFFFD, 0), (0xFFFE, 0), (0xFFFF, 0)] + [(n, TOV0) for n in range(3)]
    assert await read16(dut, TCNT0L) == 3, "the low byte and the high byte of one moment"
    await store(dut, TIFR0, TOV0)  # cleared by writing 1; not set again before the next wrap
    assert await read(dut, TIFR0) == 0
    await write16(dut, TCNT0L, 0x0102)
    assert [row[0] for row in await watch(dut, 4, dut.tcnt)] == [0x0102, 0x0103, 0x0104, 0x0105]
    assert await read(dut, TIFR0) == 0


@cocotb.test()
async def test_stopped(dut):
    """CS02:0 = 0 stops the counter. Its registers can still be read and written (DS p. 66)."""
    await start(dut)
    await write16(dut, TCNT0L, 0x1234)
    await store(dut, TCCR0B, tccrb(NORMAL, CLK1))
    await settled(dut)
    assert int(dut.tcnt.value) == 0x1235
    await store(dut, TCCR0B, tccrb(NORMAL, STOPPED))  # one more count in the clock of the write
    assert [row[0] for row in await watch(dut, 5, dut.tcnt)] == [0x1236] * 5
    await write16(dut, TCNT0L, 7)
    assert await read16(dut, TCNT0L) == 7


@cocotb.test()
@cocotb.parametrize(cs=[CLK8, CLK64, CLK256, CLK1024])
async def test_prescaler(dut, cs):
    """CS02:0 = 2 to 5 clock the counter from a tap of the prescaler: once every 8, 64, 256 or
    1024 clocks (DS pp. 64, 84). After a prescaler reset the first count comes half a tap later."""
    n = {CLK8: 8, CLK64: 64, CLK256: 256, CLK1024: 1024}[cs]
    await start(dut)
    await store(dut, TCCR0B, tccrb(NORMAL, cs))
    await store(dut, GTCCR, PSR)
    assert await read(dut, GTCCR) == 0, "PSR is cleared by hardware when TSM is clear (DS p. 88)"
    changes, then = [], 0
    for clock in range(1, n // 2 + n + 3):
        await settled(dut)
        now = int(dut.tcnt.value)
        if now != then:
            changes.append(clock)
        then = now
    assert changes == [n // 2, n // 2 + n]


@cocotb.test()
async def test_prescaler_is_free_running(dut):
    """The prescaler runs whatever CS02:0 says (DS p. 64). Stopping the timer and starting it
    again does not restart the prescaler: its taps keep their phase."""
    await start(dut)
    await store(dut, TCCR0B, tccrb(NORMAL, CLK8))
    await store(dut, GTCCR, PSR)
    for _ in range(4):
        await settled(dut)
    assert int(dut.tcnt.value) == 1, "the first count, four clocks after the reset"
    await store(dut, TCCR0B, tccrb(NORMAL, STOPPED))  # the fifth clock after the reset
    await settled(dut)
    await settled(dut)
    await store(dut, TCCR0B, tccrb(NORMAL, CLK8))  # the eighth
    for _ in range(3):
        await settled(dut)
    assert int(dut.tcnt.value) == 1
    await settled(dut)  # the twelfth
    assert int(dut.tcnt.value) == 2, "as if the timer had run on"


@cocotb.test()
async def test_timer_synchronization_mode(dut):
    """TSM keeps PSR set, which holds the prescaler reset: a prescaled timer stands still. Clearing
    TSM clears PSR by hardware and the timer goes on (DS p. 87). A timer on clkI/O is not held."""
    await start(dut)
    await store(dut, TCCR0B, tccrb(NORMAL, CLK8))
    await store(dut, GTCCR, TSM | PSR)
    assert await read(dut, GTCCR) == TSM | PSR
    assert [row[0] for row in await watch(dut, 40, dut.tcnt)] == [0] * 40
    await store(dut, GTCCR, TSM)  # PSR written 0 under TSM: the reset is no longer kept
    assert await read(dut, GTCCR) == TSM
    for _ in range(4):
        await settled(dut)
    assert int(dut.tcnt.value) == 1
    await store(dut, GTCCR, TSM | PSR)
    await store(dut, TCCR0B, tccrb(NORMAL, CLK1))
    assert [row[0] for row in await watch(dut, 3, dut.tcnt)] == [1, 2, 3], "no prescaler in the way"
    await store(dut, GTCCR, 0)
    assert await read(dut, GTCCR) == 0, "clearing TSM clears PSR"


@cocotb.test()
async def test_tsm_does_not_hold_the_external_clock(dut):
    """T0 is not behind the prescaler, so its edges still count under TSM and PSR (K24)."""
    await start(dut)
    await store(dut, TCCR0B, tccrb(NORMAL, RISING))
    await store(dut, GTCCR, TSM | PSR)
    for _ in range(3):
        for level in (1, 0):
            await outside(dut, dut.t0, level)
            for _ in range(3):
                await settled(dut)
    assert await read(dut, GTCCR) == TSM | PSR
    assert int(dut.tcnt.value) == 3


@cocotb.test()
@cocotb.parametrize(cs=[FALLING, RISING])
async def test_external_clock(dut, cs):
    """CS02:0 = 6 and 7 count the edges on T0, falling or rising (DS pp. 65, 84). The pin goes
    through the synchroniser and the edge detector, so an edge counts at the third rising edge of
    the clock after it: 2.5 to 3.5 clocks. An edge of the other kind does not count."""
    counted = int(cs == RISING)
    await start(dut)
    await write16(dut, OCR0AL, 0x7777)  # out of the way: a match sets OCF0x
    await write16(dut, OCR0BL, 0x7777)
    dut.t0.value = 1 - counted  # the pin rests at the other level
    for _ in range(4):
        await settled(dut)
    await store(dut, TCCR0B, tccrb(NORMAL, cs))
    before = int(dut.tcnt.value)
    await outside(dut, dut.t0, counted)  # just after a rising edge of the clock
    await settled(dut)
    await settled(dut)
    assert int(dut.tcnt.value) == before, "two clocks: not yet"
    await settled(dut)
    assert int(dut.tcnt.value) == before + 1, "three clocks"
    await outside(dut, dut.t0, 1 - counted)  # the edge of the other kind
    for _ in range(4):
        await settled(dut)
    assert int(dut.tcnt.value) == before + 1
    await FallingEdge(dut.clk)
    await Timer(115, unit="ns")  # just before the next falling edge
    dut.t0.value = counted
    for _ in range(2):
        await settled(dut)
    assert int(dut.tcnt.value) == before + 1
    await settled(dut)
    assert int(dut.tcnt.value) == before + 2
    assert await read(dut, TIFR0) == 0


@cocotb.test()
async def test_ctc_ocr0a(dut):
    """Mode 4: the counter is cleared when it matches OCR0A, so it counts from 0 to OCR0A (DS p. 71).
    OCF0A is set at each match. TOV0 is set only when the counter passes 0xFFFF."""
    await start(dut)
    await write16(dut, OCR0AL, 4)
    await write16(dut, OCR0BL, 0xFFFF)
    await run_in(dut, CTC_OCRA, com_a=TOGGLE)
    rows = await watch(dut, 11, dut.tcnt, dut.oc0a, dut.tifr)
    assert rows == [(n, 0, 0) for n in range(5)] + [(n % 5, n < 5, OCF0A) for n in range(6)]
    assert (await read(dut, OCR0AL), await read(dut, OCR0AH)) == (4, 0)
    # OCR0A = 0 gives f_clk_I/O / 2 (DS p. 72): the counter stays at 0 and OC0A toggles each clock.
    while int(dut.tcnt.value) != 4:
        await settled(dut)
    await store(dut, TCCR0B, tccrb(CTC_OCRA, STOPPED))  # lands on the clear
    level = int(dut.oc0a.value)
    await write16(dut, OCR0AL, 0)  # in a non-PWM mode a write reaches the compare register at once
    await store(dut, TCCR0B, tccrb(CTC_OCRA))
    rows = await watch(dut, 3, dut.tcnt, dut.oc0a)
    assert rows == [(0, level), (0, 1 - level), (0, level)]
    await store(dut, TCCR0B, tccrb(CTC_OCRA, STOPPED))
    await store(dut, TIFR0, 0xFF)
    await write16(dut, OCR0AL, 0xFFFF)
    await run_in(dut, CTC_OCRA, count=0xFFFE)
    rows = await watch(dut, 3, dut.tcnt, dut.tifr)
    assert rows == [(0xFFFE, 0), (0xFFFF, 0), (0, TOV0 | OCF0A | OCF0B)]


@cocotb.test()
async def test_ctc_icr0(dut):
    """Mode 12: as mode 4, with ICR0 as TOP. ICF0 is set when the counter reaches it. The input
    capture is disconnected, since ICR0 is the TOP (DS pp. 71, 83)."""
    await start(dut)
    await store(dut, TCCR0A, tccra(CTC_ICR))
    await store(dut, TCCR0B, tccrb(CTC_ICR, STOPPED))
    await write16(dut, ICR0L, 4)
    await write16(dut, OCR0AL, 0xFFFF)
    await write16(dut, OCR0BL, 0xFFFF)
    await store(dut, TCCR0B, tccrb(CTC_ICR))
    rows = await watch(dut, 7, dut.tcnt, dut.tifr)
    assert rows == [(n, 0) for n in range(5)] + [(0, ICF0), (1, ICF0)]
    await store(dut, TCCR0B, tccrb(CTC_ICR, STOPPED))
    await store(dut, TIFR0, ICF0)
    for level in (1, 0):
        await outside(dut, dut.icp0, level)
    for _ in range(4):
        await settled(dut)
    assert await read(dut, TIFR0) == 0 and await read16(dut, ICR0L) == 4, "ICP0 is disconnected"


# ---- the waveform modes ----


@cocotb.test()
@cocotb.parametrize(mode_top=FAST_MODES)
async def test_fast_pwm(dut, mode_top):
    """Modes 5 to 7, 14 and 15: the counter counts from BOTTOM to TOP and is cleared at the next
    timer clock (DS p. 73). Non-inverted, OC0x is cleared at the match; inverted, it is set there.
    TOV0 is set when the counter is cleared. In mode 15, OCR0A is the TOP: OCF0A is set with
    TOV0, and OC0A cannot make a PWM."""
    mode, top = mode_top
    await start(dut)
    await write16(dut, OCR0AL, top if mode == FP_OCRA else 2)
    await write16(dut, OCR0BL, 2)
    com_a = NON_INVERTED if mode == FP_OCRA else INVERTED
    await run_in(
        dut, mode, com_a=com_a, com_b=NON_INVERTED, count=top - 3, icr=9 if mode == FP_ICR else 0
    )
    rows = await watch(dut, 9, dut.tcnt, dut.oc0a, dut.oc0b, dut.tifr)
    assert [row[0] for row in rows] == [top - 3, top - 2, top - 1, top, 0, 1, 2, 3, 4]
    # ICF0, or OCF0A, is set with TOV0 when ICR0, or OCR0A, is the TOP (DS p. 73).
    at_bottom = TOV0 | {FP_ICR: ICF0, FP_OCRA: OCF0A}.get(mode, 0)
    at_match = OCF0B if mode == FP_OCRA else OCF0A | OCF0B  # OCR0x = 2, three clocks later
    assert [row[3] for row in rows] == [0] * 4 + [at_bottom] * 3 + [at_bottom | at_match] * 2
    if mode == FP_OCRA:
        assert [row[1] for row in rows] == [0, 0, 0, 0, 1, 1, 1, 1, 1], f"no PWM on OC0A: {rows}"
    else:
        assert [row[1] for row in rows] == [0, 0, 0, 0, 0, 0, 0, 1, 1], (
            "inverted: set at the match",
            rows,
        )
    assert [row[2] for row in rows] == [0, 0, 0, 0, 1, 1, 1, 0, 0], (
        "non-inverted: high for OCR + 1",
        rows,
    )


@cocotb.test()
async def test_fast_pwm_period(dut):
    """Mode 5, the whole waveform: a period is TOP + 1 = 256 clocks, and non-inverted OC0x is high
    for OCR0x + 1 of them (DS pp. 72-74)."""
    await start(dut)
    await write16(dut, OCR0AL, 0x80)
    await run_in(dut, FP_8, com_a=NON_INVERTED)
    rows = await watch(dut, 3 * 256 + 1, dut.tcnt, dut.oc0a)
    assert [row[0] for row in rows] == [n % 256 for n in range(3 * 256 + 1)]
    assert runs(row[1] for row in rows) == [
        (0, 256),
        (1, 129),
        (0, 127),
        (1, 129),
        (0, 127),
        (1, 1),
    ]


@cocotb.test()
async def test_fast_pwm_extremes(dut):
    """Fast PWM with ICR0 as TOP (DS pp. 73-74, 82). OCR0x = BOTTOM gives one clock at each
    BOTTOM: high when non-inverted, low when inverted. OCR0x = TOP gives a constant level: the
    match is ignored, and the level is the one BOTTOM sets."""
    for com_a, com_b, a_runs, b_runs in (
        (NON_INVERTED, INVERTED, [(0, 10), (1, 1), (0, 9), (1, 1)], [(0, 21)]),
        (INVERTED, NON_INVERTED, [(0, 1), (1, 9), (0, 1), (1, 9), (0, 1)], [(0, 10), (1, 11)]),
    ):
        await start(dut)
        await write16(dut, OCR0AL, 0)
        await write16(
            dut, OCR0BL, 9
        )  # written before the mode: in a PWM mode a write waits for TOP
        await store(dut, TCCR0B, tccrb(FP_ICR, STOPPED))
        await store(dut, TCCR0A, tccra(FP_ICR, com_a=com_a, com_b=com_b))
        await write16(dut, ICR0L, 9)
        await store(dut, TCCR0B, tccrb(FP_ICR))
        rows = await watch(dut, 21, dut.tcnt, dut.oc0a, dut.oc0b)
        assert [row[0] for row in rows] == [n % 10 for n in range(21)]
        assert runs(row[1] for row in rows) == a_runs, "OCR0A = BOTTOM"
        assert runs(row[2] for row in rows) == b_runs, f"OCR0B = TOP: {rows}"


@cocotb.test()
async def test_fast_pwm_toggle_and_disconnected(dut):
    """Fast PWM with COM0x1:0 = 01 (DS p. 82). With WGM03 = 0 the output is disconnected. With
    WGM03 = 1 it toggles at each compare match, which halves the frequency."""
    await start(dut)
    await write16(dut, OCR0AL, 2)
    await store(dut, TCCR0A, tccra(FP_ICR, com_a=TOGGLE, com_b=TOGGLE))
    await store(dut, TCCR0B, tccrb(FP_ICR, STOPPED))
    await write16(dut, ICR0L, 9)
    await store(dut, TCCR0B, tccrb(FP_ICR))
    rows = await watch(dut, 20, dut.oc0a, dut.oc0b, dut.oc0a_over, dut.oc0b_over)
    assert {row[2:] for row in rows} == {(1, 1)}, "the override is active"
    assert runs(row[0] for row in rows) == [(0, 3), (1, 10), (0, 7)], (
        "OCR0A = 2: one toggle a period"
    )
    assert runs(row[1] for row in rows) == [(0, 1), (1, 10), (0, 9)], (
        "OCR0B = 0: the match is at BOTTOM"
    )
    await start(dut)
    await write16(dut, OCR0AL, 9)
    await write16(dut, OCR0BL, 9)
    await run_in(dut, FP_OCRA, com_a=TOGGLE, com_b=TOGGLE)
    rows = await watch(dut, 21, dut.oc0a, dut.oc0b)
    assert runs(row[0] for row in rows) == [(0, 10), (1, 10), (0, 1)], "OCR0A is TOP: a square wave"
    assert runs(row[1] for row in rows) == [(0, 10), (1, 10), (0, 1)], f"OCR0B = TOP: {rows}"
    await start(dut)
    await run_in(dut, FP_8, com_a=TOGGLE, com_b=TOGGLE)
    rows = await watch(dut, 300, dut.oc0a, dut.oc0b, dut.oc0a_over, dut.oc0b_over)
    assert {row for row in rows} == {(0, 0, 0, 0)}, (
        "WGM03 = 0: normal port operation, disconnected",
        rows,
    )


@cocotb.test()
@cocotb.parametrize(mode_top=[(FP_8, 0xFF), (FP_9, 0x1FF), (FP_10, 0x3FF)])
async def test_fixed_top_masks_ocr(dut, mode_top):
    """With a fixed TOP, the bits of an OCR0x above TOP are masked to zero when it is written
    (DS p. 73)."""
    mode, top = mode_top
    await start(dut)
    await store(dut, TCCR0A, tccra(mode))
    await store(dut, TCCR0B, tccrb(mode, STOPPED))
    await write16(dut, OCR0AL, 0xFFFF)
    await write16(dut, OCR0BL, top | 0x100)
    assert (await read16(dut, OCR0AL), await read16(dut, OCR0BL)) == (top, top)


@cocotb.test()
@cocotb.parametrize(
    mode_levels=[
        (FP_ICR, [1] * 12 + [0] * 2),  # the buffer is taken at TOP
        (PC_ICR, [1] * 7 + [0] * 6),  # at TOP
        (PFC_ICR, [1] * 11 + [0] * 2),  # at BOTTOM
    ]
)
async def test_ocr_is_double_buffered(dut, mode_levels):
    """In the PWM modes the CPU writes and reads the OCR0x buffer, and the compare register takes
    it at TOP, or at BOTTOM in the phase and frequency correct modes (DS pp. 69, 73-77, 83).

    TOP is 8. A toggle on the match with OCR0B = 2 puts OC0B high, and a write of OCR0B = 6
    lands at a count of 4, on the way up. Taken at once, the new value would toggle OC0B at 6
    on the way up. Taken at TOP, it does so on the way down; taken at BOTTOM, not before the
    next period.
    """
    mode, levels = mode_levels
    await start(dut)
    await write16(dut, OCR0BL, 2)
    await store(dut, TCCR0B, tccrb(mode, STOPPED))
    await store(dut, TCCR0A, tccra(mode, com_b=TOGGLE))
    await write16(dut, ICR0L, 8)
    await store(dut, TCCR0B, tccrb(mode))
    for _ in range(2):
        await settled(dut)
    await write16(dut, OCR0BL, 6)
    rows = await watch(dut, len(levels), dut.tcnt, dut.oc0b)
    assert [row[1] for row in rows] == levels, (hex(mode), rows)
    assert await read16(dut, OCR0BL) == 6, "the CPU reads the buffer"


@cocotb.test()
async def test_top_is_double_buffered_in_mode_15(dut):
    """Mode 15 takes a new OCR0A, which is the TOP, at the next TOP: the running period keeps its
    length (DS p. 73)."""
    await start(dut)
    await write16(dut, OCR0AL, 3)
    await write16(dut, OCR0BL, 0xFFFF)
    await run_in(dut, FP_OCRA, com_a=OFF)
    await write16(dut, OCR0AL, 5)  # lands at a count of 2
    rows = await watch(dut, 12, dut.tcnt, dut.tifr)
    assert [row[0] for row in rows] == [2, 3, 0, 1, 2, 3, 4, 5, 0, 1, 2, 3]
    assert [row[1] for row in rows] == [0, 0, TOV0 | OCF0A] + [TOV0 | OCF0A] * 9


@cocotb.test()
@cocotb.parametrize(mode_top=DUAL_MODES)
async def test_dual_slope_pwm(dut, mode_top):
    """Modes 1 to 3, 8 to 11: the counter counts from BOTTOM to TOP and back (DS pp. 74-77).
    Non-inverted, OC0x is cleared at the match while up and set at the match while down; inverted
    is the other way round. The match at TOP counts as one made while down."""
    mode, top = mode_top
    await start(dut)
    await write16(dut, OCR0AL, top if mode == PC_OCRA else top - 2)
    await write16(dut, OCR0BL, top - 2)
    await run_in(
        dut, mode, com_a=INVERTED, com_b=NON_INVERTED, count=top - 3, icr=9 if mode == PC_ICR else 0
    )
    rows = await watch(dut, 7, dut.tcnt, dut.oc0a, dut.oc0b)
    assert [row[0] for row in rows] == [top - 3, top - 2, top - 1, top, top - 1, top - 2, top - 3]
    if mode == PC_OCRA:
        assert [row[1] for row in rows] == [0] * 7, f"OCR0A is TOP: no PWM on OC0A: {rows}"
    else:
        assert [row[1] for row in rows] == [0, 0, 1, 1, 1, 1, 0], (
            "inverted",
            [r[1] for r in rows],
            top,
        )
    assert [row[2] for row in rows] == [0, 0, 0, 0, 0, 0, 1], (
        "non-inverted: set at the match while down",
        rows,
    )


@cocotb.test()
@cocotb.parametrize(
    mode_flag=[(PC_ICR, ICF0), (PC_OCRA, OCF0A), (PFC_ICR, ICF0), (PFC_OCRA, OCF0A)]
)
async def test_dual_slope_period(dut, mode_flag):
    """Modes 8 to 11 with TOP = 9: a period is 2 x TOP = 18 clocks, and non-inverted OC0x is high
    for 2 x OCR0x = 6 of them (DS pp. 74-77). TOV0 is set at BOTTOM. ICF0, or OCF0A, is set at
    TOP when ICR0, or OCR0A, is the TOP. Phase correct and phase and frequency correct give the
    same waveform while TOP stays."""
    mode, top_flag = mode_flag
    await start(dut)
    await write16(dut, OCR0AL, 9 if mode in (PC_OCRA, PFC_OCRA) else 0xFFFF)
    await write16(dut, OCR0BL, 3)
    icr = 9 if mode in (PC_ICR, PFC_ICR) else 0
    await run_in(dut, mode, com_a=OFF, com_b=NON_INVERTED, icr=icr)
    slope = list(range(1, 10)) + list(range(8, 0, -1))
    rows = await watch(dut, 37, dut.tcnt, dut.oc0b, dut.tifr)
    assert [row[0] for row in rows] == [0] + slope + [0] + slope + [0]
    assert runs(row[1] for row in rows) == [(0, 16), (1, 6), (0, 12), (1, 3)]
    # OCF0B is set at the match on OCR0B, four samples into the first period. ICF0, or
    # OCF0A, follows at TOP and TOV0 at BOTTOM.
    assert [row[2] for row in rows][:19] == [0] * 4 + [OCF0B] * 6 + [OCF0B | top_flag] * 9, [
        hex(r[2]) for r in rows
    ]
    assert [row[2] for row in rows][19:] == [OCF0B | top_flag | TOV0] * 18, [
        hex(r[2]) for r in rows
    ]


@cocotb.test()
async def test_dual_slope_extremes(dut):
    """Phase correct PWM with ICR0 as TOP (DS pp. 76-78). Non-inverted, OCR0x = BOTTOM is
    constantly low and OCR0x = TOP is constantly high. With COM0x1:0 = 01 and WGM03 = 1, the
    output toggles at each match: twice in a period, at the same count."""
    await start(dut)
    await write16(dut, OCR0AL, 0)
    await write16(dut, OCR0BL, 9)
    await store(dut, TCCR0A, tccra(PC_ICR, com_a=NON_INVERTED, com_b=NON_INVERTED))
    await store(dut, TCCR0B, tccrb(PC_ICR, STOPPED))
    await write16(dut, ICR0L, 9)
    await store(dut, TCCR0B, tccrb(PC_ICR))
    rows = await watch(dut, 37, dut.oc0a, dut.oc0b)
    assert [row[0] for row in rows] == [0] * 37, "OCR0A = BOTTOM"
    assert [row[1] for row in rows] == [0] * 10 + [1] * 27, (
        "OCR0B = TOP: set at the first TOP",
        rows,
    )
    await start(dut)
    await write16(dut, OCR0BL, 3)
    await store(dut, TCCR0A, tccra(PC_ICR, com_b=TOGGLE))
    await store(dut, TCCR0B, tccrb(PC_ICR, STOPPED))
    await write16(dut, ICR0L, 9)
    await store(dut, TCCR0B, tccrb(PC_ICR))
    rows = await watch(dut, 18, dut.oc0b)
    assert runs(row[0] for row in rows) == [(0, 4), (1, 12), (0, 2)], (
        "toggles at 3 up and at 3 down"
    )


@cocotb.test()
async def test_reserved_mode_13_runs_as_mode_14(dut):
    """Mode 13 is reserved (DS p. 83). Here it gives what mode 14 gives, clock for clock: fast PWM
    with ICR0 as TOP, and ICP0 disconnected (K27)."""
    traces = []
    for mode in (FP_ICR, RESERVED):
        await start(dut)
        await write16(dut, OCR0AL, 2)  # written in the normal mode: no buffer in the way
        await write16(dut, OCR0BL, 5)
        await run_in(dut, mode, com_a=TOGGLE, com_b=NON_INVERTED, icr=9)
        rows = await watch(
            dut, 24, dut.tcnt, dut.oc0a, dut.oc0b, dut.oc0a_over, dut.oc0b_over, dut.tifr,
            dut.events,
        )
        assert [row[0] for row in rows] == [n % 10 for n in range(24)], mode
        assert rows[10][5] == TOV0 | OCF0A | OCF0B | ICF0, mode
        await store(dut, TIFR0, ICF0)
        await store(dut, TCCR0B, tccrb(mode, STOPPED, ices=ICES0))
        await outside(dut, dut.icp0, 1)
        for _ in range(4):
            await settled(dut)
        assert await read(dut, TIFR0) & ICF0 == 0, "ICP0 is disconnected"
        assert await read16(dut, ICR0L) == 9, mode
        traces.append(rows)
    assert traces[0] == traces[1]


@cocotb.test()
@cocotb.parametrize(
    mode_after=[
        (PFC_ICR, [9, 8, 7], ICF0),
        (PFC_OCRA, [9, 10, 11], 0),
        (PC_ICR, [9, 8, 7], ICF0),
        (PC_OCRA, [9, 10, 11], 0),
        (FP_ICR, [9, 0, 1], ICF0 | TOV0),
        (FP_OCRA, [9, 10, 11], 0),
        (RESERVED, [9, 0, 1], ICF0 | TOV0),
    ]
)
async def test_top_written_into_tcnt0(dut, mode_after):
    """TOP = 9 is written into TCNT0, and then the clock starts. With OCR0A as TOP the TOP is a
    compare, which the write blocks: the counter runs on. With ICR0 as TOP the counter still turns
    or clears and the flags of the TOP are set (DS p. 70, K26). The match on OCR0B is lost."""
    mode, counts, flags = mode_after
    top_is_ocr0a = mode in (PFC_OCRA, PC_OCRA, FP_OCRA)
    await start(dut)
    await write16(dut, OCR0AL, 9 if top_is_ocr0a else 0xFFFF)
    await write16(dut, OCR0BL, 9)
    await run_in(dut, mode, count=9, icr=0 if top_is_ocr0a else 9)
    rows = await watch(dut, 3, dut.tcnt, dut.tifr)
    assert [row[0] for row in rows] == counts, (mode, rows)
    assert [row[1] for row in rows] == [0, flags, flags], (mode, rows)


@cocotb.test()
@cocotb.parametrize(mode=[PFC_ICR, PFC_OCRA, PC_ICR, PC_OCRA])
async def test_dual_slope_toggle_on_oc0b(dut, mode):
    """In the dual-slope modes with WGM03 set, COM0B1:0 = 01 toggles OC0B at each match, up and
    down, and takes the pin from the port (K28)."""
    top_is_ocr0a = mode in (PFC_OCRA, PC_OCRA)
    await start(dut)
    await write16(dut, OCR0AL, 9 if top_is_ocr0a else 0xFFFF)
    await write16(dut, OCR0BL, 3)
    await run_in(dut, mode, com_b=TOGGLE, icr=0 if top_is_ocr0a else 9)
    rows = await watch(dut, 18, dut.oc0b, dut.oc0b_over)
    assert {row[1] for row in rows} == {1}, "the override is active"
    assert runs(row[0] for row in rows) == [(0, 4), (1, 12), (0, 2)], (mode, rows)


# ---- compare outputs and force compare ----


@cocotb.test()
async def test_compare_output_modes(dut):
    """In a non-PWM mode, COM0x1:0 says what a compare match does with OC0x: toggle it, clear it
    or set it. 00 disconnects it (DS p. 82)."""
    await start(dut)
    await write16(dut, OCR0AL, 3)
    await write16(dut, OCR0BL, 3)
    for com, levels in (
        (TOGGLE, [0, 0, 1, 1]),
        (CLEAR, [1, 1, 0, 0]),
        (SET, [0, 0, 1, 1]),
        (OFF, [1, 1, 1, 1]),
    ):
        await run_in(dut, NORMAL, com_a=com, com_b=com, count=2)
        rows = await watch(dut, 4, dut.tcnt, dut.oc0a)
        assert [row[0] for row in rows] == [2, 3, 4, 5] and [row[1] for row in rows] == levels, (
            f"{com:02b}"
        )
    assert await read(dut, TIFR0) == OCF0A | OCF0B


@cocotb.test()
async def test_force_output_compare(dut):
    """In a non-PWM mode, a 1 written to FOC0x acts on OC0x as a compare match would, at once.
    It sets no flag and does not clear the counter. In a PWM mode it does nothing (DS p. 84)."""
    await start(dut)
    await write16(dut, OCR0AL, 3)
    await store(dut, TCCR0A, tccra(CTC_OCRA, com_a=SET, com_b=TOGGLE))
    await store(dut, TCCR0B, tccrb(CTC_OCRA, STOPPED))
    await write16(dut, TCNT0L, 3)
    await store(dut, TCCR0C, FOC0A | FOC0B)
    assert (dut.oc0a.value, dut.oc0b.value) == (1, 1)
    assert await read(dut, TIFR0) == 0 and int(dut.tcnt.value) == 3, "no flag, no clear"
    await store(dut, TCCR0C, FOC0B)
    assert (dut.oc0a.value, dut.oc0b.value) == (1, 0)
    await store(dut, TCCR0A, tccra(CTC_OCRA, com_a=CLEAR, com_b=CLEAR))
    await store(dut, TCCR0C, FOC0A | FOC0B)
    assert (dut.oc0a.value, dut.oc0b.value) == (0, 0)
    await store(dut, TCCR0A, tccra(CTC_OCRA, com_a=SET))
    await store(dut, TCCR0C, FOC0B)
    assert dut.oc0b.value == 0, "the strobe acts through the COM0x1:0 bits"
    await store(dut, TCCR0A, tccra(FP_ICR, com_a=SET, com_b=SET))
    await store(dut, TCCR0C, FOC0A | FOC0B)
    assert (dut.oc0a.value, dut.oc0b.value) == (0, 0), "no force in a PWM mode"


@cocotb.test()
async def test_override(dut):
    """The override of the port is active when either COM0x1:0 bit is set, except for COM0x1:0 = 01
    in a PWM mode with WGM03 = 0, which leaves the pin to the port (DS pp. 70-71, 82)."""
    await start(dut)
    low_pwm = (PC_8, PC_9, PC_10, FP_8, FP_9, FP_10)  # the PWM modes with WGM03 = 0
    modes = (NORMAL, CTC_OCRA, CTC_ICR, *low_pwm, PC_ICR, FP_ICR, PFC_ICR, PC_OCRA, FP_OCRA)
    for mode in modes:
        for com in (CONNECTED, TOGGLE, NON_INVERTED, INVERTED):
            await store(dut, TCCR0B, tccrb(mode, STOPPED))
            await store(dut, TCCR0A, tccra(mode, com_a=com, com_b=com))
            active = int(com != CONNECTED and not (com == TOGGLE and mode in low_pwm))
            assert (dut.oc0a_over.value, dut.oc0b_over.value) == (active, active), (mode, com)


@cocotb.test()
async def test_compare_match_blocked(dut):
    """A write to TCNT0 blocks every compare match in the next timer clock cycle, whether the
    timer is running or stopped. It sets no flag, changes no output and does not clear the counter
    (DS pp. 69-70)."""
    await start(dut)
    await write16(dut, OCR0AL, 6)
    await write16(dut, OCR0BL, 6)
    # The counter is written onto the match: it falls in the first timer clock cycle.
    await run_in(dut, CTC_OCRA, com_a=SET, com_b=SET, count=6)
    rows = await watch(dut, 4, dut.tcnt, dut.oc0a, dut.tifr)
    assert rows == [(6, 0, 0), (7, 0, 0), (8, 0, 0), (9, 0, 0)], "no match at 6: not even a clear"
    # The counter is written one below the match: it falls in the second cycle, and is served.
    await run_in(dut, CTC_OCRA, com_a=SET, com_b=SET, count=5)
    rows = await watch(dut, 4, dut.tcnt, dut.oc0a, dut.tifr)
    assert rows == [(5, 0, 0), (6, 0, 0), (0, 1, OCF0A | OCF0B), (1, 1, OCF0A | OCF0B)]
    # Stopped: the block lasts until the first timer clock cycle after the write.
    await store(dut, TCCR0B, tccrb(CTC_OCRA, STOPPED))
    await store(dut, TIFR0, 0xFF)
    await write16(dut, TCNT0L, 6)
    for _ in range(3):
        await settled(dut)
    assert await read(dut, TIFR0) == 0
    await store(dut, TCCR0B, tccrb(CTC_OCRA))
    rows = await watch(dut, 3, dut.tcnt, dut.tifr)
    assert rows == [(6, 0), (7, 0), (8, 0)], "the first timer clock cycle after the start"
    # The compare register written onto the counter instead: that is not blocked.
    await store(dut, TCCR0B, tccrb(CTC_OCRA, STOPPED))
    count = int(dut.tcnt.value)
    await write16(dut, OCR0AL, count)
    await store(dut, TCCR0B, tccrb(CTC_OCRA))
    rows = await watch(dut, 2, dut.tcnt, dut.tifr)
    assert rows == [(count, 0), (0, OCF0A)], "a match that no write to TCNT0 precedes is served"


# ---- the 16-bit registers ----


@cocotb.test()
async def test_16_bit_access(dut):
    """TCNT0, OCR0A, OCR0B and ICR0 are written high byte first and read low byte first (DS pp. 66,
    69, 79-81). The high byte of a write goes to TEMP, which the low byte then uses; a read of the
    low byte of TCNT0 or ICR0 copies its high byte into TEMP, and their high bytes read TEMP. The
    OCR0x are read directly. ICR0 can be written only when it is the TOP."""
    await start(dut)
    await store(dut, TCNT0H, 0x12)
    assert int(dut.tcnt.value) == 0 and await read(dut, TCNT0H) == 0x12, "TCNT0H is TEMP"
    await store(dut, TCNT0L, 0x34)
    assert int(dut.tcnt.value) == 0x1234
    assert await read16(dut, TCNT0L) == 0x1234
    # The same high byte serves several registers (DS p. 81).
    await store(dut, OCR0AH, 0x02)
    await store(dut, OCR0AL, 0x11)
    await store(dut, TCNT0L, 0x22)
    await store(dut, ICR0L, 0x33)
    assert (int(dut.ocr_a.value), int(dut.tcnt.value)) == (0x0211, 0x0222)
    assert (await read16(dut, OCR0AL), await read16(dut, TCNT0L)) == (0x0211, 0x0222)
    assert await read16(dut, ICR0L) == 0, "not written in a mode that does not use ICR0 as TOP"
    # Reading an OCR does not go through TEMP (DS p. 80).
    await store(dut, TCNT0H, 0x55)
    assert [await load(dut, address) for address in (OCR0AL, OCR0AH, OCR0BL, OCR0BH)] == [
        0x11,
        0x02,
        0,
        0,
    ]
    assert await read(dut, TCNT0H) == 0x55, "TEMP is not touched by a read of an OCR"
    # ICR0 is written in the modes that use it as TOP; its high byte reads TEMP.
    for mode in (PFC_ICR, PC_ICR, CTC_ICR, FP_ICR):
        await store(dut, TCCR0B, tccrb(mode, STOPPED))
        await store(dut, TCCR0A, tccra(mode))
        await write16(dut, ICR0L, 0x1234)
        assert int(dut.icr.value) == 0x1234, hex(mode)
        await store(dut, TCNT0H, 0xAB)
        assert await read(dut, ICR0H) == 0xAB, "ICR0H is TEMP"
        assert await read16(dut, ICR0L) == 0x1234
        assert await read(dut, ICR0H) == 0x12, "the read of the low byte copied the high byte"
    await store(dut, TCCR0B, tccrb(NORMAL, STOPPED))
    await store(dut, TCCR0A, tccra(NORMAL))
    await write16(dut, ICR0L, 0xFFFF)
    assert await read16(dut, ICR0L) == 0x1234


@cocotb.test()
async def test_pin_high_at_the_end_of_reset(dut):
    """The edge detector starts from a low level. ICP0 that is high when the reset ends is one
    rising edge, seen three clocks later. So a program that selects rising edges in its first
    clock gets one capture (DS pp. 65-67)."""
    dut.icp0.value = 1
    dut.io_read.value = 0
    dut.irq_ack.value = 0
    idle(dut)
    dut.rst_n.value = 0
    await release(dut)
    await store(dut, TCCR0B, tccrb(NORMAL, STOPPED, ices=ICES0))  # one clock after the reset
    await settled(dut)
    assert await read(dut, TIFR0) == 0, "the second clock: not yet"
    await settled(dut)
    assert await read(dut, TIFR0) == ICF0, "the third clock: one capture"
    for _ in range(4):
        await settled(dut)
    assert await read16(dut, ICR0L) == 0 and await read(dut, TIFR0) == ICF0, "and only one"


@cocotb.test()
@cocotb.parametrize(cs=[FALLING, RISING])
async def test_t0_high_at_the_end_of_reset(dut, cs):
    """The T0 synchroniser starts from a low level too. T0 that is high when the reset ends is one
    rising edge: a program that selects rising edges in its first clock gets one count, and one
    that selects falling edges gets none (K25)."""
    dut.t0.value = 1
    dut.icp0.value = 0
    dut.io_read.value = 0
    dut.irq_ack.value = 0
    idle(dut)
    dut.rst_n.value = 0
    await release(dut)
    await store(dut, TCCR0B, tccrb(NORMAL, cs))  # one clock after the reset
    await settled(dut)
    assert int(dut.tcnt.value) == 0, "the second clock: not yet"
    await settled(dut)
    assert int(dut.tcnt.value) == int(cs == RISING), "the third clock"
    for _ in range(4):
        await settled(dut)
    assert int(dut.tcnt.value) == int(cs == RISING), "and no more"


# ---- input capture ----


@cocotb.test()
@cocotb.parametrize(edge=[FALLING, RISING])
async def test_input_capture(dut, edge):
    """A change on ICP0 to the level ICES0 selects copies the counter into ICR0 and sets ICF0
    (DS pp. 66-67). The pin goes through the same synchroniser as T0, so the capture is at the
    third rising edge of the clock after the edge. It runs with the timer stopped, and the
    other edge does nothing."""
    counted = int(edge == RISING)
    await start(dut)
    await write16(dut, TCNT0L, 0x1000)
    await write16(dut, OCR0AL, 0xFFFF)
    await store(dut, TCCR0B, tccrb(NORMAL, STOPPED, ices=counted))
    dut.icp0.value = 1 - counted
    for _ in range(4):
        await settled(dut)
    assert await read(dut, TIFR0) == 0
    await outside(dut, dut.icp0, counted)
    for _ in range(2):
        await settled(dut)
    assert await read(dut, TIFR0) == 0 and int(dut.icr.value) == 0, "two clocks: not yet"
    await settled(dut)
    assert await read(dut, TIFR0) == ICF0 and await read16(dut, ICR0L) == 0x1000
    await outside(dut, dut.icp0, 1 - counted)
    await store(dut, TIFR0, ICF0)
    for _ in range(4):
        await settled(dut)
    assert await read(dut, TIFR0) == 0
    # Running: what is captured is the counter of the clock of the capture, before its own update.
    await write16(dut, TCNT0L, 0)
    await store(dut, TCCR0B, tccrb(NORMAL, CLK1, ices=counted))
    dut.icp0.value = counted  # just after the edge that started the clock
    for _ in range(3):
        await settled(dut)
    assert await read(dut, TIFR0) == ICF0 and await read16(dut, ICR0L) == 2


@cocotb.test()
@cocotb.parametrize(length=[1, 2, 3, 4])
async def test_noise_canceler(dut, length):
    """With ICNC0 set, the capture input changes only after four samples of the pin that are
    equal. So a pulse of one to three clocks on ICP0 captures nothing, and one of four clocks
    does (DS pp. 67-68). The samples cost four clocks more than without the canceler, on clkI/O
    whatever the prescaler says. Switching the canceler on or off is not an edge."""
    await start(dut)
    await write16(dut, TCNT0L, 7)
    await store(dut, TCCR0B, tccrb(NORMAL, CLK64, icnc=ICNC0, ices=ICES0))
    for _ in range(4):
        await settled(dut)
    await outside(dut, dut.icp0, 1)
    for _ in range(length - 1):
        await settled(dut)
    await outside(dut, dut.icp0, 0)
    for _ in range(6):
        await settled(dut)
    assert await read(dut, TIFR0) == (ICF0 if length == 4 else 0), f"a pulse of {length} clocks"
    assert await read16(dut, ICR0L) == (7 if length == 4 else 0)
    for canceler, delay in ((ICNC0, 7), (0, 3)):
        await store(dut, TCCR0B, tccrb(NORMAL, CLK64, icnc=canceler, ices=ICES0))
        await store(dut, TIFR0, ICF0)
        for _ in range(8):
            await settled(dut)
        assert await read(dut, TIFR0) == 0, "the pin has been low all along"
        await outside(dut, dut.icp0, 1)
        for _ in range(delay - 1):
            await settled(dut)
        assert await read(dut, TIFR0) == 0, f"ICNC0 = {canceler >> 7}: not before {delay} clocks"
        await settled(dut)
        assert await read(dut, TIFR0) == ICF0, f"ICNC0 = {canceler >> 7}: {delay} clocks"
        await outside(dut, dut.icp0, 0)
        await store(dut, TIFR0, ICF0)
        for _ in range(8):
            await settled(dut)
    await outside(dut, dut.icp0, 1)
    for _ in range(3):
        await settled(dut)
    await store(dut, TIFR0, ICF0)
    for _ in range(8):
        await settled(dut)
    for icnc in (ICNC0, 0):
        await store(dut, TCCR0B, tccrb(NORMAL, CLK64, icnc=icnc, ices=ICES0))
        for _ in range(8):
            await settled(dut)
        assert await read(dut, TIFR0) == 0, f"ICNC0 = {icnc >> 7} with the pin high: not an edge"


# ---- interrupts ----


@cocotb.test()
async def test_interrupts(dut):
    """Each flag raises irq[n] for its vector, 3 to 6, when its enable bit is set. The enable does
    not gate the flag. A flag is cleared when its request is served, or by writing 1 to it (DS pp.
    45, 86-87). A flag that is set in the clock of a clear stays set."""
    await start(dut)
    await write16(dut, OCR0AL, 3)
    await write16(dut, OCR0BL, 2)
    await store(dut, TCCR0A, tccra(FP_OCRA))
    await store(dut, TCCR0B, tccrb(FP_OCRA, STOPPED, ices=ICES0))
    await store(dut, TIMSK0, 0xFF)
    assert await read(dut, TIMSK0) == 0x27 and dut.irq.value == 0
    await store(dut, TCCR0B, tccrb(FP_OCRA, ices=ICES0))
    rows = await watch(dut, 5, dut.tifr, dut.irq)
    assert rows == [
        (0, 0),
        (0, 0),
        (0, 0),
        (OCF0B, req(COMPARE_B)),
        (TOV0 | OCF0A | OCF0B, req(OVERFLOW, COMPARE_A, COMPARE_B)),
    ]
    await outside(dut, dut.icp0, 1)
    for _ in range(3):
        await settled(dut)
    await store(dut, TCCR0B, tccrb(FP_OCRA, STOPPED, ices=ICES0))
    assert await read(dut, TIFR0) == ALL_FLAGS
    assert dut.irq.value == req(CAPTURE, OVERFLOW, COMPARE_A, COMPARE_B)
    await FallingEdge(dut.clk)
    dut.irq_ack.value = req(OVERFLOW)
    await settled(dut)
    dut.irq_ack.value = 0
    assert await read(dut, TIFR0) == ALL_FLAGS & ~TOV0, "serving a request clears its flag"
    await store(dut, TIFR0, 0xFF, mask=ICF0)
    assert await read(dut, TIFR0) == OCF0A | OCF0B, "writing 1 clears the flags it names"
    await store(dut, TIFR0, 0xFF)
    assert await read(dut, TIFR0) == 0 and dut.irq.value == 0
    # The enable bits let the requests through and do not gate the flags.
    await store(dut, TIMSK0, 0)
    await store(dut, TCCR0B, tccrb(FP_OCRA, ices=ICES0))
    for _ in range(4):
        await settled(dut)
    await store(dut, TCCR0B, tccrb(FP_OCRA, STOPPED, ices=ICES0))
    assert await read(dut, TIFR0) == TOV0 | OCF0A | OCF0B, "set with no enable"
    assert dut.irq.value == 0
    for enable, vectors in (
        (OCIE0B, (COMPARE_B,)),
        (TOIE0 | OCIE0A, (OVERFLOW, COMPARE_A)),
        (ICIE0, ()),
    ):
        await store(dut, TIMSK0, enable)
        assert dut.irq.value == req(*vectors)
    # A 1 written to a flag in the clock of its setting does not lose it.
    await store(dut, TIMSK0, 0)
    await store(dut, TIFR0, 0xFF)
    await write16(dut, TCNT0L, 0)  # so that the period starts at 0
    await store(dut, TCCR0B, tccrb(FP_OCRA, ices=ICES0))
    for _ in range(3):
        await settled(dut)  # OCF0B was set at the last of these edges
    await store(dut, TIFR0, 0xFF)  # lands on the edge that sets TOV0 and OCF0A
    assert await read(dut, TIFR0) == TOV0 | OCF0A, (
        "set again",
        hex(int(dut.tcnt.value)),
        hex(int(dut.tifr.value)),
    )
    await store(dut, TCCR0B, tccrb(FP_OCRA, STOPPED, ices=ICES0))


# ---- events for the ADC ----


@cocotb.test()
async def test_events(dut):
    """events is high for one clock after the edge that set a flag by hardware: bit 0 for a
    capture, bit 1 for an overflow, bit 2 for a compare match on A. A clear does not show."""
    await start(dut)
    await write16(dut, OCR0AL, 2)
    await write16(dut, OCR0BL, 0xFFFF)  # out of the way
    await store(dut, TCCR0B, tccrb(FP_OCRA, STOPPED, ices=ICES0))
    await store(dut, TCCR0A, tccra(FP_OCRA))
    dut.icp0.value = 1  # the capture is at the second edge after the clock starts
    await store(dut, TCCR0B, tccrb(FP_OCRA, ices=ICES0))
    rows = await watch(dut, 8, dut.tcnt, dut.events, dut.tifr)
    assert [row[0] for row in rows] == [0, 1, 2, 0, 1, 2, 0, 1]
    assert [row[1] for row in rows] == [0, 0, 1, 6, 0, 0, 6, 0], (
        "at the capture, then at each overflow"
    )
    assert [row[2] for row in rows] == [0, 0, ICF0] + [ICF0 | TOV0 | OCF0A] * 5
    await store(dut, TCCR0B, tccrb(FP_OCRA, STOPPED, ices=ICES0))
    await store(dut, TIFR0, 0xFF)
    await settled(dut)
    assert int(dut.events.value) == 0 and await read(dut, TIFR0) == 0
