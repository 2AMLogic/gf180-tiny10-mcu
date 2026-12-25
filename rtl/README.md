# rtl

Verilog sources for synthesis. Simulation models are in `verification/models/`.

| File | What it is |
|---|---|
| `core.v` | The CPU core and the status register. It executes `NOP` and the instructions of `alu.v`, `data_access.v` and `control.v`, asks `sysctrl.v` for sleep and a watchdog restart, and can be held after a wake. |
| `alu.v` | Decode, result and flags of the 28 register, ALU and status-bit encodings |
| `data_access.v` | Decode, clocks and addresses of the 26 load, store, stack and I/O encodings, and the stack pointer |
| `control.v` | Decode, clocks and targets of the 16 jump, branch, skip, call, return and MCU control encodings, and interrupt entry. `SLEEP` and `WDR` say so here. |
| `data_ram.v` | The 32 bytes of data memory |
| `regfile.v` | The registers R16 to R31, of which the last six are also the pointers X, Y and Z |
| `core_fetch.v` | Instruction fetch, jumps to a new address, and byte reads of the program image |
| `port_b.v` | Port B: the four pins with their registers, and the pin interrupts INT0 and PCINT0, which can wake the core |
| `clk_gate.v` | The one clock gate of the design: it cannot glitch. Every gated clock is made here. |
| `clock_gen.v` | The clocks: the divide by 6 from the oscillator, the select of `CLKMSR`, the prescaler of `CLKPSR`, the gates of the sleep modes and of `PRR` |
| `reset_ctrl.v` | Reset: the sources, the start-up time, and the flags of `RSTFLR` |
| `ccp.v` | The CCP register: the signature that opens the protected registers for four clocks |
| `sleep_ctrl.v` | `SMCR`, the sleep that `SLEEP` asks for, what wakes each mode, and the hold after a wake |
| `watchdog.v` | The watchdog: `WDTCSR`, its counter on the 128 kHz clock, and its interrupt and reset |
| `vlm.v` | The supply monitor's control and flag, `VLMCSR` |
| `sysctrl.v` | Clock control, reset, sleep, the watchdog and the monitor, joined and put on the peripheral bus |
| `timer.v` | The 16-bit timer: the counter with its prescaler and external clock, two compare outputs, and the input capture unit |
| `adc_ctrl.v` | The ADC's registers, prescaler, conversion timing, auto trigger and interrupt. The conversion itself is the next file's |
| `sar_ctrl.v` | The ADC's successive-approximation sequencer, `sar_ctrl_a`: gf180-sar-adc's file at `7a03c75`, verbatim ([DR-0008](../spec/decision-records/DR-0008-adc-sequencer-source.md)) |
| `acomp.v` | The analog comparator's register, the output sampled on the I/O clock, its three interrupt modes, and the level the timer captures on |
| `nvm_regs.v` | The configuration and calibration bytes, as registers that only a power-on reset clears, the lock bits and the signature, for a program at 0x3F00 to 0x3FC3 and for the programming port |
| `tpi_phy.v` | The physical layer of the programming port, on the programmer's clock ([DR-0007](../spec/decision-records/DR-0007-programming-port.md)) |
| `tpi.v` | The access layer of the port and the memory controller, on the programmer's clock |
| `sram_port.v` | The one port of the program memory between the core and the loader, and the hold that keeps the core off it ([DR-0007](../spec/decision-records/DR-0007-programming-port.md)). The handover has its own test, and the port's tests load and run a program through it |
| `gate_latch.v` | The latch of one gate of that handover. Synthesis takes `flow/gate_latch_latrnq.v`, a library latch, in its place |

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

The bytes at 0x3F00 to 0x3FFF are read like the program, one clock more, although
they are registers and not in the memory (DS p. 115): the core asks for them as it
asks for a program byte, with `byte_nvm`, and the memory stays idle. The reserved
bytes between them read 0. What a program sees there follows DR-0004: the lock bits
read unlocked, the configuration and calibration bytes are whatever a session
wrote, and the signature is a parameter of `nvm_regs.v` whose value waits for O12.
I/O 0x32 and 0x33, the controller's status and command registers, read 0 for a
program ([DR-0007](../spec/decision-records/DR-0007-programming-port.md)).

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

