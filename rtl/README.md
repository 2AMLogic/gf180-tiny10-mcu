# rtl

Verilog sources for synthesis. Simulation models are in `verification/models/`.

| File | What it is |
|---|---|
| `core.v` | The CPU core and the status register. It executes `NOP` and the instructions of `alu.v`, `data_access.v` and `control.v`. |
| `alu.v` | Decode, result and flags of the 28 register, ALU and status-bit encodings |
| `data_access.v` | Decode, clocks and addresses of the 26 load, store, stack and I/O encodings, and the stack pointer |
| `control.v` | Decode, clocks and targets of the 16 jump, branch, skip, call, return and MCU control encodings, and interrupt entry |
| `data_ram.v` | The 32 bytes of data memory |
| `regfile.v` | The registers R16 to R31, of which the last six are also the pointers X, Y and Z |
| `core_fetch.v` | Instruction fetch, jumps to a new address, and byte reads of the program image |
| `port_b.v` | Port B: the four pins with their registers, and the pin interrupts INT0 and PCINT0 |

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

A new PC value therefore costs one clock before its instruction executes. This
gives the 2-clock jumps of DS p. 159: the jump executes in clock *n*, its target is
fetched in *n* + 1 and executes in *n* + 2. The word that is read in clock *n* is
dropped.

## Registers and flags

Every instruction in `alu.v` takes one clock (DS pp. 159-160). It reads its
registers and the status register, and writes its results at the end of the same
clock (DS p. 20), so the next instruction can use them. The full list, with page
numbers, is in `verification/tests/core/isa.py`.

Reset clears the status register (DS p. 22) but not R16 to R31. The CPU chapter
gives no reset value for them, so a program must load a register before using it.

The core passes over a word that is not an instruction: it takes one clock,
changes nothing and is not reported on `trace_valid`.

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

## Jumps, skips, calls and returns

| Instruction | Clocks | The next instruction is at |
|---|---|---|
| `RJMP`, `IJMP` | 2 | PC + 1 + *k*, or Z |
| `RCALL`, `ICALL` | 3 | the same |
| `RET`, `RETI` | 4 (open) | the address on the stack |
| `BRBS`, `BRBC` | 1 not taken, 2 taken | PC + 1, or PC + 1 + *k* |
| `CPSE`, `SBRC`, `SBRS`, `SBIC`, `SBIS` | 1 not taken, 2 taken | PC + 1, or PC + 2 |
| `SLEEP`, `BREAK`, `WDR` | 1 | PC + 1 |

The counts are from DS pp. 159-160. `control.v` gives `core_fetch.v` a target, and
the target is fetched in the last clock of the instruction. Calls, returns and
interrupt entry move the return address first, one byte in each clock:

| Clock | *n* | *n* + 1 | *n* + 2 | *n* + 3 |
|---|---|---|---|---|
| `RCALL` | low byte stored | high byte stored | target fetched | |
| `RET` | SP moves up | high byte read, SP moves up | low byte read | target fetched |
| Interrupt entry | I cleared, `irq_ack` | low byte stored | high byte stored | vector fetched |

- **A skip is a jump to PC + 2.** The skipped instruction never reaches the rest of
  the core. It therefore has no effect, and costs one clock whatever it would have
  taken. No instruction of this core has two words, so there is no 3-clock skip.
- **The stack has to be in RAM,** as DS p. 19 requires. Calls and returns with SP
  anywhere else are not tested.

`SLEEP`, `BREAK` and `WDR` take their clock and change nothing. What is missing:

| Instruction | Still needed |
|---|---|
| `SLEEP` | The sleep modes: something that stops the clock and starts it again. Until then the program goes straight on. |
| `WDR` | The watchdog, and a signal that restarts it |
| `BREAK` | Nothing for a program. It would stop the CPU for a debugger, and without one it does nothing (ISM p. 36). |

## Interrupts

