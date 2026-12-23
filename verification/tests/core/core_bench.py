"""Run programs on the core and compare its whole state after every instruction."""

from dataclasses import dataclass

from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge
from isa import FLAGS, asm
from model import BUS, POINTERS, RAM, transfer
from prog_image import WORDS, load

# What RAM and the test registers hold when a program starts. All differ.
INITIAL = {address: address ^ 0xA5 for address in (*BUS, *RAM)}


async def start(dut, program, mem=INITIAL):
    """Load, reset, and stop in the first clock out of reset, which only fetches."""
    dut.rst_n.value = 0
    Clock(dut.clk, 125, unit="ns").start()
    await restart(dut, program, mem, clocks=3)


async def restart(dut, program, mem=INITIAL, clocks=3):
    """As start(), when the clock is running already. Reset lasts `clocks` clocks."""
    await RisingEdge(dut.clk)
    dut.rst_n.value = 0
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
    """One instruction, what it does on the peripheral bus, and the state it leaves."""

    text: str
    word: int
    executes: bool
    clocks: int
    read: int | None  # the I/O address it reads over the bus
    write: tuple | None  # the I/O address and bit mask it writes over the bus
    regs: dict
    sreg: int
    sp: int
    mem: dict  # RAM and the test registers, by data address


class Program:
    """Instructions, each with the state it should leave behind.

    `tail` is instruction words for the end of program memory, which are only data.
    `mem` is what RAM and the test registers hold at first, where it is not INITIAL.
    """

    def __init__(self, tail=(), mem=()):
        self.steps = []
        self.tail = list(tail)
        self.regs = {}  # known registers by number, 16 to 31
        self.sreg = 0  # as reset leaves it, DS p. 22
        self.sp = 0x005F  # likewise
        self.mem = self.initial = {**INITIAL, **dict(mem)}

    def add(self, text, word, regs=(), sreg=None, executes=True, *,
            clocks=1, sp=None, mem=(), read=None, write=None):  # fmt: skip
        """Append an instruction. Name only what it changes, and any bus access."""
        self.regs = {**self.regs, **dict(regs)}
        self.sreg = self.sreg if sreg is None else sreg
        self.sp = self.sp if sp is None else sp
        self.mem = {**self.mem, **dict(mem)}
        self.steps.append(
            Step(text, word, executes, clocks, read, write, self.regs, self.sreg, self.sp, self.mem)
        )

    def add_data(self, mnemonic, **operands):
        """Append a load or store with the result that model.py works out."""
        change = transfer(mnemonic, operands, self, self.image())
        self.add(f"{mnemonic} {operands}", asm(mnemonic, **operands), **change)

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
            self.add(f"{mnemonic} {s}", asm(mnemonic, s=s), sreg=sreg)

    def image(self):
        """The 512 instructions, with NOP between the program and the tail."""
        words = [step.word for step in self.steps]
        return words + [asm("NOP")] * (WORDS - len(words) - len(self.tail)) + self.tail

    async def run(self, dut, reset=start):
        """Run from reset. Every instruction must start and complete in its own clocks."""
        await reset(dut, self.image(), self.initial)
        await FallingEdge(dut.clk)
        for pc, step in enumerate(self.steps):
            await self._run_step(dut, f"{step.text} at {pc:#05x}", pc, step)

    async def _run_step(self, dut, name, pc, step):
        for clock in range(1, step.clocks + 1):
            # It completes, and uses the peripheral bus, in its last clock only.
            last = clock == step.clocks
            assert dut.trace_valid.value == (step.executes and last), (
                f"{name}: trace_valid in clock {clock} of {step.clocks}"
            )
            assert not last or dut.trace_pc.value == pc, f"{name} is not in its clock"
            read = step.read if last else None
            address, mask = step.write if last and step.write else (None, 0)
            assert dut.io_read.value == (read is not None), f"{name}: io_read in clock {clock}"
            assert dut.io_wmask.value == mask, f"{name}: io_wmask in clock {clock}"
            for expected in (read, address):
                assert expected is None or dut.io_addr.value == expected, f"{name}: io_addr"
            await FallingEdge(dut.clk)
        self._check_state(dut, name, step)

    @staticmethod
    def _check_state(dut, name, step):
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
