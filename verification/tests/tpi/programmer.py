"""A programmer for the port that uses only the pins, as the data sheet asks.

"DS" is DS40002060A, chapter 15. The pins are PB0 (TPIDATA), PB1 (TPICLK) and
PB3 (RESET). A frame is a start bit, eight data bits least significant first, an
even parity bit and two stop bits (DS p. 106). The programmer changes the data at
falling edges of its clock and samples at rising edges (DS p. 107); here it
changes the data just after a falling edge and samples just after a rising one.

It keeps RESET and TPICLK driven all the time, and TPIDATA while it sends.
"""

from cocotb.triggers import Timer

DATA, TPICLK, RESET = 0, 1, 3  # bits of ext
SLD, SLD_PI, SIN, SOUT = 0x20, 0x24, 0x10, 0x90
SSTCS, SST, SST_PI, SLDCS, SSTPR, SKEY = 0xC0, 0x60, 0x64, 0x80, 0x68, 0xE0
TPIIR, TPIPCR, TPISR = 0x0F, 0x02, 0x00
NVMCSR, NVMCMD = 0x32, 0x33
NO_OPERATION, CHIP_ERASE, SECTION_ERASE, WORD_WRITE = 0x00, 0x10, 0x14, 0x1D
KEY = (0xFF, 0x88, 0xD8, 0xCD, 0x45, 0xAB, 0x89, 0x12)  # Table 15-10, least significant byte first
CODE = 0x4000  # the program memory in the data space
PERIOD = 500  # ns: 2 MHz, the limit (DS p. 129)
T_RST = 1000  # ns to wait after RESET goes low: 700 ns at 3 V (DS Table 17-4)
WORDS = 256


def sio(address):
    """The six bits of an I/O address as SIN and SOUT carry them: around the fixed bit."""
    return (address & 0x30) << 1 | address & 0x0F


def frame(byte, parity=None, stops=(1, 1)):
    """The twelve bits of a frame, in the order they go. `parity` and `stops` are there to be wrong."""
    data = [(byte >> n) & 1 for n in range(8)]
    if parity is None:
        parity = sum(data) % 2
    return [0, *data, parity, *stops]


