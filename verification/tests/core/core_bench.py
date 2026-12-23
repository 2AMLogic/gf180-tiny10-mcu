"""Run programs on the core and compare its whole state after every instruction."""

from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge
from isa import FLAGS, asm
from prog_image import WORDS, load


async def start(dut, program):
    """Load, reset, and stop in the first clock out of reset, which only fetches."""
    dut.rst_n.value = 0
    Clock(dut.clk, 125, unit="ns").start()
    await restart(dut, program)


async def restart(dut, program):
    """As start(), when the clock is running already."""
    await RisingEdge(dut.clk)
    dut.rst_n.value = 0
    load(dut.u_prog, program)
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.rst_n.value = 1
    await FallingEdge(dut.clk)
    assert dut.trace_valid.value == 0


class Program:
    """Instructions, each with the registers and SREG it should leave behind."""

    def __init__(self):
        self.steps = []
        self.regs = {}  # known registers by number, 16 to 31
        self.sreg = 0  # as reset leaves it, DS p. 22

    def add(self, text, word, regs=(), sreg=None, executes=True):
        """Append an instruction. Name only what it changes."""
        self.regs = {**self.regs, **dict(regs)}
        self.sreg = self.sreg if sreg is None else sreg
        self.steps.append((text, word, self.regs, self.sreg, executes))

    def ldi(self, d, value):
        self.add(f"LDI R{d}, {value:#04x}", asm("LDI", d=d, K=value), {d: value})

    def fill_registers(self):
        """Give each register its own value, so that a stray write shows."""
        for d in range(16, 32):
            self.ldi(d, 0x11 * (d - 16) ^ 0x5A)

    def set_sreg(self, value):
        for s in range(8):
            mnemonic = "BSET" if value >> s & 1 else "BCLR"
            sreg = self.sreg & ~(1 << s) | value & 1 << s
            self.add(f"{mnemonic} {s}", asm(mnemonic, s=s), sreg=sreg)

    async def run(self, dut):
        """Run from reset. Instruction i must execute in clock i + 1 and nowhere else."""
        words = [word for _, word, *_ in self.steps]
        await start(dut, words + [asm("NOP")] * (WORDS - len(words)))
        await FallingEdge(dut.clk)
        for pc, (text, _, regs, sreg, executes) in enumerate(self.steps):
            assert dut.trace_valid.value == executes, f"{text} at {pc:#05x}: trace_valid"
            assert dut.trace_pc.value == pc, f"{text} at {pc:#05x} is not in its clock"
            await FallingEdge(dut.clk)
            got = {n: int(dut.u_core.u_regs.regs[n - 16].value) for n in regs}
            wrong = {
                f"R{n}": f"{got[n]:#04x}, not {regs[n]:#04x}" for n in regs if got[n] != regs[n]
            }
            assert not wrong, f"{text} at {pc:#05x}: {wrong}"
            got = int(dut.u_core.sreg.value)
            assert got == sreg, f"{text} at {pc:#05x}: {FLAGS} is {got:08b}, not {sreg:08b}"
