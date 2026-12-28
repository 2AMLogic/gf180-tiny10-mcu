"""The control of the analog comparator, rtl/acomp.v, with the comparator modelled and the
timer beside it, whose input capture the comparator can trigger.

"DS" is DS40002060A: the comparator is on pp. 89-90, ACSR on p. 157, the timer's capture on
pp. 66-68. The bus is driven as the core drives it, by lib/io_bus.py, and rests on NOWHERE
between accesses. `above` is what the comparator's input pair decides; the comparator takes
it at every rising edge of clk, and ACO takes that at the next edge (DR-0002). So a level
set just after a rising edge is in ACO two edges later, and an event on it is in ACI at
the third.
"""

from functools import partial

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, Timer

import io_bus
from io_bus import read, settled

ACSR = 0x1F
ICR0L, ICR0H, OCR0BL, OCR0BH, OCR0AL, OCR0AH, TCNT0L, TCNT0H = range(0x22, 0x2A)
TIFR0, TIMSK0, TCCR0C, TCCR0B, TCCR0A, GTCCR = 0x2A, 0x2B, 0x2C, 0x2D, 0x2E, 0x2F
NOWHERE = 0x20  # reserved, between ACSR and the timer (DS p. 157)
ACD, ACO, ACI, ACIE, ACIC = 0x80, 0x20, 0x10, 0x08, 0x04
TOGGLE, RESERVED, FALLING, RISING = range(4)  # ACIS1:0, Table 13-1 (DS p. 89)
ICF0 = 0x20  # TIFR0
ICNC0, ICES0 = 0x80, 0x40  # TCCR0B
ANALOG_COMP, CAPTURE = 7, 3  # vectors, so bits of irq and irq_ack (DS p. 45)
PERIOD = 125  # ns, as in the tests of the core

idle = partial(io_bus.idle, nowhere=NOWHERE)
store = partial(io_bus.store, nowhere=NOWHERE)


def request(dut):
    """irq, the comparator's bit and the timer's: the bench leaves bits 2 and 1 unconnected."""
    value = dut.irq.value  # bit 7 of the vector is element 6, bits 6:3 are elements 5:2
    return int(value[6]) << ANALOG_COMP | int(value[5:2]) << CAPTURE


async def start(dut):
    """From reset, with the comparator's inputs equal. Ends just after an edge, with rst_n
    high."""
    dut.above.value = 0
    dut.irq_ack.value = 0
    dut.io_read.value = 0
    idle(dut)
    dut.rst_n.value = 0
    Clock(dut.clk, PERIOD, unit="ns").start()
    await ClockCycles(dut.clk, 3)
    await Timer(1, unit="ns")
    dut.rst_n.value = 1


async def decide(dut, level):
    """The comparator's inputs move so that it decides `level` at the next edge. Ends just
    after that edge: ACO has it at the next one."""
    await FallingEdge(dut.clk)
    dut.above.value = level
    await settled(dut)


# Just after `decide`: this edge, ACO follows; the next, ACI is set and events is high; the
# one after, events is low again.
ACO_SEEN, FLAG_SET, EVENT_OVER = 1, 2, 3


@cocotb.test()
async def test_aco_follows_the_comparator(dut):
    """ACO is the comparator's decision one clock later, on ACSR bit 5 and on the output the
    timer sees; it is held between decisions and reads 0 after reset."""
    await start(dut)
    assert await read(dut, ACSR) == 0 and int(dut.aco.value) == 0 and int(dut.ac_en.value) == 1
    await store(dut, ACSR, RESERVED)  # no interrupt mode, so that only ACO is watched
    await decide(dut, 1)
    assert await read(dut, ACSR) == RESERVED
    for _ in range(ACO_SEEN):
        await settled(dut)
    assert await read(dut, ACSR) == RESERVED | ACO and int(dut.aco.value) == 1
    for _ in range(5):
        await settled(dut)
    assert await read(dut, ACSR) == RESERVED | ACO, "held"
    await decide(dut, 0)
    for _ in range(ACO_SEEN):
        await settled(dut)
    assert await read(dut, ACSR) == RESERVED and int(dut.aco.value) == 0


@cocotb.test()
async def test_the_register(dut):
    """ACD, ACIE, ACIC and ACIS1:0 are kept; bit 6 reads 0; ACO cannot be written; a 1
    written to ACI clears it; and no other address is the comparator's."""
    await start(dut)
    await store(dut, ACSR, 0xFF)
    assert await read(dut, ACSR) == 0b1000_1111
    assert int(dut.ac_en.value) == 0 and int(dut.acic.value) == 1
    await store(dut, ACSR, 0b0011_0000 | 0b1111)
    assert await read(dut, ACSR) == 0b0000_1111, "ACO and ACI are not written"
    assert await read(dut, NOWHERE) == 0
    await store(dut, NOWHERE, 0xFF)
    assert await read(dut, ACSR) == 0b0000_1111


async def edges(dut, acis, *levels):
    """In the mode `acis`, the output follows `levels`, each decided from where the last one
    left it. Returns ACI after each move, three edges later: set when that move was an event
    of the mode's kind. A set flag is cleared before the next move."""
    await start(dut)
    await store(dut, ACSR, acis)
    flags = []
    for level in levels:
        await decide(dut, level)
        for _ in range(FLAG_SET):
            await settled(dut)
        flags.append(await read(dut, ACSR) & ACI)
        await settled(dut)
        assert int(dut.events.value) == 0, "the event is one clock"
        await store(dut, ACSR, acis | ACI)  # a 1 written to the flag clears it
        assert await read(dut, ACSR) & ACI == 0
    return flags


