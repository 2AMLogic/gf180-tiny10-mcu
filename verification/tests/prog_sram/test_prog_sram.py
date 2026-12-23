"""The program store model keeps the port rules of the gf180-sram interface record."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

ALL_ONES = 0xFFFF_FFFF


async def clock(dut, cen=1, gwen=1, a=0, d=0, wen=ALL_ONES):
    """Apply one clock's inputs, let the next rising edge sample them, and return Q after it."""
    await FallingEdge(dut.CLK)
    dut.CEN.value = cen
    dut.GWEN.value = gwen
    dut.A.value = a
    dut.D.value = d
    dut.WEN.value = wen
    await RisingEdge(dut.CLK)
    await FallingEdge(dut.CLK)
    return dut.Q.value


@cocotb.test()
async def test_port_rules(dut):
    Clock(dut.CLK, 125, unit="ns").start()
    dut.mem[0].value = 0x1111_1111
    dut.mem[255].value = 0x2222_2222

    assert not (await clock(dut, cen=0, a=0)).is_resolvable, (
        "read before CEN was seen high"
    )
    assert not (await clock(dut, cen=1)).is_resolvable, "Q known before the first read"
    assert await clock(dut, cen=0, a=0) == 0x1111_1111
    assert await clock(dut, cen=0, a=255) == 0x2222_2222
    assert await clock(dut, cen=1, a=0) == 0x2222_2222, (
        "Q must hold through an idle clock"
    )

    # WEN is active low, one bit per data bit.
    q = await clock(dut, cen=0, gwen=0, a=0, d=0xABCD_EF98, wen=0xFF00_FFF0)
    assert q == 0x2222_2222, "Q must hold through a write"
    assert await clock(dut, cen=0, a=0) == 0x11CD_1118
    await clock(dut, cen=0, gwen=0, a=0, d=0, wen=ALL_ONES)
    assert await clock(dut, cen=0, a=0) == 0x11CD_1118, (
        "WEN all high must write nothing"
    )
