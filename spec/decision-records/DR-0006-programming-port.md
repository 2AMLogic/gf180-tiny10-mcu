# DR-0006: The programming port and the handover of the program memory

- **Status**: proposed. Not ratified: it changes how row D10 is met and proposes the
  switch that open row O14 asks for. O14 stays open until this record is ratified
  with a load-and-start simulation at several rates and phases behind it.
- **Date**: 2026-12-24
- **Rows**: D10, D11, D12; O14
- **Builds on**: [DR-0004](DR-0004-program-storage.md)

## Decision

1. **One port, two clocks.** The program memory keeps its one port. The core has
   it on the system clock; the programming port has it on the clock the programmer
   drives, TPICLK. The port never samples the system clock and the core never
   samples TPICLK, so no ratio between them is needed, as DR-0004 says.
2. **The handover** (`rtl/sram_port.v`):
   - A session starts when RESET goes low. That cuts the core off from the memory
     at once, without any clock: the memory's chip enable goes high through a gate,
     not a register. The core's reset asserts at the same moment.
   - The memory clock changes to TPICLK at the first rising edge of TPICLK in the
     session, which the data sheet puts at least tRST after RESET falls (DS p. 105).
   - It changes back when the session ends, whether or not TPICLK runs.
   - The chip enable is high across every change of the clock: the memory does
     nothing on a clock edge while it is high.
   - The core is released four system clocks after the session ends, by a register
     on the system clock. With that clock stopped it waits, as the core does.
3. **The core is held** until a session has written or erased the program memory
   and ended, as DR-0004 decision 1 says. A power-on reset alone clears that state
   and the configuration and calibration bytes. A session that ends with NVM
   programming still enabled keeps the port on and the core held, until power is
   cycled (DS p. 106). `sram_port.v` gives the reset block one signal, `run_n`, to
   AND with its own resets.
4. **The port** (`rtl/tpi_phy.v`, `rtl/tpi.v`) follows DS pp. 104-114 and
   pp. 119-123: the frame, the guard time, the instructions, the control and status
   space, the key, the command register and the busy flag. The bytes at 0x3F00 to
   0x3FC3 that a program reads are in `rtl/nvm_regs.v`.
