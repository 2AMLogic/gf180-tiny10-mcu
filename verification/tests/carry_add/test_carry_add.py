"""carry_add adds like the + operator, at the widths the core uses, and tells the carry into each bit."""

import cocotb
from cocotb.triggers import Timer


def expected(width, a, b, cin):
    """The sum, the carry into each bit and the carry out, by the definition of addition."""
    total = a + b + cin
    mask = (1 << width) - 1
    carries = cin
    for bit in range(1, width):
        below = (1 << bit) - 1
        carries |= (((a & below) + (b & below) + cin) >> bit) << bit
    return total & mask, carries, total >> width


async def check(dut, width, a, b, cin):
    width = int(width)
    getattr(dut, f"a{width}").value = a
    getattr(dut, f"b{width}").value = b
    getattr(dut, f"cin{width}").value = cin
    await Timer(1, unit="ns")
    total, carries, cout = expected(width, a, b, cin)
    name = f"{width} bits, {a} + {b} + {cin}"
    assert int(getattr(dut, f"sum{width}").value) == total, f"{name}: sum"
    assert int(getattr(dut, f"carries{width}").value) == carries, f"{name}: carries"
    assert int(getattr(dut, f"cout{width}").value) == cout, f"{name}: carry out"


async def check_all(dut, width):
    """Every pair of operands, with and without a carry in."""
    size = 1 << int(width)
    for a in range(size):
        for b in range(size):
            for cin in (0, 1):
                await check(dut, width, a, b, cin)


def edges(width):
    """The ends of the range, the values next to them, and each single bit."""
    top = (1 << width) - 1
    values = {0, 1, 2, top - 2, top - 1, top, top >> 1, (top >> 1) + 1, top ^ (top >> 1)}
    for bit in range(width):
        values |= {1 << bit, top ^ (1 << bit)}
    return sorted(values)


@cocotb.test()
async def test_eight_bits(dut):
    """8 bits, the ALU's adder: every sum."""
    await check_all(dut, "8")


@cocotb.test()
async def test_nine_bits(dut):
    """9 bits, the jump target: every sum at the edges of the range, and a spread of the rest."""
    values = edges(9)
    for a in values:
        for b in values:
            for cin in (0, 1):
                await check(dut, "9", a, b, cin)
    for a in range(0, 512, 7):
        for b in range(0, 512, 11):
            await check(dut, "9", a, b, a >> 7 & 1)


@cocotb.test()
async def test_sixteen_bits(dut):
    """16 bits, the pointer update: every sum at the edges of the range, and a spread of the rest."""
    values = edges(16)
    for a in values:
        for b in values:
            for cin in (0, 1):
                await check(dut, "16", a, b, cin)
    for a in range(0, 1 << 16, 7919):
        for b in (a, a ^ 0xFFFF, 0xFFFF, 0, a ^ (a >> 8)):
            await check(dut, "16", a, b, 1)
