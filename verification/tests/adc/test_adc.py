"""The ADC: rtl/adc_ctrl.v around the sequencer sar_ctrl_a and the model of the analog block.

"DS" is DS40002060A: the ADC is on pp. 91-97, its registers on p. 157. The bus is driven as
the core drives it, by lib/io_bus.py, and rests on NOWHERE between accesses. The trigger
sources are the event pulses of the timer, the port logic and the comparator; the bench
gives each one clock.

Clocks run from rising edge to rising edge, and `edges` counts them from where the clock
starts. The ADC clock is clkI/O over 2 to 128 (ADPS2:0), so one ADC clock is `div` clocks.
The prescaler counts from where ADEN was set, and a conversion starts at the next ADC clock
edge after ADSC is written (DS p. 92). It ends 13 ADC clocks later, or 25 for the first after
ADEN. The top-plate switch opens 3.5 ADC clocks after the start, or 16.5 for the first
(Table 14-1, DS p. 93).

The input is a code in units of V_REF / 4096 (models/adc_block.v); the n side is on V_CM,
which is 2048. The sequencer truncates to 10 bits and adc_ctrl.v rounds that to 8 (DR-0008): `result`.
"""

from functools import partial

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge, Timer
from cocotb.utils import get_sim_time

import io_bus
from io_bus import read, settled

DIDR0, ADCL, ADMUX, ADCSRB, ADCSRA = 0x17, 0x19, 0x1B, 0x1C, 0x1D
NOWHERE = 0x18  # reserved, next to the ADC's addresses (DS p. 157)
ADEN, ADSC, ADATE, ADIF, ADIE = 0x80, 0x40, 0x20, 0x10, 0x08
PERIOD = 125  # ns, as in the tests of the core
FIRST, NORMAL = 25, 13  # ADC clocks in a conversion: the first after ADEN, and any other
VCM = 2048
DIVISION = [2, 2, 4, 8, 16, 32, 64, 128]  # ADPS2:0, Table 14-3 (DS p. 96)
COMP, INT0, COMPA, OVERFLOW, COMPB, PCINT, CAPTURE = range(1, 8)  # ADTS2:0, Table 14-4
SOURCES = [  # each trigger source, and the bench signal and bit that give its flag's rising edge
    (COMP, "acomp_event", 0b1),
    (INT0, "port_events", 0b01),
    (COMPA, "timer_events", 0b0100),
    (OVERFLOW, "timer_events", 0b0010),
    (COMPB, "timer_events", 0b1000),
    (PCINT, "port_events", 0b10),
    (CAPTURE, "timer_events", 0b0001),
]

idle = partial(io_bus.idle, nowhere=NOWHERE)
store = partial(io_bus.store, nowhere=NOWHERE)

edges = 0  # rising edges of clk since the clock was last started
counter = None  # the task that counts them for the clock that runs now


async def count(dut):
    global edges
    while True:
        await RisingEdge(dut.clk)
        edges += 1


