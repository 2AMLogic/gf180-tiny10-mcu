# rtl

Verilog sources for synthesis. Simulation models are in `verification/models/`.

| File | What it is |
|---|---|
| `core.v` | The CPU core and the status register. It fetches in sequence and executes `NOP` and the instructions of `alu.v` and `data_access.v`. |
| `alu.v` | Decode, result and flags of the 28 register, ALU and status-bit encodings |
| `data_access.v` | Decode, clocks and addresses of the 26 load, store, stack and I/O encodings, and the stack pointer |
| `data_ram.v` | The 32 bytes of data memory |
| `regfile.v` | The registers R16 to R31, of which the last six are also the pointers X, Y and Z |
| `core_fetch.v` | Instruction fetch, and byte reads of the program image |

"DS" is Microchip data sheet DS40002060A. "ISM" is the AVR Instruction Set
Manual, DS40002198B.

## Program memory

The program is 512 instructions of 16 bits (DS p. 24), held in 256 words of 32
bits. `PC[8:1]` selects the word and `PC[0]` selects the half: 0 is bits 15:0,
1 is bits 31:16. Program byte `n` is byte `n % 4` of word `n / 4`, counting from
bits 7:0, so an even byte address is the low byte of an instruction (DS p. 119).

The memory has one port. It samples the address on a rising clock edge, and the
data is valid in the clock after that edge. This is the interface of
[gf180-sram](https://github.com/2AMLogic/gf180-sram) (`spec/macro-interface-decision.md`
at `dbb89b0`). The core only reads.

## Fetch timing

An instruction executes in the clock after its address is sampled, while the
next one is fetched (DS p. 19). Clock 0 is the first clock with `rst_n` high.

| Clock | 0 | 1 | 2 | 3 |
|---|---|---|---|---|
| Address sampled at the end of the clock | 0x000 | 0x001 | 0x002 | 0x003 |
| Executes (`instr_valid` high) | none | 0x000 | 0x001 | 0x002 |

