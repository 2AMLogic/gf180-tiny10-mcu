"""The handover of the memory clock, sram_port.v alone (DR-0007 decision 2).

The loader side is driven directly, with its enable left low across the end of
the session, as in an erase that RESET cuts short. A monitor on the memory's pins
checks every edge of the memory clock. The power-up case fills the handover state
with ones, as silicon might wake, and lets a power-on reset alone clear it: the
session stays low, so no edge of it can do the clearing. Zero-delay simulation:
it shows the order of events, not setup and hold. The session never changes on a clock edge here;
that case is left to the timing constraints of DR-0007.
"""
import cocotb
from cocotb.triggers import Edge, ReadOnly, ReadWrite, Timer
from cocotb.utils import get_sim_time

CORE_ADDR, LD_ADDR = 0x11, 0x22


class Clock:
    """A clock that can be stopped at either level."""

    def __init__(self, signal, half, phase):
        self.signal, self.half, self.stop_at = signal, half, None
        signal.value = 0
        self.task = cocotb.start_soon(self.run(phase))

    async def run(self, phase):
        level = 0
        if phase:
            await Timer(phase, "ns")
        while True:
            await Timer(self.half, "ns")
            if level != self.stop_at:
                level ^= 1
                self.signal.value = level


async def monitor(dut, shortest, log):
    async def pulses():
        last = None
        while True:
            await Edge(dut.sram_clk)
            now = get_sim_time("ns")
            if last is not None and now - last < shortest - 0.01:
                log["errors"].append(f"{now} ns: pulse of {now - last} ns")
            last = now
            await ReadOnly()
            if int(dut.sram_clk.value):
                log["edges"].append((now, int(dut.sram_addr.value), int(dut.sram_cen.value)))
                if not int(dut.sram_cen.value) and not int(dut.session.value):
                    log["errors"].append(f"{now} ns: a cycle outside a session")

    async def changes():
        while True:
            await Edge(dut.sram_addr)     # the select moved
            await ReadOnly()
            if not int(dut.sram_cen.value):
                log["errors"].append(f"{get_sim_time('ns')} ns: select moved with the enable low")

    cocotb.start_soon(pulses())
    cocotb.start_soon(changes())


def idle_inputs(dut):
    for name, value in (("session", 0), ("core_cen", 1), ("core_addr", CORE_ADDR),
                        ("ld_cen", 1), ("ld_gwen", 1), ("ld_wen", 0), ("ld_addr", LD_ADDR),
                        ("ld_data", 0), ("sram_q", 0), ("ld_loaded", 1)):
        getattr(dut, name).value = value


async def start(dut, sys_half, ld_half, phase):
    idle_inputs(dut)
    dut.por_n.value = 0
    sys_clock = Clock(dut.clk, sys_half, 0)
    ld_clock = Clock(dut.ld_clk, ld_half, phase)
    await Timer(3, "ns")
    dut.por_n.value = 1
    await Timer(12 * sys_half, "ns")
    log = {"errors": [], "edges": []}
    await monitor(dut, min(sys_half, ld_half), log)
    return sys_clock, ld_clock, log


async def session(dut, level):
    """Change the session at an odd time: every clock edge here is on an even one."""
    if int(get_sim_time("ns")) % 2 == 0:
        await Timer(1, "ns")
    dut.session.value = level
    await Timer(1, "ns")


def loader_cycles(log, since):
    return [e for e in log["edges"] if e[0] > since and e[1] == LD_ADDR and not e[2]]


async def round_trip(dut, sys_clock, ld_clock, log, release_after):
    await session(dut, 1)
    wait = 8 * ld_clock.half
    await Timer(wait, "ns")
    since = get_sim_time("ns")
    dut.ld_cen.value = 0
    dut.ld_gwen.value = 0
    await Timer(wait + release_after, "ns")
    assert loader_cycles(log, since), "the loader never had the memory"
    assert int(dut.run_n.value) == 0
    await session(dut, 0)           # the loader's enable stays low
    ended = get_sim_time("ns")
    await Timer(16 * max(sys_clock.half, ld_clock.half), "ns")
    dut.ld_cen.value = 1
    dut.ld_gwen.value = 1
    return ended


def core_is_back(dut, log, ended):
    assert int(dut.run_n.value) == 1
    assert [e for e in log["edges"] if e[0] > ended and e[1] == CORE_ADDR], "no core clock"


