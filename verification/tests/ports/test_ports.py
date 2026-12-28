"""Port B and its pin interrupts, over the peripheral bus. "DS" is DS40002060A.

tb_ports.v wraps rtl/port_b.v in models/pin_model.v. The bus is driven as the core
drives it, by lib/io_bus.py, and rests on NOWHERE between accesses. The outside
drives the pins through ext and ext_oe.

Clocks run from rising edge to rising edge. settled() returns just after one, when
the registers hold what it changed. The synchroniser of the pins is a latch that is
open while the clock is high, then a flip-flop (DS p. 53), so a change made just
after a rising edge is in PINB at the next rising edge, and the interrupt logic,
which compares PINB with its last value, sees it in the clock after that.
"""

from functools import partial

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer
import io_bus
from io_bus import read, settled

PINB, DDRB, PORTB, PUEB, PORTCR = 0x00, 0x01, 0x02, 0x03, 0x0C
PCMSK, PCIFR, PCICR, EIMSK, EIFR, EICRA = 0x10, 0x11, 0x12, 0x13, 0x14, 0x15
ADDRESSES = (PINB, DDRB, PORTB, PUEB, PORTCR, PCMSK, PCIFR, PCICR, EIMSK, EIFR, EICRA)
NOWHERE = 0x16  # reserved, next to the port's own addresses (DS p. 157)
LEVEL, CHANGE, FALLING, RISING = 0b00, 0b01, 0b10, 0b11  # ISC01:ISC00, DS p. 48
INT0, PCINT = 1, 2  # vectors, so bits of irq and irq_ack (DS p. 45)
INT0_PIN = 0b0100  # PB2
PINS = range(4)
PERIOD = 125  # ns, as in the tests of the core


def bit(pin):
    return 1 << pin


def pads(dut):
    """What goes to the pads, and the levels on the pins: out, oe, pue, pin."""
    return tuple(int(signal.value) for signal in (dut.pb_out, dut.pb_oe, dut.pb_pue, dut.pin))


idle = partial(io_bus.idle, nowhere=NOWHERE)
store = partial(io_bus.store, nowhere=NOWHERE)


async def seen(dut):
    """Two edges later: PINB holds what the pins were, and the interrupt logic has looked at it."""
    await settled(dut)
    await settled(dut)


async def release(dut):
    """Start the clock, hold the reset for three clocks, and let it go. Returns the clock."""
    clock = Clock(dut.clk, PERIOD, unit="ns")
    clock.start()
    await ClockCycles(dut.clk, 3)
    await Timer(1, unit="ns")
    dut.rst_n.value = 1
    return clock


async def start(dut):
    """From reset, with nothing on the pins. Ends just after an edge, with rst_n high."""
    dut.ext.value = 0
    dut.ext_oe.value = 0
    dut.pvoe.value = 0
    dut.pvov.value = 0
    dut.din_dis.value = 0
    dut.irq_ack.value = 0
    dut.tpi_session.value = 0
    dut.tpi_tx_oe.value = 0
    dut.tpi_tx_data.value = 0
    idle(dut)
    dut.rst_n.value = 0
    return await release(dut)


async def outside(dut, value):
    """The outside puts `value` on the pins it drives, just after a rising edge (DS p. 53)."""
    await settled(dut)
    dut.ext.value = value
    await seen(dut)


# ---- the programming port on the pins ----


@cocotb.test()
async def test_tpi_session(dut):
    """While a programming session is on, PB0 is the data pin of the port: it drives tpi_tx_data
    when tpi_tx_oe is high and is pulled up otherwise. PB1, its clock, and PB3, the enable, are
    inputs whatever DDRB says, and PB2 goes on as before (DS pp. 104-105). The registers keep what
    the program wrote, and the pins follow them again when the session ends.
    """
    await start(dut)
    await store(dut, DDRB, 0b1111)
    await store(dut, PORTB, 0b1010)
    await store(dut, PUEB, 0b0101)
    assert pads(dut) == (0b1010, 0b1111, 0b0101, 0b1010), "all outputs before the session"

    async def settle():
        await Timer(1, unit="ns")  # the pins follow the port logic without a clock

    dut.tpi_session.value = 1
    dut.ext_oe.value = 0b1010  # the programmer: TPICLK high, RESET low
    dut.ext.value = 0b0010
    await settle()
    # PB0 released and pulled up, PB1 and PB3 from the programmer, PB2 still an output.
    assert pads(dut) == (0b1000, 0b0100, 0b0101, 0b0011), "released: pulled up, and the outside drives"
    assert await read(dut, DDRB) == 0b1111 and await read(dut, PORTB) == 0b1010, "the registers keep"
    dut.tpi_tx_oe.value = 1
    await settle()
    assert pads(dut) == (0b1000, 0b0101, 0b0101, 0b0010), "the port drives a zero"
    dut.tpi_tx_data.value = 1
    await settle()
    assert pads(dut) == (0b1001, 0b0101, 0b0101, 0b0011), "PB0 follows tpi_tx_data"
    dut.tpi_tx_oe.value = 0
    dut.ext.value = 0
    await settle()
    assert pads(dut) == (0b1001, 0b0100, 0b0101, 0b0001), "PB1 is what the programmer puts there"
    dut.tpi_session.value = 0
    await settle()
    assert pads(dut) == (0b1010, 0b1111, 0b0101, 0b1010), "back as the program left it"


