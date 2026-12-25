"""The programming port, the memory switch and the core, through the pins.

"DS" is DS40002060A, chapter 15 and 16; "DR" is a record in spec/decision-records/.
programmer.py drives PB0, PB1 and PB3 as a programmer does. tb_tpi.v puts the core
on the system clock `clk`, which a test may stop, and the port on TPICLK.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer

from isa import asm
from programmer import (
    CHIP_ERASE, CODE, KEY, NO_OPERATION, NVMCSR, NVMCMD, PERIOD, SECTION_ERASE, SIN, SKEY, SLDCS, SLD,
    SOUT, SST, SSTCS, SST_PI, TPIIR, TPIPCR, TPISR, WORDS, WORD_WRITE, Programmer, frame, sio,
)

SIGNATURE = (0x5A, 0xA5, 0xC3)  # the parameter of tb_tpi.v, in address order from 0x3FC0
GUARD = (128, 64, 32, 16, 8, 4, 2, 0)  # Table 15-13


def idle(guard, fixed=3):
    """Idle bit times before a reply, from the frame's last stop bit: the guard time and two bits
    (DS p. 108), but no fewer than the port needs, 3 bits, or 5 for the program memory (K30)."""
    return max(guard + 2, fixed)



async def power(dut, period=None, phase=0):
    """Power up with RESET high. Starts the system clock of `period` ns, or leaves it stopped.
    `phase` is how far into its period the part is when the test goes on."""
    dut.ext.value = 0b1010
    dut.ext_oe.value = 0b1010
    p = Programmer(dut)
    dut.por_n.value = 0
    await Timer(10, unit="ns")  # power comes up with the reset asserted
    dut.por_n.value = 1
    await Timer(1, unit="ns")
    if period is not None:
        clock = Clock(dut.clk, period, unit="ns")
        clock.start()
        if phase:
            await Timer(phase * period / 4, unit="ns")
        return p, clock
    return p, None


async def power_cycle(dut, clock):
    """A power-on reset: it clears what only a power cycle clears."""
    dut.por_n.value = 0
    if clock is not None:
        await FallingEdge(dut.clk)
    await Timer(PERIOD, unit="ns")
    dut.por_n.value = 1


def wrong(byte):
    """The parity bit that is not the one the frame wants."""
    return 1 - frame(byte)[9]


def words(dut):
    """The 256 words of the program store, or None for one that was never written: SRAM starts
    at random."""
    return [int(w.value) if w.value.is_resolvable else None for w in dut.u_prog.mem]


async def watch(dut, sys_half, tpi_half):
    """What DR-0007 promises about the memory port, checked on every edge.

    The memory clock changes only while the enable is high; an edge with the enable
    low is a whole pulse of the clock that was selected; and nothing is written
    outside a session. Returns a dictionary that gets "error" if a promise is broken.
    """
    state = {"error": None, "edges": 0}

    async def edges():
        last = {}
        while True:
            await RisingEdge(dut.sram_clk)
            now = cocotb.utils.get_sim_time("ns")
            if dut.sram_cen.value == 0:
                state["edges"] += 1
                half = tpi_half if dut.loader.value else sys_half
                if "fall" in last and now - last["fall"] < half - 1:
                    state["error"] = f"a low pulse of {now - last['fall']:.1f} ns ended with the enable low"
                if dut.sram_gwen.value == 0 and dut.session.value == 0:
                    state["error"] = "a write outside a session"
            last["rise"] = now
            await FallingEdge(dut.sram_clk)
            now = cocotb.utils.get_sim_time("ns")
            if dut.sram_cen.value == 0:
                half = tpi_half if dut.loader.value else sys_half
                if "rise" in last and now - last["rise"] < half - 1:
                    state["error"] = f"a high pulse of {now - last['rise']:.1f} ns ended with the enable low"
            last["fall"] = now

    async def switches():
        while True:
            await FallingEdge(dut.loader)
            await Timer(1, unit="ns")
            if dut.sram_cen.value == 0:
                state["error"] = "the memory clock changed while the enable was low"
            await RisingEdge(dut.loader)
            await Timer(1, unit="ns")
            if dut.sram_cen.value == 0:
                state["error"] = "the memory clock changed while the enable was low"

    for task in (edges, switches):
        cocotb.start_soon(_guard(task(), state))
    return state


async def _guard(coroutine, state):
    try:
        await coroutine
    except AssertionError as error:  # a promise was broken: keep it for the test
        state["error"] = str(error)


BLINK = [  # PB0 as an output, then toggle it for ever: a one written to PINB toggles the pin
    asm("LDI", d=16, K=0x01), asm("OUT", A=0x01, r=16), asm("LDI", d=17, K=0x01),
    asm("OUT", A=0x00, r=16), asm("RJMP", k=-2),
]


async def run_trace(dut, p, clock, period, count=12):
    """Release RESET, make sure the system clock runs, and return (the trace, what PB0 drove).

    The core is held for four system clocks after the session ends; the fifth executes 0x000.
    """
    await p.release()
    if clock is None:
        clock = Clock(dut.clk, period, unit="ns")
        clock.start()
    pcs, levels = [], []
    await RisingEdge(dut.clk)
    for n in range(1, 4 + count + 2):
        await FallingEdge(dut.clk)
        assert dut.run_n.value == (n >= 4), f"run_n in system clock {n} after the session"
        if dut.trace_valid.value:
            pcs.append(int(dut.trace_pc.value))
        levels.append(int(dut.pin.value) & 1)
    return pcs, levels


# ---- enabling ----


@cocotb.test()
async def test_enable_and_key(dut):
    """RESET low and sixteen clocks enable the port; two BREAKs put it in its default state (DS pp. 105, 109).
    TPIIR reads 0x80. Nothing can be written until the eight bytes of the key have come
    (DS pp. 112, 121), and writing a zero to NVMEN disables programming again."""
    p, _ = await power(dut)
    assert dut.session.value == 0 and dut.run_n.value == 0, "nothing is loaded, so the core is held"

    p.pin(3, 0)  # RESET low, and the clock runs at once: the TPI is not enabled yet
    await p.apply()
    assert dut.session.value == 1 and dut.run_n.value == 0
    await p.clock(4)
    await p.send(0xF0)  # SLDCS TPIIR: the data sheet promises nothing this early (DS p. 105)
    await p.receive(wait=20)
    p.pin(3, 1)
    await p.apply()
    assert dut.session.value == 0

    await p.begin(key=False)
    assert await p.css(TPIIR) == 0x80, "the identification code (DS Table 15-12)"
    assert await p.css(TPISR) == 0, "NVMEN is clear until the key comes"
    assert p.idle_bits == idle(128), "the default guard time is 128 bits"

    # Without the key: no command, no write.
    await p.io_write(NVMCMD, WORD_WRITE)
    assert await p.io_read(NVMCMD) == 0
    await p.store(CODE, 0x5A, 0xA5)
    assert words(dut)[0] is None, "the program memory was not touched"

    # A wrong key, wrong in its last byte, does not enable programming.
    await p.send(0xE0, *KEY[:7], 0x13)
    assert await p.css(TPISR) == 0
    # The byte 0x00 has its stop bits high: it is data, not a BREAK.
    await p.css_write(TPIPCR, 0)
    assert await p.css(TPIPCR) == 0, "the data byte 0x00 reaches the register"
    # The key, least significant byte first.
    await p.enable()
    assert await p.css(TPISR) == 2, "NVMEN (DS p. 114)"
    await p.io_write(NVMCMD, WORD_WRITE)
    assert await p.io_read(NVMCMD) == WORD_WRITE

    await p.css_write(TPISR, 0)
    assert await p.css(TPISR) == 0, "a zero disables NVM programming"
    await p.io_write(NVMCMD, NO_OPERATION)
    assert await p.io_read(NVMCMD) == WORD_WRITE, "and the command register is closed again"
    await p.css_write(TPISR, 2)
    assert await p.css(TPISR) == 0, "a one does not enable it: only the key does"
    await p.release()
    assert dut.session.value == 0, "the TPI is disabled when RESET is released (DS p. 106)"


@cocotb.test()
@cocotb.parametrize(gt=list(range(8)))
async def test_guard_time(dut, gt):
    """GT2:0 sets the idle time before a reply: the guard time of Table 15-13 and two bits
    (DS p. 108), and three bit times where that is only two."""
    p, _ = await power(dut)
    await p.begin(key=False, guard=None)
    await p.css_write(TPIPCR, gt)
    assert await p.css(TPIPCR) == gt
    assert await p.css(TPIIR) == 0x80
    assert p.idle_bits == idle(GUARD[gt]), f"guard time {gt}"
    dut.u_prog.mem[0].value = 0x0000_005A
    await p.point(CODE)
    assert await p.ask(SLD) == 0x5A
    assert p.idle_bits == idle(GUARD[gt], 5), f"guard time {gt}, the program memory"


# ---- the instructions ----


@cocotb.test()
async def test_instructions(dut):
    """Every instruction of Table 15-1 on a part with the key given: through the Pointer Register
    and directly, to the program memory, to I/O space and to the Control and Status Space."""
    p, _ = await power(dut)
    await p.begin()

    # SSTPR, byte by byte, and SLD: a byte of the program memory, which is unknown until written.
    await p.point(0x4001)
    await p.send(SLD)  # without post-increment; the reply is unknown bits, so it is not decoded
    await p.clock(160)
    await p.command(WORD_WRITE)
    dut.u_prog.mem[1].value = 0
    # SST with and without post-increment; the high byte of a word starts the write (DS p. 120).
    await p.point(CODE + 4)
    await p.send(SST, 0x56, SST, 0x34)  # the low byte twice: nothing is written, the last one waits
    assert words(dut)[1] == 0, "two low bytes write nothing"
    await p.point(CODE + 5)
    await p.send(SST, 0x12)
    assert words(dut)[1] & 0xFFFF == 0x1234, "the high byte writes the word"
    await p.point(CODE + 6)
    await p.send(SST_PI, 0x78, SST_PI, 0x56)  # post-increment: both bytes in a row
    assert words(dut)[1] == 0x5678_1234
    # SLD and SLD+ read the low byte, then the high one.
    assert await p.load(CODE + 4, 4) == [0x34, 0x12, 0x78, 0x56]
    assert p.idle_bits == idle(GUARD[0], 5), "the program memory, with the default guard time"
    await p.point(CODE + 5)
    assert [await p.ask(0x20), await p.ask(0x20)] == [0x12, 0x12], "SLD stays"

    # The rest of the data space: the lock bits, the signature, I/O space, and nothing.
    assert await p.load(0x3F00, 2) == [0xFF, 0xFF], "lock bits read unlocked (DR-0004)"
    assert await p.load(0x3FC0, 4) == [*SIGNATURE, 0x00]
    assert await p.load(0x3F40, 2) == [0xFF, 0x00] and await p.load(0x3F80, 1) == [0xFF]
    await p.io_write(NVMCMD, SECTION_ERASE)
    assert await p.load(NVMCMD, 2) == [SECTION_ERASE, 0], "I/O space through the Pointer Register"
    assert await p.load(0x0060, 1) == [0] and await p.load(0x4400, 1) == [0], "reserved reads 0"

    # SIN and SOUT with the six address bits around the fixed one (DS Table 15-5, 15-6).
    for a in (0x00, 0x0F, 0x10, 0x2F, 0x30, 0x3F):
        assert sio(a) & 0x0F == a & 0x0F and sio(a) >> 5 == a >> 4
    assert await p.io_read(0x32) == 0, "NVMBSY is clear"
    await p.io_write(0x00, 0xFF)
    assert await p.io_read(0x00) == 0, "a session reaches no I/O register but the two of the controller"
    assert int(dut.u_port_b.ddr.value) == 0

    # SSTCS and SLDCS, the Control and Status Space (DS Table 15-11).
    await p.css_write(TPIPCR, 5)
    assert await p.css(TPIPCR) == 5 and p.idle_bits == idle(4)
    for a in (0x01, 0x03, 0x04, 0x08, 0x0E):
        assert await p.css(a) == 0, "reserved reads 0"
        await p.css_write(a, 0xFF)
    await p.css_write(TPIIR, 0x00)
    assert await p.css(TPIIR) == 0x80, "TPIIR is read only"


@cocotb.test()
async def test_the_reply_on_the_pin(dut):
    """The port drives a zero for the whole bit, and a one only for the first bit after a zero;
    then it releases the pin to its pull-up (DS p. 108). So the line still shows the frame, and
    a one that follows a one can be pulled low by the programmer: that is the collision test."""
    p, _ = await power(dut)
    await p.begin(guard=0)
    driven, released = 1, 0

    # TPIIR is 0x80: the start bit and seven zeros are driven, then the one, then nothing.
    await p.send_frame(frame(SLDCS | TPIIR))
    assert await p.receive() == 0x80
    assert p.oe_samples[-12:] == [driven] * 9 + [released] * 3

    # Through NVMCMD: all zeros, and 0x3F, whose ones come in runs of one and six.
    for value, enable in ((0x00, [driven] * 11 + [released]),
                          (0x3F, [driven, driven] + [released] * 5 + [driven] * 4 + [released])):
        await p.io_write(NVMCMD, value)
        assert await p.io_read(NVMCMD) == value
        assert p.oe_samples[-12:] == enable, f"the output enable for a reply of {value:#04x}"


# ---- errors ----


async def expect_error_then_break(p, dut, then):
    """After an exception the port is in its error state: nothing is answered or written until a BREAK."""
    assert await then() is None, "no reply from the error state"
    await p.io_write(NVMCMD, WORD_WRITE)
    assert await p.css(TPISR) == 2, "the key survives an error (DR-0007)"
    assert int(dut.u_tpi.nvmcmd.value) == NO_OPERATION, "nothing was written"
    await p.break_()
    assert await p.css(TPIIR) == 0x80, "one BREAK is the way back (DS p. 109)"
    await p.break_()
    await p.break_()
    assert await p.css(TPIIR) == 0x80, "BREAKs in the default state change nothing"


@cocotb.test()
async def test_parity_and_frame_errors(dut):
    """A wrong parity bit, or a stop bit that is low, aborts the message (DS pp. 107, 109)."""
    p, _ = await power(dut)
    await p.begin()

    await p.send_frame(frame(SOUT | sio(NVMCMD)))
    await p.send_frame(frame(WORD_WRITE, parity=wrong(WORD_WRITE)))
    await p.receive(wait=40)
    assert int(dut.u_tpi.nvmcmd.value) == NO_OPERATION, "a byte with the wrong parity is dropped"
    await p.send(SIN | sio(NVMCMD))  # the error state: not even this is answered
    assert await p.receive(wait=40) is None
    await p.break_()
    assert await p.io_read(NVMCMD) == 0

    # A frame whose second stop bit is low.
    await p.send_frame(frame(SOUT | sio(NVMCMD), stops=(1, 0)))
    await p.send_frame(frame(WORD_WRITE))
    assert int(dut.u_tpi.nvmcmd.value) == NO_OPERATION, "a frame error aborts the message"
    await p.break_()
    await p.io_write(NVMCMD, WORD_WRITE)
    assert await p.io_read(NVMCMD) == WORD_WRITE

    # The instruction byte with a frame error, and an operand with the wrong parity.
    await p.send_frame(frame(SOUT | sio(NVMCMD), stops=(0, 0)))
    await p.send_frame(frame(CHIP_ERASE))
    await p.break_()
    assert int(dut.u_tpi.nvmcmd.value) == WORD_WRITE
    await p.send_frame(frame(SOUT | sio(NVMCMD)))
    await p.send_frame(frame(SECTION_ERASE, parity=wrong(SECTION_ERASE)))
    await p.break_()
    assert int(dut.u_tpi.nvmcmd.value) == WORD_WRITE, "the operand was dropped, the instruction with it"

    # A data byte for the program memory, with a wrong parity or stop bit, or a BREAK
    # in its place: the operand never reaches the memory.
    dut.u_prog.mem[0].value = 0x1111_2222
    for bad in (frame(0x55, parity=wrong(0x55)), frame(0x55, stops=(1, 0)), [0] * 12):
        await p.point(CODE)
        await p.send(SST, 0x44)
        await p.point(CODE + 1)
        await p.send_frame(frame(SST))
        await p.send_frame(bad)
        await p.clock(2)
        assert words(dut)[0] == 0x1111_2222, f"nothing is written for {bad}"
        await p.break_()

    # A key byte with a wrong parity bit does not enable programming.
    await p.css_write(TPISR, 0)
    await p.send(SKEY, *KEY[:7])
    await p.send_frame(frame(KEY[7], parity=wrong(KEY[7])))
    await p.break_()
    assert await p.css(TPISR) == 0, "the key with a bad byte is not the key"


@cocotb.test()
async def test_break_resynchronises(dut):
    """A BREAK ends any message, and leaves the port in its default state (DS p. 109). Two BREAKs
    always get it there: the first ends what was going on, the second finds it idle."""
    p, _ = await power(dut)
    await p.begin(key=False)
    assert await p.css(TPISR) == 0

    # Half a key, a BREAK, and the next byte is an instruction again.
    await p.send(0xE0, *KEY[:3])
    await p.break_()
    assert await p.css(TPISR) == 0, "the key did not finish"
    assert await p.css(TPIIR) == 0x80, "and the parser is back at an instruction"
    # Half a write message: the instruction without its operand.
    await p.send_frame(frame(SSTCS | TPIPCR))
    await p.break_()
    assert await p.css(TPIPCR) == 0, "the operand never came"
    await p.enable()
    assert await p.css(TPISR) == 2, "the whole key still works"
    # BREAKs can be longer than twelve bits, and come in a row.
    await p.send_frame([0] * 20)
    await p.break_()
    assert await p.css(TPIIR) == 0x80
    # An instruction the port does not have puts it in the error state.
    await p.send(0x00)
    assert await p.receive(wait=40) is None
    await p.break_()
    assert await p.css(TPIIR) == 0x80


@cocotb.test()
async def test_collision(dut):
    """If the programmer pulls TPIDATA low while the port sends a one it has released, the port
    stops at once and goes to its error state (DS pp. 107-108)."""
    p, _ = await power(dut)
    await p.begin(key=False, guard=None)
    await p.css_write(TPIPCR, 7)

    # A reply of 0x80 (TPIIR): start, seven zeros, a one that follows a zero and is driven,
    # then a parity bit that is a one after a one: released.
    await p.send_frame(frame(SLDCS | TPIIR))
    # Wait for the start bit, then drive the line low at the second data bit, which is a one.
    seen = []
    for _ in range(40):
        if await p.sample() == 0:
            break
    seen.append(await p.sample())  # d0 = 0, driven
    seen.append(await p.sample())  # d1 = 0
    seen.append(await p.sample())  # d2 = 0
    seen.append(await p.sample())  # d3 = 0
    seen.append(await p.sample())  # d4 = 0
    seen.append(await p.sample())  # d5 = 0
    seen.append(await p.sample())  # d6 = 0
    seen.append(await p.sample())  # d7 = 1: driven, as it follows a zero
    # The parity bit is a one that follows a one: released. Drive it low.
    p.drive(0, True)
    p.pin(0, 0)
    await p.apply()
    await p.clock(2)
    assert dut.u_tpi.state.value == 4, "the access layer is in its error state"
    p.drive(0, False)
    await p.break_()
    assert await p.css(TPIIR) == 0x80


# ---- the memory controller ----


@cocotb.test()
async def test_chip_erase_runs_on_the_programmers_clock(dut):
    """CHIP_ERASE erases the program memory one word a clock of the programmer, and the lock
    bits, which were never locked. Configuration, signature and calibration do not change
    (DS p. 120). A clock that stops, stops the erase."""
    p, _ = await power(dut)
    dut.u_prog.mem[0].value = 0x0123_4567
    dut.u_prog.mem[255].value = 0x89AB_CDEF
    await p.begin()
    await p.command(WORD_WRITE)
    await p.point(0x3F40)
    await p.send(SST_PI, 0x00, SST_PI, 0x00)  # the configuration byte to 0xF8
    assert await p.load(0x3F40, 1) == [0xF8]

    await p.command(CHIP_ERASE)
    await p.point(CODE | 1)
    await p.send(SST, 0xFF)
    # The erase takes 256 clocks: it is still busy after one read.
    assert await p.io_read(NVMCSR) == 0x80, "NVMBSY is set while the erase runs"
    # Stop the clock: nothing more is erased.
    await Timer(20 * PERIOD, unit="ns")
    partial = words(dut)
    assert 0 < sum(w == 0xFFFF_FFFF for w in partial) < WORDS, "the erase stopped half way"
    busy = await p.poll()
    assert busy >= 1, "the rest of the erase takes more reads"
    assert words(dut) == [0xFFFF_FFFF] * WORDS, "erased words read 0xFF"
    assert await p.load(0x3F40, 1) == [0xF8], "the chip erase leaves the configuration byte (DS p. 120)"
    assert await p.load(0x3FC0, 1) == [SIGNATURE[0]]

    # The command register is blocked while the controller is busy (DS p. 119).
    await p.command(CHIP_ERASE)
    await p.point(CODE | 1)
    await p.send(SST, 0xFF)
    await p.io_write(NVMCMD, NO_OPERATION)
    assert await p.io_read(NVMCMD) == CHIP_ERASE, "NVMCMD keeps its value while busy"
    await p.io_write(NVMCSR, 0xFF)
    assert await p.io_read(NVMCSR) & 0x80, "NVMBSY cannot be written"
    await p.poll()
    assert await p.load(CODE, 2) == [0xFF, 0xFF]


@cocotb.test()
async def test_writes(dut):
    """Word writes to the code section, the configuration word and the calibration word, and
    what takes no write: the lock bits, the signature, and everything without the key."""
    p, _ = await power(dut)
    dut.u_prog.mem[7].value = 0x0123_4567
    await p.begin()
    await p.write_word(CODE + 28, 0xCD, 0xAB)  # word 7, low byte at 0x401C
    assert words(dut)[7] == 0x0123_ABCD, "the write replaces the low half of the word only"
    await p.write_word(CODE + 30, 0x21, 0x43)
    assert words(dut)[7] == 0x4321_ABCD
    await p.write_word(CODE + 28, 0x99, 0x88)  # without an erase in between (K17)
    assert words(dut)[7] == 0x4321_8899

    await p.command(WORD_WRITE)
    await p.point(0x3F40)
    await p.send(SST_PI, 0x00, SST_PI, 0x00)
    assert await p.load(0x3F40, 2) == [0xF8, 0x00] and dut.cfg_byte.value == 0xF8
    assert dut.cal_valid.value == 0 and dut.calibration.value == 0xFF
    await p.command(SECTION_ERASE)
    await p.point(0x3F41)
    await p.send(SST, 0xFF)
    assert await p.load(0x3F40, 1) == [0xFF] and dut.cfg_byte.value == 0xFF, "the configuration section erase"
    await p.write_word(0x3F80, 0x6B, 0x00)  # the calibration word, written like a configuration word (DR-0007)
    assert await p.load(0x3F80, 2) == [0x6B, 0x00] and dut.calibration.value == 0x6B and dut.cal_valid.value == 1
    await p.command(SECTION_ERASE)
    await p.point(0x3F41)
    await p.send(SST, 0xFF)
    assert dut.calibration.value == 0x6B, "erasing the configuration section leaves the calibration byte"

    # The lock bits and the signature take no write (DR-0004).
    await p.write_word(0x3F00, 0x00, 0x00)
    await p.write_word(0x3FC0, 0x00, 0x00)
    assert await p.load(0x3F00, 2) == [0xFF, 0xFF] and await p.load(0x3FC0, 3) == list(SIGNATURE)
    # A section erase of the signature does nothing, and one of the lock bits neither.
    await p.erase(SECTION_ERASE, 0x3FC0)
    await p.erase(SECTION_ERASE, 0x3F00)
    assert await p.load(0x3FC0, 3) == list(SIGNATURE)
    # NO_OPERATION: a byte to the program memory changes nothing.
    await p.command(NO_OPERATION)
    await p.point(CODE + 29)
    await p.send(SST, 0x00)
    assert words(dut)[7] == 0x4321_8899
    # With NVM programming disabled, nothing can be written at all.
    await p.css_write(TPISR, 0)
    await p.command(WORD_WRITE)  # no effect: the register is closed
    await p.point(CODE + 28)
    await p.send(SST_PI, 0x00, SST_PI, 0x00)
    assert words(dut)[7] == 0x4321_8899
    await p.enable()
    await p.erase(SECTION_ERASE)
    assert words(dut) == [0xFFFF_FFFF] * WORDS, "the section erase of the code section erases it all"


# ---- the load, and the run ----


@cocotb.test()
@cocotb.parametrize(
    period=[None, 66.6, 125, 250, 500, 1000],  # None: the system clock is stopped; 500: the same rate
    phase=[0, 1, 2],  # RESET goes low and high this many quarter periods into the system clock
)
async def test_load_and_run(dut, period, phase):
    """Load, read back and run a program through the pins (D10, D11; DR-0007).

    With the system clock stopped, at 2 MHz, and running at several rates and phases
    against the programmer's clock: RESET goes low at any point of the system clock,
    and the part comes out of the session and runs the program from 0x000.
    """
    sys_half = (period or 125) / 2  # a stopped clock is started at 125 ns for the run
    p, clock = await power(dut, period, phase)
    state = await watch(dut, sys_half, PERIOD / 2)

    # A program of the old session is running when RESET goes low: it is cut off at once.
    if clock is not None:
        dut.u_tpi.loaded.value = 1
        for _ in range(6):
            await FallingEdge(dut.clk)
        assert dut.run_n.value == 1
    await p.begin()
    assert dut.run_n.value == 0, "the core is held during the session"
    await p.erase(CHIP_ERASE)
    await p.program(BLINK)
    assert await p.load(CODE, 2 * len(BLINK)) == [b for w in BLINK for b in (w & 0xFF, w >> 8)]
    assert await p.load(CODE + 2 * len(BLINK), 2) == [0xFF, 0xFF]
    await p.css_write(TPISR, 0)
    if clock is not None:  # end the session at this phase of the system clock
        await FallingEdge(dut.clk)
        await Timer(phase * period / 4 + 2, unit="ns")

    pcs, levels = await run_trace(dut, p, clock, period or 125, count=18)
    assert pcs[:11] == [0, 1, 2, 3, 4, 3, 4, 3, 4, 3, 4], "the program from the reset vector"
    # OUT takes one clock and RJMP two, so PB0 changes every third clock.
    tail = levels[-9:]
    assert set(tail) == {0, 1} and all(a != b for a, b in zip(tail, tail[3:])), f"PB0 toggles: {levels}"
    assert dut.loader.value == 0 and dut.session.value == 0
    assert state["error"] is None, state["error"]
    assert state["edges"] > 4, "the monitor saw the memory clock"
    if clock is not None:
        clock.stop()


@cocotb.test()
async def test_reset_sources(dut):
    """D11: the program survives a reset from the RESET pin, which is a session with no
    message in it, and the core runs it again from 0x000. A power-on reset clears it: the
    core is held until the next load, and the configuration and calibration bytes are gone."""
    p, _ = await power(dut)
    await p.begin()
    await p.write_word(CODE, BLINK[0] & 0xFF, BLINK[0] >> 8)
    await p.write_word(CODE + 2, BLINK[1] & 0xFF, BLINK[1] >> 8)
    await p.write_word(0x3F40, 0x00, 0x00)
    await p.write_word(0x3F80, 0x6B, 0x00)
    await p.end()

    # A reset pulse longer than tRST, with nothing on the other pins (DS p. 127).
    p.pin(3, 0)
    await p.apply()
    await Timer(1000, unit="ns")
    assert dut.session.value == 1, "RESET low is a session, message or not"
    clock = Clock(dut.clk, 125, unit="ns")
    clock.start()
    await FallingEdge(dut.clk)
    pcs, _ = await run_trace(dut, p, clock, 125, count=4)
    assert pcs[:2] == [0, 1], "the same program, from the start"
    await p.begin(key=False)
    assert await p.load(CODE, 2) == [BLINK[0] & 0xFF, BLINK[0] >> 8], "the memory survived the reset"
    assert await p.load(0x3F40, 1) == [0xF8] and await p.load(0x3F80, 1) == [0x6B]
    await FallingEdge(dut.clk)
    pcs, _ = await run_trace(dut, p, clock, 125, count=4)
    assert pcs[:2] == [0, 1]

    await power_cycle(dut, clock)
    for _ in range(8):
        await FallingEdge(dut.clk)
    assert dut.run_n.value == 0, "nothing is loaded after power-on, so the core is held"
    assert dut.calibration.value == 0xFF and dut.cal_valid.value == 0 and dut.cfg_byte.value == 0xFF
    await p.begin(key=False)
    assert await p.load(0x3F40, 1) == [0xFF], "the configuration byte is cleared by power-on reset"
    await p.enable()
    await p.write_word(CODE, BLINK[0] & 0xFF, BLINK[0] >> 8)
    await p.write_word(CODE + 2, BLINK[1] & 0xFF, BLINK[1] >> 8)
    await p.css_write(TPISR, 0)
    await FallingEdge(dut.clk)
    pcs, _ = await run_trace(dut, p, clock, 125, count=4)
    assert pcs[:2] == [0, 1]
    clock.stop()


# ---- leaving the session ----


@cocotb.test()
async def test_exit_and_abort(dut):
    """RESET released in the middle of a message, while programming is still enabled; a
    session ended between the two bytes of a word, and RESET released in an erase (DR-0007)."""
    p, _ = await power(dut)
    dut.u_prog.mem[3].value = 0x1111_2222
    await p.begin()
    await p.command(WORD_WRITE)
    await p.point(CODE + 12)

    # In the middle of the data byte of an SST: no write, and the next session starts clean.
    await p.send_frame(frame(SST_PI)[:6])
    await p.release()
    await Timer(PERIOD, unit="ns")
    assert words(dut)[3] == 0x1111_2222, "a message cut off writes nothing"
    await p.begin()
    await p.command(WORD_WRITE)
    await p.point(CODE + 13)
    await p.send(SST, 0x55)  # the high byte alone: the low byte of the last session is gone
    assert words(dut)[3] == 0x1111_2222, "no low byte in this session, so no write"
    # Between the low byte and the high byte, with the session ended. It ends only with
    # NVM programming disabled: otherwise the port stays on and the low byte waits.
    await p.point(CODE + 12)
    await p.send(SST_PI, 0x77)
    await p.end()
    assert dut.session.value == 0
    assert words(dut)[3] == 0x1111_2222
    await p.begin()
    await p.command(WORD_WRITE)
    await p.point(CODE + 13)
    await p.send(SST, 0x66)
    assert words(dut)[3] == 0x1111_2222, "the stale low byte did not cross the session"
    await p.point(CODE + 12)
    await p.send(SST_PI, 0x77, SST_PI, 0x66)
    assert words(dut)[3] == 0x1111_6677, "CODE+12 is the low half of word 3"

    # RESET released with NVM programming still enabled: the session goes on (DS p. 106).
    await p.release()
    assert dut.session.value == 1, "the TPI stays enabled"
    assert await p.css(TPISR) == 2 and await p.css(TPIIR) == 0x80
    clock = Clock(dut.clk, 125, unit="ns")
    clock.start()
    for _ in range(8):
        await FallingEdge(dut.clk)
    assert dut.run_n.value == 0, "and the core is still held"
    await p.write_word(CODE + 14, 0xAA, 0xBB)
    assert words(dut)[3] == 0xBBAA_6677
    await power_cycle(dut, clock)
    await Timer(PERIOD, unit="ns")
    assert dut.session.value == 0, "only a power cycle ends that session"
    assert dut.run_n.value == 0

    # Released in the middle of an erase: the session stays on until the last word.
    dut.u_prog.mem[0].value = 0x0123_4567
    await p.begin()
    await p.command(CHIP_ERASE)
    await p.point(CODE | 1)
    await p.send(SST, 0xFF)  # the erase starts
    await p.css_write(TPISR, 0)  # without this the session would go on past the release
    await p.release()
    assert dut.session.value == 1, "the erase holds the session"
    # TPICLK stops: the erase waits, and the core stays held however long its own clock runs.
    for _ in range(8):
        await FallingEdge(dut.clk)
    assert 0 < sum(w == 0xFFFF_FFFF for w in words(dut)) < WORDS
    assert dut.session.value == 1 and dut.run_n.value == 0
    cycles = []  # (GWEN, address) of the loader's memory cycles

    async def record():
        while True:
            await RisingEdge(dut.sram_clk)
            if dut.loader.value == 1 and dut.sram_cen.value == 0:
                cycles.append((int(dut.sram_gwen.value), int(dut.sram_addr.value)))

    recorder = cocotb.start_soon(record())
    await p.clock(WORDS)
    recorder.cancel()
    assert cycles[-2:] == [(0, 0), (1, 0)], "the enable is held over a read after the last write"
    assert words(dut) == [0xFFFF_FFFF] * WORDS, "the erase finished"
    assert dut.session.value == 0, "and the session ended with it"
    for _ in range(8):
        await FallingEdge(dut.clk)
    assert dut.run_n.value == 1, "then the core runs"
    clock.stop()


@cocotb.test()
async def test_bytes_by_a_program(dut):
    """D12: configuration and calibration written through the pins, the bytes read through the
    pins and by a program. A program also reads 0 at NVMCSR and NVMCMD, and its writes there change nothing."""
    p, _ = await power(dut)
    program = [
        asm("LDI", d=30, K=0xC0), asm("LDI", d=31, K=0x3F),  # Z = 0x3FC0
        asm("LD Z+", d=16), asm("OUT", A=0x02, r=16),       # the maker, on PORTB
        asm("LD Z+", d=17), asm("OUT", A=0x02, r=17),
        asm("LD Z+", d=18), asm("OUT", A=0x02, r=18),
        asm("LDI", d=30, K=0x40), asm("LD Z+", d=19), asm("OUT", A=0x02, r=19),  # the configuration byte
        asm("LDI", d=30, K=0x80), asm("LD Z+", d=20), asm("OUT", A=0x02, r=20),  # the calibration byte
        asm("IN", d=21, A=0x32), asm("OUT", A=0x02, r=21),  # NVMCSR
        asm("IN", d=22, A=0x33), asm("OUT", A=0x02, r=22),  # NVMCMD
        asm("LDI", d=23, K=0x7E), asm("OUT", A=0x33, r=23), asm("OUT", A=0x32, r=23),  # writes: nothing
        asm("LDI", d=30, K=0x00), asm("LD Z", d=24), asm("OUT", A=0x02, r=24),  # the lock byte
        asm("RJMP", k=0),
    ]
    await p.begin()
    await p.erase(CHIP_ERASE)
    await p.program(program)
    await p.write_word(0x3F40, 0x09, 0x00)  # WDTON and RSTDISBL programmed
    await p.write_word(0x3F80, 0x6B, 0x00)
    assert await p.load(0x3F40, 2) == [0xF9, 0] and await p.load(0x3F80, 1) == [0x6B]
    assert await p.load(0x3FC0, 3) == list(SIGNATURE)
    await p.css_write(TPISR, 0)
    clock = Clock(dut.clk, 125, unit="ns")
    clock.start()
    await FallingEdge(dut.clk)
    await p.release()
    written = []  # the whole byte of each write to PORTB, which keeps only four bits of it
    for _ in range(60):
        await FallingEdge(dut.clk)
        if dut.io_addr.value == 0x02 and dut.io_wmask.value != 0:
            written.append(int(dut.io_wdata.value))
    assert written == [*SIGNATURE, 0xF9, 0x6B, 0, 0, 0xFF], "what the program read of the non-volatile bytes"
    assert dut.cfg_byte.value == 0xF9 and dut.calibration.value == 0x6B
    clock.stop()