5. **The loader port is the place for the OTP.** `sram_port.v` has one loader
   port. The copy of the OTP into the memory at start-up (#23) is a second user of
   it, with its own request instead of the RESET pin.

## What the port maps onto the memory and the registers

| Through the pins | In this part |
|---|---|
| A byte read at 0x4000 to 0x43FF | A read of the program memory |
| `WORD_WRITE`: the low byte, then the high byte | A write of one 16-bit half of a memory word. The low byte alone waits in a register. |
| `CHIP_ERASE`, and `SECTION_ERASE` in the code section | The whole memory to 0xFF, one word a clock of TPICLK, while `NVMBSY` reads 1 |
| `WORD_WRITE` at 0x3F40 and 0x3F41 | The configuration byte, in a register |
| `SECTION_ERASE` at 0x3F40 or 0x3F41 | The configuration byte to 0xFF |
| `WORD_WRITE` at 0x3F80 and 0x3F81 | The calibration byte, in a register |
| `SECTION_ERASE` at 0x3F80 or 0x3F81 | The calibration byte to 0xFF, and "none written" |
| Anything at 0x3F00, 0x3F01 or 0x3FC0 to 0x3FC3 | Nothing. The lock bits read 0xFF and the signature is fixed (DR-0004). |

A write replaces what was there, as row K17 says. The calibration byte is written
with the word-write sequence of DS p. 121, at the calibration word, because
DR-0004 decision 2 and row D12 need it written and the data sheet makes that
section read-only to a programmer (DS p. 115). That is a difference from the
ATtiny10 for a programmer that expects a write there to fail.

## Readings of the data sheet, and what was chosen

- **A frame of all zeros.** A BREAK is twelve bit times of low level, and a zero
  byte with its parity bit is the same twelve bits (DS pp. 106-107). The documented
  way out of programming is a zero to the NVMEN bit (DS p. 122), so the port takes
  an all-zero frame as a zero byte while it expects an operand, and as a BREAK at
  every other time. That also explains why two BREAKs are said to always work
  (DS p. 109): the first ends a message that was under way.
- **The key** is sent least significant byte first: FF 88 D8 CD 45 AB 89 12. This
  was checked against a public programmer, not against a part.
- **The error state keeps the key.** After a parity error, a frame error or a
  collision, the port answers nothing until a BREAK (DS p. 109). The enable bit,
  the pointer and the guard time are kept; a message that was under way is dropped.
  An instruction the port does not have puts it in the error state too.
- **The reply** starts five bit times after the guard time, counted from the last
  stop bit of the instruction. The data sheet asks for two (DS p. 108).
- **The erase runs on TPICLK.** The programmer polls `NVMBSY`, which takes clocks.
  A programmer that releases RESET without waiting leaves the erase half done, and
  the core then runs what is there. On the ATtiny10 an erase finishes by itself.
- **What a session sees outside the memory.** The two registers of the controller
  at I/O 0x32 and 0x33; 0 at every other I/O address, at the data RAM and at every
  reserved address. A write there has no effect. What a program sees at 0x32 and
  0x33 is 0, always: the session state is cleared when the session ends, so no
  command or busy flag can be standing while a program runs. The data sheet does
  not say what a session sees there.
- **A program reads 0x3F00 to 0x3FFF like the program**, one clock more (DS p. 115),
  although the bytes are in registers. The reserved bytes between read 0.
- **Nothing without the key** can be written, through the command register or the
  data space. Reads are not gated (DS p. 112).

## The cases

| Case | What happens |
|---|---|
| No system clock | Nothing on the system side is asked for. The core is cut off by the gate, the memory clock changes at a TPICLK edge, and the core waits for its clock after the session. |
| Entry while the CPU runs, at any phase of either clock | The cut-off is a gate on RESET, so the core's address and enable stop at the memory at once. Its clock may run on: it is held in reset. A read that the cut-off interrupts changes nothing in the memory. |
| First access after power-up | The memory needs one clock edge with the enable high (gf180-sram interface record). Before the first access of a session there are the 16 clocks of the enable sequence, two BREAKs and the key; after a session there are four system clocks. |
| RESET released in the middle of a frame, or between the two bytes of a word | No write. The half message is dropped with the rest of the session state, so the low byte of one session never meets the high byte of the next. |
| A RESET pulse with no message | A reset of the core: the program survives and runs again from 0x000 (row D11). A pulse shorter than tRST is not promised to reset (DS p. 39); here any low level is a session. |
| RESET released with programming enabled | The port stays on and the core stays held, until power is cycled. |
| RESET released in the middle of an erase | The erase stops. The core is released, since the session did write the memory. |
| CLKI and TPICLK on PB1 | The system clock may be the programmer's clock, may run at any other rate, or may stop. Each is allowed: the only crossings are the gate, a request taken at an edge of the clock it is given to, and a release counted on the system clock. |

## Timing constraints to check later

The switch adds no clock of its own. What static timing has to show:

1. **Pulse widths.** The switch never shortens a pulse of either clock while the
   enable is low. A pulse can be cut only at a change of the clock, when the enable
   is high. So the memory has to work with the programmer's pulses (200 ns low and
   high, DS Table 17-9) and with the system clock's (row T1). The gf180-sram
   interface record ratifies no minimum pulse: that is the constraint to add there.
2. **The TPICLK domain:** a 500 ns period; the pin changes at falling edges and is
   sampled at rising ones (DS p. 107); 50 ns of setup and 100 ns of hold at the
   pin (DS Table 17-9); the reply valid 200 ns after the falling edge.
3. **The change of clock** is a mux output. Its select changes just after a rising
   edge of the clock it hands over to, or when the session ends. The first edge
   after the change can be early or late by the delay of that path: the memory's
   setup and hold have to be met against it, with the enable high at that edge.
4. **`run_n`** is a register output. Its recovery and removal against the system
   clock have to be met at the asynchronous resets of the port registers.

## Evidence

`verification/tests/tpi/` drives PB0, PB1 and PB3 as a programmer does, with the
core on a system clock that the tests stop, run at 66.6 ns to 1 µs, and run at the
programmer's own rate. Its tests cover the instructions, the guard time, parity,
frame and collision errors with recovery by BREAK, every erase and write command,
the reset sources of row D11, the cases above, and the load-and-run of row D10. A
monitor in the tests checks the two promises of decision 2 on every edge of the
memory clock. **At the time of writing these tests do not all pass**: see the pull
request that adds them. The record stays proposed until they do.

## Consequences

- O14 can close on this record once the load-and-start tests pass at several rates
  and phases, and the constraints above are in the static timing of the built part.
- The reset block (#33) gets `run_n` to AND with its resets, and must not filter
  RESET for longer than tRST (700 ns at 3 V, DS Table 17-4) before the port sees it.
- During a session the port logic gives PB0 to the port and makes PB1 and PB3
  inputs (DS pp. 104-105). The port's pull-up on PB0 is on for the session.
- The port logic runs on a clock from a pin, so it needs the pin's timing bounds
  as its constraints, and row D10 asks for exactly that.