# ---- the pins ----


@cocotb.test()
@cocotb.parametrize(pin=list(PINS))
async def test_output(dut, pin):
    """DDBn makes Pxn an output and PORTn is what it drives.

    PINn shows it one clock later: the nop of DS p. 54.
    """
    b = bit(pin)
    await start(dut)
    assert pads(dut) == (0, 0, 0, 0), "after reset"
    await store(dut, PORTB, b)  # PORTn first: it does not reach the pin while DDBn is clear
    assert pads(dut) == (b, 0, 0, 0)
    await store(dut, DDRB, b)
    assert pads(dut) == (b, b, 0, b), "the output is on the pin in the same clock"
    assert await read(dut, DDRB) == b and await read(dut, PORTB) == b
    assert await read(dut, PINB) == 0, "PINn is a clock behind"
    await settled(dut)
    assert await read(dut, PINB) == b
    await store(dut, PORTB, 0)
    assert pads(dut) == (0, b, 0, 0)
    await settled(dut)
    assert await read(dut, PINB) == 0
    await store(dut, DDRB, 0)  # an input again: tri-state at once, with nothing outside
    assert pads(dut) == (0, 0, 0, 0)


@cocotb.test()
@cocotb.parametrize(pin=list(PINS))
async def test_override(dut, pin):
    """An alternate function with pvoe set on a pin replaces what PORTB puts there, at once and
    without a clock. DDRB still decides whether the pin is driven (DS pp. 56, 70).
    """
    b = bit(pin)
    await start(dut)
    await store(dut, DDRB, b)
    await store(dut, PORTB, b)
    assert pads(dut) == (b, b, 0, b)

    dut.pvov.value = 0
    dut.pvoe.value = b
    await settled(dut)
    assert pads(dut) == (0, b, 0, 0), "the alternate function drives the pin, not PORTB"
    assert await read(dut, PORTB) == b, "PORTB itself is not touched"
    dut.pvov.value = b
    await settled(dut)
    assert await read(dut, PINB) == b, "PINB shows the pin, whatever drives it"
    dut.pvoe.value = 0
    await settled(dut)
    assert pads(dut) == (b, b, 0, b), "with pvoe clear, PORTB is back at once"
    await store(dut, DDRB, 0)
    dut.pvov.value = 0
    dut.pvoe.value = b
    await settled(dut)
    assert pads(dut) == (0, 0, 0, 0), "DDBn clear: nothing is driven"
    # The other pins keep following their own PORTB bits.
    others = 0b1111 & ~b
    await store(dut, DDRB, 0b1111)
    await store(dut, PORTB, others)
    for level in (0, b):
        dut.pvov.value = level
        await settled(dut)
        assert int(dut.pb_out.value) == others | level, "only the overridden pin takes pvov"
    await store(dut, PORTB, b)
    dut.pvov.value = 0
    await settled(dut)
    assert int(dut.pb_out.value) == 0, "PORTB does not reach the overridden pin"


@cocotb.test()
@cocotb.parametrize(pin=list(PINS))
async def test_input(dut, pin):
    """With DDBn clear the pin is an input: PINn is what the outside puts on it, and nothing
    else moves (DS p. 52).
    """
    b = bit(pin)
    await start(dut)
    dut.ext_oe.value = b
    await outside(dut, b)
    assert await read(dut, PINB) == b
    assert pads(dut) == (0, 0, 0, b)
    await outside(dut, 0)
    assert await read(dut, PINB) == 0
    await store(dut, PORTB, b)
    await store(dut, PUEB, b)
    assert pads(dut) == (b, 0, b, 0), (
        "PORTn and PUEn do not make it an output: the outside holds it"
    )


