"""Run each compiled program on the core and write down what it does.

This judges nothing. `run_compat.py --core` starts it and then compares the records,
build/<program>.core.json, with what the data sheet says:

    trace     a line for each instruction, in the format of the reference's log: its
              byte address, its name, every byte it stored in RAM or I/O, and every
              byte it loaded from program memory
    clocks    the clocks from the end of the instruction before it to its own end
    states    R16 to R31, SREG and the stack pointer after it
    entries   for each interrupt, the number of its first instruction and its vector
    stopped   whether the program ended in a jump to itself
    waveform  for pwm: the level on PB0 after the program has ended, as runs of equal
              levels [[level, clocks], ...]. The timer keeps running there.

A stored byte is read back from the RAM, the test register or, on tb_mcu, the register
of the port logic or of the timer that the address belongs to, after the clock edge, at
the address where the core raised its write strobe.
"""

import json
import os

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge
from core_bench import start
from isa import decode
from prog_image import WORDS
from run_compat import (
    BUILD,
    EIMSK,
    FLASH_MAPPING,
    INT0_GAPS,
    PWM_PERIOD,
    SRAM_BASE,
    TIMER_REGISTERS,
    flash_image,
)

LIMIT = 20000  # clocks; the longest program, blink, takes about a quarter of them
PWM_PIN = 0  # OC0A is on PB0 (DS40002060A p. 8)
PWM_CLOCKS = 5 * PWM_PERIOD  # the rest of a low time, then four whole periods

# The registers of rtl/port_b.v on tb_mcu, by I/O address: the register, how far its
# bit 0 sits up in the byte, and the bits of the byte that exist (DS40002060A p. 157).
PORT_REGISTERS = {
    0x00: ("pin", 0, 0x0F),
    0x01: ("ddr", 0, 0x0F),
    0x02: ("port", 0, 0x0F),
    0x03: ("pue", 0, 0x0F),
    0x0C: ("bbmb", 1, 0x02),
    0x10: ("pcmsk", 0, 0x0F),
    0x11: ("pcif", 0, 0x01),
    0x12: ("pcie", 0, 0x01),
    0x13: ("int0", 0, 0x01),
    0x14: ("intf", 0, 0x01),
    0x15: ("isc", 0, 0x03),
}
INT0_PIN = 0b0100  # PB2 is INT0 (DS p. 59)


def timer_byte(timer, address):
    """What a read of an I/O address of rtl/timer.v gives, as its io_rdata gives it (DS p. 157)."""
    byte = lambda signal, shift=0: int(signal.value) >> shift & 0xFF
    # In the PWM modes the CPU reads the OCR0x buffers (DS p. 69).
    ocr = lambda buf, compare, shift=0: byte(buf if int(timer.pwm.value) else compare, shift)
    return {
        0x22: lambda: byte(timer.icr),
        0x23: lambda: byte(timer.temp),
        0x24: lambda: ocr(timer.ocr_b_buf, timer.ocr_b),
        0x25: lambda: ocr(timer.ocr_b_buf, timer.ocr_b, 8),
        0x26: lambda: ocr(timer.ocr_a_buf, timer.ocr_a),
        0x27: lambda: ocr(timer.ocr_a_buf, timer.ocr_a, 8),
        0x28: lambda: byte(timer.tcnt),
        0x29: lambda: byte(timer.temp),
        0x2A: lambda: byte(timer.tifr),
        0x2B: lambda: byte(timer.timsk),
        0x2C: lambda: 0,
        0x2D: lambda: byte(timer.tccrb),
        0x2E: lambda: byte(timer.tccra),
        0x2F: lambda: int(timer.tsm.value) << 7 | int(timer.psr.value),
    }[address]()


def contents(dut, address):
    """What a read of this data address gives, after the clock edge.

    On tb_mcu the port logic and the timer own their addresses, so a byte stored there
    is read back from one of their registers and not from the test register behind it.
    """
    if address >= SRAM_BASE:
        return int(dut.u_core.u_data.u_ram.mem[address - SRAM_BASE].value)
    if address in PORT_REGISTERS and hasattr(dut, "u_port_b"):
        name, shift, mask = PORT_REGISTERS[address]
        return int(getattr(dut.u_port_b, name).value) << shift & mask
    if address in TIMER_REGISTERS and hasattr(dut, "u_timer"):
        return timer_byte(dut.u_timer, address)
    return int(dut.u_port.mem[address].value)