@cocotb.test()
async def test_interrupt_on_toggle(dut):
    """ACIS1:0 of 00: both a rise and a fall of the output set ACI (DS p. 89)."""
    assert await edges(dut, TOGGLE, 1, 0, 1) == [ACI, ACI, ACI]


@cocotb.test()
async def test_interrupt_on_falling(dut):
    """ACIS1:0 of 10: a fall of the output sets ACI, and a rise does not (DS pp. 89-90)."""
    assert await edges(dut, FALLING, 1, 0, 0, 1, 0) == [0, ACI, 0, 0, ACI]


@cocotb.test()
async def test_interrupt_on_rising(dut):
    """ACIS1:0 of 11: a rise of the output sets ACI, and a fall does not (DS pp. 89-90)."""
    assert await edges(dut, RISING, 1, 0, 0, 1, 1) == [ACI, 0, 0, ACI, 0]


@cocotb.test()
async def test_the_reserved_mode(dut):
    """ACIS1:0 of 01 is reserved: no edge sets the flag (README.md, Readings)."""
    assert await edges(dut, RESERVED, 1, 0, 1, 0) == [0, 0, 0, 0]


@cocotb.test()
async def test_the_interrupt(dut):
    """The request is ACIE and ACI. ACIE gates the request and not the flag. ACI is cleared
    when the request is served, and an event in that clock is a new request."""
    await start(dut)
    await store(dut, ACSR, RISING)
    await decide(dut, 1)
    for _ in range(FLAG_SET):
        await settled(dut)
    assert await read(dut, ACSR) == RISING | ACO | ACI and request(dut) == 0
    await store(dut, ACSR, RISING | ACIE)
    assert request(dut) == 1 << ANALOG_COMP
    dut.irq_ack.value = 1 << (ANALOG_COMP - 1)  # the port is [7:1]
    await settled(dut)
    dut.irq_ack.value = 0
    await settled(dut)
    assert await read(dut, ACSR) == RISING | ACO | ACIE and request(dut) == 0
    await decide(dut, 0)
    for _ in range(EVENT_OVER):
        await settled(dut)
    assert await read(dut, ACSR) == RISING | ACIE, "a fall is not the event here"


@cocotb.test()
async def test_the_comparator_off(dut):
    """With ACD set the comparator is off: its bias goes, ACO reads 0, and a mode that counts
    a fall sees one. With ACD cleared the output follows the comparator again (DS p. 89)."""
    await start(dut)
    await decide(dut, 1)
    for _ in range(ACO_SEEN):
        await settled(dut)
    assert int(dut.aco.value) == 1
    await store(dut, ACSR, ACD | FALLING)
    assert int(dut.ac_en.value) == 0
    for _ in range(FLAG_SET):
        await settled(dut)
    assert await read(dut, ACSR) == ACD | FALLING | ACI and await read(dut, ACSR) & ACO == 0
    dut.above.value = 0
    dut.above.value = 1
    for _ in range(EVENT_OVER):
        await settled(dut)
    assert await read(dut, ACSR) == ACD | FALLING | ACI, "the input no longer reaches ACO"
    await store(dut, ACSR, FALLING | ACIE | ACI)
    assert int(dut.ac_en.value) == 1
    for _ in range(ACO_SEEN + 1):  # the comparator decides at one edge, ACO takes it at the next
        await settled(dut)
    assert int(dut.aco.value) == 1, "ACO is the input again"
    for _ in range(FLAG_SET):
        await settled(dut)
    assert await read(dut, ACSR) == FALLING | ACO | ACIE, "a rise is not the event in this mode"


@cocotb.test()
async def test_capture_from_the_comparator(dut):
    """With ACIC set the comparator's output triggers the input capture instead of ICP0, and
    ICES0 picks the edge: a capture two edges after the output changed, with ICF0 set (DS
    pp. 66-67, 89). With ICNC0 it is four clocks later (DS p. 67). With ACIC clear the
    comparator captures nothing."""
    for icnc, later in ((0, 0), (ICNC0, 4)):
        await start(dut)
        await store(dut, TCNT0H, 0x12)
        await store(dut, TCNT0L, 0x34)
        await store(dut, TCCR0B, ICES0 | icnc)
        await store(dut, ACSR, ACIC)
        assert int(dut.acic.value) == 1
        await decide(dut, 1)
        for _ in range(2 + later - 1):
            await settled(dut)
            assert await read(dut, TIFR0) == 0
        await settled(dut)
        assert await read(dut, TIFR0) == ICF0, "the capture, at the rising edge the output made"
        assert (await read(dut, ICR0L), await read(dut, ICR0H)) == (0x34, 0x12)
        await store(dut, TIFR0, ICF0)
        await store(dut, TCNT0L, 0x78)
        await decide(dut, 0)
        for _ in range(EVENT_OVER + later):
            await settled(dut)
        assert await read(dut, TIFR0) == 0, "ICES0 is 1: a fall captures nothing"
        await store(dut, TCCR0B, icnc)  # ICES0 cleared: the level is 0, and a rise is nothing
        await decide(dut, 1)
        for _ in range(EVENT_OVER + later):
            await settled(dut)
        assert await read(dut, TIFR0) == 0
        await store(dut, TCNT0L, 0x9A)
        await decide(dut, 0)
        for _ in range(2 + later):
            await settled(dut)
        assert await read(dut, TIFR0) == ICF0 and await read(dut, ICR0L) == 0x9A, (
            "the fall captures")
    await start(dut)
    await store(dut, TCCR0B, ICES0)
    await store(dut, ACSR, 0)  # ACIC clear: the comparator is not the capture source
    await decide(dut, 1)
    for _ in range(EVENT_OVER + 4):
        await settled(dut)
    assert await read(dut, TIFR0) == 0