@cocotb.test()
@cocotb.parametrize(pin=list(PINS))
async def test_pull_up(dut, pin):
    """PUEn enables the pull-up on its own, whatever DDn and PORTn are: the rows of Table 11-1
    (DS p. 52).
    """
    b = bit(pin)
    await start(dut)
    assert await read(dut, PINB) == 0, "nothing on the pin and no pull-up"
    await store(dut, PUEB, b)
    assert await read(dut, PUEB) == b and dut.pb_pue.value == b
    await settled(dut)
    assert await read(dut, PINB) == b, "pulled up"
    for ddb, port in ((0, 0), (0, 1), (1, 0), (1, 1)):
        await store(dut, DDRB, ddb << pin)
        await store(dut, PORTB, port << pin)
        level = (port if ddb else 1) << pin  # an output drives; otherwise the pull-up
        assert pads(dut) == ((port & 1) << pin, (ddb & 1) << pin, b, level)
        await settled(dut)
        assert await read(dut, PINB) == level
    await store(dut, DDRB, 0)
    await store(dut, PUEB, 0)
    assert pads(dut) == (b, 0, 0, 0), "PUEB clear switches the pull-up off (DS p. 52)"
    # An outside driver is stronger than the pull-up.
    await store(dut, PUEB, b)
    dut.ext_oe.value = b
    await outside(dut, 0)
    assert dut.pin.value == 0 and await read(dut, PINB) == 0
    dut.ext_oe.value = 0
    await outside(dut, 0)
    assert await read(dut, PINB) == b


@cocotb.test()
@cocotb.parametrize(pin=list(PINS))
async def test_toggle(dut, pin):
    """Writing 1 to PINn toggles PORTn, whatever DDn is.

    SBI does it, CBI does nothing (DS p. 52).
    """
    b = bit(pin)
    await start(dut)
    for _ in range(2):
        await store(dut, PINB, 0xFF, mask=b)  # SBI PINB, n
        assert await read(dut, PORTB) == b and dut.pb_out.value == b
        await store(dut, PINB, 0x00, mask=b)  # CBI PINB, n
        assert await read(dut, PORTB) == b
        await store(dut, PINB, 0xFF, mask=b)
        assert await read(dut, PORTB) == 0
    await store(dut, PINB, 0xF ^ b)  # a whole byte: its ones toggle, its zeros do not
    assert await read(dut, PORTB) == 0xF ^ b
    await store(dut, DDRB, 0xF)  # the same on outputs
    await store(dut, PINB, 0xFF, mask=b)
    assert await read(dut, PORTB) == 0xF and dut.pin.value == 0xF
    assert await read(dut, PINB) == 0xF ^ b, "a write to PINB does not write the pin register"
    await store(dut, DDRB, 0)


@cocotb.test()
@cocotb.parametrize(pin=list(PINS), bbmb=[0, 1])
async def test_break_before_make(dut, pin, bbmb):
    """With BBMB set, a pin that becomes an output is tri-stated for one clock first
    (DS pp. 52-53).

    An output that stays one, and an output that becomes an input, change at once.
    """
    b = bit(pin)
    waits = 0 if bbmb else b
    await start(dut)
    await store(dut, PORTB, b)
    await store(dut, PORTCR, 0xFF if bbmb else 0)
    assert await read(dut, PORTCR) == (0x02 if bbmb else 0), "BBMB is the only bit"
    await store(dut, DDRB, b)
    assert await read(dut, DDRB) == b
    assert dut.pb_oe.value == waits, "the clock after DDRB was written"
    assert dut.pin.value == waits, "tri-state in that clock, and nothing else on the pin"
    await settled(dut)
    assert dut.pb_oe.value == b and dut.pin.value == b, "one clock later"
    await store(dut, DDRB, b)  # still an output: no second tri-state clock
    assert dut.pb_oe.value == b
    await store(dut, DDRB, 0)  # output to input: no tri-state clock before it
    assert dut.pb_oe.value == 0
    await store(dut, DDRB, b)
    assert dut.pb_oe.value == waits


@cocotb.test()
async def test_the_data_sheet_example(dut):
    """The example of DS p. 55: PB0 high, PB1 low, PB2 and PB3 inputs with a pull-up on PB2.

    After a nop, PINB is 0101.
    """
    await start(dut)
    await store(dut, PUEB, bit(2))
    await store(dut, PORTB, bit(0))
    await store(dut, DDRB, bit(1) | bit(0))
    await settled(dut)  # the nop
    assert await read(dut, PINB) == 0b0101
    assert pads(dut) == (0b0001, 0b0011, 0b0100, 0b0101)


