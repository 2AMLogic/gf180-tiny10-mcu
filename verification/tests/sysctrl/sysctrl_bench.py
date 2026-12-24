"""The bench of rtl/sysctrl.v on tests/sysctrl/tb_sysctrl.v: its clocks, its bus and its inputs.

"DS" is DS40002060A, the register summary on p. 157. A write is io_addr, io_wmask and
io_wdata at a rising edge of clk_sys, the clock of every control register. sysctrl makes
clk_sys from the clocks the testbench gives it. The real rates are in rtl/README.md; the
tests use round ones, with the watchdog clock at no particular phase to clk_sys.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer
from cocotb.utils import get_sim_time

WDTCSR, VLMCSR, PRR, CLKPSR, CLKMSR, SMCR, RSTFLR, CCP = 0x31, 0x34, 0x35, 0x36, 0x37, 0x3A, 0x3B, 0x3C
SIGNATURE = 0xD8
NOWHERE = 0x3F  # a reserved address: the bus rests here

IDLE, ADC_NR, STANDBY, POWER_DOWN = 0b000, 0b001, 0b100, 0b010  # SM2:0, DS p. 35
MODES = {"idle": IDLE, "ADC noise reduction": ADC_NR, "standby": STANDBY, "power-down": POWER_DOWN}

RESPONSE_CLOCKS = 4  # of the core after a wake (DS p. 21)

# The clocks, in ns. The oscillator is divided by 6 and, after reset, by 8: clk_sys has
# a period of 2000 ns until CLKPSR says otherwise.
OSC, WDT, CLKI = 240.0, 1100.0, 300.0
SYS = OSC * 6 * 8


async def start_clocks(dut, wdt_phase=0.0):
    """The three clocks from time now, all low. clk_wdt starts `wdt_phase` ns later."""
    dut.clk_osc.value = 0
    dut.clki.value = 0
    dut.clk_wdt.value = 0
    Clock(dut.clki, CLKI, unit="ns").start()
    if wdt_phase:
        await Timer(wdt_phase, unit="ns")
    wdt, osc = Clock(dut.clk_wdt, WDT, unit="ns"), Clock(dut.clk_osc, OSC, unit="ns")
    wdt.start()
    osc.start()
    return wdt, osc


async def reset(dut, clocks=3):
    """Every input at rest, in power-on reset, the clocks started.

    In power-on reset the divider of the oscillator is held at 0, so clk_sys does not
    run: `clocks` are waited in nanoseconds, 100 each.
    """
    dut.por_n.value = 0
    dut.reset_pin_n.value = 1
    dut.rst_disbl.value = 0
    dut.wdton.value = 0
    dut.vlm_trip.value = 0
    dut.sleep_instr.value = 0
    dut.wdr.value = 0
    dut.irq_in.value = 0
    dut.irq_ack.value = 0
    dut.io_addr.value = NOWHERE
    dut.io_wdata.value = 0xFF
    dut.io_wmask.value = 0
    clocks_started = await start_clocks(dut)
    await Timer(100 * clocks, unit="ns")
    return clocks_started


async def bring_up(dut, wdt_phase=0.0, wdton=0):
    """Out of power-on reset: the time-out and the wake-up clocks of Table 7-1 have passed.

    Ends at a falling edge of clk_sys, with rst_n high.
    """
    dut.por_n.value = 0
    dut.reset_pin_n.value = 1
    dut.rst_disbl.value = 0
    dut.wdton.value = wdton
    dut.vlm_trip.value = 0
    dut.sleep_instr.value = 0
    dut.wdr.value = 0
    dut.irq_in.value = 0
    dut.irq_ack.value = 0
    dut.io_addr.value = NOWHERE
    dut.io_wdata.value = 0xFF
    dut.io_wmask.value = 0
    started = await start_clocks(dut, wdt_phase)
    await Timer(300, unit="ns")
    dut.por_n.value = 1
    await FallingEdge(dut.clk_sys)
    for _ in range(20000):
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
        if dut.rst_n.value == 1:
            break
    else:
        raise AssertionError("rst_n did not come out of power-on reset")
    await FallingEdge(dut.clk_sys)
    return started


async def edges(dut, n):
    """Wait for n rising edges of clk_sys, and settle after the last."""
    for _ in range(n):
        await RisingEdge(dut.clk_sys)
    await Timer(1, unit="ns")


async def store(dut, address, byte, mask=0xFF):
    """A write of these bits of this byte, sampled at the next rising edge of clk_sys.

    Ends just after that edge, as the next one begins to be set up.
    """
    await FallingEdge(dut.clk_sys)
    dut.io_addr.value = address
    dut.io_wdata.value = byte
    dut.io_wmask.value = mask
    await RisingEdge(dut.clk_sys)
    await Timer(1, unit="ns")
    dut.io_wmask.value = 0
    dut.io_addr.value = NOWHERE


async def read(dut, address):
    """What a read of this I/O address gives."""
    dut.io_addr.value = address
    await Timer(1, unit="ns")
    value = int(dut.io_rdata.value)
    dut.io_addr.value = NOWHERE
    return value


async def signature(dut):
    """The CCP signature: the next four clocks take a write to a protected register."""
    await store(dut, CCP, SIGNATURE)


async def request(dut, *vectors):
    """Raise these interrupt requests: bit n is the vector at word address n."""
    value = int(dut.irq_in.value)
    for vector in vectors:
        value |= 1 << vector - 1
    dut.irq_in.value = value
    await Timer(1, unit="ns")


async def withdraw(dut, *vectors):
    value = int(dut.irq_in.value)
    for vector in vectors:
        value &= ~(1 << vector - 1)
    dut.irq_in.value = value
    await Timer(1, unit="ns")


def close(got, expected, rel=0.01):
    """Whether a measured period is within `rel` of its expected value."""
    return abs(got - expected) <= abs(expected) * rel


def seen(dut, vector):
    """Whether the core sees this request: what sysctrl gives it."""
    return (int(dut.irq.value) >> vector - 1) & 1 == 1


async def sleep_now(dut, mode, se=True):
    """Write SMCR, then the sleep request of the core: one clock, sampled at the next edge."""
    await store(dut, SMCR, mode << 1 | se)
    await FallingEdge(dut.clk_sys)
    dut.sleep_instr.value = 1
    await RisingEdge(dut.clk_sys)
    await Timer(1, unit="ns")
    dut.sleep_instr.value = 0


class Edges:
    """The times of the rising edges of a signal, recorded as they come."""

    def __init__(self, signal):
        self.signal, self.times, self.task = signal, [], None

    def start(self):
        async def run():
            while True:
                await RisingEdge(self.signal)
                self.times.append(get_sim_time(units="ns"))

        self.task = cocotb.start_soon(run())
        return self

    def after(self, time):
        """The edges later than `time`."""
        return [t for t in self.times if t > time]

    def __len__(self):
        return len(self.times)


async def wake_response(dut, limit=100):
    """After a request has been raised: how many clocks of clk_cpu the core was held.

    Waits for sleeping to fall, then counts the clocks of the core in which stall is high,
    which start right after the first clock in which it was low. A core that does not
    wake raises.
    """
    for _ in range(limit):
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
        if dut.u_sysctrl.sleeping.value == 0:
            break
    else:
        raise AssertionError("the core did not wake")
    assert dut.stall.value == 1, "the core is not held after the wake"
    held = 0
    for _ in range(100):
        await RisingEdge(dut.clk_cpu)
        await Timer(1, unit="ns")
        if dut.stall.value == 0:
            return held
        held += 1
    raise AssertionError("the core is held forever")