@cocotb.test()
@cocotb.parametrize(halves=[(34, 250), (250, 250), (500, 250), (4000, 250), (50, 600)])
async def test_running_clocks(dut, halves):
    sys_clock, ld_clock, log = await start(dut, *halves, phase=14)
    for release_after in range(0, 2 * halves[1] + 2 * halves[0], 46):
        ended = await round_trip(dut, sys_clock, ld_clock, log, release_after)
        core_is_back(dut, log, ended)
        assert not log["errors"], log["errors"][:4]


@cocotb.test()
@cocotb.parametrize(level=[0, 1])
async def test_stopped_system_clock(dut, level):
    sys_clock, ld_clock, log = await start(dut, 34, 250, phase=14)
    sys_clock.stop_at = level
    await Timer(200, "ns")
    ended = await round_trip(dut, sys_clock, ld_clock, log, 0)
    assert int(dut.run_n.value) == 0, "released with no system clock"
    sys_clock.stop_at = None
    await Timer(1000, "ns")
    core_is_back(dut, log, ended)
    assert not log["errors"], log["errors"][:4]


@cocotb.test()
@cocotb.parametrize(level=[0, 1])
async def test_stopped_loader_clock(dut, level):
    sys_clock, ld_clock, log = await start(dut, 34, 250, phase=14)
    await session(dut, 1)
    await Timer(2000, "ns")
    dut.ld_cen.value = 0
    await Timer(1000, "ns")
    ld_clock.stop_at = level
    await Timer(2000, "ns")
    await session(dut, 0)
    ended = get_sim_time("ns")
    await Timer(1000, "ns")
    core_is_back(dut, log, ended)
    assert not log["errors"], log["errors"][:4]


@cocotb.test()
@cocotb.parametrize(sys_level=[0, 1], ld_level=[0, 1])
async def test_power_up(dut, sys_level, ld_level):
    """No session ever: the core's clock must reach the memory after power-on."""
    idle_inputs(dut)
    dut.por_n.value = 1
    dut.clk.value = sys_level
    dut.ld_clk.value = ld_level
    await Timer(10, "ns")
    for name, value in (("turn", 1), ("late", 1), ("sys_meta", 1), ("sys_arm", 1),
                        ("ld_meta", 1), ("ld_arm", 1),
                        ("quiet", 7)):
        getattr(dut, name).value = value
    dut.u_sys_gate.q.value = 1  # the two latches
    dut.u_ld_gate.q.value = 1
    await Timer(10, "ns")

    dut.por_n.value = 0
    await Timer(10, "ns")
    await ReadWrite()
    assert str(dut.sram_clk.value) == "0", "a memory clock under power-on reset"
    for name in ("turn", "late", "sys_meta", "sys_arm", "ld_meta", "ld_arm",
                 "sys_open", "ld_open", "quiet"):
        assert int(getattr(dut, name).value) == 0, f"{name} not cleared"
    dut.por_n.value = 1
    await Timer(10, "ns")
    assert str(dut.sram_clk.value) == "0", "a pulse part way through at the release"

    log = {"errors": [], "edges": []}
    await monitor(dut, 34, log)
    # both clocks start now, from the levels they were stopped at
    for _ in range(40):
        await Timer(34, "ns")
        dut.clk.value = 1 - int(dut.clk.value)
        dut.ld_clk.value = 1 - int(dut.ld_clk.value)
    assert len([e for e in log["edges"] if e[1] == CORE_ADDR]) >= 18, "no core clock"
    assert not log["errors"], log["errors"][:4]


@cocotb.test()
async def test_two_flops_before_a_gate(dut):
    """Each gate opens after the second falling edge of its clock, not the first."""
    idle_inputs(dut)
    dut.clk.value = 0
    dut.ld_clk.value = 0
    dut.por_n.value = 0
    await Timer(10, "ns")
    dut.por_n.value = 1

    async def cycle(clock):
        await Timer(10, "ns")
        clock.value = 1
        await Timer(10, "ns")
        clock.value = 0
        await Timer(10, "ns")

    await cycle(dut.clk)
    assert int(dut.sys_open.value) == 0, "the system gate opened after one edge"
    await cycle(dut.clk)
    assert int(dut.sys_open.value) == 1

    # The system clock stays stopped low: its gate closes by itself.
    dut.session.value = 1
    await cycle(dut.ld_clk)
    assert int(dut.sys_open.value) == 0
    assert int(dut.ld_open.value) == 0, "the loader gate opened after one edge"
    await cycle(dut.ld_clk)
    assert int(dut.ld_open.value) == 1
