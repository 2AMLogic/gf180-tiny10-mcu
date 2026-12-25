"""Reset, instruction fetch and byte reads on the shared program memory port.

"DS" is Microchip data sheet DS40002060A.

Every check names the clock it applies to. Nothing here waits for a value to
appear, so a result that is one clock early or late fails.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge
from prog_image import WORDS, load

# 512 different instructions. The low byte is 0x80 or more and the high byte is
# less, and the four bytes of a 32-bit word all differ, so a swapped half, a
# swapped byte or a neighboring address always shows.
IMAGE = [((i >> 7) << 5 | i & 0x1F) << 8 | 0x80 | i & 0x7F for i in range(WORDS)]
BYTES = [byte for instr in IMAGE for byte in (instr & 0xFF, instr >> 8)]
assert len(set(IMAGE)) == WORDS
assert all(len(set(BYTES[n : n + 4])) == 4 for n in range(0, len(BYTES), 4))


async def clock(dut, rst_n=1, read=None, hold=0, jump=None, register=None):
    """Run one clock. Inputs change after its rising edge; the caller sees it at mid-clock.

    `read` asks for program byte `n`. `register` asks for byte `value` of the lock,
    configuration, calibration and signature registers instead: the core asks for
    them the same way, and the memory is left alone.
    """
    await RisingEdge(dut.clk)
    dut.rst_n.value = rst_n
    dut.hold.value = hold
    dut.byte_req.value = int(read is not None or register is not None)
    dut.byte_addr.value = read or 0
    dut.byte_nvm.value = int(register is not None)
    dut.nvm_rdata.value = register or 0
    dut.jump.value = int(jump is not None)
    dut.target.value = jump or 0
    await FallingEdge(dut.clk)


def expect(dut, pc=None, byte=None, value=None):
    """This clock executes the instruction at `pc` and returns byte `byte`: a program byte, or
    `value` from the registers; None is neither."""
    assert dut.instr_valid.value == int(pc is not None), (
        f"instr_valid, expected pc {pc}"
    )
    if pc is not None:
        assert dut.instr_pc.value == pc
        assert dut.fetch_pc.value == (pc + 1) % WORDS
        assert dut.instr.value == IMAGE[pc], f"instruction at {pc:#05x}"
    assert dut.byte_valid.value == int(byte is not None), (
        f"byte_valid, expected byte {byte}"
    )
    if byte is not None:
        expected = BYTES[byte] if value is None else value
        assert dut.byte_data.value == expected, f"byte {byte:#05x}"


async def reset(dut, clocks=1):
    """Hold reset, then run the first clock out of reset, which fetches address 0."""
    for n in range(clocks):
        await clock(dut, rst_n=0)
        assert dut.mem_cen.value == 1, "chip enable must stay high in reset"
        if n:  # reset is synchronous: it takes effect at the end of its first clock
            expect(dut)
    await clock(dut)
    expect(dut)


async def start(dut):
    Clock(dut.clk, 125, unit="ns").start()
    load(dut.u_prog, IMAGE)
    await reset(dut, clocks=3)


@cocotb.test()
async def test_fetches_every_address_in_order(dut):
    """From 0x000 (DS p. 37), one instruction per clock, to 0x1FF and then 0x000 again.

    The wrap is our reading of the 9-bit program counter; see rtl/README.md.
    """
    await start(dut)
    for n in range(WORDS + 3):
        await clock(dut)
        expect(dut, pc=n % WORDS)


@cocotb.test()
@cocotb.parametrize(clocks_run=[1, 2, 7], read=[None, 0x3FE])
async def test_reset_again_mid_run(dut, clocks_run, read):
    """A one-clock reset restarts at 0x000 with the same timing, even during a byte read."""
    await start(dut)
    for pc in range(clocks_run):
        await clock(dut, read=read if pc == clocks_run - 1 else None)
        expect(dut, pc=pc)
    await reset(dut)
    for pc in range(4):
        await clock(dut)
        expect(dut, pc=pc)


@cocotb.test()
async def test_reads_every_program_byte(dut):
    """Bytes 0x000 to 0x3FF, low byte of each instruction first (DS pp. 25, 119)."""
    await start(dut)
    for n in range(len(BYTES)):
        await clock(dut, read=n)
        expect(dut, pc=n % WORDS)
        await clock(dut)
        expect(dut, byte=n)


@cocotb.test()
@cocotb.parametrize(
    pc=[4, 5],
    # A distant word, the word holding 4 and 5, and the word holding 6 and 7: the
    # instruction that waits may or may not be in the word that is read.
    first=[0x3FE, 0x008, 0x00C],
    reads=[1, 2],
)
async def test_byte_read_delays_fetch_one_clock(dut, pc, first, reads):
    """Each byte read goes first and costs exactly one clock (DS p. 115)."""
    await start(dut)
    for n in range(pc):
        await clock(dut)
        expect(dut, pc=n)

    # The instruction at `pc` executes while the first read is requested.
    await clock(dut, read=first)
    expect(dut, pc=pc)
    # Each byte arrives on the clock after its request, and nothing executes.
    for n in range(reads):
        await clock(dut, read=first + 1 if n + 1 < reads else None)
        expect(dut, byte=first + n)
    # The next instruction is `reads` clocks late. None is lost or repeated.
    for n in range(pc + 1, pc + 5):
        await clock(dut)
        expect(dut, pc=n)


@cocotb.test()
@cocotb.parametrize(pc=[4, 5])
async def test_register_byte_read_leaves_the_memory_idle(dut, pc):
    """A byte at data 0x3F00 to 0x3FC3 is in registers, not in the memory (DS pp. 25, 115-118).

    The request keeps the chip enable high. The byte on nvm_rdata in the clock of the
    request comes back in the next clock, and the fetch waits that clock, as it does for
    a byte of the program: the data sheet delays the CPU for any byte of the non-volatile
    memory.
    """
    await start(dut)
    for n in range(pc):
        await clock(dut)
        expect(dut, pc=n)

    await clock(dut, register=0xA5)
    expect(dut, pc=pc)
    assert dut.mem_cen.value == 1, "the request must not read the memory"
    await clock(dut)
    assert dut.mem_cen.value == 0, "the clock after the request fetches again"
    expect(dut, byte=0, value=0xA5)
    for n in range(pc + 1, pc + 4):
        await clock(dut)
        expect(dut, pc=n)

    # Two in a row, as the core asks when a program reads the three signature bytes.
    await clock(dut, register=0x10)
    expect(dut, pc=pc + 4)
    assert dut.mem_cen.value == 1
    await clock(dut, register=0x54)
    expect(dut, byte=0, value=0x10)
    assert dut.mem_cen.value == 1
    await clock(dut)
    expect(dut, byte=0, value=0x54)
    for n in range(pc + 5, pc + 8):
        await clock(dut)
        expect(dut, pc=n)


@cocotb.test()
@cocotb.parametrize(pc=[4, 5], holds=[1, 2], read=[None, 0x3FE, 0x008])
async def test_hold_keeps_the_instruction(dut, pc, holds, read):
    """Each clock of hold costs one clock and leaves the memory idle, also before a byte read."""
    await start(dut)
    for n in range(pc):
        await clock(dut)
        expect(dut, pc=n)

    for n in range(holds):
        await clock(dut, hold=1)
        expect(dut, pc=pc)
        assert dut.waited.value == n
        assert dut.mem_cen.value == 1, "a held clock must not read"
    await clock(dut, read=read)  # its last clock
    expect(dut, pc=pc)
    assert dut.waited.value == holds
    if read is not None:
        await clock(dut)
        expect(dut, byte=read)
    for n in range(pc + 1, pc + 5):
        await clock(dut)
        expect(dut, pc=n)
        assert dut.waited.value == 0


@cocotb.test()
@cocotb.parametrize(pc=[4, 5], holds=[0, 1, 4])
async def test_jump(dut, pc, holds):
    """The target runs two clocks after the clock of the jump, for every target (DS p. 159).

    The clock between them executes nothing, and still shows the address of the jump.
    """
    await start(dut)
    for target in range(WORDS):
        await reset(dut)
        for _ in range(pc):
            await clock(dut)
        for _ in range(holds):  # as in a call or a return
            await clock(dut, hold=1)
        await clock(dut, jump=target)
        expect(dut, pc=pc)
        await clock(dut)
        expect(dut)
        assert dut.instr_pc.value == pc
        for n in range(target, target + 3):
            await clock(dut)
            expect(dut, pc=n % WORDS)


@cocotb.test()
async def test_jumps_in_a_row(dut):
    """Each jump takes two clocks, also to itself."""
    await start(dut)
    await clock(dut, jump=0x123)
    expect(dut, pc=0)
    for here, there in ((0x123, 0x0FE), (0x0FE, 0x0FE), (0x0FE, 0x1FF), (0x1FF, 0x000)):
        await clock(dut)
        expect(dut)
        await clock(dut, jump=there)
        expect(dut, pc=here)
    await clock(dut)
    expect(dut)
    await clock(dut)
    expect(dut, pc=0)


@cocotb.test()
@cocotb.parametrize(after=[0, 1])
async def test_reset_during_jump(dut, after):
    """Reset wins over a jump, in the clock of the jump and in the next one."""
    await start(dut)
    await clock(dut)
    if after:
        await clock(dut, jump=0x155)
        await clock(dut, rst_n=0)
    else:
        await clock(dut, rst_n=0, jump=0x155)
    await clock(dut)
    expect(dut)
    for pc in range(3):
        await clock(dut)
        expect(dut, pc=pc)


@cocotb.test()
async def test_reset_during_hold(dut):
    """Reset wins over hold."""
    await start(dut)
    await clock(dut)
    await clock(dut, hold=1)
    await clock(dut, rst_n=0, hold=1)
    await clock(dut)
    expect(dut)
    for pc in range(3):
        await clock(dut)
        expect(dut, pc=pc)
