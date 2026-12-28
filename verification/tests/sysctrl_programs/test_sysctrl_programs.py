"""Record compiled programs on tb_sleep. run_compat compares these observations."""

import json
import os

import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, Timer
from cocotb.utils import get_sim_time
from core_bench import register_value
from prog_image import instruction_words
from run_compat import BUILD, IO_REGISTERS, RSTFLR, flash_image
from sleep_bench import start


def bus_write(dut):
    """A full-byte peripheral write on the bus, sampled before its rising edge."""
    if dut.io_wmask.value == 0xFF and int(dut.io_addr.value) in IO_REGISTERS:
        return [int(dut.io_addr.value), int(dut.io_wdata.value)]
    return None


async def power_down(dut, int0):
    mask = 4 if int0 else 1  # PB2 for INT0, PB0 for PCINT0
    dut.ext_oe.value = mask
    dut.ext.value = mask if int0 else 0
    events = []
    last_pin, last_cpu = None, 1
    clocks = 192
    for tick in range(clocks):
        await FallingEdge(dut.clk_sys)
        pin = int(dut.pin.value) & mask
        if pin != last_pin:
            events.append([tick, "pin", pin])
        last_pin = pin
        write = bus_write(dut)
        ack = int(dut.irq_ack.value)
        sleep = dut.sleep_instr.value == 1

        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
        # clk_cpu is a gated copy of clk_sys. Sample every high phase, including
        # both quiet intervals, so even a single extra clock is in the record.
        cpu = int(dut.clk_cpu.value)
        if cpu != last_cpu:
            events.append([tick, "cpu", cpu])
        last_cpu = cpu
        if cpu:
            if sleep:
                events.append([tick, "sleep", int(dut.u_sysctrl.sleeping.value),
                               int(dut.u_sysctrl.mode.value)])
            if ack:
                events.append([tick, "ack", ack])
            if write:
                events.append([tick, "write", *write])

        if tick == 79:  # fixed stimulus, independent of when the program first sleeps
            dut.ext.value = 0 if int0 else mask
        if int0 and ack and cpu:
            dut.ext.value = mask  # remove the low level before the ISR returns
    return {"events": events, "clocks": clocks}


async def clock_prescaler(dut):
    edges, writes = [], []
    for tick in range(96):
        await FallingEdge(dut.clk_sys)
        write = bus_write(dut)
        await RisingEdge(dut.clk_sys)
        edges.append(int(get_sim_time(unit="ns")))
        if write:
            writes.append([tick, *write])
    return {"edges_ns": edges, "writes": writes}


async def watchdog_reset(dut):
    events = []
    first_fetch, in_reset = True, False
    # Includes the independent watchdog count and a second full reset time-out.
    # The check uses the order of events, never the duration of either wait.
    for _ in range(2500):
        await FallingEdge(dut.clk_cpu)
        if dut.rst_n.value == 0:
            if not in_reset:
                events.append(["reset"])
            first_fetch, in_reset = True, True
            continue
        in_reset = False
        if first_fetch and dut.trace_valid.value == 1:
            events.append(["first_pc", int(dut.trace_pc.value)])
            first_fetch = False
        if dut.io_read.value == 1 and dut.io_addr.value == RSTFLR:
            events.append(["flags", int(dut.io_rdata.value)])
        if write := bus_write(dut):
            events.append(["write", *write])
    return {"events": events}


@cocotb.test(timeout_time=100, timeout_unit="ms")
@cocotb.parametrize(program=os.environ["COMPAT_PROGRAMS"].split())
async def test_record(dut, program):
    await start(dut, instruction_words(flash_image(BUILD / f"{program}.elf")))
    for n in range(16):
        dut.u_core.u_regs.regs[n].value = register_value(n)
    if program == "clock_prescaler":
        record = await clock_prescaler(dut)
    elif program == "watchdog_reset":
        record = await watchdog_reset(dut)
    else:
        record = await power_down(dut, int0=program == "sleep_int0")
    (BUILD / f"{program}.core.json").write_text(json.dumps(record) + "\n")