@cocotb.test()
@cocotb.parametrize(after=[0.1, 0.4, 0.6, 0.9])
async def test_synchroniser(dut, after):
    """A change on a pin reaches PINB after half a clock to one and a half (DS p. 53).

    `after` is the change's place in the clock, as a fraction. The latch is open while
    the clock is high and closes at its falling edge; the flip-flop takes the latch at
    the next rising edge. So a change in the first half of a clock is in PINB at its
    end, and one in the second half at the end of the next clock.
    """
    await start(dut)
    dut.ext_oe.value = 0xF
    await outside(dut, 0x0)
    await Timer(after * PERIOD, unit="ns")
    dut.ext.value = 0xF
    await settled(dut)
    first = await read(dut, PINB)
    await settled(dut)
    assert first == (0xF if after < 0.5 else 0x0), f"at the next rising edge, {after=}"
    assert await read(dut, PINB) == 0xF, "at the one after"


@cocotb.test()
async def test_reset_without_a_clock(dut):
    """Reset tri-states the pins and takes the pull-ups away with no clock running (DS pp. 52, 54).

    The rest of the registers are clear once the clock has run.
    """
    clock = await start(dut)
    dut.ext_oe.value = 0xF
    await outside(dut, 0xF)
    for address, byte in ((PCMSK, 0xF), (PCICR, 1), (EIMSK, 1), (EICRA, CHANGE)):
        await store(dut, address, byte)
    await outside(dut, 0x0)  # a change on every pin: both flags
    assert dut.irq.value == INT0 | PCINT
    for address, byte in ((DDRB, 0xF), (PORTB, 0xF), (PUEB, 0xF), (PORTCR, 0xFF)):
        await store(dut, address, byte)
    assert pads(dut) == (0xF, 0xF, 0xF, 0xF)
    clock.stop()
    dut.rst_n.value = 0
    await Timer(1, unit="ns")
    assert pads(dut) == (0, 0, 0, 0), "no clock has run"
    assert [await read(dut, a) for a in (DDRB, PORTB, PUEB)] == [0, 0, 0]
    await release(dut)
    await settled(dut)
    assert [await read(dut, a) for a in ADDRESSES] == [0] * len(ADDRESSES)
    assert dut.irq.value == 0 and pads(dut) == (0, 0, 0, 0)


@cocotb.test()
async def test_reserved_bits_and_addresses(dut):
    """Only the bits of the register summary exist: the rest read 0, and writing them changes
    nothing (DS p. 157).
    The reserved addresses next to the port's own are not the port's.
    """
    await start(dut)
    for address in (DDRB, PORTB, PUEB, PCMSK):
        await store(dut, address, 0xFF)
        assert await read(dut, address) == 0x0F, f"{address:#04x}"
    await store(dut, PORTCR, 0xFF)
    await store(dut, EICRA, 0xFF)
    await store(dut, EIMSK, 0xFF)
    await store(dut, PCICR, 0xFF)
    assert [await read(dut, a) for a in (PORTCR, EICRA, EIMSK, PCICR)] == [0x02, 0x03, 1, 1]
    assert await read(dut, PINB) == 0x0F, (
        "the pins are pulled up, and bits 7:4 of PINB are not there"
    )
    await store(dut, EIMSK, 0x00, mask=0xF0)  # CBI on bits that do not exist
    await store(dut, EICRA, 0x00, mask=0xFC)
    await store(dut, PORTCR, 0x00, mask=0xFD)
    for address in (0x04, 0x0B, 0x0D, 0x0F, 0x16, 0x3C):
        await store(dut, address, 0xFF)
    # PCIF0 is clear: PCMSK was written while the pins were high, and that is no change
    # (test_mask_on_a_high_pin).
    expected = [0xF, 0xF, 0xF, 0xF, 0x02, 0xF, 0, 1, 1, 0, 0x03]
    assert [await read(dut, a) for a in ADDRESSES] == expected


# ---- INT0 ----


@cocotb.test()
@cocotb.parametrize(isc=[CHANGE, FALLING, RISING], edge=["falling", "rising"])
async def test_int0_edges(dut, isc, edge):
    """Each edge mode sets INTF0 for the edges it asks for and only those (DS pp. 47-48).

    The flag is set whether or not INT0 is enabled: EIMSK lets the request through
    and does not gate the flag.
    """
    asked = isc == CHANGE or isc == (FALLING if edge == "falling" else RISING)
    await start(dut)
    await store(dut, EICRA, isc | 0xFC)
    assert await read(dut, EICRA) == isc, "ISC01:ISC00 are the only bits"
    dut.ext_oe.value = INT0_PIN
    await outside(dut, INT0_PIN if edge == "falling" else 0x0)  # the level before
    await store(dut, EIFR, 1)  # the edge that put it there is not the one under test
    assert await read(dut, EIFR) == 0 and dut.irq.value == 0
    await outside(dut, 0x0 if edge == "falling" else INT0_PIN)
    assert [await read(dut, EIFR) for _ in range(3)] == [int(asked)] * 3, f"a {edge} edge"
    assert dut.irq.value == 0, "INT0 is masked"
    await store(dut, EIMSK, 0xFF)
    assert await read(dut, EIMSK) == 1
    assert dut.irq.value == (INT0 if asked else 0)


