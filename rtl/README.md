# rtl

Verilog sources for synthesis. Simulation models are in `verification/models/`.

| File | What it is |
|---|---|
| `core.v` | The CPU core and the status register. It fetches in sequence and executes `NOP` and the instructions of `alu.v`. |
| `alu.v` | Decode, result and flags of the 28 register, ALU and status-bit encodings |
| `regfile.v` | The registers R16 to R31 |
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
changes nothing and is not reported on `trace_valid`. Loads and stores are issue
#8, and jumps, skips and interrupts are issue #9.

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

Nothing in the core raises `byte_req` yet. The 0x4000 decode and the load
instructions are issue #8.

## Readings of the data sheet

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