| Signal | Meaning |
|---|---|
| `irq[n]` | A request for the vector at word address *n*, 1 to 10 (DS p. 45). The flag and its enable bit are both set. |
| `irq_ack[n]` | High for one clock when the core serves that request. The peripheral then clears its flag. |

An entry takes 4 clocks and takes the place of the next instruction. It stores the
address of that instruction, clears I and goes to the vector (DS pp. 19-21). `RETI`
goes back and sets I. The other bits of SREG do not change. The lowest address wins
if several requests are up (DS p. 20).

A request is served between two instructions, if I is set, and if the request was up
in the last clock of the first one and still is in the next clock. So:

- An instruction of several clocks finishes first (DS p. 21).
- A request that comes in the clock of a `CLI` is not served (DS p. 20).
- A request is not served if the instruction before has just cleared its flag or its
  enable bit.
- A request that stays up is served again after the return, such as the low level of
  INT0 (DS p. 46). It needs no flag, so its peripheral can ignore `irq_ack`.

The requests of INT0 and of the pin change interrupt come from `port_b.v`.

After an instruction that writes 1 to I, one more instruction runs first. DS pp. 20
and 21 say so for `SEI` and `RETI`.

The interrupts that the CPU ignores after a write to the CCP register (DS p. 21) are
not built. They belong with the registers that CCP protects.

## Port B and the pin interrupts

`port_b.v` holds the four pins PB0 to PB3 and the two interrupts that watch them:
INT0, on PB2, and the pin change interrupt (DS pp. 45-61). It sits on the peripheral
bus and answers these addresses (DS p. 157):

| Address | Register | Bits | Reset |
|---|---|---|---|
| 0x00 | `PINB` | 3:0 | follows the pins |
| 0x01 | `DDRB` | 3:0 | 0 |
| 0x02 | `PORTB` | 3:0 | 0 |
| 0x03 | `PUEB` | 3:0 | 0 |
| 0x0C | `PORTCR` | 1, `BBMB` | 0 |
| 0x10 | `PCMSK` | 3:0 | 0 |
| 0x11 | `PCIFR` | 0, `PCIF0` | 0 |
| 0x12 | `PCICR` | 0, `PCIE0` | 0 |
| 0x13 | `EIMSK` | 0, `INT0` | 0 |
| 0x14 | `EIFR` | 0, `INTF0` | 0 |
| 0x15 | `EICRA` | 1:0, `ISC01` and `ISC00` | 0 |

The other bits read 0, and writing them changes nothing. Nor does a write to any
other address.

### The pins

- A 1 in `DDRB` makes the pin an output that drives `PORTB`. Otherwise it is an input.
- A 1 in `PUEB` enables the pull-up, whatever `DDRB` says (DS p. 52).
- Writing 1 to a bit of `PINB` toggles that bit of `PORTB`, and writes nothing to
  `PINB`. So `SBI` toggles one bit and `CBI` does nothing (DS p. 52).
- With `BBMB` set, a pin that turns into an output is tri-stated for one clock first
  (DS p. 52). A pin that stops being an output, or stays one, changes at once.
- `PINB` is the pins, one clock behind. The synchroniser is a latch that is open while
  the clock is high, then a flip-flop (DS p. 53). A change from outside reaches `PINB`
  after half a clock to one and a half. A value the program drives reaches it after
  one clock, so one `NOP` between the store and the load is enough (DS p. 54).

### The signals to the pads

No pad cell is chosen (O6). The port logic gives a pad what it needs:

| Signal | Way | Meaning |
|---|---|---|
| `pb_out` | out | the value to drive, which is `PORTB` |
| `pb_oe` | out | drive it; low is tri-state |
| `pb_pue` | out | enable the pull-up |
| `pb_in` | in | the level on the pin |