@cocotb.test()
async def test_int0_level(dut):
    """With ISC01:ISC00 = 00 the request is the low level of the pin itself, for as long as
    it lasts, and INTF0 stays 0 (DS pp. 46, 48). The level needs no clock to be seen.
    """
    await start(dut)
    await store(dut, EICRA, LEVEL | 0xFC)
    await store(dut, EIMSK, 1)
    dut.ext_oe.value = INT0_PIN
    await outside(dut, INT0_PIN)
    assert dut.irq.value == 0
    dut.ext.value = 0
    await Timer(1, unit="ns")
    assert dut.irq.value == INT0, "the level is seen before any clock (DS p. 46)"
    assert await read(dut, EIFR) == 0
    await seen(dut)
    assert dut.irq.value == INT0 and await read(dut, EIFR) == 0
    dut.irq_ack.value = INT0  # served: there is no flag to clear, and the level stays
    await settled(dut)
    dut.irq_ack.value = 0
    await settled(dut)
    assert dut.irq.value == INT0, "served again after the return (DS p. 46)"
    await store(dut, EIMSK, 0)
    assert dut.irq.value == 0
    await store(dut, EIMSK, 1)
    assert dut.irq.value == INT0
    await outside(dut, INT0_PIN)
    assert dut.irq.value == 0 and await read(dut, EIFR) == 0, "no edge sets a flag in level mode"


@cocotb.test()
async def test_switch_to_level_mode(dut):
    """A flag set in an edge mode does not survive a change to the level mode: INTF0 is constantly
    zero there (DS p. 48), and the request follows the pin.
    """
    await start(dut)
    await store(dut, EICRA, CHANGE)
    dut.ext_oe.value = INT0_PIN
    await outside(dut, INT0_PIN)
    assert await read(dut, EIFR) == 1
    await store(dut, EICRA, LEVEL)
    assert await read(dut, EIFR) == 0, "from the clock the mode is chosen"
    await store(dut, EIMSK, 1)
    assert dut.irq.value == 0, "the pin is high"
    await outside(dut, 0x0)
    assert dut.irq.value == INT0 and await read(dut, EIFR) == 0
    await store(dut, EICRA, CHANGE)  # the pin has not moved: the old flag has not come back
    assert await read(dut, EIFR) == 0 and dut.irq.value == 0
    await settled(dut)
    assert await read(dut, EIFR) == 0 and dut.irq.value == 0


@cocotb.test()
@cocotb.parametrize(how=["served", "a byte with a one", "SBI", "CBI", "a byte with a zero"])
async def test_int0_clear(dut, how):
    """INTF0 is cleared when the interrupt is served, or by writing 1 to it.

    Writing 0, as CBI does, leaves it (DS p. 48).
    """
    clears = how not in ("CBI", "a byte with a zero")
    await start(dut)
    await store(dut, EICRA, CHANGE)
    await store(dut, EIMSK, 1)
    dut.ext_oe.value = INT0_PIN
    await outside(dut, INT0_PIN)
    await outside(dut, 0x0)
    assert await read(dut, EIFR) == 1 and dut.irq.value == INT0
    if how == "served":
        dut.irq_ack.value = INT0
        await settled(dut)
        dut.irq_ack.value = 0
        await settled(dut)
    elif how == "SBI":
        await store(dut, EIFR, 0xFF, mask=1)
    elif how == "CBI":
        await store(dut, EIFR, 0x00, mask=1)
    else:
        await store(dut, EIFR, int(how.endswith("one")))
    assert await read(dut, EIFR) == int(not clears), how
    assert dut.irq.value == (0 if clears else INT0), how
    assert (await read(dut, EIMSK), await read(dut, EICRA)) == (1, CHANGE), (
        "the neighbours are left alone"
    )


@cocotb.test()
async def test_edge_with_the_acknowledge(dut):
    """An edge that comes in the clock of the acknowledge is a new request: the flag stays set."""
    await start(dut)
    await store(dut, EICRA, CHANGE)
    await store(dut, EIMSK, 1)
    dut.ext_oe.value = INT0_PIN
    await outside(dut, INT0_PIN)
    await outside(dut, 0x0)
    assert await read(dut, EIFR) == 1
    await settled(dut)
    dut.ext.value = INT0_PIN  # the logic sees this edge two edges on
    await settled(dut)
    dut.irq_ack.value = INT0  # in that clock
    await settled(dut)
    dut.irq_ack.value = 0
    assert await read(dut, EIFR) == 1 and dut.irq.value == INT0