def state(dut):
    regs = "".join(f"{int(dut.u_core.u_regs.regs[n].value):02x}" for n in range(16))
    return f"{regs} {int(dut.u_core.sreg.value):02x} {int(dut.u_core.u_data.sp.value):04x}"


async def int0(dut):
    """Put falling edges on PB2, as the outside world would. The INT0 logic of rtl/port_b.v
    makes each one a request, which stays until the core serves it."""
    while not (int(dut.io_wmask.value) and int(dut.io_addr.value) == EIMSK):
        await FallingEdge(dut.clk)
    dut.ext.value = INT0_PIN  # the outside holds the pin high between the edges
    dut.ext_oe.value = INT0_PIN
    for gap in INT0_GAPS:
        await ClockCycles(dut.clk, gap)
        dut.ext.value = 0  # the falling edge
        await ClockCycles(dut.clk, 2)  # longer than the synchroniser takes to pass it (DS p. 53)
        dut.ext.value = INT0_PIN
    await ClockCycles(dut.clk, INT0_GAPS[-1])


async def follow(dut, words, source=None):
    """Record from reset until the program jumps to itself, or until `source` has finished."""
    record = {"trace": [], "clocks": [], "states": [], "entries": [], "stopped": False}
    clocks, effects = 0, []  # since the last instruction ended
    stores, ended = [], None  # in the clock before this one
    last = asked = None
    for _ in range(LIMIT):
        await FallingEdge(dut.clk)
        effects += [f"({address:02x})<-{contents(dut, address):02x}" for address in stores]
        if ended is not None:
            if ended == last:
                record["stopped"] = True
                return record
            line = [f"{2 * ended:04x}:", *decode(words[ended]), *effects]
            record["trace"].append(" ".join(line))
            record["clocks"].append(clocks)
            record["states"].append(state(dut))
            last, clocks, effects = ended, 0, []
        if source and source.done():
            return record

        clocks += 1
        core = dut.u_core
        stores = [int(dut.io_addr.value)] if int(dut.io_wmask.value) else []
        if core.u_data.u_ram.write.value:
            stores.append(SRAM_BASE + int(core.u_data.u_ram.addr.value))
        if core.byte_valid.value:
            effects.append(f"({FLASH_MAPPING + asked:04x})->{int(core.byte_data.value):02x}")
        if core.byte_req.value:
            asked = int(core.byte_addr.value)
        if vectors := int(dut.irq_ack.value):
            record["entries"].append([len(record["trace"]), vectors.bit_length()])
        ended = int(dut.trace_pc.value) if dut.trace_valid.value else None
    return record


async def waveform(dut, pin, clocks):
    """The level on a pin for the next `clocks` clocks, read at each falling edge: the runs of
    equal levels, in order, as [[level, clocks], ...]."""
    runs = []
    for _ in range(clocks):
        await FallingEdge(dut.clk)
        level = int(dut.pin.value) >> pin & 1
        if runs and runs[-1][0] == level:
            runs[-1][1] += 1
        else:
            runs.append([level, 1])
    return runs


@cocotb.test()
@cocotb.parametrize(program=os.environ["COMPAT_PROGRAMS"].split())
async def test_record(dut, program):
    """From reset. Registers, RAM and the test registers hold arbitrary bytes, so a program
    has to set its own."""
    image = flash_image(BUILD / f"{program}.elf").ljust(2 * WORDS, b"\xff")
    words = [low | high << 8 for low, high in zip(image[::2], image[1::2], strict=True)]
    if hasattr(dut, "ext"):  # tb_mcu: nothing is on the pins until a test puts it there
        dut.ext.value = 0
        dut.ext_oe.value = 0
    await start(dut, words)
    for n in range(16):
        dut.u_core.u_regs.regs[n].value = 0x11 * n ^ 0x5A
    source = cocotb.start_soon(int0(dut)) if program == "interrupts" else None
    record = await follow(dut, words, source)
    if program == "pwm" and record["stopped"]:
        # The timer runs on after the program has ended. OC0A reaches PB0 through the port logic.
        record["waveform"] = await waveform(dut, PWM_PIN, PWM_CLOCKS)
    (BUILD / f"{program}.core.json").write_text(json.dumps(record, indent=0) + "\n")