The alternate functions are not built. They override these signals, and `DDRB` keeps
the direction: the compare outputs of the timer on PB0 and PB1 (#31); the clock input,
the clock output, the reset and the programming port on PB1 to PB3 (#32, #33); and the
digital input disable (#34).

### The interrupts

| Request | Vector | Raised by | Ended by |
|---|---|---|---|
| `irq[1]` | 1 | In the edge modes, a flag set by an edge on PB2: any change, falling or rising, as `ISC01:ISC00` says 01, 10 or 11 | The flag is cleared when the request is served, or by writing 1 to `INTF0` |
| `irq[1]` | 1 | In the level mode, 00: the low level of the pin itself | Nothing. It goes when the pin goes high |
| `irq[2]` | 2 | A flag set by a change on any pin whose `PCINTn` is in `PCMSK` | The flag is cleared when the request is served, or by writing 1 to `PCIF0` |

- `EIMSK` and `PCICR` let a request through. They do not gate the flags (DS pp. 48, 49).
- In the level mode `INTF0` is 0 (DS p. 48).
- Both watch the pin, so a pin that is an output asks too (DS p. 46).
- An edge is found from `PINB`, one clock after it changed. A pulse that no falling
  edge of the clock sees is not seen (DS pp. 47-48).

`verification/tests/ports/` has a test per pin and per interrupt mode.

## Peripheral bus

I/O addresses 0x00 to 0x3C go to the peripherals. A read or a write takes one clock.

| Signal | Meaning |
|---|---|
| `io_addr` | The I/O address |
| `io_read` | The core uses `io_rdata` in this clock |
| `io_rdata` | The byte at `io_addr`, in the same clock |
| `io_wmask` | The bits to write at the end of this clock, 0 for none |
| `io_wdata` | Their new values |

- `io_read` is high for one clock of an `IN`, `SBIC` or `SBIS`, or of an `LD` or `POP`
  from one of these addresses, and never otherwise while the stack is in RAM. A read
  can have a side effect: reading the low byte of the timer copies its high byte
  (DS p. 66).
- `SBI` and `CBI` set one bit of `io_wmask` and do not read. Some flags are cleared
  by writing 1, so reading a register and writing it back would clear the others.
  The data sheet says that these two instructions change only the named bit (DS p. 26).
- SPL, SPH and SREG never appear on the bus.
- `port_b.v` answers 0x00 to 0x03, 0x0C and 0x10 to 0x15. Its reads have no side
  effect, and its `io_rdata` is the byte at `io_addr` whether or not `io_read` is high.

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

- **Six clock counts are open.** The two documents disagree on them:

  | Instruction | DS | ISM | Built |
  |---|---|---|---|
  | `LDS` | 1 (p. 160) | 2 (p. 95) | 1 |
  | `PUSH` | 2 (p. 160) | 1 (p. 110) | 2 |
  | `POP` | 2 (p. 160) | 3 (p. 109) | 2 |
  | `RET`, `RETI` | 4 or 5 (p. 159), 4 for an interrupt return (p. 21) | 6 (pp. 112, 113) | 4 |
  | `LD` with post-increment, from program memory | 2 (p. 160), but p. 115 adds a clock | 2 or 3 (pp. 88, 90, 92) | 3 |

  We build the data sheet's counts, because it is the document for this part. For
  the last row we follow p. 115: the CPU waits one clock whenever a program reads
  that memory, because it has one read port. That also explains why p. 160 gives a
  range for the other two forms of `LD`. Each count is one constant, at the top of
  `control.v` for `RET` and `RETI` and of `data_access.v` for the others.
  `verification/tests/core/test_open_clocks.py` tests them.
- **Calls take 3 clocks and returns 4,** the lower numbers of DS p. 159. The higher
  ones are for a return address of three bytes. The data sheet does not say that, but
  the ISM gives the same pairs and separates them by the size of the PC (pp. 111, 112).
- **The low byte of a return address goes to SP,** and the high byte to the address
  below. Neither document gives the order, but a program can see it. We measured it on
  the reference simulator (`avrtest-tiny_log` at the commit in `scripts/setup-env.sh`):
  `RCALL` at 0x0122 with SP at 0x5F stores 0x23 at 0x5F and 0x01 at 0x5E. That is a
  simulator, not a real part, and it has no interrupts. We use the same order for
  them, because DS p. 19 describes both in the same way.
- **Only 9 bits of an address count.** The PC has 9 bits (DS p. 24), so the top 7 bits
  of Z in `IJMP` and `ICALL`, and of the address that a return reads, are ignored.
- **The jump at a vector is an ordinary `RJMP`** and takes 2 clocks after the 4 of the
  entry. DS p. 21 says that this jump takes 3, but both documents give 2 for `RJMP`
  (DS p. 159, ISM p. 19).
- **A store that sets I delays interrupts as `SEI` does.** DS pp. 20 and 21 give the
  one-instruction delay only for `SEI` and `RETI`. Writing SREG with `OUT` or `ST` gets
  it too, because compilers rely on it: on parts with SPH, avr-gcc 7.3.0 writes SREG
  back between the two halves of the stack pointer (`gcc/config/avr/avr.c`). A program
  that does not need the delay sees a request served one instruction later.
- **`BREAK` is an instruction here.** DS p. 160 lists it, but the ISM says that this
  part does not have it (p. 154). Without a debugger the difference does not show: it
  takes one clock and does nothing, like a word that is not an instruction.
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
  missing numbers do in most instructions. For `LDS` and `STS` the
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
  could disturb it. The port registers that reach the pads, `DDRB`, `PORTB` and
  `PUEB`, are the exception: DS pp. 52 and 54 say a reset tri-states the pins and
  takes the pull-ups away with no clock running, so they reset asynchronously in
  `port_b.v`. No memory is behind them.
- **`PORTCR` is at 0x0C.** p. 60 prints 0x03, which is the address of `PUEB`, and
  the register summary (p. 157) prints 0x0C. We build the summary's address.
- **The latch of the synchroniser is a register clocked on the falling edge.** DS
  p. 53 describes a latch that is open while the clock is high and closes when it
  falls. A register that takes the pin at the falling edge holds the same level
  for the flip-flop to take at the next rising edge.
- **An edge wins over a clear in the same clock.** The flags are cleared by
  `irq_ack` and by writing 1 (DS pp. 48, 49). An edge that comes in the clock of a
  clear is a new request, so the flag stays set. The data sheet does not say.
- **`PCMSK` lets a change through, and never makes one.** Figure 10-1 (p. 47) draws
  the detector before the mask: a pin is compared with the level the synchroniser
  last held for it, and the `PCMSK` bit of that pin then lets the difference through.
  The text says only that a change on a pin in `PCMSK` sets the flag, and nothing
  about a write to `PCMSK` (pp. 46, 49). We take the figure as drawn, so both
  directions of a write are alike: while PBn is steady, neither setting `PCINTn` nor
  clearing it sets a flag. A pin that has just been masked in has to change again to
  count, and one that has been masked off stops counting from that write.
  `test_mask_on_a_high_pin` and `test_mask_off_a_high_pin` hold both directions.
- **The low level is the pin itself, not `PINB`.** DS p. 46 says the level is
  detected without a clock. `PINB` is a clock behind, so the level mode reads
  `pb_in`.
- **A flag does not survive a change to the level mode.** DS p. 48 says `INTF0` is
  constantly zero there. It is cleared in the clock after `EICRA` selects the
  level, and reads 0 from the clock of that write.
- **A pulse is seen when a falling edge of the clock sees it.** DS pp. 47-48
  promise an interrupt for a pulse longer than a clock and none for a shorter
  one. With the latch, a pulse is seen exactly when it covers a falling edge.
- **Counting starts when `rst_n` rises.** The start-up delay of DS p. 30 belongs
  to the reset block.
