"""SLEEP and WDR on the core, with clock control, the port logic and the timer: tests/sleep/tb_sleep.v.

"DS" is DS40002060A: sleep on pp. 33-35, the response from sleep on p. 21, CCP on p. 21,
the watchdog on pp. 40-43. The programs are assembled with tests/core/isa.py and loaded into
the store; cocotb plays the pins, the vectors without logic (7 and 10) and the supply
monitor's input. A trace is the address of every instruction the core completes, in order,
with the clocks it took.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer
from cocotb.utils import get_sim_time
from isa import asm
from prog_image import WORDS, load

SMCR, EIMSK, PCMSK, PCICR, CCP, WDTCSR, CLKPSR, RSTFLR = 0x3A, 0x13, 0x10, 0x12, 0x3C, 0x31, 0x36, 0x3B
OSC, WDT = 240.0, 1100.0             # ns; clk_sys is 11.52 us after reset
IDLE, ADC_NR, STANDBY, POWER_DOWN = 0b000, 0b001, 0b100, 0b010  # SM2:0, DS p. 35
RESPONSE_CLOCKS, ENTRY_CLOCKS = 4, 4  # DS p. 21
MAIN, HANDLER = 0x100, 0x140
WDTIF, WDRF = 0x08, 0x08


class Program:
    """Instructions by address, with NOP elsewhere."""

    def __init__(self):
        self.words = [asm("NOP")] * WORDS
        self.pc = 0

    def at(self, address):
        self.pc = address
        return self

    def add(self, mnemonic, **operands):
        self.words[self.pc] = asm(mnemonic, **operands)
        self.pc += 1

    def out(self, address, register):
        self.add("OUT", A=address, r=register)

    def ldi(self, register, value):
        self.add("LDI", d=register, K=value)

    def handler(self, vector, register, value):
        """A handler at the vector: it loads a register and returns."""
        self.at(vector).add("RJMP", k=HANDLER - vector - 1)
        self.at(HANDLER).ldi(register, value)
        self.add("RETI")

    def image(self):
        return self.words


async def boot(dut, program):
    """Load the program, come out of power-on reset, and record what the core does.

    The record is a list of (clocks of clk_cpu since the reset, what happened): ("fetch",
    pc) for an instruction that completed, ("ack", vector) for a request served, and
    ("wake",) when sleeping fell.
    """
    load(dut.u_prog, program.image())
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
    record = []

    # What the core is doing is read in the middle of a clock, and recorded once a rising
    # edge of clk_cpu completes it: an instruction held by a stopped clock has not run. Its
    # number is that of the clock it ran in. The clock of the core does not advance while
    # it sleeps, so the wake is told in the clock after the SLEEP.
    async def trace():
        clock, asleep = 0, False
        while True:
            await FallingEdge(dut.clk_sys)
            valid = dut.trace_valid.value == 1
            pc = int(dut.trace_pc.value) if valid else None
            ack = int(dut.irq_ack.value) if dut.rst_n.value == 1 else 0
            await RisingEdge(dut.clk_sys)
            await Timer(1, unit="ns")
            if dut.clk_cpu.value == 1:
                if valid:
                    record.append((clock, "fetch", pc))
                if ack:
                    record.append((clock, "ack", ack.bit_length()))
                clock += 1
            if dut.u_sysctrl.sleeping.value == 1 and not asleep:
                record.append((clock, "asleep"))
            elif dut.u_sysctrl.sleeping.value == 0 and asleep:
                record.append((clock, "wake"))
            asleep = dut.u_sysctrl.sleeping.value == 1

    cocotb.start_soon(trace())
    await FallingEdge(dut.clk_sys)
    return record


async def until(dut, record, kind, *detail, limit=400):
    """Wait for clocks of the core until something of this kind is recorded: an instruction
    at a pc, or a vector served. Returns the clock of the core it happened in."""
    for _ in range(limit):
        for clock, what, *rest in record:
            if what == kind and (not detail or rest == list(detail)):
                return clock
        await RisingEdge(dut.clk_sys)
        await Timer(1, unit="ns")
    raise AssertionError(f"no {kind} {detail} in {limit} clocks; last: {record[-8:]}")


def fetched(record, pc):
    """The clock of the core at which the instruction at pc completed."""
    return [clock for clock, what, *rest in record if what == "fetch" and rest == [pc]]


def acked(record, vector):
    return [clock for clock, what, *rest in record if what == "ack" and rest == [vector]]


def clocks_of(record, kind):
    return [clock for clock, what, *_ in record if what == kind]


async def register(dut, number):
    return int(dut.u_core.u_regs.regs[number - 16].value)


def sleep_program(mode, vector=None, register_mark=17, value=0x5A, sei=True, handler_register=18,
                  handler_value=0x33):
    """SE set, the mode, SLEEP, then a load: the instruction after SLEEP. With a vector, its
    handler loads another register and returns."""
    program = Program()
    program.at(0).add("RJMP", k=MAIN - 1)
    program.at(MAIN)
    if sei:
        program.add("SEI")
    program.ldi(16, 0x01 if mode == IDLE else mode << 1 | 1)
    program.out(SMCR, 16)
    program.add("SLEEP")
    program.ldi(register_mark, value)
    program.add("RJMP", k=-1)
    if vector is not None:
        program.handler(vector, handler_register, handler_value)
    return program


@cocotb.test()
async def test_sleep_with_se_clear_costs_one_clock(dut):
    """SLEEP with SE clear is an instruction of one clock: nothing sleeps (DS p. 35)."""
    program = Program()
    program.at(0).add("SLEEP")
    program.ldi(17, 0x55)
    record = await boot(dut, program)
    await until(dut, record, "fetch", 1)
    assert fetched(record, 0) == [1] and fetched(record, 1) == [2]
    assert not clocks_of(record, "asleep")
    assert await register(dut, 17) == 0x55


@cocotb.test()
@cocotb.parametrize((("mode", "vector"), [(IDLE, 7), (IDLE, 10), (ADC_NR, 10)]))
async def test_a_request_wakes_the_core_and_is_served(dut, mode, vector):
    """From SLEEP to the handler: the core is held four clocks after the wake, then the entry
    takes four (DS p. 21), then the RJMP at the vector two. The request is one of the vectors without logic here: 7 and 10."""
    program = sleep_program(mode, vector)
    record = await boot(dut, program)
    sleep_pc = [pc for pc, word in enumerate(program.words) if word == asm("SLEEP")][0]
    await until(dut, record, "fetch", sleep_pc)
    await until(dut, record, "asleep")
    # The core's clock is stopped: nothing completes for a while.
    for _ in range(4):
        await RisingEdge(dut.clk_sys)
    assert fetched(record, sleep_pc + 1) == []
    assert dut.clk_cpu.value != 1
    dut.irq.value = 1 << vector - 7
    served = await until(dut, record, "ack", vector)
    dut.irq.value = 0
    handler = await until(dut, record, "fetch", HANDLER)
    await until(dut, record, "fetch", sleep_pc + 1)
    wake = clocks_of(record, "wake")[0]
    assert served - wake == RESPONSE_CLOCKS + 1, f"the entry began {served - wake} clocks after the wake"
    assert handler - wake == RESPONSE_CLOCKS + ENTRY_CLOCKS + 1 + 2
    # The instruction after SLEEP runs after the return, and the handler left its mark.
    assert fetched(record, sleep_pc + 1)[0] > handler
    assert await register(dut, 18) == 0x33
    assert await register(dut, 17) == 0x5A
    assert int(dut.u_core.u_data.sp.value) == 0x5F


@cocotb.test()
@cocotb.parametrize(mode=[IDLE, ADC_NR])
async def test_a_wake_with_i_clear_runs_on(dut, mode):
    """With I clear the core wakes and runs the instruction after SLEEP, four clocks later,
    and no vector is served (DS pp. 33, 21)."""
    program = sleep_program(mode, sei=False)
    record = await boot(dut, program)
    sleep_pc = [pc for pc, word in enumerate(program.words) if word == asm("SLEEP")][0]
    await until(dut, record, "asleep")
    dut.irq.value = 1 << 10 - 7
    await until(dut, record, "fetch", sleep_pc + 1)
    wake = clocks_of(record, "wake")[0]
    assert fetched(record, sleep_pc + 1)[0] - wake == RESPONSE_CLOCKS + 1
    assert not [what for _, what, *_ in record if what == "ack"]
    assert await register(dut, 17) == 0x5A
    dut.irq.value = 0


@cocotb.test()
async def test_power_down_stops_the_generated_clocks(dut):
    """Table 8-1: in power-down clkCPU, clkFLASH, clkI/O and clkADC are stopped; the
    oscillator is asked to stop (O11: it has no enable, so this is the request only)."""
    record = await boot(dut, sleep_program(POWER_DOWN))
    await until(dut, record, "asleep")
    await RisingEdge(dut.clk_sys)
    edges = {name: 0 for name in ("clk_cpu", "clk_flash", "clk_io", "clk_adc")}
    for _ in range(6):
        await RisingEdge(dut.clk_sys)
        await FallingEdge(dut.clk_sys)
        for name in edges:
            edges[name] += getattr(dut, name).value == 1
    assert edges == {name: 0 for name in edges}
    assert dut.osc_enable.value == 0
    assert dut.clk_sys.value in (0, 1)


@cocotb.test()
async def test_the_int0_level_wakes_power_down(dut):
    """The low level of PB2 with INT0 in the level mode wakes power-down without a clock
    (DS pp. 34, 46). The handler leaves its mark; the bench lifts the level when the vector
    is served."""
    program = Program()
    program.at(0).add("RJMP", k=MAIN - 1)
    program.at(MAIN).add("SBI", A=EIMSK, b=0)      # INT0 on; EICRA is 0: the level mode
    program.add("SEI")
    program.ldi(16, POWER_DOWN << 1 | 1)           # power-down, SE
    program.out(SMCR, 16)
    program.add("SLEEP")
    program.ldi(17, 0x5A)
    program.add("RJMP", k=-1)
    program.handler(1, 18, 0x33)
    record = await boot(dut, program)
    dut.ext_oe.value = 1 << 2
    dut.ext.value = 1 << 2
    await until(dut, record, "asleep")
    assert dut.clk_io.value != 1
    dut.ext_oe.value = 1 << 2
    dut.ext.value = 0                               # PB2 low
    served = await until(dut, record, "ack", 1)
    wake = clocks_of(record, "wake")[0]
    assert served - wake == RESPONSE_CLOCKS + 1
    dut.ext.value = 1 << 2                          # the level is gone before the return
    await until(dut, record, "fetch", MAIN + 5)
    assert await register(dut, 18) == 0x33
    assert await register(dut, 17) == 0x5A
    assert len(acked(record, 1)) == 1


@cocotb.test()
async def test_a_level_gone_too_early_wakes_without_an_interrupt(dut):
    """A level that is gone before the core runs again wakes it, and no vector is served
    (DS pp. 46, 54)."""
    program = Program()
    program.at(0).add("RJMP", k=MAIN - 1)
    program.at(MAIN).add("SBI", A=EIMSK, b=0)
    program.add("SEI")
    program.ldi(16, POWER_DOWN << 1 | 1)
    program.out(SMCR, 16)
    program.add("SLEEP")
    program.ldi(17, 0x5A)
    program.add("RJMP", k=-1)
    program.handler(1, 18, 0x33)
    record = await boot(dut, program)
    dut.ext_oe.value = 1 << 2
    dut.ext.value = 1 << 2
    await until(dut, record, "asleep")
    dut.ext.value = 0
    await RisingEdge(dut.clk_sys)                   # one clock of clk_sys: the wake is on its way
    dut.ext.value = 1 << 2
    await until(dut, record, "fetch", MAIN + 5)
    assert clocks_of(record, "wake")
    assert not acked(record, 1)
    assert not fetched(record, HANDLER)             # the handler did not run
    assert await register(dut, 17) == 0x5A


@cocotb.test()
@cocotb.parametrize(pulse=[False, True])
async def test_a_pin_change_wakes_power_down(dut, pulse):
    """A change on a pin of PCMSK with PCIE0 set wakes power-down and sets PCIF0 without a
    clock (DS pp. 34, 47). A pulse that is over before the clock runs again wakes too, and
    the flag is still set: the change is what counts (rtl/README.md)."""
    program = Program()
    program.at(0).add("RJMP", k=MAIN - 1)
    program.at(MAIN).ldi(16, 0x01)
    program.out(PCMSK, 16)                          # PB0
    program.add("SBI", A=PCICR, b=0)
    program.add("SEI")
    program.ldi(16, POWER_DOWN << 1 | 1)
    program.out(SMCR, 16)
    program.add("SLEEP")
    program.ldi(17, 0x5A)
    program.add("RJMP", k=-1)
    program.handler(2, 19, 0x44)
    record = await boot(dut, program)
    await until(dut, record, "asleep")
    dut.ext_oe.value = 1 << 0
    dut.ext.value = 1 << 0
    if pulse:
        await RisingEdge(dut.clk_sys)
        dut.ext.value = 0
    served = await until(dut, record, "ack", 2)
    wake = clocks_of(record, "wake")[0]
    assert served - wake == RESPONSE_CLOCKS + 1
    await until(dut, record, "fetch", MAIN + 8)
    assert await register(dut, 19) == 0x44
    assert await register(dut, 17) == 0x5A


@cocotb.test()
@cocotb.parametrize(nops=[0, 2, 3, 8])
async def test_a_program_changes_the_prescaler_inside_the_window(dut, nops):
    """CLKPSR is written in the four clocks after the CCP signature, and not later (DS p. 21).
    The signature itself is a write of one clock."""
    program = Program()
    program.at(0).add("RJMP", k=MAIN - 1)
    program.at(MAIN).ldi(16, 0xD8)
    program.out(CCP, 16)
    for _ in range(nops):
        program.add("NOP")
    program.ldi(17, 0x00)
    program.out(CLKPSR, 17)
    program.add("RJMP", k=-1)
    record = await boot(dut, program)
    ccp_pc = MAIN + 1
    await until(dut, record, "fetch", ccp_pc + 2 + nops)
    for _ in range(4):
        await RisingEdge(dut.clk_sys)
    expected = 0 if nops + 2 <= 4 else 3          # LDI, then OUT in clock nops + 2
    assert int(dut.u_sysctrl.u_clock.clkps.value) == expected, f"with {nops} NOPs"


@cocotb.test()
async def test_a_write_without_the_signature_changes_nothing(dut):
    program = Program()
    program.at(0).add("RJMP", k=MAIN - 1)
    program.at(MAIN).ldi(17, 0x00)
    program.out(CLKPSR, 17)
    program.add("RJMP", k=-1)
    record = await boot(dut, program)
    await until(dut, record, "fetch", MAIN + 1)
    assert int(dut.u_sysctrl.u_clock.clkps.value) == 3


@cocotb.test()
async def test_interrupts_are_ignored_in_the_window(dut):
    """A request that comes up in the four clocks after the signature is served after them:
    the instructions of the window run first (DS p. 21)."""
    program = Program()
    program.at(0).add("RJMP", k=MAIN - 1)
    program.at(MAIN).add("SEI")
    program.ldi(16, 0xD8)
    program.out(CCP, 16)
    program.ldi(17, 0x00)
    program.out(CLKPSR, 17)
    program.ldi(18, 0xAA)
    program.add("RJMP", k=-1)
    program.handler(10, 19, 0x77)
    record = await boot(dut, program)
    await until(dut, record, "fetch", MAIN + 2)          # OUT CCP has completed
    dut.irq.value = 1 << 10 - 7                     # the request comes up inside the window
    await until(dut, record, "fetch", MAIN + 4)
    served = await until(dut, record, "ack", 10)
    dut.irq.value = 0
    await until(dut, record, "fetch", HANDLER)
    assert fetched(record, MAIN + 3) and fetched(record, MAIN + 4), "the window's instructions ran"
    assert fetched(record, MAIN + 3)[0] < served
    assert fetched(record, MAIN + 4)[0] < served
    assert fetched(record, MAIN + 5), "the request was not served after the window"
    assert await register(dut, 19) == 0x77 and await register(dut, 18) == 0xAA


@cocotb.test()
async def test_wdr_restarts_the_watchdog(dut):
    """WDR from a program keeps the watchdog, in interrupt mode, from a time-out; when the
    WDRs stop, the vector is served a period later (DS p. 43). The watchdog's wake from
    power-down is an open row (O2); this runs in idle."""
    program = Program()
    program.at(0).add("RJMP", k=MAIN - 1)
    program.at(MAIN).ldi(16, 0x40)                   # WDIE: interrupt mode, 2K clocks
    program.out(WDTCSR, 16)
    program.add("SEI")
    loop = program.pc
    program.add("WDR")
    program.add("SBIS", A=0x1F, b=0)                 # leaves the loop when the bench sets the bit
    program.add("RJMP", k=loop - program.pc - 1)
    program.ldi(17, 0x55)
    program.add("RJMP", k=-1)
    program.handler(8, 18, 0x66)
    record = await boot(dut, program)
    dut.u_port.mem[0x1F].value = 0
    await until(dut, record, "fetch", loop)
    for _ in range(1500):                            # three periods of the watchdog, WDR all along
        await RisingEdge(dut.clk_cpu)
    assert not acked(record, 8), "the watchdog timed out although WDR ran"
    assert int(dut.u_sysctrl.u_watchdog.wdif.value) == 0
    dut.u_port.mem[0x1F].value = 1
    await until(dut, record, "fetch", loop + 4)
    await until(dut, record, "ack", 8, limit=4000)
    await until(dut, record, "fetch", HANDLER)
    assert await register(dut, 18) == 0x66
    assert await register(dut, 17) == 0x55
