"""Start tb_sleep with an instruction image and the two independent bench clocks."""

from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from prog_image import load

OSC, WDT = 240, 1100  # ns; clk_sys is 11.52 us after reset


async def start(dut, words):
    load(dut.u_prog, words)
    dut.por_n.value = 0
    dut.wdton.value = 0
    dut.vlm_trip.value = 0
    dut.irq.value = 0
    dut.ext.value = 0
    dut.ext_oe.value = 0
    dut.clk_osc.value = 0
    dut.clk_wdt.value = 0
    Clock(dut.clk_osc, OSC, unit="ns").start()
    Clock(dut.clk_wdt, WDT, unit="ns").start()
    await Timer(300, unit="ns")
    dut.por_n.value = 1
    for _ in range(20000):
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
        if dut.rst_n.value == 1:
            break
    else:
        raise AssertionError("rst_n did not rise")