@cocotb.test()
async def test_int0_from_an_output(dut):
    """The logic watches the pin, so a pin that is an output asks for INT0 too: a software
    interrupt (DS p. 46).
    """
    await start(dut)
    await store(dut, EICRA, FALLING)
    await store(dut, EIMSK, 1)
    await store(dut, DDRB, INT0_PIN)  # drives 0 since reset: no edge
    await seen(dut)
    await store(dut, PORTB, INT0_PIN)  # rising: not asked for in this mode
    await seen(dut)
    assert await read(dut, EIFR) == 0
    await store(dut, PORTB, 0)
    await seen(dut)
    assert await read(dut, EIFR) == 1 and dut.irq.value == INT0


@cocotb.test()
@cocotb.parametrize(after=[0.0, 0.2, 0.4, 0.7])
async def test_pulse_longer_than_a_clock(dut, after):
    """The pin is sampled before edges are found, so a pulse longer than a clock is seen
    wherever it starts (DS pp. 47-48).
    """
    await start(dut)
    await store(dut, EICRA, RISING)
    dut.ext_oe.value = INT0_PIN
    await outside(dut, 0x0)
    if after:
        await Timer(after * PERIOD, unit="ns")
    dut.ext.value = INT0_PIN
    await Timer(1.2 * PERIOD, unit="ns")
    dut.ext.value = 0
    await seen(dut)
    assert await read(dut, EIFR) == 1, after


@cocotb.test()
async def test_pulse_no_falling_edge_sees(dut):
    """A pulse that no falling edge of the clock sees is not seen at all.

    The data sheet does not promise it
    (DS p. 47); this is what the latch of p. 53 gives.
    """
    await start(dut)
    await store(dut, EICRA, RISING)
    dut.ext_oe.value = INT0_PIN
    await outside(dut, 0x0)
    await Timer(0.6 * PERIOD, unit="ns")
    dut.ext.value = INT0_PIN  # high from 0.6 to 0.9 of the clock, while the latch is closed
    await Timer(0.3 * PERIOD, unit="ns")
    dut.ext.value = 0
    await seen(dut)
    assert await read(dut, EIFR) == 0


# ---- the pin change interrupt ----


@cocotb.test()
@cocotb.parametrize(pin=list(PINS), edge=["falling", "rising"])
async def test_pin_change(dut, pin, edge):
    """A change on PBn sets PCIF0 when PCINTn is in PCMSK, and PCIE0 lets the request through
    (DS pp. 46, 49).
    """
    b = bit(pin)
    await start(dut)
    dut.ext_oe.value = 0xF
    await outside(dut, 0x0)
    await store(dut, PCMSK, 0xFF)
    await store(dut, PCICR, 1)
    assert (await read(dut, PCMSK), await read(dut, PCICR)) == (0xF, 1)
    if edge == "falling":
        await outside(dut, 0xF)
        await store(dut, PCIFR, 1)  # the rising edge is not this test's
    assert await read(dut, PCIFR) == 0
    await outside(dut, b if edge == "rising" else 0x0)
    assert await read(dut, PCIFR) == 1, f"a {edge} edge on PB{pin}"
    assert dut.irq.value == PCINT


@cocotb.test()
@cocotb.parametrize(pin=list(PINS))
async def test_pin_change_mask(dut, pin):
    """Only the pins in PCMSK count, and PCIE0 gates the request and not the flag
    (DS p. 49, Figure 10-1).
    """
    b = bit(pin)
    await start(dut)
    dut.ext_oe.value = 0xF
    await outside(dut, 0x0)
    await store(dut, PCMSK, 0xF ^ b)  # this pin is left out
    await store(dut, PCICR, 1)
    await outside(dut, b)
    assert await read(dut, PCIFR) == 0, "a change on a pin that is not in PCMSK"
    await outside(dut, 0x0)
    assert await read(dut, PCIFR) == 0
    await store(dut, PCMSK, 0xFF, mask=b)  # SBI PCMSK, n
    await outside(dut, b)
    assert await read(dut, PCIFR) == 1 and dut.irq.value == PCINT
    await store(dut, PCIFR, 1)
    await store(dut, PCICR, 0)
    await outside(dut, 0x0)
    assert await read(dut, PCIFR) == 1 and dut.irq.value == 0, "set, but not asked"
    await store(dut, PCICR, 1)
    assert dut.irq.value == PCINT