def result(code):
    """The ADCL of an input code: the 10-bit code rounded to 8 bits, at most 0xFF."""
    return min((code // 4 + 2) // 4, 255)


async def start(dut, code=0):
    """From reset, with the trigger sources quiet and the input at `code`. Ends just after an
    edge, with rst_n high."""
    global edges, counter
    dut.timer_events.value = 0
    dut.port_events.value = 0
    dut.acomp_event.value = 0
    dut.irq_ack.value = 0
    dut.io_read.value = 0
    dut.vinp_code.value = code
    dut.vinn_code.value = VCM
    idle(dut)
    dut.rst_n.value = 0
    edges = 0
    Clock(dut.clk, PERIOD, unit="ns").start()
    if counter is not None:
        counter.kill()  # the counter of the clock that ran before
    counter = cocotb.start_soon(count(dut))
    await ClockCycles(dut.clk, 3)
    await Timer(1, unit="ns")
    dut.rst_n.value = 1


async def until(dut, condition, limit=8000):
    """Waits for condition(), which is looked at just after every rising edge and may read
    the bus. Ends just after the first edge where it holds."""
    for _ in range(limit):
        if condition():
            return
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
    assert False, "it did not happen"


def adif(dut):
    """ADIF, looked at now: the bus is on ADCSRA afterwards."""
    dut.io_addr.value = ADCSRA
    return int(dut.io_rdata.value) & ADIF


def adsc(dut):
    """ADSC, looked at now, as adif() looks at ADIF."""
    dut.io_addr.value = ADCSRA
    return int(dut.io_rdata.value) & ADSC


async def opens(dut, not_before=0):
    """The top-plate switch opening: the sampling instant. The switch also moves in the
    initialisation pass, so the one at or after `not_before` is taken. Ends just after the
    sequencer's edge that opened it, and returns `edges`, which is that edge."""
    while True:
        await FallingEdge(dut.sample)
        await Timer(1, unit="ns")
        if edges >= not_before:
            return edges


def adc_edge_after(enabled, div, after):
    """The first ADC clock edge after `after`, the prescaler counting from `enabled`."""
    return enabled + div * ((after - enabled) // div + 1)


async def convert(dut, adps, clocks, code, together=False):
    """A conversion from a write of ADSC, which ends `clocks` ADC clocks after its start. ADEN
    and ADSC are written one clock apart, or in one write with `together`. Returns the edge
    at which ADEN was written, the end, the sampling instant and the result."""
    div = DIVISION[adps]
    dut.vinp_code.value = code
    if together:
        await store(dut, ADCSRA, ADEN | ADSC | adps)
        enabled = edges
    else:
        await store(dut, ADCSRA, ADEN | adps)
        enabled = edges
        await store(dut, ADCSRA, ADEN | ADSC | adps)
        assert edges == enabled + 1
    assert adc_edge_after(enabled, div, edges) == enabled + div
    # The first conversion samples after the whole initialisation pass, at 16.5 clocks.
    opening = cocotb.start_soon(opens(dut, enabled + (16 if clocks == FIRST else 0) * div))
    await until(dut, lambda: adif(dut))
    idle(dut)
    ended = edges
    assert ended == enabled + div * (clocks + 1), f"{clocks} ADC clocks after the start"
    sampled = opening.result()
    assert sampled == enabled + div + (16 if clocks == FIRST else 3) * div + div // 2, (
        "the sampling instant, 16.5 or 3.5 ADC clocks after the start"
    )
    assert await read(dut, ADCSRA) & ADSC == 0
    return enabled, ended, sampled, await read(dut, ADCL)


@cocotb.test()
async def test_registers(dut):
    """The registers read 0 after reset and keep their bits; the rest of each byte reads 0.
    ADCL cannot be written, and a reserved address is not the ADC's."""
    await start(dut)
    for address in DIDR0, ADCL, ADMUX, ADCSRB, ADCSRA:
        assert await read(dut, address) == 0
    await store(dut, DIDR0, 0xFF)
    await store(dut, ADMUX, 0xFF)
    await store(dut, ADCSRB, 0xFF)
    await store(dut, ADCSRA, ADEN | ADATE | ADIF | ADIE | 7)
    assert await read(dut, DIDR0) == 0x0F and int(dut.didr.value) == 0xF
    assert await read(dut, ADMUX) == 0x03
    assert await read(dut, ADCSRB) == 0x07
    assert await read(dut, ADCSRA) == ADEN | ADATE | ADIE | 7, "ADIF was written 1: cleared"
    await store(dut, DIDR0, 0x05)
    await store(dut, ADMUX, 0x02)
    await store(dut, ADCSRB, 0x05)
    assert await read(dut, DIDR0) == 0x05 and int(dut.didr.value) == 0x05
    assert await read(dut, ADMUX) == 0x02 and await read(dut, ADCSRB) == 0x05
    await store(dut, ADCL, 0xAA)
    assert await read(dut, ADCL) == 0
    assert await read(dut, NOWHERE) == 0
    await store(dut, NOWHERE, 0xFF)
    assert await read(dut, ADCSRA) == ADEN | ADATE | ADIE | 7


@cocotb.test()
async def test_the_flag_and_the_interrupt(dut):
    """ADIF is set when a conversion ends, and cleared by writing 1 to it or by irq_ack. The
    request is ADIE and ADIF; the enable does not gate the flag."""
    await start(dut, 3000)
    await store(dut, ADCSRA, ADEN | ADSC)
    await until(dut, lambda: adif(dut))
    idle(dut)
    assert int(dut.irq.value) == 0 and await read(dut, ADCSRA) == ADEN | ADIF
    await store(dut, ADCSRA, ADEN | ADIE)  # the flag bit is written 0, which leaves it
    assert await read(dut, ADCSRA) == ADEN | ADIE | ADIF and int(dut.irq.value) == 1
    await store(dut, ADCSRA, ADEN | ADIE | ADIF)  # a 1 written to the flag clears only it
    assert await read(dut, ADCSRA) == ADEN | ADIE and int(dut.irq.value) == 0
    await store(dut, ADCSRA, ADEN | ADIE | ADSC)
    for _ in range(3):
        await settled(dut)
    await store(dut, ADCSRA, ADEN | ADIE)  # a 0 written to ADSC does not stop it
    await until(dut, lambda: adif(dut))
    idle(dut)
    assert await read(dut, ADCSRA) == ADEN | ADIE | ADIF and int(dut.irq.value) == 1
    dut.irq_ack.value = 1
    await settled(dut)
    dut.irq_ack.value = 0
    await settled(dut)
    assert await read(dut, ADCSRA) == ADEN | ADIE and int(dut.irq.value) == 0


@cocotb.test()
async def test_the_first_conversion_takes_25_clocks(dut):
    """The first conversion after ADEN takes 25 ADC clocks whatever the prescaler, and
    samples at 16.5 (Table 14-1). It is the first whether ADSC comes one clock after ADEN or
    in the same write (DS p. 96). Its result is right: the pass before it leaves the
    sequencer's registers defined (README.md)."""
    for adps in 0, 1, 2, 4, 7:
        code = 1000 + 311 * adps
        await start(dut, code)
        assert (await convert(dut, adps, FIRST, code))[3] == result(code)
        await start(dut, code)
        assert (await convert(dut, adps, FIRST, code, together=True))[3] == result(code)
    await start(dut, 2048)
    assert (await convert(dut, 3, FIRST, 2048))[3] == 128


@cocotb.test()
async def test_a_conversion_takes_13_clocks(dut):
    """Every conversion after the first takes 13 ADC clocks and samples at 3.5: row A2. The
    prescaler is free running, so where ADSC is written decides which ADC clock starts it."""
    for adps in 0, 1, 3, 6:
        div = DIVISION[adps]
        await start(dut, 0)
        enabled = (await convert(dut, adps, FIRST, 0))[0]
        await store(dut, ADCSRA, ADEN | ADIF | adps)
        for waits, code in ((0, 4095), (0, 123), (1, 2047), (2, 2048), (0, 16), (0, 15),
                        (0, 7), (0, 8), (0, 4071), (0, 4072), (0, 4088)):
            for _ in range(waits):
                await settled(dut)
            dut.vinp_code.value = code
            await store(dut, ADCSRA, ADEN | ADSC | adps)
            written = edges
            start_edge = adc_edge_after(enabled, div, written)
            opening = cocotb.start_soon(opens(dut))
            assert await read(dut, ADCSRA) & ADSC == ADSC, "set by the write, before the start"
            await until(dut, lambda: adif(dut))
            idle(dut)
            assert edges == start_edge + NORMAL * div, f"{NORMAL} ADC clocks after the start"
            assert opening.result() == start_edge + 3 * div + div // 2, (
                "the sampling instant, 3.5 ADC clocks after the start"
            )
            assert await read(dut, ADCL) == result(code)
            await store(dut, ADCSRA, ADEN | ADIF | adps)


@cocotb.test()
async def test_each_channel(dut):
    """The channel in ADMUX is the one the multiplexer gives the block while it samples, and
    the result is that channel's input."""
    codes = [100, 1500, 2600, 4095]
    await start(dut)
    await convert(dut, 3, FIRST, 0)
    await store(dut, ADCSRA, ADEN | ADIF | 3)
    for channel, code in enumerate(codes):
        await store(dut, ADMUX, channel)
        await store(dut, ADCSRA, ADEN | ADSC | 3)
        assert int(dut.channel.value) == channel
        dut.vinp_code.value = code  # what is on that channel when it is sampled
        await until(dut, lambda: adif(dut))
        idle(dut)
        assert await read(dut, ADCL) == result(code)
        assert int(dut.channel.value) == channel
        await store(dut, ADCSRA, ADEN | ADIF | 3)


@cocotb.test()
async def test_the_channel_is_locked_during_a_conversion(dut):
    """A channel written during a conversion takes effect at its end, not before: the
    conversion keeps the channel it started with (DS p. 94)."""
    await start(dut, 2600)
    await convert(dut, 6, FIRST, 0)
    await store(dut, ADCSRA, ADEN | ADIF | 6)
    dut.vinp_code.value = 2600
    await store(dut, ADMUX, 2)
    await store(dut, ADCSRA, ADEN | ADSC | 6)
    for _ in range(5):
        await settled(dut)
        assert int(dut.channel.value) == 2
    await store(dut, ADMUX, 0)
    assert int(dut.channel.value) == 2
    await until(dut, lambda: adif(dut))
    idle(dut)
    assert int(dut.channel.value) == 0 and await read(dut, ADMUX) == 0
    assert await read(dut, ADCL) == result(2600)


@cocotb.test()
async def test_aden_off_ends_the_conversion(dut):
    """Clearing ADEN ends a conversion in progress: ADSC reads 0 and no flag comes. The next
    conversion after ADEN is set again is a first one."""
    await start(dut, 777)
    await store(dut, ADCSRA, ADEN | ADSC)
    for _ in range(4):
        await settled(dut)
    assert await read(dut, ADCSRA) == ADEN | ADSC
    await store(dut, ADCSRA, 0)
    assert await read(dut, ADCSRA) == 0
    for _ in range(FIRST * 2 + 8):
        await settled(dut)
        assert await read(dut, ADCSRA) == 0 and await read(dut, ADCL) == 0
    assert (await convert(dut, 0, FIRST, 777))[3] == result(777)


@cocotb.test()
async def test_nothing_runs_without_adsc(dut):
    """With the ADC on and ADSC never written, the sequencer's clock stays still, the
    sampling switch stays open, and no flag comes."""
    await start(dut)
    await store(dut, ADCSRA, ADEN)
    for _ in range(FIRST * 4):
        await settled(dut)
        assert await read(dut, ADCSRA) == ADEN
        assert int(dut.sar_clk.value) == 0 and int(dut.sample.value) == 0


async def pulse(dut, signal, value):
    """A trigger source at `value` for one clock. Returns the edge that ends that clock: the
    flag rose at the edge before it."""
    await FallingEdge(dut.clk)
    getattr(dut, signal).value = value
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    getattr(dut, signal).value = 0
    return edges


# From the end of a trigger's clock to the edge that restarts the prescaler. The flag rose
# at the edge before that clock, so it is the three clocks of synchronisation (DS p. 93).
SYNC = 2


async def triggered(dut, adts, signal, value, adps):
    """One conversion started by a pulse on a trigger source, with ADATE set. Returns the
    end of the pulse's clock, the edge at which the conversion ends, the sampling instant's
    edge, and the division."""
    div = DIVISION[adps]
    await store(dut, ADCSRB, adts)
    await store(dut, ADCSRA, ADEN | ADATE | ADIF | adps)  # the flag cleared, to see it set
    fell = await pulse(dut, signal, value)
    opening = cocotb.start_soon(opens(dut))
    assert await read(dut, ADCSRA) & ADSC == 0  # the synchroniser has not passed it yet
    await ClockCycles(dut.clk, SYNC)
    await Timer(1, unit="ns")
    assert await read(dut, ADCSRA) & ADSC == ADSC, "set when the trigger is accepted"
    await until(dut, lambda: adif(dut))
    idle(dut)
    assert await read(dut, ADCSRA) & ADSC == 0
    return fell, edges, opening.result(), div


@cocotb.test()
async def test_each_trigger_source(dut):
    """With ADATE set, a rising edge of the selected flag starts a conversion: each source
    of Table 14-4 does, and only the selected one. The prescaler restarts at the trigger, so
    the sampling instant is 4 ADC clocks and the end 13.5 after the trigger's edge, plus
    the three clocks of synchronisation (Table 14-1, DS p. 93). ADSC reads 1 while it runs."""
    await start(dut, 1500)
    await convert(dut, 2, FIRST, 1500)
    for adts, signal, value in SOURCES:
        fell, ended, sampled, div = await triggered(dut, adts, signal, value, 2)
        assert sampled - fell == SYNC + 4 * div, f"source {adts}"
        assert ended - fell == SYNC + NORMAL * div + div // 2, f"source {adts}"
        assert await read(dut, ADCL) == result(1500)
    await store(dut, ADCSRA, ADEN | ADATE | ADIF | 2)
    await store(dut, ADCSRB, COMPA)
    for adts, signal, value in SOURCES:
        if adts != COMPA:
            await pulse(dut, signal, value)
    for _ in range(NORMAL * 4 + 8):
        await settled(dut)
        assert await read(dut, ADCSRA) == ADEN | ADATE | 2, "only the selected source"
    fell, ended, _, div = await triggered(dut, COMPA, "timer_events", 0b0100, 2)
    assert ended - fell == SYNC + NORMAL * div + div // 2


@cocotb.test()
async def test_when_a_trigger_does_nothing(dut):
    """A pulse does nothing while ADATE is clear, while ADEN is clear, or during a
    conversion; and nothing waits for it afterwards."""
    await start(dut, 0)
    await store(dut, ADCSRB, INT0)
    await store(dut, ADCSRA, ADEN | ADIF)
    await pulse(dut, "port_events", 0b01)
    for _ in range(NORMAL * 2 + 8):
        await settled(dut)
        assert await read(dut, ADCSRA) == ADEN, "ADATE is clear"
    await store(dut, ADCSRA, ADIF)
    await pulse(dut, "port_events", 0b01)
    for _ in range(NORMAL * 2 + 8):
        await settled(dut)
        assert await read(dut, ADCSRA) == 0, "ADEN is clear"
    await convert(dut, 0, FIRST, 0)
    await store(dut, ADCSRB, INT0)
    fell, ended, _, div = await triggered(dut, INT0, "port_events", 0b01, 0)
    assert ended - fell == SYNC + NORMAL * div + div // 2
    await store(dut, ADCSRA, ADEN | ADATE | ADIF | ADSC)
    await settled(dut)
    assert await read(dut, ADCSRA) & ADSC == ADSC
    await pulse(dut, "port_events", 0b01)
    await until(dut, lambda: adif(dut))
    idle(dut)
    await store(dut, ADCSRA, ADEN | ADATE | ADIF)
    for _ in range(NORMAL * 2 + 8):
        await settled(dut)
        assert await read(dut, ADCSRA) == ADEN | ADATE, "the pulse in the conversion was dropped"


@cocotb.test()
async def test_free_running(dut):
    """With ADATE set and ADTS at 0, the end of a conversion starts the next at the same
    edge: one every 13 ADC clocks, with ADSC reading 1 throughout. Nothing runs until ADSC
    is written, and the flag is set at each end whether or not it was cleared (DS p. 93).
    The ADC was initialised by the conversion before, so these are all ordinary ones."""
    adps = 5
    div = DIVISION[adps]
    await start(dut, 0)
    enabled = (await convert(dut, adps, FIRST, 0))[0]
    await store(dut, ADCSRB, 0)
    await store(dut, ADCSRA, ADEN | ADATE | ADIF | adps)
    for _ in range(NORMAL * 2):
        await settled(dut)
        assert await read(dut, ADCSRA) == ADEN | ADATE | adps
    dut.vinp_code.value = 3000
    await store(dut, ADCSRA, ADEN | ADATE | ADSC | adps)
    start_edge = adc_edge_after(enabled, div, edges)
    await until(dut, lambda: adif(dut))
    idle(dut)
    assert edges == start_edge + NORMAL * div and await read(dut, ADCL) == result(3000)
    ends = [edges]
    dut.vinp_code.value = 700
    for _ in range(3):
        await store(dut, ADCSRA, ADEN | ADATE | ADIF | adps)  # cleared, to see the next end
        assert await read(dut, ADCSRA) & ADSC == ADSC
        await until(dut, lambda: adif(dut))
        idle(dut)
        ends.append(edges)
    assert [b - a for a, b in zip(ends, ends[1:])] == [NORMAL * div] * 3
    assert await read(dut, ADCL) == result(700)
    await store(dut, ADCSRA, ADATE | ADIF)  # ADEN off: they stop
    assert await read(dut, ADCSRA) == ADATE
    for _ in range(NORMAL * 2):
        await settled(dut)
    assert await read(dut, ADCSRA) == ADATE


@cocotb.test()
async def test_free_running_takes_no_trigger(dut):
    """ADTS at 0 selects no flag: with free running armed and ADSC never written, no
    source's event starts a conversion, the capture's included (Table 14-4)."""
    await start(dut, 1500)
    await convert(dut, 2, FIRST, 1500)
    await store(dut, ADCSRB, 0)
    await store(dut, ADCSRA, ADEN | ADATE | ADIF | 2)
    for adts, signal, value in SOURCES:
        await pulse(dut, signal, value)
        for _ in range(NORMAL * 4 + 8):
            await settled(dut)
            assert await read(dut, ADCSRA) == ADEN | ADATE | 2, f"the event of source {adts}"


@cocotb.test()
async def test_the_input_is_taken_at_the_sampling_instant(dut):
    """The result is that of the input when the top-plate switch opens: a change after it
    does not reach the result."""
    await start(dut, 0)
    await convert(dut, 3, FIRST, 0)
    await store(dut, ADCSRA, ADEN | ADIF | 3)
    dut.vinp_code.value = 3000
    await store(dut, ADCSRA, ADEN | ADSC | 3)
    await opens(dut)
    dut.vinp_code.value = 700
    await until(dut, lambda: adif(dut))
    idle(dut)
    assert await read(dut, ADCL) == result(3000)


@cocotb.test()
async def test_adsc_reads_1_from_the_write_to_the_end(dut):
    """A program that starts a conversion and polls ADSC until it reads 0 gets that
    conversion's result: ADSC is set by the write, also while the start waits for the ADC
    clock, and clears as the result arrives (DS p. 96). Also for the first conversion."""
    for adps in 0, 6, 7:
        await start(dut)
        await store(dut, ADCSRA, ADEN | adps)
        for code in 3000, 700:
            dut.vinp_code.value = code
            await store(dut, ADCSRA, ADEN | ADIF | ADSC | adps)
            written = edges
            assert await read(dut, ADCSRA) & ADSC == ADSC
            await until(dut, lambda: not adsc(dut))
            idle(dut)
            assert edges > written + DIVISION[adps]
            assert await read(dut, ADCSRA) == ADEN | ADIF | adps
            assert await read(dut, ADCL) == result(code)


@cocotb.test()
async def test_a_trigger_while_a_start_waits_is_ignored(dut):
    """A trigger that comes after ADSC is written and before the ADC clock edge that starts
    the conversion is ignored like one during it: the prescaler does not restart."""
    adps = 7
    div = DIVISION[adps]
    await start(dut, 0)
    enabled = (await convert(dut, adps, FIRST, 0))[0]
    await store(dut, ADCSRB, INT0)
    # Just after an ADC clock edge, so that the next one is far off.
    await until(dut, lambda: (edges - enabled) % div == 0)
    await store(dut, ADCSRA, ADEN | ADATE | ADIF | ADSC | adps)
    start_edge = adc_edge_after(enabled, div, edges)
    await pulse(dut, "port_events", 0b01)
    await until(dut, lambda: adif(dut))
    idle(dut)
    assert edges == start_edge + NORMAL * div


@cocotb.test()
async def test_the_comparator_strobe_has_no_runt(dut):
    """Every pulse of the comparator strobe is the whole low half of a clkI/O cycle. A shorter
    one, as after the last cycle that the gate passes, could fire the comparator."""
    await start(dut, 3000)
    widths = []

    async def watch():
        while True:
            await RisingEdge(dut.cmpclk)
            rose = get_sim_time("ns")
            await FallingEdge(dut.cmpclk)
            widths.append(get_sim_time("ns") - rose)

    watching = cocotb.start_soon(watch())
    await store(dut, ADCSRA, ADEN | ADSC | 1)  # prescale 2, where the gate switches most often
    await until(dut, lambda: adif(dut))
    await ClockCycles(dut.clk, 4)
    watching.cancel()
    # one strobe for each rising edge of the sequencer's clock: two passes of 16 phases
    assert widths == [PERIOD / 2] * 32, widths
