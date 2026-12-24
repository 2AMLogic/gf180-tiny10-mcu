"""Configuration change protection, rtl/ccp.v (DS40002060A p. 21): what the register reads,
how long the signature opens the protected registers, and that no interrupt is taken meanwhile.
"""

import cocotb
from sysctrl_bench import CCP, CLKPSR, SIGNATURE, bring_up, edges, read, request, seen, signature, store, withdraw


@cocotb.test()
async def test_ccp_reads_one_in_bit_0_and_nothing_else(dut):
    await bring_up(dut)
    assert await read(dut, CCP) == 0x01
    await signature(dut)
    assert await read(dut, CCP) == 0x01


@cocotb.test()
@cocotb.parametrize(byte=[0xD7, 0xD9, 0x00, 0xFF, 0x58])
async def test_no_other_byte_opens_the_window(dut, byte):
    await bring_up(dut)
    await store(dut, CCP, byte)
    await store(dut, CLKPSR, 0)
    assert await read(dut, CLKPSR) == 3


@cocotb.test()
@cocotb.parametrize(mask=[0x0F, 0xF0, 0x7F])
async def test_the_signature_is_a_whole_byte(dut, mask):
    """A write of part of the register is not the signature: SBI and CBI cannot reach 0x3C,
    but a store through a pointer can write any bits."""
    await bring_up(dut)
    await store(dut, CCP, SIGNATURE, mask)
    await store(dut, CLKPSR, 0)
    assert await read(dut, CLKPSR) == 3


@cocotb.test()
async def test_a_second_signature_opens_the_window_again(dut):
    await bring_up(dut)
    await signature(dut)
    await edges(dut, 3)
    await signature(dut)        # clock 4 of the first window: a new one starts
    await edges(dut, 3)
    await store(dut, CLKPSR, 0)  # clock 4 of the second
    assert await read(dut, CLKPSR) == 0


@cocotb.test()
async def test_interrupts_are_ignored_in_the_window(dut):
    """A request up in the four clocks after the signature does not reach the core; it does in
    the clock after, and a request that was up before is back (DS p. 21)."""
    await bring_up(dut)
    await request(dut, 3, 10)   # the timer and the ADC: 8 and 9 are made in sysctrl
    assert seen(dut, 3) and seen(dut, 10)
    await signature(dut)
    for clock in range(1, 5):
        assert not seen(dut, 3) and not seen(dut, 10), f"clock {clock} of the window"
        await edges(dut, 1)
    assert seen(dut, 3) and seen(dut, 10), "the clock after the window"
    await withdraw(dut, 3, 10)
    await signature(dut)
    await request(dut, 1)       # a request that comes up inside the window
    assert not seen(dut, 1)
    await edges(dut, 3)
    assert not seen(dut, 1)
    await edges(dut, 1)
    assert seen(dut, 1)