@cocotb.test()
@cocotb.parametrize(pin=list(PINS), how=["SBI", "a byte"])
async def test_mask_on_a_high_pin(dut, pin, how):
    """Setting PCINTn while PBn reads 1 sets no flag (Figure 10-1, DS p. 47): the change is
    found before PCMSK lets it through, and a steady pin has not changed.

    A change on the pin afterwards still counts.
    """
    b = bit(pin)
    await start(dut)
    dut.ext_oe.value = 0xF
    await outside(dut, b)
    assert await read(dut, PINB) == b and await read(dut, PCIFR) == 0
    if how == "SBI":
        await store(dut, PCMSK, 0xFF, mask=b)  # SBI PCMSK, n
    else:
        await store(dut, PCMSK, b)  # OUT PCMSK, Rr
    assert (await read(dut, PCMSK), await read(dut, PCIFR)) == (b, 0), "in the clock of the write"
    await seen(dut)
    assert await read(dut, PCIFR) == 0, "and in the clocks after"
    await outside(dut, 0)  # a change on a pin that is in PCMSK
    assert await read(dut, PCIFR) == 1


@cocotb.test()
@cocotb.parametrize(pin=list(PINS), how=["CBI", "a byte"])
async def test_mask_off_a_high_pin(dut, pin, how):
    """Clearing PCINTn while PBn reads 1 sets no flag either (Figure 10-1, DS p. 47), and
    the pin stops counting from that write.
    """
    b = bit(pin)
    await start(dut)
    dut.ext_oe.value = 0xF
    await outside(dut, 0)
    await store(dut, PCMSK, 0xFF, mask=b)  # SBI PCMSK, n while the pin reads 0
    await outside(dut, b)  # high, and counted
    assert await read(dut, PCIFR) == 1
    await store(dut, PCIFR, 1)
    assert (await read(dut, PINB), await read(dut, PCIFR)) == (b, 0)
    if how == "CBI":
        await store(dut, PCMSK, 0x00, mask=b)  # CBI PCMSK, n
    else:
        await store(dut, PCMSK, 0)  # OUT PCMSK, Rr with the bit clear
    assert (await read(dut, PCMSK), await read(dut, PCIFR)) == (0, 0), "in the clock of the write"
    await seen(dut)
    assert await read(dut, PCIFR) == 0, "and in the clocks after"
    await outside(dut, 0)  # not in PCMSK: the change does not count
    assert await read(dut, PCIFR) == 0


@cocotb.test()
async def test_pin_change_from_an_output(dut):
    """A pin that is an output counts too (DS p. 46)."""
    await start(dut)
    await store(dut, PCMSK, 0xF)
    await store(dut, PCICR, 1)
    await store(dut, DDRB, bit(0))  # drives 0 since reset: no change
    await seen(dut)
    assert await read(dut, PCIFR) == 0
    await store(dut, PORTB, bit(0))
    await seen(dut)
    assert await read(dut, PCIFR) == 1 and dut.irq.value == PCINT
    await store(dut, PCIFR, 1)
    await store(dut, PINB, 0xFF, mask=bit(0))  # the toggle of DS p. 52, from the program
    await seen(dut)
    assert await read(dut, PCIFR) == 1 and dut.pin.value == 0


@cocotb.test()
@cocotb.parametrize(how=["served", "a byte with a one", "SBI", "CBI", "a byte with a zero"])
async def test_pin_change_clear(dut, how):
    """PCIF0 is cleared when the interrupt is served, or by writing 1 to it. Writing 0 leaves
    it (DS p. 49).
    """
    clears = how not in ("CBI", "a byte with a zero")
    await start(dut)
    await store(dut, PCMSK, 0xF)
    dut.ext_oe.value = 0xF
    await outside(dut, 0x0)
    await outside(dut, 0xF)
    assert await read(dut, PCIFR) == 1
    if how == "served":
        dut.irq_ack.value = PCINT
        await settled(dut)
        dut.irq_ack.value = 0
        await settled(dut)
    elif how == "SBI":
        await store(dut, PCIFR, 0xFF, mask=1)
    elif how == "CBI":
        await store(dut, PCIFR, 0x00, mask=1)
    else:
        await store(dut, PCIFR, int(how.endswith("one")))
    assert await read(dut, PCIFR) == int(not clears), how
    assert (await read(dut, PCMSK), await read(dut, PCICR)) == (0xF, 0), (
        "the neighbours are left alone"
    )


@cocotb.test()
async def test_the_two_flags_are_separate(dut):
    """Each flag register and each acknowledge reaches its own flag only."""
    await start(dut)
    await store(dut, EICRA, CHANGE)
    await store(dut, EIMSK, 1)
    await store(dut, PCMSK, 0xF)
    await store(dut, PCICR, 1)
    dut.ext_oe.value = 0xF
    await outside(dut, 0xF)  # every pin rises: both flags
    assert dut.irq.value == INT0 | PCINT
    await store(dut, EIFR, 1)
    assert (await read(dut, EIFR), await read(dut, PCIFR), dut.irq.value) == (0, 1, PCINT)
    dut.irq_ack.value = PCINT
    await settled(dut)
    dut.irq_ack.value = 0
    await settled(dut)
    assert (await read(dut, EIFR), await read(dut, PCIFR), dut.irq.value) == (0, 0, 0)


