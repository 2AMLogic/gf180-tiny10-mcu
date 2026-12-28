"""Run programs on the core and compare its whole state after every instruction."""

from dataclasses import dataclass

from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge
from isa import FLAGS, asm
from model import BUS, POINTERS, RAM, flow, return_address, transfer
from prog_image import WORDS, load

# What RAM and the test registers hold when a program starts. All differ.
INITIAL = {address: address ^ 0xA5 for address in (*BUS, *RAM)}

NOP = asm("NOP")
ENTRY_CLOCKS = 4  # of an interrupt, DS40002060A p. 21


def register_value(number):
    """Arbitrary initial byte for R16 + number in the compiled programs."""
    return 0x11 * number ^ 0x5A


async def start(dut, program, mem=INITIAL):
    """Load, reset, and stop in the first clock out of reset, which only fetches."""
    dut.rst_n.value = 0
    dut.irq.value = 0
    Clock(dut.clk, 125, unit="ns").start()
    await restart(dut, program, mem, clocks=3)


async def restart(dut, program, mem=INITIAL, clocks=3):
    """As start(), when the clock is running already. Reset lasts `clocks` clocks."""
    await RisingEdge(dut.clk)
    dut.rst_n.value = 0
    dut.irq.value = 0
    await RisingEdge(dut.clk)  # an instruction may still complete at this edge
    load(dut.u_prog, program)
    for address in BUS:
        dut.u_port.mem[address].value = mem[address]
    for address in RAM:
        dut.u_core.u_data.u_ram.mem[address - RAM.start].value = mem[address]
    for _ in range(clocks - 1):
        await RisingEdge(dut.clk)
    dut.rst_n.value = 1
    await FallingEdge(dut.clk)
    assert dut.trace_valid.value == 0


@dataclass(frozen=True)
class Step:
    """One instruction or interrupt entry, its bus access, and the state it leaves."""

    text: str
    pc: int  # its address, or for an entry the address to return to
    executes: bool
    clocks: int
    vector: int | None  # the interrupt that this entry serves
    read: int | None  # the I/O address it reads over the bus
    write: tuple | None  # the I/O address and bit mask it writes over the bus
    bus_clock: int  # the clock in which it does either
    regs: dict
    sreg: int
    sp: int
    mem: dict  # RAM and the test registers, by data address