class Programmer:
    def __init__(self, dut, period=PERIOD):
        self.dut = dut
        self.half = period / 2
        self.ext = {RESET: 1, TPICLK: 1, DATA: 1}
        self.oe = {RESET: 1, TPICLK: 1, DATA: 0}
        self.idle_bits = None  # idle bit times before the last reply
        self.oe_samples = []  # the port's output enable on PB0, at the sampling edges of the last reply

    # ---- the pins ----
    def pin(self, n, level):
        self.ext[n] = level & 1

    def drive(self, n, on):
        self.oe[n] = bool(on)

    async def apply(self, settle=1):
        """Put the pins as they are now, and let them settle for `settle` ns."""
        self.dut.ext.value = sum(level << n for n, level in self.ext.items())
        self.dut.ext_oe.value = sum(on << n for n, on in self.oe.items())
        await Timer(settle, unit="ns")

    def seen(self, n):
        return int(self.dut.pin.value) >> n & 1

    async def clock(self, n=1):
        """`n` clock periods with TPIDATA as it is."""
        for _ in range(n):
            self.pin(TPICLK, 0)
            await self.apply()
            await Timer(self.half - 1, unit="ns")
            self.pin(TPICLK, 1)
            await self.apply()
            await Timer(self.half - 1, unit="ns")

    async def sample(self):
        """One clock with the line released; returns what is on PB0 at the rising edge."""
        self.drive(DATA, False)
        self.pin(TPICLK, 0)
        await self.apply(2)  # after the falling edge: the port may have changed the line
        await Timer(self.half - 2, unit="ns")
        self.pin(TPICLK, 1)
        await self.apply(2)  # after the rising edge
        level = self.seen(DATA)
        self.oe_samples.append(int(self.dut.pb_oe.value) & 1)
        await Timer(self.half - 2, unit="ns")
        return level

    async def send_frame(self, bits):
        """Send twelve bits, driving the line. The last clock leaves it high."""
        self.drive(DATA, True)
        for bit in bits:
            self.pin(TPICLK, 0)
            self.pin(DATA, bit)
            await self.apply()
            await Timer(self.half - 1, unit="ns")
            self.pin(TPICLK, 1)
            await self.apply()
            await Timer(self.half - 1, unit="ns")
        self.drive(DATA, False)  # released: the port may answer

    async def send(self, *bytes):
        """Send a message, then two idle bits. The port takes the last byte in the first
        clock after its frame, and the program memory a write in the second."""
        for byte in bytes:
            await self.send_frame(frame(byte))
        await self.clock(2)

    async def ask(self, instruction):
        """Send an instruction that is answered, and receive the reply. No idle bits are
        clocked in between, so that receive() counts all of them."""
        await self.send_frame(frame(instruction))
        return await self.receive()

    async def break_(self):
        """BREAK: twelve bits of zero, then one idle bit (DS pp. 106, 109)."""
        await self.send_frame([0] * 12)
        self.pin(DATA, 1)
        self.drive(DATA, True)
        await self.clock()
        self.drive(DATA, False)

    async def receive(self, wait=200):
        """Wait up to `wait` bit times for a reply, then read its twelve bits.

        Returns the byte, or None when no start bit came. Counts the idle bit times
        from the release of the line to the start bit, and keeps what the port did
        with its output enable.
        """
        self.oe_samples = []
        idle = 0
        while True:
            if await self.sample() == 0:
                break
            idle += 1
            if idle >= wait:
                self.idle_bits = None
                return None
        bits = [0] + [await self.sample() for _ in range(11)]
        self.idle_bits = idle
        byte = sum(bit << n for n, bit in enumerate(bits[1:9]))
        assert bits[9] == sum(bits[1:9]) % 2, f"parity of the reply {byte:#04x}"
        assert bits[10] == 1 and bits[11] == 1, f"stop bits of the reply {byte:#04x}"
        return byte

    # ---- the session ----
    async def begin(self, key=True, guard=0):
        """RESET low, TPIDATA high for sixteen clocks, two BREAKs (DS p. 105), the guard time and the key."""
        self.pin(RESET, 0)
        self.pin(DATA, 1)
        self.drive(DATA, True)
        await self.apply()
        await Timer(T_RST, unit="ns")
        await self.clock(16)
        self.drive(DATA, False)
        await self.break_()
        await self.break_()
        if guard is not None:
            await self.css_write(TPIPCR, guard)
        if key:
            await self.enable()

    async def end(self):
        """Disable NVM programming and release RESET (DS p. 122)."""
        await self.css_write(TPISR, 0)
        await self.release()

    async def release(self):
        self.drive(DATA, False)
        self.pin(RESET, 1)
        await self.apply()

    # ---- instructions ----
    async def enable(self):
        await self.send(SKEY, *KEY)

    async def css(self, address):
        return await self.ask(SLDCS | address)

    async def css_write(self, address, byte):
        await self.send(SSTCS | address, byte)

    async def io_read(self, address):
        return await self.ask(SIN | sio(address))

    async def io_write(self, address, byte):
        await self.send(SOUT | sio(address), byte)

    async def point(self, address):
        await self.send(SSTPR, address & 0xFF, SSTPR | 1, address >> 8)

    async def load(self, address, count=1):
        """`count` bytes from the data space, through the Pointer Register."""
        await self.point(address)
        return [await self.ask(SLD_PI) for _ in range(count)]

    async def store(self, address, *bytes):
        """Write bytes to the data space through the Pointer Register."""
        await self.point(address)
        for byte in bytes:
            await self.send(SST_PI, byte)

    async def command(self, code):
        await self.io_write(NVMCMD, code)

    async def poll(self):
        """Read NVMCSR until it is not busy. Returns how many reads were busy."""
        busy = 0
        while await self.io_read(NVMCSR) & 0x80:
            busy += 1
            assert busy < 100, "the controller stays busy"
        return busy

    async def erase(self, command, address=CODE):
        """Start an erase with a byte to the high byte of a word (DS p. 120). Returns the busy polls."""
        await self.command(command)
        await self.point(address | 1)
        await self.send(SST, 0xFF)
        return await self.poll()

    async def write_word(self, address, low, high):
        """The word write of DS p. 120: the low byte, then the high one."""
        await self.command(WORD_WRITE)
        await self.point(address)
        await self.send(SST_PI, low, SST_PI, high)
        await self.poll()

    async def program(self, words):
        """Write a program, one 16-bit word after the other from 0x000, and poll at the end."""
        await self.command(WORD_WRITE)
        await self.point(CODE)
        for word in words:
            await self.send(SST_PI, word & 0xFF, SST_PI, word >> 8)
        await self.poll()