# ---- the events for the ADC, and the digital input disable (#34) ----


@cocotb.test()
async def test_events(dut):
    """events is high for the one clock in which INTF0 or PCIF0 rises: bit 0 and bit 1. The
    ADC triggers on a flag's rising edge, so an event that finds its flag set already gives
    nothing, and a clear does not show."""

    async def move(value):
        """The outside puts `value` on the pins just after a rising edge; returns events two
        edges later, when the flags of the change have risen, and after that."""
        await settled(dut)
        dut.ext.value = value
        await settled(dut)
        await settled(dut)
        first = int(dut.events.value)
        await settled(dut)
        return first, int(dut.events.value)

    await start(dut)
    dut.ext_oe.value = 0xF
    await outside(dut, 0x0)
    await store(dut, PCMSK, 0xFF)
    await store(dut, EICRA, CHANGE)
    assert await move(0xF) == (0b11, 0) and await read(dut, EIFR) == 1
    assert await move(0x0) == (0, 0), "the flags are still set: no rising edge"
    await store(dut, EIFR, 1)
    await store(dut, PCIFR, 1)
    assert int(dut.events.value) == 0
    assert await move(INT0_PIN) == (0b11, 0), "PB2 rises: both flags"
    await store(dut, PCIFR, 1)
    assert await move(0x0) == (0b10, 0), "INTF0 is still set: only PCIF0 rises"
    await store(dut, EIFR, 1)
    assert await move(0xF) == (0b01, 0), "PCIF0 is still set: only INTF0 rises"
    await store(dut, EIFR, 1)
    await store(dut, PCIFR, 1)
    assert await move(0x0) == (0b11, 0), "both cleared: both rise again"


@cocotb.test()
async def test_digital_input_disable(dut):
    """A 1 in DIDR0 switches off the digital input buffer of that pin: the pin reads 0 in
    PINB, a change on it reaches no interrupt, and the level mode reads it low, while the
    other pins are as before (DS pp. 89-90)."""
    await start(dut)
    dut.ext_oe.value = 0xF
    await outside(dut, 0xF)
    await store(dut, PCMSK, 0xFF)
    await store(dut, EICRA, CHANGE)
    assert await read(dut, PINB) == 0xF
    dut.din_dis.value = 0b0101
    await seen(dut)
    assert await read(dut, PINB) == 0b1010 and int(dut.pin.value) == 0xF
    await store(dut, PCIFR, 1)
    await store(dut, EIFR, 1)
    await outside(dut, 0x0)
    assert await read(dut, PCIFR) == 1, "PB1 and PB3 still count"
    assert await read(dut, EIFR) == 0, "and PB2, whose buffer is off, does not"
    dut.din_dis.value = 0xF
    await seen(dut)
    await seen(dut)
    assert await read(dut, PINB) == 0
    await store(dut, PCIFR, 1)
    await store(dut, EIFR, 1)
    await outside(dut, 0xF)
    await outside(dut, 0x0)
    assert await read(dut, PCIFR) == 0 and await read(dut, EIFR) == 0, "nothing reaches the port"
    await outside(dut, 0xF)
    dut.din_dis.value = 0b0100
    await seen(dut)
    assert await read(dut, PINB) == 0b1011
    await store(dut, EICRA, LEVEL)
    await store(dut, EIMSK, 1)
    await outside(dut, 0xF)
    assert dut.irq.value == INT0, "PB2 is high, but with its buffer off the level reads low"
    dut.din_dis.value = 0
    await Timer(1, unit="ns")
    assert dut.irq.value == 0, "the level needs no clock (DS p. 46)"
    await seen(dut)
    assert await read(dut, PINB) == 0xF

@cocotb.test()
async def test_digital_input_disable_asleep(dut):
    """With the I/O clock stopped, a pin whose buffer is off wakes nothing, although its
    pad differs from the 0 the port last saw."""
    await start(dut)
    dut.ext_oe.value = 0xF
    await outside(dut, 0xF)
    dut.din_dis.value = 0xF
    await seen(dut)
    await seen(dut)
    await store(dut, PCMSK, 0xFF)
    await store(dut, PCIFR, 1)
    dut.sleep.value = 1
    await Timer(1, unit="ns")
    await outside(dut, 0x0)
    await outside(dut, 0xF)
    dut.sleep.value = 0
    assert await read(dut, PCIFR) == 0