A new PC value therefore costs one clock before its instruction executes. That
leaves room for the 2-clock jumps of DS p. 159: the jump executes in clock *n*,
its target is fetched in *n* + 1 and executes in *n* + 2. Jumps are not built yet
(issue #9).

## Registers and flags

Every instruction in `alu.v` takes one clock (DS pp. 159-160). It reads its
registers and the status register, and writes its results at the end of the same
clock (DS p. 20), so the next instruction can use them. The full list, with page
numbers, is in `verification/tests/core/isa.py`.

Reset clears the status register (DS p. 22) but not R16 to R31. The CPU chapter
gives no reset value for them, so a program must load a register before using it.

The core passes over an encoding that is not built yet: it takes one clock,
changes nothing and is not reported on `trace_valid`. Jumps, skips and interrupts
are issue #9.

## Data space

| Address | What is there | A load returns | A store |
|---|---|---|---|
| 0x0000 to 0x003C | The peripheral bus | the peripheral's byte | writes it |
| 0x003D, 0x003E, 0x003F | SPL, SPH and SREG, inside the core | the register | writes it |
| 0x0040 to 0x005F | RAM | the byte | writes it |
| 0x4000 to 0x43FF | The program (DS p. 24) | the program byte | has no effect |
| Anything else | Reserved (DS p. 25) | 0x00 | has no effect |

`LD` and `ST` reach all of it. `LDS` and `STS` reach 0x40 to 0xBF, `IN` and `OUT`
reach 0x00 to 0x3F, and `SBI` and `CBI` reach 0x00 to 0x1F (DS pp. 24, 26).

The lock, configuration, calibration and device ID bytes at 0x3F00 to 0x3FC3 are
not built and read as reserved. Where they are stored is a question for issue #1.

RAM is made of flip-flops. It answers in the clock that gives the address, which a
one-clock `LD` needs. Reset does not change it.

## Clocks of loads and stores

Every instruction uses the data space in one clock, its access clock. Some wait a
clock before it, and a program byte arrives in the clock after it.

| Clocks | Plain | Post-increment | Pre-decrement |
|---|---|---|---|
| `LD` from RAM or I/O | 1 | 2 | 2 |
| `LD` from program memory | 2 | 3 (open) | 3 |
| `ST` | 1 | 1 | 2 |

`IN`, `OUT`, `SBI`, `CBI` and `STS` take 1. `LDS` takes 1, and `PUSH` and `POP`
take 2; these three are open. "Open" means that the documents disagree: see the
readings below. The counts are from DS p. 160.

For example, `LD R16, -X` from program memory at address *p*:

| Clock | *n* | *n* + 1 | *n* + 2 |
|---|---|---|---|
| `hold` | 1 | 0 | 0 |
| X | moves down at the end | the new address | |
| `byte_req` | 0 | 1 | 0 |
| R16 | | | written at the end |
| `trace_valid` | 0 | 0 | 1 |
| Address sampled at the end of the clock | none | the byte | *p* + 1 |

- While `hold` is high, the program memory is not enabled. It keeps its output, so
  the instruction can still be read in the next clock.
- X, Y and Z move down in the first clock, or up in the access clock. So the
  address of an access is what the pointer holds, and never waits for the adder.
  The stack pointer moves up in the first clock of a `POP`, and down in the access
  clock of a `PUSH`.
- `trace_valid` marks the last clock of an instruction.

## Peripheral bus

I/O addresses 0x00 to 0x3C go to the peripherals. A read or a write takes one clock.

| Signal | Meaning |
|---|---|
| `io_addr` | The I/O address |
| `io_read` | The core uses `io_rdata` in this clock |
| `io_rdata` | The byte at `io_addr`, in the same clock |
| `io_wmask` | The bits to write at the end of this clock, 0 for none |
| `io_wdata` | Their new values |

- `io_read` is high for one clock of an `IN`, or of an `LD` or `POP` from one of
  these addresses, and never otherwise. A read can have a side effect: reading the
  low byte of the timer copies its high byte (DS p. 66).
- `SBI` and `CBI` set one bit of `io_wmask` and do not read. Some flags are cleared
  by writing 1, so reading a register and writing it back would clear the others.
  The data sheet says that these two instructions change only the named bit (DS p. 26).
- SPL, SPH and SREG never appear on the bus.

## Byte reads share the port

A load from data address 0x4000 + `n` reads program byte `n`. The data sheet
says the data is read first and the CPU is delayed by one clock (DS p. 115).
Here `byte_req` is raised while the instruction at address *p* executes:

| Clock | *n* | *n* + 1 | *n* + 2 |
|---|---|---|---|
| `byte_req` | 1 | 0 | 0 |
| Address sampled at the end of the clock | the byte | *p* + 1 | *p* + 2 |
| Executes | *p* | none | *p* + 1 |
| `byte_data` (`byte_valid` high) | none | the byte | none |

- Every byte read costs one clock, whether *p* is even or odd and whichever word
  the byte is in. The spare half of a fetched word is not kept, because using it
  would hide the delay for some addresses.
- Reads in consecutive clocks cost one clock each.
- `instr` shows the data word in clock *n* + 1. A load has to keep what it needs
  from its own instruction, such as the destination register.

`data_access.v` raises `byte_req` in the access clock of a load from 0x4000 to
0x43FF, and keeps the number of the destination register for the next clock.

## Readings of the data sheet

- **Four clock counts are open.** The two documents disagree on them:

  | Instruction | DS | ISM | Built |
  |---|---|---|---|
  | `LDS` | 1 (p. 160) | 2 (p. 95) | 1 |
  | `PUSH` | 2 (p. 160) | 1 (p. 110) | 2 |
  | `POP` | 2 (p. 160) | 3 (p. 109) | 2 |
  | `LD` with post-increment, from program memory | 2 (p. 160), but p. 115 adds a clock | 2 or 3 (pp. 88, 90, 92) | 3 |

  We build the data sheet's counts, because it is the document for this part. For
  the last row we follow p. 115: the CPU waits one clock whenever a program reads
  that memory, because it has one read port. That also explains why p. 160 gives a
  range for the other two forms of `LD`. Each count is one constant at the top of
  `data_access.v`, and `verification/tests/core/test_open_clocks.py` tests them.
- **A RAM access takes one clock.** DS p. 25 says two. DS p. 160 gives one clock
  for a whole `ST`, `STS` or plain `LD`, and the ISM agrees (pp. 88, 138, 143). A
  program can only see the instruction's count, so we follow that.
- **Reserved addresses read as 0x00,** and a store there has no effect. The data
  sheet does not say what happens (DS p. 25).
- **The stack pointer has all 16 bits.** DS p. 19 leaves the number of bits open and
  allows a part with no SPH. But the register description lists SPH and shows all
  16 bits as readable and writable (DS p. 22), so a program may read back what it
  wrote.
- **Pointers move as 16-bit numbers** and wrap at 0xFFFF. The ISM says that only the
  low byte moves in a device with no more than 256 bytes of data space (ISM p. 87).
  This one has program memory at 0x4000.
- **Moving a pointer while loading or storing half of it is undefined,** as in
  `LD R26, X+` or `ST -X, R27` (ISM pp. 87, 89, 91, 137, 138, 140). Here the loaded
  byte replaces the moved one. No test checks that result.
- **Shifts update S.** The summary leaves S out of the flags for `LSL`, `LSR`,
  `ROL`, `ROR` and `ASR` (DS p. 159). The register description says S is always
  N xor V (DS p. 22), and the manual updates it for all five (ISM pp. 29, 96, 98,
  114, 115). We update it. Otherwise a signed branch after a shift would test an
  old S.
- **Register numbers 0 to 15 select R16 to R31.** Only R16 to R31 exist (DS p. 18),
  but most encodings have room for 0 to 31. Neither document says what the
  missing numbers do in the instructions built so far. For `LDS` and `STS` the
  manual says R0 to R15 are remapped to R16 to R31 (ISM pp. 95, 143). We do the
  same everywhere by ignoring the top bit of the number. A compiler for this
  core does not use these numbers, so no compiled program tests this reading.
- **After 0x1FF comes 0x000.** We found no direct statement of this. The PC is 9
  bits wide (DS p. 24) and `NOP` adds one to it (ISM p. 104), so it wraps. The
  ISM also says that relative jumps reach all of a memory this small from every
  address (ISM p. 113), which is only true if the PC wraps.
- **Reset is synchronous here.** `rst_n` must change only after a rising clock
  edge, and the reset block has to ensure that. The SRAM holds the only copy of
  the program, and an address or chip enable that changes at the wrong moment
  could disturb it. DS p. 37 says the I/O ports reset without a clock, so the
  port logic will need its own path.
- **Counting starts when `rst_n` rises.** The start-up delay of DS p. 30 belongs
  to the reset block.