`SLEEP` and `WDR` take their clock and change nothing in the core. They say so on two
outputs, and `sysctrl.v` does the rest: [Sleep](#sleep) and [The watchdog](#the-watchdog).
`BREAK` does nothing: it would stop the CPU for a debugger, and without one there is
nothing to do (ISM p. 36).

The core has a `stall` input. While it is high, the instruction that is fetched does not
execute, no request is served, and `core_fetch.v` moves nothing: the hold is not counted
in `waited`. The requests are still seen, so one that is up is served in the first clock
after the hold. `sysctrl.v` raises it for the four clocks after a wake from sleep.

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

The requests of INT0 and of the pin change interrupt come from `port_b.v`, those of the
timer from `timer.v`, that of the analog comparator (`irq[7]`) from `acomp.v` and that of
the ADC (`irq[10]`) from `adc_ctrl.v` (DS p. 45).

After an instruction that writes 1 to I, one more instruction runs first. DS pp. 20
and 21 say so for `SEI` and `RETI`.

The requests that the CPU ignores after a write to the CCP register (DS p. 21) are
taken away in `sysctrl.v`, in [Configuration change protection](#configuration-change-protection-ccp).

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
| `pvoe` | in | an alternate function overrides `PORTB` on this pin |
| `pvov` | in | and puts this level there |
| `din_dis` | in | DIDR0 bits 3:0 of the ADC, from `adc_ctrl.v`: a 1 switches that pin's digital input buffer off |
| `events` | out | for the ADC's auto trigger (#34): one clock in which `INTF0` (bit 0) or `PCIF0` (bit 1) rises |

- **A pin whose digital input buffer is off is 0 to the whole port.** `PINB` reads 0 for it,
  neither interrupt sees a change on it, and the level mode of INT0 reads it low. The data
  sheet promises only the `PINB` bit (DS pp. 89-90); the buffer is upstream of all three.
  The timer's `t0` and `icp0` come from the pads through the top level, which has to mask
  them with the same bits: `port_b.v` does not see them.

The compare outputs of the timer override `PORTB` on PB0 and PB1 through `pvoe` and
`pvov`, and `DDRB` keeps the direction: see [The 16-bit timer](#the-16-bit-timer).
The clock input CLKI on PB1 and the RESET pin on PB3 are inputs of `sysctrl.v`
([The signals to the chip top](#the-signals-to-the-chip-top)); the port does not override
anything for them. The programming port's override is built: during a session `port_b.v`
gives PB0 to the port and makes PB1 and PB3 inputs, through `tpi_session`. The clock
output and the reset override are not built.

A fifth input, `sleep`, says that the I/O clock is stopped: [The interrupts](#the-interrupts_1).

### The interrupts

| Request | Vector | Raised by | Ended by |
|---|---|---|---|
| `irq[1]` | 1 | In the edge modes, a flag set by an edge on PB2: any change, falling or rising, as `ISC01:ISC00` says 01, 10 or 11. In the level mode, the low level of the pin: it wakes the core from every sleep mode | The flag is cleared when the request is served, or by writing 1 to `INTF0` |
| `irq[1]` | 1 | In the level mode, 00: the low level of the pin itself | Nothing. It goes when the pin goes high |
| `irq[2]` | 2 | A flag set by a change on any pin whose `PCINTn` is in `PCMSK`, with a clock or, while `sleep` is high, without one | The flag is cleared when the request is served, or by writing 1 to `PCIF0` |

- `EIMSK` and `PCICR` let a request through. They do not gate the flags (DS pp. 48, 49).
- In the level mode `INTF0` is 0 (DS p. 48).
- Both watch the pin, so a pin that is an output asks too (DS p. 46).
- An edge is found from `PINB`, one clock after it changed. A pulse that no falling
  edge of the clock sees is not seen (DS pp. 47-48).

`verification/tests/ports/` has a test per pin and per interrupt mode.

## The 16-bit timer

`timer.v` is the timer of DS pp. 62-88: a 16-bit counter with a prescaler and an external
clock, two compare units whose outputs go to the port, an input capture unit with its
noise canceler, and four interrupt flags. It sits on the peripheral bus and answers these
addresses (DS p. 157):

| Address | Register | Bits | Reset |
|---|---|---|---|
| 0x22, 0x23 | `ICR0L`, `ICR0H` | the input capture register, 16 bits | 0 |
| 0x24, 0x25 | `OCR0BL`, `OCR0BH` | the compare register of channel B, 16 bits | 0 |
| 0x26, 0x27 | `OCR0AL`, `OCR0AH` | the compare register of channel A, 16 bits | 0 |
| 0x28, 0x29 | `TCNT0L`, `TCNT0H` | the counter, 16 bits | 0 |
| 0x2A | `TIFR0` | 5 `ICF0`, 2 `OCF0B`, 1 `OCF0A`, 0 `TOV0` | 0 |
| 0x2B | `TIMSK0` | 5 `ICIE0`, 2 `OCIE0B`, 1 `OCIE0A`, 0 `TOIE0` | 0 |
| 0x2C | `TCCR0C` | 7 `FOC0A`, 6 `FOC0B` | 0 |
| 0x2D | `TCCR0B` | 7 `ICNC0`, 6 `ICES0`, 4:3 `WGM03:2`, 2:0 `CS02:0` | 0 |
| 0x2E | `TCCR0A` | 7:6 `COM0A1:0`, 5:4 `COM0B1:0`, 1:0 `WGM01:0` | 0 |
| 0x2F | `GTCCR` | 7 `TSM`, 0 `PSR` | 0 |

The other bits read 0, and writing them changes nothing. Nor does a write to any other
address. `FOC0A` and `FOC0B` are strobes: a 1 written to them acts at once and reads 0 (DS
p. 84).

### The counter and its clock

- `CS02:0` selects the clock (DS p. 84): none, `clkI/O` divided by 1, 8, 64, 256 or 1024, or
  the edges of T0, falling at 6 and rising at 7. The prescaler is free running: it does not
  restart with the clock select (DS p. 64). A prescaler reset makes the first count come half
  a divisor later.
- `WGM03:0` selects the mode (DS p. 83):

  | Modes | The counter | TOP | OCR0x is taken from its buffer | TOV0 is set | ICF0 or OCF0A is set |
  |---|---|---|---|---|---|
  | 0 | 0xFFFF is followed by 0 | | never | at 0xFFFF | |
  | 4, 12 | cleared at TOP | OCR0A, or ICR0 | never | at 0xFFFF | OCF0A, or ICF0, at TOP |
  | 5, 6, 7, 14, 15 | BOTTOM to TOP, then BOTTOM at the next clock | 0xFF, 0x1FF, 0x3FF, ICR0, or OCR0A | at TOP | at TOP | OCF0A, or ICF0, at TOP |
  | 1, 2, 3, 10, 11 | BOTTOM to TOP and back, TOP and BOTTOM held for one clock | 0xFF, 0x1FF, 0x3FF, ICR0, or OCR0A | at TOP | at BOTTOM | OCF0A, or ICF0, at TOP |
  | 8, 9 | as 10 and 11 | ICR0, or OCR0A | at BOTTOM | at BOTTOM | OCF0A, or ICF0, at TOP |

- With a fixed TOP, the bits of an OCR0x above TOP read 0 after a write (DS p. 73). In the
  PWM modes, 1 to 11 and 14 to 15, the CPU reads and writes the OCR0x buffer, and the compare
  register takes it at the clock of the table. Elsewhere the CPU reaches the compare register
  itself (DS p. 69). So an OCR0x written in a PWM mode waits for that clock, also while the
  timer is stopped, and a TOP for mode 9, 11 or 15 is written before the mode.
- A write to `TCNT0L` puts the new 16 bits into the counter before any count or clear (DS
  p. 66), and blocks the compare matches of the next timer clock: no flag, no output change
  and no clear (DS pp. 69-70). The block ends with the first timer clock after the write,
  also when the timer was stopped in between.
- A flag, an output or the buffer copy of a compare changes at the end of the cycle of its
  event, which is the clock edge that changes the counter. So a flag set by a compare match
  reads 1 in the cycle after the match (DS p. 68), TOV0 reads 1 in the cycle after the one
  the table names, and so on.
- `TSM` keeps `PSR` set, which holds the prescaler reset. Clearing `TSM` clears `PSR`. A timer
  on an external clock or on undivided `clkI/O` is not held (DS pp. 87-88).

### The 16-bit registers

One temporary byte, TEMP, serves `TCNT0`, `OCR0A`, `OCR0B` and `ICR0` (DS pp. 66, 79-81).

- A write to a high byte goes to TEMP. A write to a low byte writes the 16-bit register from
  TEMP and the byte, in that clock. So the high byte is written first, and one high byte
  serves several registers.
- A read of `TCNT0L` or `ICR0L`, made with `io_read`, copies the high byte into TEMP in that
  clock. `TCNT0H` and `ICR0H` read TEMP. So the low byte is read first.
- The OCR0x are not read through TEMP: their high bytes read the register.
- `ICR0` takes a write only in the modes where it is TOP (DS p. 67). A capture writes it in
  any other mode.

### The compare outputs

`COM0x1:0` says what a match does with OC0x (DS p. 82). 00 does nothing and leaves the pin to
the port.

| `COM0x1:0` | Non-PWM modes | Fast PWM | Phase correct and phase and frequency correct |
|---|---|---|---|
| 01 | toggle at the match | WGM03 = 0: nothing; WGM03 = 1: toggle at the match | the same |
| 10 | clear at the match | clear at the match, set at BOTTOM | up: clear at the match; down: set at the match |
| 11 | set at the match | set at the match, clear at BOTTOM | up: set at the match; down: clear at the match |

- In the fast PWM modes a match with OCR0x = TOP is left out in the 10 and 11 rows, so the
  level of BOTTOM stays (DS p. 82). In mode 15, OCR0A is the TOP, so OC0A is constant there.
- In the dual-slope modes the cycle at TOP counts as one made while down, and the cycle at
  BOTTOM as one made while up. So OCR0x = TOP gives a constant level and OCR0x = BOTTOM the
  other one (DS pp. 76, 78).
- A change of `COM0x1:0` acts at the next match. The level of OC0x is kept from mode to mode,
  and is 0 after a reset (DS pp. 70-71).
- `FOC0x` acts in the non-PWM modes only: OC0x changes as at a match, at once, with no flag
  and no clear of the counter (DS p. 84).

### The input capture

- A change of ICP0 to the level `ICES0` selects, 0 for falling and 1 for rising, copies the
  counter into `ICR0` and sets `ICF0` (DS pp. 66-67, 83). It works with the timer stopped.
- ICP0 and T0 are sampled like T0 in Figure 12-3: a latch that is open while the clock is
  high, two flip-flops, then the edge detector (DS p. 65). An edge on a pin acts at the third
  rising clock edge after it: 2.5 to 3.5 clocks.
- With `ICNC0` set, the level at the edge detector changes only after four samples of the pin
  that are equal. So a pulse of up to three clocks captures nothing, and the capture comes
  four clocks later than without the canceler, on `clkI/O` whatever the prescaler says (DS
  pp. 67-68).
- ICP0 is disconnected in the modes where ICR0 is TOP (DS p. 83). There `ICF0` is set at TOP.

### The interrupts

| Request | Vector | Raised by | Ended by |
|---|---|---|---|
| `irq[3]` | 3 | `ICF0`: a capture, or TOP where ICR0 is TOP | The flag is cleared when the request is served, or by writing 1 to `ICF0` |
| `irq[4]` | 4 | `TOV0` | The same for `TOV0` |
| `irq[5]` | 5 | `OCF0A`: a match on OCR0A | The same for `OCF0A` |
| `irq[6]` | 6 | `OCF0B`: a match on OCR0B | The same for `OCF0B` |

`TIMSK0` lets the requests through. It does not gate the flags (DS p. 86).

### The signals to the port, the pins and the ADC

| Signal | Way | Meaning |
|---|---|---|
| `oc0a`, `oc0b` | out | the level of OC0A and OC0B, which are on PB0 and PB1 (DS p. 8) |
| `oc0a_over`, `oc0b_over` | out | the output overrides the port: `COM0x1:0` is not 00, save 01 in a PWM mode with WGM03 clear |
| `t0`, `icp0` | in | the levels on PB2 and PB1, as the pads give them |
| `acic`, `aco` | in | from `acomp.v`: while `acic` (ACSR bit 2) is set the capture logic takes `aco`, the comparator's synchronised output, instead of the pin |
| `events[3:0]` | out | for the ADC (#34): one clock in which `ICF0` (bit 0), `TOV0` (1), `OCF0A` (2) or `OCF0B` (3) rises |

`port_b.v` takes `oc0a_over` and `oc0b_over` as `pvoe` on PB0 and PB1, and the levels as
`pvov`. `DDRB` still decides whether the pin is driven (DS p. 70). A pin that is an output
still clocks the counter through T0 when it changes (DS p. 84).

With `ACIC` set the comparator is the capture source (DS pp. 66-67, 89). Its output has
been sampled on the I/O clock already ([The analog comparator](#the-analog-comparator)), so
it goes straight to the noise canceler and the edge detector: a change of the output
captures at the second rising edge after the comparator decided it, four clocks later with
`ICNC0` set. A change of `ACIC` changes the level the edge detector sees, so it can capture,
as a change of trigger source can (DS p. 67).

`events` is for the ADC's auto trigger, which is a rising edge of a flag (DS p. 93). So an
event whose flag is set already gives nothing.

`verification/tests/timer/` has a test per mode and per unit.

## The ADC

`adc_ctrl.v` is the control of the ADC of DS pp. 91-97. The conversion is made by the
sequencer `sar_ctrl_a` ([`sar_ctrl.v`](#the-sequencers-clock)) and by the analog block
behind it, `ADC_BLOCK` of gf180-sar-adc, which are outside `adc_ctrl.v`: the top level
wires them as `verification/tests/adc/tb_adc.v` does (DR-0008). The block is single ended
here: the sequencer's `mode` is 0, its input switch is `sel_in`, its top-plate switch
`tp_gn`, and its 54 switch legs are the sequencer's legs under the block's names
(`rel_n_256p` is `rel_256_p`, and so on). The pins that carry voltages are the analog
multiplexer's and the supply's: `pinp` is the channel, and `pinn` is V_CM. The multiplexer
is not built; `channel` is what it selects.

It answers these addresses (DS p. 157):

| Address | Register | Bits | Reset |
|---|---|---|---|
| 0x17 | `DIDR0` | 3:0 `ADC3D` to `ADC0D` | 0 |
| 0x19 | `ADCL` | 7:0, the result | 0 |
| 0x1B | `ADMUX` | 1:0 `MUX1:0` | 0 |
| 0x1C | `ADCSRB` | 2:0 `ADTS2:0` | 0 |
| 0x1D | `ADCSRA` | 7 `ADEN`, 6 `ADSC`, 5 `ADATE`, 4 `ADIF`, 3 `ADIE`, 2:0 `ADPS2:0` | 0 |

The other bits read 0, and writing them changes nothing. `ADCL` cannot be written.

### The ADC clock

- `ADPS2:0` divides clkI/O by 2, 2, 4, 8, 16, 32, 64 or 128 (DS p. 96).
- The prescaler counts from where `ADEN` was set for as long as it is set, and is held at
  0 while the ADC is off (DS p. 92). So a conversion starts at the first ADC clock edge
  after `ADSC` is written, which is up to one ADC clock later.
- Clearing `ADEN` ends a conversion in progress, and the next conversion after `ADEN` is
  set again is a first one (DS p. 96). Writing 1 to `ADSC` in the same write as `ADEN`
  starts one.

### A conversion

| Conversion | Starts | Sampling instant | Ends |
|---|---|---|---|
| The first after `ADEN` | 0 | 16.5 | 25 |
| Any other, by `ADSC` | 0 | 3.5 | 13 |
| By a trigger | 0.5, and three clkI/O clocks after the trigger | 4 | 13.5 |

In ADC clocks after the edge that starts it (Table 14-1, DS p. 93). At the end `ADCL` takes
the top 8 bits of the sequencer's 10 (DR-0002), `ADIF` is set, and `ADSC` reads 0. The result is
not rounded, which is half an LSB of offset for row O3 to count (DR-0008).

### The sequencer's clock

`sar_ctrl_a` is a ring of 16 phases with no clock enable: 4 to sample, 10 bit trials, one
to take the result, and the last for `drdy`. Its clock therefore cannot be the ADC clock.
`adc_ctrl.v` makes it from the clkI/O cycles the conversion needs, through the gate
`u_sar_gate` of [`clk_gate.v`](#clock-gates), and starts the ring at each conversion. The
sampling instant is where it opens the top-plate switch, 3.5 ADC clocks after the start.

| Phase | 0 | 1 | 2 | 3 | 4 to 9 | 10 to 15 |
|---|---|---|---|---|---|---|
| Half ADC clocks | 2 | 2 | 3 | 1 | 2 each | 1 each |

That is 26: 13 ADC clocks. The comparator of the block is strobed by the other half of the
same cycles (`cmp_clk`), so it decides after the switches have moved and before the ring
takes its decision (as in the sibling's own decks).

- **The first conversion runs the ring twice.** Its 13 extra clocks are the initialisation
  the data sheet describes. The sequencer's registers have no reset, so the ring is run once
  through before the conversion: 16 phases in 13 clocks. That leaves them defined, and the
  conversion that follows, 12 clocks, samples at 16.5 and ends at 25.
- **`ADSC` reads 1 from the write that starts a conversion to its end**, including the
  wait for the ADC clock edge (DS p. 96), so a program may poll it straight after the
  write. For a trigger it reads 1 from when the synchronised trigger is taken. A trigger
  that comes while it reads 1 is ignored.
- **The channel is locked during a conversion.** `channel` follows `MUX1:0` while the ADC
  is idle and keeps the channel a conversion started with until it ends, when it takes
  what `ADMUX` holds then (DS p. 94).
- **Free running mode** is `ADATE` with `ADTS2:0` of 0. The end of a conversion starts the
  next at the same edge, so they are 13 ADC clocks apart, and `ADSC` reads 1 throughout.
  The first is started by `ADSC`. `ADTS2:0` of 0 selects no flag, so no source's event starts
  a conversion.
- **The auto trigger** is a rising edge of a flag (DS pp. 92-93, Table 14-4). The sources
  are `timer_events`, `port_events` and `acomp_event`, one clock for each rising edge: 1
  the comparator's `ACI`, 2 `INTF0`, 3 `OCF0A`, 4 `TOV0`, 5 `OCF0B`, 6 `PCIF0` and 7
  `ICF0`. A trigger passes two flip-flops, which with the register that gives the event
  its clock is the three clkI/O clocks of synchronisation the data sheet counts, and
  restarts the prescaler half a clock in. A trigger during a conversion is dropped.

`verification/tests/adc/` has the cycle counts.

## The analog comparator

`acomp.v` is the control of the comparator of DS pp. 89-90. The comparator is
`comparator_dut` of gf180-comparator, strobed by clkI/O itself: `ac_en` says its bias is
on, and `ac_out` is its `dout`, the decision of the last strobe. It answers 0x1F (DS p.
157):

| Address | Register | Bits | Reset |
|---|---|---|---|
| 0x1F | `ACSR` | 7 `ACD`, 5 `ACO`, 4 `ACI`, 3 `ACIE`, 2 `ACIC`, 1:0 `ACIS1:0` | 0 |

Bit 6 and the other bits read 0; `ACO` cannot be written.

- **The output is sampled on every I/O clock.** The comparator decides at each rising edge
  and holds its decision; its latch is the first synchroniser stage (DR-0002). `ACO` is the
  second, so it holds the decision of the edge before, and the input reaches it one to two
  clocks after it changed, as DS p. 89 says. This is row A6, which is open (O4): the tests
  show it and no more.
- **The flag.** `ACIS1:0` selects what sets `ACI`: 00 a change of `ACO`, 10 a fall, 11 a
  rise (DS pp. 89-90). The flag is cleared when the request is served or by writing 1 to it,
  and an event in the clock of a clear is a new one. `ACIE` lets the request through and
  does not gate the flag.
- **`ACIC`** gives the comparator's output to the timer's input capture instead of ICP0
  ([The 16-bit timer](#the-input-capture)).
- **`ACD`** switches the comparator off: `ac_en` goes low and `ACO` reads 0. That change
  is a fall, which the modes that count a fall see: the data sheet warns of an interrupt
  when the bit is changed (DS p. 89).
- `events` is for the ADC's auto trigger: one clock in which `ACI` rises.

`verification/tests/acomp/` has a test per interrupt mode, and one for the capture.

## Clock gates

Every gated clock of the design, except the handover of the memory clock (`sram_port.v`), is
made by `clk_gate.v`, and each instance is named, so
that the timing constraints can find the clock it makes (#33). The gate takes its enable
while the clock is low, so the gated clock passes the rising edges of `clk` for which the
enable was high at the falling edge before, and no other. It cannot glitch on one condition:
the enable comes from flip-flops on `clk`, which change just after a rising edge, through
logic that settles within half a period, before the falling edge takes it. Static timing
has to show that for each instance. For `u_sar_gate` there is a
[netlist estimate](../verification/records/adc-gate-timing-5.md). It meets that condition
and **does not meet hold** on the paths from clk into the sequencer before a clock tree
balances `sar_clk`; the routed check is #33's. The paths from `sar_clk` to `sar_clk` meet hold
by only 0.025 ns at the worst corner, with no skew inside `sar_clk` modelled, so #33 has to
limit that skew as well. At 15 MHz the comparator's time from the rise of `cmp_clk`
is under the 31.25 ns its owner allocates at three corners once `sar_clk` is balanced.

| Instance | Clock it makes | For |
|---|---|---|
| `u_sar_gate` in `adc_ctrl.v` | `sar_clk`: the ADC sequencer's 16 rising edges in 13 ADC clocks | `sar_ctrl_a` |

## Clock control

`clock_gen.v` makes the system clock and the clocks the sleep modes stop. Its registers
are the three of DS pp. 29, 31 and 36:

| Address | Register | Bits | Reset |
|---|---|---|---|
| 0x35 | `PRR` | 1 `PRADC`, 0 `PRTIM0` | 0 |
| 0x36 | `CLKPSR` | 3:0 `CLKPS` | 3 |
| 0x37 | `CLKMSR` | 1:0 `CLKMS` | 0 |

The other bits read 0, and writing them changes nothing. Nor does a write to any other
address.

### The system clock

- **Divide by 6.** The main oscillator is `gf180-rcosc` at 48 MHz (DR-0001, decision 1,
  not ratified). Three, then two, give the 8 MHz clock of DS p. 28.
- **Select** (DS p. 28). `CLKMS` (DS p. 31) is 0 for that clock, 1 for the 128 kHz clock and
  2 for CLKI on PB1. 3 is reserved, and a write of it is ignored. Each source is let through by its own enable, which is taken at a
  falling edge of that source, and only when no other source is let through. So one clock
  is stopped at a falling edge and the next starts at its own rising edge: no pulse is
  shorter than half a period of the fastest source. Only power-on puts the select back to
  the oscillator without a clock.
- **Prescaler** (DS p. 29). The system clock is divided by 2 to the power of `CLKPS`, from
  1 to 256; 9 and above divide by 256. Divide by one is the selected clock itself; the
  others are bits of a counter that never stops. The tap changes at a falling edge of the
  selected clock, when the old tap and the new one are both low, so the switch makes no
  edge and no pulse is shorter than half a period of the selected clock, which is the
  shortest the clock itself has. The switch waits for such an edge, so it takes up to
  about one period of the slower of the two taps. After a reset the clock is divided by 8.
- `clk_sys` is the system clock. It always runs: every control register of these blocks
  is clocked by it.

### The gates

Table 8-1 (DS p. 33) says which clock each sleep mode stops, and `PRR` (DS p. 36) stops
two more. Each gate is one `clk_gate` of `clk_gate.v`, by name:

| Gate | Clock | Stopped by | Goes to |
|---|---|---|---|
| `u_cpu_gate` | `clk_cpu` | every sleep mode | the core |
| `u_flash_gate` | `clk_flash` | every sleep mode | the program store |
| `u_io_gate` | `clk_io` | every sleep mode but idle | the port, and what else runs on clkI/O |
| `u_adc_gate` | `clk_adc` | standby and power-down | the ADC's clock domain |
| `u_timer_gate` | `clk_timer` | as `clk_io`, and by `PRTIM0` | `timer.v` |
| `u_conv_gate` | `clk_conv` | as `clk_adc`, and by `PRADC` | the ADC |

A gate takes its enable while the clock is low and passes the rising edges for which it
was high. The enables come from registers on `clk_sys`, so each is stable half a period
before the gate takes it: a timing condition, which static timing has to check. A
register behind a stopped gate keeps its value: a read shows it, a write is lost.

The 128 kHz clock is not gated: the watchdog needs it in every mode (T5).

## Reset

`reset_ctrl.v` joins the sources of DS pp. 37-39 and releases the reset after the
start-up time of p. 30.

| Source | Input of `sysctrl.v` | Flag in `RSTFLR` (0x3B) |
|---|---|---|
| Power-on | `por_n`, from the analog block, asynchronous | `PORF`, bit 0; it also clears the other two |
| The RESET pin, PB3 | `reset_pin_n`, unless `rst_disbl` is set | `EXTRF`, bit 1 |
| The watchdog | a time-out with its reset enabled | `WDRF`, bit 3 |
| The supply monitor at level 1 | `vlm_trip[0]` with `VLM2:0` 1 or 2 | `PORF`; it clears `WDRF`, and `EXTRF` unless the pin is low |

A flag is cleared by writing 0 to it; a 1 written sets nothing. A source that is active
sets its flag whatever is written (DS p. 44).

- **`rst_n` is a register on `clk_sys`.** It changes just after a rising edge of the system
  clock, as the SRAM needs ([Readings](#readings-of-the-data-sheet)), and only when that
  clock runs. It falls at once at power-on: there is no program in the SRAM to protect then.
- **Start-up** (DS p. 30, Table 7-1). After the last source lets go, the reset is held
  for 8192 clocks of the 128 kHz clock, which is 64 ms at its nominal rate (T6, open),
  and then for 21 clocks of `clk_sys`. The time-out is counted on the watchdog clock, so
  it runs with the system clock stopped, as after power-on. The six oscillator cycles of
  the table are inside the 21 system clocks: each of them holds at least one oscillator
  cycle. A source that comes back inside the time starts it again, however short: the count
  and the flags of the crossing are cleared without a clock while the reset is asserted, so
  nothing left from power-up or from an earlier time-out can release it.
- **The pin with the clock stopped.** In power-down `osc_enable` is low. A reset on the
  pin raises it at once, without a clock, and `rst_n` falls at the first rising edge of
  `clk_sys` after that. The reset also ends the sleep, one clock later: the gates open, the core is in
  reset and nothing is held.

`rst_n` is the reset of the core and of every peripheral, and of the registers of these
blocks. `wdrf` goes to the watchdog, which it forces into the reset mode.

## Configuration change protection (CCP)

`ccp.v` is the CCP register at 0x3C (DS p. 21). It reads 0x01: bit 0 is 1 and nothing else
is there. A write of the whole byte 0xD8 opens the protected registers, `CLKMSR`,
`CLKPSR` and `WDTCSR`, for the four clocks after the clock of the write. A write of part
of the byte is not the signature.

- `ccp_ok` says that a write to a protected register is taken in this clock.
- In the same four clocks the core sees no request: `sysctrl.v` gives it `irq` as 0. A
  request that is up then is seen again in the clock after, and served at the first
  instruction boundary the core's rule allows, so the earliest is five clocks after the
  signature.
- A second signature inside the window opens it again.

`OSCCAL` (0x39) is not built. The calibration byte it would start from is in `nvm_regs.v`,
which gives it out as `calibration` and `cal_valid`.

## Sleep

`sleep_ctrl.v` holds `SMCR` at 0x3A: bit 0 `SE`, bits 3:1 `SM2:0` (DS p. 35). `SLEEP` asks for sleep
through the core's `sleep` output, and nothing happens unless `SE` is set (DS p. 35).
`SE` stays set after a wake: a program clears it.

| `SM2:0` | Mode | `clk_cpu`, `clk_flash` | `clk_io` | `clk_adc` | `osc_enable` |
|---|---|---|---|---|---|
| 0 | Idle | stopped | runs | runs | 1 |
| 1 | ADC noise reduction | stopped | stopped | runs | 1 |
| 4 | Standby | stopped | stopped | stopped | 1 |
| 2 | Power-down | stopped | stopped | stopped | 0 |

`osc_enable` is the request to stop the main oscillator in power-down (O11: `gf180-rcosc`
has no enable, so no current is saved by it yet). A reset source raises it again.

With any other `SM2:0`, which DS p. 35 reserves, `SLEEP` does nothing.

**Waking** (Table 8-1, DS p. 33). A request that is up wakes the core:

| Mode | Requests that wake |
|---|---|
| Idle | every one: every clock an interrupt needs runs |
| ADC noise reduction | INT0 (1), the pin change (2), the watchdog (8), the monitor (9) and the ADC (10) |
| Standby, power-down | the watchdog (8), the low level of INT0 (1) and the pin change (2) |

- A request is caught without a clock while the core sleeps, so that none is missed
  between two clocks of a stopped domain. The level of INT0 and the pin change are made
  without a clock in `port_b.v`, and the watchdog and the monitor run on clocks that are
  not stopped.
- A request that is up in the clock of `SLEEP` wakes the core at once. The clock is not
  stopped then, and the four clocks below are added all the same.
- **After a wake** (DS p. 21) the gates open, and the core is held by `stall` for four
  clocks of `clk_cpu`. Then an interrupt entry takes its four, or, with I clear, the
  instruction after `SLEEP` runs. From the wake to the first instruction of a handler
  are therefore nine clocks of the core: one to take the wake, four held, four of the
  entry. The watchdog and the monitor wake from standby and power-down, and stopping the
  oscillator, are open rows (D9; O2, O5, O11): the tests show the logic, not the rows.
- A level of INT0 that is gone before the core runs again wakes it, and no vector is
  served (DS pp. 46, 54). A pin change that is over by then wakes it with the flag set
  ([Port B](#the-interrupts_1)).

Waking from power-down takes up to 10 µs more than on the ATtiny10 (K7), for the
oscillator's start-up, which is not modelled here.

## The watchdog

`watchdog.v` is the watchdog of DS pp. 40-43. Its counter runs on the 128 kHz clock, which
comes from outside this logic (O2) and is not stopped by any sleep mode. `WDTCSR` is at
0x31 (DS p. 157): bit 7 `WDIF`, 6 `WDIE`, 5 `WDP3`, 3 `WDE`, 2:0 `WDP2:0` (DS p. 42).

| `WDP3:0` | Clocks of 128 kHz | At the nominal rate |
|---|---|---|
| 0 to 9 | 2K to 1024K, doubling | 16 ms to 8 s |
| 10 to 15 | reserved: 1024K | |

- **Protection** (DS p. 41). `WDIE` and `WDIF` are written without the signature, and `WDE`
  is set without it. At safety level 1 (`WDTON` clear) clearing `WDE` takes the CCP
  signature and `WDP` is free. At level 2 (`WDTON` set) `WDE` always reads 1 and a new
  `WDP` takes the signature.
- **Disabled,** with `WDE` and `WDIE` both clear, the counter is held at 0 (DS p. 40).
- **Reset mode.** With `WDTON` set every time-out resets, whatever `WDIE` says (DS p. 42).
  Otherwise, with `WDE` set a time-out resets the part. `WDTON`, a configuration bit
  of #32, forces it, and so does `WDRF`: `WDE` reads 1 while `WDRF` is set, and the
  program has to clear `WDRF` before it can turn the watchdog off.
- **Interrupt mode.** With `WDE` clear and `WDIE` set, a time-out sets `WDIF` and gives
  `irq[8]`. `WDIF` is cleared by writing 1 to it and by serving the vector. The counter
  starts again at every time-out, so without a `WDR` the interrupt comes back every period.
- **Interrupt-and-reset mode.** With both set, the first time-out is the interrupt. The
  next one resets, unless the vector was served, which clears `WDIE` and leaves the mode
  at System Reset, or `WDIF` was cleared and `WDIE` set again. A time-out with `WDIF`
  still set resets.
- **`WDR`** restarts the counter. The instruction gives one clock on `clk_cpu`; a
  flip-flop changes at every one, the watchdog clock sees the change, and the counter
  starts again. Two `WDR` inside one clock of 128 kHz are one restart.
- **Between the clocks.** `WDE`, `WDTON`, `WDRF` and `WDP` change seldom and go through
  two flip-flops each, so for a clock of 128 kHz they may disagree. Every time-out comes
  back as a change of a flip-flop, and sets `WDIF` or the reset on `clk_sys`.
- **A reset clears the counter,** so the first time-out comes a full period after the
  reset ends. `WDTCSR` is reset too, save that `WDRF` keeps the reset mode on.

## The supply monitor

`vlm.v` is `VLMCSR` at 0x34 (DS pp. 43-44): bit 7 `VLMF`, 6 `VLMIE`, 2:0 `VLM2:0`. The
thresholds are analog and come from outside (O5): `vlm_trip[n]` is high when the supply is
below level *n* + 1.

| `VLM2:0` | Level | When its output is high |
|---|---|---|
| 0 | off | nothing |
| 1, 2 | the two settings of level 1, both on `vlm_trip[0]` | a power-on reset; `VLMF` is not set |
| 3 | 2 (`vlm_trip[1]`) | `VLMF` |
| 4 | 3 (`vlm_trip[2]`) | `VLMF` |
| 5 to 7 | not allowed | nothing |

- `VLMF` follows the output of level 2 or 3 one clock behind. A 0 written to it clears it;
  with the supply low it is set again in the next clock
  ([Readings](#readings-of-the-data-sheet)).
- `irq[9]` is `VLMIE` and `VLMF` both set.
- The reset of level 1 is made from the input alone: it works with the clock stopped.
- K13 at our supply: level 1 never trips before the reset does, and level 3 always reads
  low. The logic shows what the analog block gives it; `vlm_trip` is three inputs so
  that the levels can be three fixed thresholds.

## The signals to the chip top

`sysctrl.v` joins the blocks above and answers on the bus. A chip top gives it:

| Signal | Way | Meaning |
|---|---|---|
| `clk_osc`, `clk_wdt`, `clki` | in | the main oscillator, the 128 kHz clock and CLKI on PB1 |
| `por_n`, `reset_pin_n` | in | power-on reset from the analog block, and PB3 |
| `rst_disbl`, `wdton` | in | configuration bits (#32) |
| `vlm_trip[2:0]` | in | the supply monitor's output for each level (O5) |
| `sleep_instr`, `wdr` | in | the core executes `SLEEP`, `WDR` |
| `irq_in[10:1]` | in | the requests of vectors 1 to 7 and 10 |
| `irq[10:1]`, `irq_ack[10:1]` | out, in | every request, with 8 and 9, and the ones the core serves |
| `stall` | out | the core is held after a wake |
| `clk_sys`, `clk_cpu`, `clk_flash`, `clk_io`, `clk_adc`, `clk_timer`, `clk_conv` | out | [The gates](#the-gates) |
| `rst_n` | out | the reset of the core and the peripherals |
| `osc_enable` | out | to the main oscillator |
| `io_stopped` | out | clkI/O is stopped: `port_b.v` takes it as `sleep` |

While `rst_disbl` is clear the chip top has to pull PB3 up, or the floating pin holds the
part in reset. `port_b.v` does not do it.

The program store is clocked by `clk_flash`, the core by `clk_cpu`, `port_b.v` by
`clk_io` and `timer.v` by `clk_timer`. `tests/sleep/tb_sleep.v` wires them so.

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
- `timer.v` answers 0x22 to 0x2F in the same way, save that a read of `TCNT0L` or
  `ICR0L` copies the high byte into its temporary byte, and only when `io_read` is high.
- `adc_ctrl.v` answers 0x17 and 0x19 to 0x1D, and `acomp.v` answers 0x1F, as `port_b.v`
  does: `io_rdata` is the byte at `io_addr`, whether or not `io_read` is high, and a read
  has no side effect.
- `sysctrl.v` answers 0x31, 0x34 to 0x37 and 0x3A to 0x3C. Its reads have no side
  effect. `CLKMSR`, `CLKPSR` and `WDTCSR` take a write only as [CCP](#configuration-change-protection-ccp) says.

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
- **A pin change is found without a clock while the I/O clock is stopped.** DS pp. 46 and
  54 say that the pin change interrupt wakes the core from every sleep mode, and the
  detector above is clocked by clkI/O, which stops outside idle. While `sleep` is high,
  a pin of `PCMSK` that differs from `pin`, the last level the clock saw, sets `PCIF0` at
  once. The set wins over every clear, as a new request does. A pulse that is over before
  the clock runs again wakes the core too and leaves the flag set: the change is what
  counts. The data sheet does not say that.
- **The low level is the pin itself, not `PINB`.** DS p. 46 says the level is
  detected without a clock. `PINB` is a clock behind, so the level mode reads
  `pb_in`.
- **A flag does not survive a change to the level mode.** DS p. 48 says `INTF0` is
  constantly zero there. It is cleared in the clock after `EICRA` selects the
  level, and reads 0 from the clock of that write.
- **A pulse is seen when a falling edge of the clock sees it.** DS pp. 47-48
  promise an interrupt for a pulse longer than a clock and none for a shorter
  one. With the latch, a pulse is seen exactly when it covers a falling edge.
- **Counting starts when `rst_n` rises.** The start-up delay of DS p. 30 is in
  `reset_ctrl.v`.
- **CCP counts clocks of `clk_sys`.** DS p. 21 gives four cycles for the signature and
  does not say what a cycle is. Every clock counts: those of an instruction of several
  clocks, and those of the hold after a wake. A write to a protected register is taken
  when its clock falls inside the window, so an instruction that starts inside it and
  writes later is refused. The data sheet does not say.
- **The core is held four clocks after a wake, and nothing is served inside the CCP
  window.** DS p. 21 gives four cycles from sleep and four for the response. A request
  that is up in the clock of `SLEEP` does not stop the clock, and the four clocks are
  added anyway. The data sheet does not say.
- **The monitor's level 1 is a power-on reset** (DS p. 44): `PORF` is set and the other
  flags are cleared.
- **`VLMF` can be written.** p. 38 says a 0 clears it and p. 43 calls it read-only. We
  build p. 38: the flag follows the monitor, and a 0 clears it for the clock.
- **`WDTCSR` resets to 0: the shortest period, and no watchdog unless `WDTON` is set.**
  The register description (p. 42) leaves `WDE` to the reset source; here it reads 1
  through `WDTON` or `WDRF`. After a watchdog reset the period is the shortest one.
- **Serving the vector clears `WDIE` only in interrupt-and-reset mode.** That is the
  paragraph of p. 41 that says so. In interrupt mode alone `WDIE` stays, as a program
  that uses the watchdog as a timer needs.
- **A reserved watchdog period never times out.** With `WDP3:0` from 10 to 15 (reserved,
  DS p. 42) the counter runs and reaches no time-out, so neither the interrupt nor the reset
  comes. The data sheet does not say.
- **A write that clears `WDIF` wins over a time-out in the same clock.** Writing 1 to `WDIF`
  in the very clock of a time-out leaves it clear. A write with 0 there does not touch a flag
  the time-out sets. The data sheet does not say.
- **A clock source that does not run stops the part.** Selecting it in `CLKMSR` closes the
  old source, and the new one never opens. The RESET pin cannot recover from this, because
  `rst_n` is a register on the system clock. Only power-on does.
- **A reset clears the watchdog's counter.** The data sheet does not say. Without it a
  part with the shortest period would time out again inside its own start-up time.
- **A pin change that is over before the clock runs again sets `PCIF0` all the same.**
  See [Port B](#the-interrupts_1). The set is asynchronous and made by combinational logic
  from the pins and `PCMSK`, so a glitch there while `sleep` is high sets the flag too. While
  a masked pin stays changed and `clkI/O` is stopped, the set holds: neither `irq_ack` nor a
  write of 1 clears `PCIF0` until the clock has taken the new level.
- **Mode 13 is built as mode 14.** Table 12-5 calls it reserved and gives nothing for it (DS
  p. 83). Its bits are those of mode 14 with one changed, so that is what it does.
- **"At TOP" and "at BOTTOM" are the ends of those cycles.** In the dual-slope modes a flag
  set at TOP or at BOTTOM, and the copy from an OCR0x buffer, happen at the clock edge that
  ends the TOP or the BOTTOM cycle, where the counter turns. The note under Figure 12-14 (DS
  p. 79) says that the one timing diagram serves every mode, and in the single-slope modes
  that edge is the one that clears the counter. So TOV0 reads 1 from the first clock after
  BOTTOM, and ICF0 and OCF0A from the first clock after TOP. The data sheet does not give
  the edge itself.
- **A match at TOP or at BOTTOM counts as made in the direction the counter takes next.**
  The data sheet leaves the match with OCR0x = TOP out (DS p. 82) and gives constant levels
  for the extremes (DS pp. 74, 76, 78). Reading the cycle at TOP as one made while down, and
  the cycle at BOTTOM as one made while up, gives both with no special case.
- **The block after a write to TCNT0 covers the OCR0x compares.** In modes 9, 11 and 15 the
  TOP is the compare on OCR0A, so there a blocked match also misses the TOP, as DS p. 70
  says of a write onto TOP. Where ICR0 or a fixed value is TOP, the counter still turns or
  clears, and only the flags and the outputs of a match are blocked. The data sheet does not
  say.
  *Superseded in part by
  [DR-0006](../spec/decision-records/DR-0006-timer-known-differences.md) (K26):* the sentence
  at p. 70 covers every PWM mode with a variable TOP by its wording, so in a PWM mode where ICR0
  is TOP the data sheet does say, and this part differs from it. What this part does is as above.
- **`COM0B1:0 = 01` with WGM03 set toggles OC0B.** The table calls it reserved (DS p. 82).
  The two channels are built alike.
- **The synchronisers of T0 and ICP0 always run,** whatever the clock select and the mode.
  DS p. 65 warns of a false clock pulse when the clock input is enabled while T0 is moving.
  With a synchroniser that always runs, an edge that is over before the select is written
  cannot count. The data sheet does not say.
- **A change of ICNC0 is not a capture.** The edge detector starts from the level it sees
  after the change. DS p. 67 says that a change of trigger source can capture. For the
  canceler the data sheet does not say.
- **A pin that is high when the reset ends is one rising edge,** seen three clocks later,
  because every synchroniser starts from 0. So ICP0 high at the end of the reset captures
  once for a program that selects rising edges in its first clock, and T0 high then counts
  once for one that selects rising edges just as early. DS pp. 67-68 tell a program to clear
  ICF0 after a change, which covers the capture. The data sheet does not say.
- **The first conversion's extra 13 clocks are an initialisation pass.** DS p. 92 says the
  first conversion initialises the analog circuitry and Table 14-1 puts its sampling
  instant at 16.5. We run the sequencer once through in those 13 clocks, and give the
  conversion that follows 3.5 clocks of sampling like any other. The data sheet does not
  say what goes on in them.
- **An auto-triggered conversion restarts the prescaler half a clock in.** Table 14-1 gives
  it 4 clocks to the sampling instant and 13.5 to the end, against 3.5 and 13. The half
  clock is that restart; the three clkI/O clocks of synchronisation come before it. The
  text next to the table says two clocks to the sampling instant, which disagrees with
  its own table; we follow the table.
- **Selecting a trigger source whose flag is already set starts nothing.** DS p. 134 says
  it is a trigger edge. The sources here are the events of the flags, not their levels, so
  a set flag has no edge to give. A program that relies on it sees one conversion fewer.
- **`ACIS1:0` of 01 sets no flag.** The data sheet calls it reserved (DS pp. 89-90).
- **A change of `ACIS1:0` or of `ACD` is not an event by itself.** An event is a change of
  `ACO` between two clocks. The data sheet warns of an interrupt when the bits are changed
  (DS pp. 89-90); with the comparator off the output changes, which is such an event.
- **With the comparator off, `ACO` reads 0.** The data sheet does not say what it reads.
- **TSM holds the prescaler, not the counter.** DS p. 87 says that TSM halts the timer. What
  it keeps is the prescaler reset (DS p. 88), so a timer on undivided `clkI/O` or on T0 goes
  on counting. The data sheet does not say for those.
- **A capture on a timer clock copies the counter before its own update.** The data sheet
  does not say.
