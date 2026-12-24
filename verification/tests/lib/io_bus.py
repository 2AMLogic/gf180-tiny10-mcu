"""The peripheral bus, driven as the core drives it: what the benches of the peripherals share.
"DS" is DS40002060A.

A write is io_addr, io_wmask and io_wdata for one clock, and store() is that clock. A whole
byte is what OUT writes, one bit of ones is SBI and one bit of zeros is CBI (rtl/data_access.v).
read() is the bench looking at a register, not a read the core makes: io_addr holds the
address and io_rdata is what it gives, and io_read is left alone.

Between accesses the bus rests on NOWHERE, a reserved address that the peripheral under test
does not answer. Each bench names its own, and gives it to idle() and store(), which take it
rather than choose it: bound once with functools.partial, or at each call.

Clocks run from rising edge to rising edge. settled() returns just after one, when the
registers hold what it changed. The bench starts the clock.
"""

from cocotb.triggers import FallingEdge, RisingEdge, Timer


def idle(dut, *, nowhere):
    """The bus between accesses: on `nowhere`, a reserved address, with nothing to write."""
    dut.io_addr.value = nowhere
    dut.io_wdata.value = 0xFF
    dut.io_wmask.value = 0


async def settled(dut):
    """Just after the next rising edge, when everything it changed can be read."""
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")


async def store(dut, address, byte, mask=0xFF, *, nowhere):
    """A write of these bits of this byte, in the clock that follows. Ends just after its edge,
    with the bus back on `nowhere`."""
    await FallingEdge(dut.clk)
    dut.io_addr.value = address
    dut.io_wdata.value = byte
    dut.io_wmask.value = mask
    await settled(dut)
    idle(dut, nowhere=nowhere)


async def read(dut, address):
    """What a read of this I/O address gives."""
    dut.io_addr.value = address
    await Timer(1, unit="ns")
    return int(dut.io_rdata.value)