class Program:
    """Instructions in the order in which they run, each with the state it should leave.

    Each one goes to the address that the one before it leads to. An address can
    come up again, with the same instruction. `tail` is instruction words for the end
    of program memory, which are only data. `mem` is what RAM and the test registers
    hold at first, where it is not INITIAL.
    """

    def __init__(self, tail=(), mem=()):
        self.steps = []
        self.words = dict(enumerate(tail, WORDS - len(tail)))  # by address
        self.changes = {}  # (step number, clock): the requests that change in that clock
        self.levels = set()  # requests that stay when they are served
        self.pc = 0  # where the next instruction goes
        self.one_more = False  # an instruction has to run before an interrupt
        self.regs = {}  # known registers by number, 16 to 31
        self.sreg = 0  # as reset leaves it, DS p. 22
        self.sp = 0x005F  # likewise
        self.mem = self.initial = {**INITIAL, **dict(mem)}

    def add(self, text, word, regs=(), sreg=None, executes=True, *, to=None, one_more=False,
            **details):  # fmt: skip
        """Append an instruction. Name only what it changes, and any bus access.

        `to` is the address that follows, if it is not the next one.
        """
        pc = self.pc
        self.place(pc, word)
        self.pc = (pc + 1) % WORDS if to is None else to
        self.one_more = one_more
        self._append(text, pc, executes, regs, sreg, **details)

    def _append(self, text, pc, executes, regs=(), sreg=None, *, clocks=1, sp=None, mem=(),
                vector=None, read=None, write=None, bus_clock=None):  # fmt: skip
        self.regs = {**self.regs, **dict(regs)}
        self.sreg = self.sreg if sreg is None else sreg
        self.sp = self.sp if sp is None else sp
        self.mem = {**self.mem, **dict(mem)}
        self.steps.append(
            Step(f"{text} at {pc:#05x}", pc, executes, clocks, vector, read, write,
                 bus_clock or clocks, self.regs, self.sreg, self.sp, self.mem)
        )  # fmt: skip

    def place(self, address, word):
        """Put a word in program memory, whether or not it runs."""
        assert self.words.setdefault(address, word) == word, f"{address:#05x} is in use"

    def request(self, *vectors, clock=1, level=False):
        """Raise these interrupt requests in this clock of the last step.

        They stay up until they are served, or if `level` is set, until withdraw().
        """
        self.changes.setdefault((len(self.steps) - 1, clock), []).append((True, vectors))
        self.levels = self.levels | set(vectors) if level else self.levels - set(vectors)

    def withdraw(self, *vectors, clock=1):
        self.changes.setdefault((len(self.steps) - 1, clock), []).append((False, vectors))

    def interrupt(self, vector):
        """The core serves this request here. The next instruction is the one at its vector."""
        back, self.pc, self.one_more = self.pc, vector, False
        self._append(f"interrupt {vector}", back, False, sreg=self.sreg & 0x7F, vector=vector,
                     clocks=ENTRY_CLOCKS, **return_address(back, self.sp))  # fmt: skip

    def add_data(self, mnemonic, **operands):
        """Append a load or store with the result that model.py works out."""
        change = transfer(mnemonic, operands, self, self.image())
        self.add(f"{mnemonic} {operands}", asm(mnemonic, **operands), **change)

    def add_flow(self, mnemonic, **operands):
        """Append a jump, skip, call or return, likewise."""
        word = asm(mnemonic, **operands)
        self.add(f"{mnemonic} {operands}", word, **flow(mnemonic, operands, self))

    def ldi(self, d, value):
        self.add(f"LDI R{d}, {value:#04x}", asm("LDI", d=d, K=value), {d: value})

    def point(self, pointer, address):
        """Set X, Y or Z."""
        low = POINTERS[pointer]
        self.ldi(low, address & 0xFF)
        self.ldi(low + 1, address >> 8)

    def fill_registers(self):
        """Give each register its own value, so that a stray write shows."""
        for d in range(16, 32):
            self.ldi(d, 0x11 * (d - 16) ^ 0x5A)

    def set_sreg(self, value):
        for s in range(8):
            mnemonic = "BSET" if value >> s & 1 else "BCLR"
            sreg = self.sreg & ~(1 << s) | value & 1 << s
            word = asm(mnemonic, s=s)
            self.add(f"{mnemonic} {s}", word, sreg=sreg, one_more=word == asm("SEI"))

    def image(self):
        """The 512 instructions, with NOP where nothing has been placed."""
        words = [NOP] * WORDS
        for address, word in self.words.items():
            words[address] = word
        return words

    async def run(self, dut, reset=start):
        """Run from reset. Every instruction must start and complete in its own clocks."""
        await reset(dut, self.image(), self.initial)
        requests = set()
        served = None
        for number, step in enumerate(self.steps):
            for clock in range(1, step.clocks + 1):
                changes = self.changes.get((number, clock), ())
                if changes or served:
                    await RisingEdge(dut.clk)  # a peripheral changes them after an edge
                    requests -= {served} - self.levels
                    for up, vectors in changes:
                        requests = requests | set(vectors) if up else requests - set(vectors)
                    dut.irq.value = sum(1 << vector - 1 for vector in requests)
                await FallingEdge(dut.clk)
                if clock == 1 and number:
                    self._check_state(dut, self.steps[number - 1])
                self._check_clock(dut, step, clock)
                served = step.vector if clock == 1 else None
        await FallingEdge(dut.clk)
        self._check_state(dut, self.steps[-1])

    @staticmethod
    def _check_clock(dut, step, clock):
        """It completes in its last clock, and uses the bus and the acknowledge in only one."""
        name = f"{step.text}, clock {clock} of {step.clocks}"
        last = clock == step.clocks
        assert dut.trace_valid.value == (step.executes and last), f"{name}: trace_valid"
        assert not last or dut.trace_pc.value == step.pc, f"{name}: trace_pc"
        ack = 1 << step.vector - 1 if step.vector and clock == 1 else 0
        assert dut.irq_ack.value == ack, f"{name}: irq_ack"
        on_bus = clock == step.bus_clock
        read = step.read if on_bus else None
        address, mask = step.write if on_bus and step.write else (None, 0)
        assert dut.io_read.value == (read is not None), f"{name}: io_read"
        assert dut.io_wmask.value == mask, f"{name}: io_wmask"
        for expected in (read, address):
            assert expected is None or dut.io_addr.value == expected, f"{name}: io_addr"

    @staticmethod
    def _check_state(dut, step):
        name = step.text
        got = {n: int(dut.u_core.u_regs.regs[n - 16].value) for n in step.regs}
        wrong = {
            f"R{n}": f"{got[n]:#04x}, not {v:#04x}" for n, v in step.regs.items() if got[n] != v
        }
        assert not wrong, f"{name}: {wrong}"
        got = int(dut.u_core.sreg.value)
        assert got == step.sreg, f"{name}: {FLAGS} is {got:08b}, not {step.sreg:08b}"
        got = int(dut.u_core.u_data.sp.value)
        assert got == step.sp, f"{name}: SP is {got:#06x}, not {step.sp:#06x}"
        got = dut.io.value.to_unsigned().to_bytes(len(BUS), "little")
        got += dut.ram.value.to_unsigned().to_bytes(len(RAM), "little")
        wrong = {
            f"{address:#06x}": f"{value:#04x}, not {step.mem[address]:#04x}"
            for address, value in zip((*BUS, *RAM), got, strict=True)
            if value != step.mem[address]
        }
        assert not wrong, f"{name}: {wrong}"
