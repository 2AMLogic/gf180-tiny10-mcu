# DR-0007: The programming port and the handover of the program memory

- **Status**: proposed. Not ratified: it changes how row D10 is met and proposes the
  switch that open row O14 asks for. O14 needs ratification, a load-and-start
  simulation at several rates and phases, and static timing of the built part.
- **Date**: 2026-12-24
- **Rows**: D10, D11, D12; O14
- **Builds on**: [DR-0004](DR-0004-program-storage.md)

## Decision

1. **One port, two clocks.** The program memory keeps its one port. The core has
   it on the system clock; the programming port has it on the clock the programmer
   drives, TPICLK. The port never samples the system clock and the core never
   samples TPICLK, so no ratio between them is needed, as DR-0004 says.
2. **The handover** (`rtl/sram_port.v`):
   - Each clock reaches the memory through its own gate. A gate closes only while
     its clock is low, and opens only after two falling edges of that clock have
     found the other gate closed: the first flop takes the level from the other
     domain and has a cycle to resolve, the second arms the gate. No pulse is
     started part way, and the two are never open together. Between running clocks
     no pulse is meant to be cut, but that is not guaranteed: the closing side has
     no synchroniser, and a latch that is left undecided can give the memory a
     short pulse, also in the middle of a core access (constraint 4).
   - A session starts when RESET goes low. That raises the memory's chip enable at
     once, through a gate, not a register. The core's reset does not act at once:
     the core takes it at its next system clock edge.
   - The system clock's gate closes after the first rising edge of TPICLK in the
     session, and TPICLK's opens two falling edges of TPICLK after it has found
     that one closed.
   - An erase holds the session on until one read cycle after its last word,
     whatever RESET and the NVM enable do. So RESET never cuts a write of the
     memory, and the chip enable is held for a TPICLK period after the last one.
   - A session's end raises the chip enable at once. TPICLK's gate then closes,
     the system clock's opens, and the core is released four system clocks after
     the session ended, by a register on the system clock.
   - A clock stopped high would hold its gate open for ever. The other domain
     closes it then: the system clock's gate at the second TPICLK edge of a
     session, TPICLK's at the second system clock edge after one. The pulse that is
     cut has been high for at least one period of the other clock. A clock stopped
     low closes, or has closed, its own gate.
   - A power-on reset closes both gates and clears the handover state, with or
     without a clock. After it the system clock's gate opens at the second falling
     edge of the system clock. Without this the state is undefined until a session
     has ended, and the core's clock may never reach the memory.
   - The two gates are latches, `rtl/gate_latch.v`, not instances of
     `rtl/clk_gate.v`, where every other gated clock of this design is made. That
     cell can only change while its own clock is low; a clock stopped high needs
     an override from the other domain, which it does not have. A library
     clock-gating cell has none either: gf180-riscv-soc put an `icgtp` in place
     of its core's clock gate, which never has to close with its clock high.
     That record's reason for a substitution does apply here: these latches have
     a reset, and `klt synthesize` maps inferred latches without one only
     (klayout-tools#11072). So synthesis replaces `gate_latch` with
     `flow/gate_latch_latrnq.v`, one `gf180mcu_fd_sc_mcu9t5v0__latrnq_1`: `E` is
     the inverted clock and `RN` the inverted forced close. The mapping is in
     `verification/records/core-area-3.md`. The constraints have to name these
     two clocks as well.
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
| `CHIP_ERASE`, and `SECTION_ERASE` in the code section | The whole memory to 0xFF, one word a clock of TPICLK, while `NVMBSY` reads 1; then one read cycle |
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

- **A frame of all zeros** is a BREAK wherever it comes, also where an operand or
  a key byte is expected: it drops the message (DS pp. 106, 109). The byte 0x00,
  such as the zero to the NVMEN bit that leaves programming (DS p. 122), has its
  stop bits high and is not a BREAK. A BREAK longer than a frame is one BREAK: its
  later zeros are not a start bit until the line has been high.
- **A damaged frame carries nothing.** An instruction, operand or key byte with a
  wrong parity or stop bit is not taken.
- **A high byte needs its low byte.** In a word write, a high byte with no low
  byte since the session began, or since the last word write, writes nothing.
- **The key** is sent least significant byte first: FF 88 D8 CD 45 AB 89 12. This
  was checked against a public programmer, not against a part.
- **The error state keeps the key.** After a parity error, a frame error or a
  collision, the port answers nothing until a BREAK (DS p. 109). The enable bit,
  the pointer and the guard time are kept; a message that was under way is dropped.
  An instruction the port does not have puts it in the error state too.
- **The reply** starts two bit times after the guard time, as the data sheet asks
  (DS p. 108), counted from the last stop bit of the instruction, where the port
  can. It cannot go below three idle bit times for a reply from a register or I/O
  space: the received byte, the request to send and the load of the sender are
  three registers in a row. A byte of the program memory takes two more: the
  memory takes the read at one edge and the port takes the data two edges after
  the request. So the reply is late only at guard times of 0 bits (one bit, or
  three for the program memory) and 2 bits (one bit, program memory). Removing
  the rest needs a path without a register from the receiver to the sender, and
  to the memory's address. That was not chosen: it lengthens the path from the
  PB0 pin, for guard times a programmer has to select. The reset value is 128
  bits.
- **A code-section read during an erase** (`SLD` while `NVMBSY` reads 1) is
  answered with 0x00. The erase has the memory port, so there is no content to
  give. It is not an error state, and the byte says nothing about the memory: a
  programmer polls `NVMBSY` to 0 before it reads.
- **Nothing is received during the guard time.** From the end of an instruction
  that asks for a reply to the end of that reply the receiver is off, and the
  collision check runs only while the reply's bits are sent. A BREAK that begins
  and ends inside the guard time (128 bits after a reset) is lost, and the reply
  is still driven. A programmer waits for the reply, or for its time to pass,
  before it sends a BREAK. The data sheet's behaviour for a BREAK there was not
  established.
- **The erase runs on TPICLK.** The programmer polls `NVMBSY`, which takes clocks.
  A programmer that stops clocking leaves the erase waiting. If it has also
  disabled programming and released RESET, the session stays on and the core held
  until TPICLK has clocked the erase and its read cycle to the end, or power is
  cycled. On the
  ATtiny10 an erase finishes by itself. Holding the session was chosen over
  ending it with RESET: that would cut the memory's write at a moment unrelated
  to TPICLK, and could corrupt a word, and it would let the core run a half
  erased program.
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

## Known differences this record proposes

These join the list in section 6 of the target specification when this record is
ratified, and not before.

| # | ATtiny10 | This part | Affects |
|---|---|---|---|
| K29 | An erase finishes by itself | An erase runs on the programming clock. If that clock stops, the erase waits, and the session and the hold of the core last until it is done, also with programming disabled and RESET released | Loaders must poll `NVMBSY` to 0 before reading, stopping TPICLK or releasing RESET |
| K30 | The port's reply starts two bit times after the guard time (DS p. 108) | The same, but no sooner than three bit times after the instruction, five for a byte of the program memory: one to three bits late at a guard time of 0, one bit late for the program memory at 2 | Programmers that set such a guard time and expect the reply at an exact bit |


| Case | What happens |
|---|---|
| No system clock | The core's enable is cut by the gate on RESET. If the clock stopped high, its gate is closed by the second TPICLK edge. The core waits for its clock after the session. |
| Entry while the CPU runs, at any phase of either clock | The enable is raised by a gate on RESET, and the clock pulse under way ends as usual. A read that this interrupts changes nothing in the memory. |
| First access after power-up | The memory needs one clock edge with the enable high (gf180-sram interface record). Before the first access of a session there are the 16 clocks of the enable sequence, two BREAKs and the key; after a session the system clock has at least one edge with the enable high before the core's first access. |
| A session ended by RESET in the middle of a frame, or between the two bytes of a word | No write. The half message is dropped with the rest of the session state, so the low byte of one session never meets the high byte of the next. With programming still enabled the session does not end (below), and a low byte goes on waiting. |
| A RESET pulse with no message | A reset of the core: the program survives and runs again from 0x000 (row D11). A pulse shorter than tRST is not promised to reset (DS p. 39); here any low level is a session. |
| RESET released with programming enabled | The port stays on and the core stays held, until power is cycled. |
| RESET released in the middle of an erase, programming disabled | The session stays on and the erase goes on as TPICLK clocks. It ends the session one clock after its last word, and the core is then released. With TPICLK stopped the core stays held. |
| CLKI and TPICLK on PB1 | The system clock may be the programmer's clock, may run at any other rate, or may stop. Each is allowed: the crossings are those of decision 2 and of the constraints below. |

## Timing constraints to check later

Ratification requires bounds on the memory clock pulse and input setup and hold.
[The SRAM record at `624884d`](https://github.com/2AMLogic/gf180-sram/blob/624884dccc426037c8e97f536ac9988c43adb2b8/spec/clock-pulse-bound-decision.md)
now gives tested clock pairs and input arcs. It leaves the long phases of both
clocks and four input polarities uncharacterised.

1. **Pulse widths.** The memory sees whole pulses of the two clocks, and the long
   ones of a forced close. So it has to work with the programmer's pulses (200 ns
   low and high, DS Table 17-9) and with the system clock's (row T1).
2. **The TPICLK domain:** a 500 ns period; the pin changes at falling edges and is
   sampled at rising ones (DS p. 107); 50 ns of setup and 100 ns of hold at the
   pin (DS Table 17-9); the reply valid 200 ns after the falling edge.
3. **RESET against either clock.** RESET raises the chip enable without regard to
   a clock. A change of RESET within the memory's setup and hold window of a
   rising edge of the open clock is not covered by the gates: the memory cycle of
   that edge is then undefined. Those cycles are reads. An erase holds the session
   until the read cycle after its last word, and a write is taken one TPICLK after its frame, with programming enabled, which
   takes further frames to disable; so RESET does not end a session under either.
   A session that ends because the erase is done, or because programming was
   disabled with RESET high, ends just after a rising edge of TPICLK: the hold of
   the chip enable at that edge has to be met. That edge takes a read, after an
   erase too. The last write of an erase is one TPICLK earlier: the enable,
   address, data and masks are held over that whole period, and the write enable
   rises just after the edge, as after any other write. Those inputs' hold is
   the ordinary hold of the memory's inputs, from registers on TPICLK through
   the gated clock.
4. **The gates.** Each arm is two flops at falling edges. The first samples a
   level from the other domain (the other gate) one period before the second
   samples it. The second drives the gate during the low phase. The mean time
   between failures at row T1's clock is to be stated before ratification
   (see Evidence below).
   The two flops cover opening only. A gate is closed by a level from the other
   domain that reaches its latch directly: `turn`, as it rises for the system
   clock's gate and falls for TPICLK's, and the forced closes. A change at the
   edge that closes the latch can leave it undecided for part of a pulse, and
   these flops do not remove that. A close through flops of the gate's own clock
   would never come if that clock were stopped, or too late for the forced
   close. The gates are latch cells: the flow has to time them as clock gates.
   The `latrnq_1` has checks of its own that have to be in that run. `E` is the
   inverted clock, so its minimum high pulse (1.246 ns at ss, 125 C, 3.0 V) is a
   minimum low time of each gate's clock. `RN` is the inverted forced close: it
   has a minimum low pulse (0.731 ns at the same corner), and recovery and
   removal arcs against the falling edge of `E`, a rising edge of the clock.
   Those arcs check the release of the forced close, not its assertion, which
   the library does not time against `E`. Both gates, both arcs and both pulse
   widths are to be reported. In the RTL the latch's `D` is low whenever `shut`
   is released (the arm flops are held cleared), so no release is meant to
   change `Q`; that is an argument from the source, not a timing result.
5. **`run_n`** is combinational: `por_n & ld_loaded & ~session & quiet[2]`. It
   is not a register output. All four terms have to be constrained to the
   asynchronous resets it drives, through the reset block (#33):
   - `quiet[2]`, a register on the system clock, is the term meant to raise it.
     Recovery and removal against the system clock are timed from it.
   - `session` is an asynchronous level. It lowers `run_n` at once. It also
     clears `quiet`, so `~session` rising at a session's end is masked until
     `quiet[2]` sets again.
   - `ld_loaded` is a register on TPICLK. It is set only in a session, while the
     other terms hold `run_n` low.
   - `por_n` is asynchronous. It lowers `run_n` at once, and it clears the
     register behind `ld_loaded`, so its release does not raise `run_n`.

   A timing exception for `session`, `ld_loaded` or `por_n` may rest only on
   this masking, and each has to be written as such. A very short pulse on
   RESET can give a pulse on `session`, and so on `run_n`, too short to reset
   every flop: the minimum reset pulse of the flops it drives has to be met or
   the reset block has to stretch it.
6. **The asynchronous clears of the handover.** `sys_meta` and `sys_arm` are
   cleared by `turn`, which rises on TPICLK and falls with `session`; `quiet` is
   cleared by
   `session`. `session` follows the RESET pin, unsynchronised to either clock (and falls on
   TPICLK when `nvmen` or `busy` was the last to hold it), so
   the recovery and removal of these clears against the system clock have to be
   checked, as have those of `turn`, `late`, `ld_meta` and `ld_arm` against TPICLK. The same
   holds for the release of `por_n` against both clocks. `session` is also the
   asynchronous reset of the port's registers in `rtl/tpi.v` and
   `rtl/tpi_phy.v`, so its release at the start of a session has a recovery and
   removal against TPICLK there too.
7. **Quasi-static levels.** `cfg_byte`, `calibration` and `cal_valid` are
   registers on TPICLK in `rtl/nvm_regs.v` that the reset block (#33) reads on the
   system clock; `core_byte` is read from them by the core, and `loaded` goes into
   `run_n`. None is synchronised. They change only while the port can write, which
   needs programming enabled, so a session is on and the core is held; the core is
   released four system clocks after it. Logic on the system clock that reads them
   must take them only after that release, not while `run_n` is held low by a
   session.
8. **Both edges of TPICLK.** The port uses both, so these paths have half a
   period, and each has to fit the shorter phase of the programmer's clock
   (200 ns, constraint 1):
   - rising to falling: `tx_state` and `tx_shift` to `data_out`, `data_oe` and
     `prev_bit` in `rtl/tpi_phy.v`;
   - falling to rising: `data_oe` back to `collision`, `tx_state` and `tx_bit`;
   - falling to rising in the handover: from `ld_arm` through the TPICLK gate's
     latch to the gated clock, and from the latch's output through the enable,
     write enable, mask, address and data selects to the memory's inputs, which
     it samples at the next rising edge.

   The output delay from a falling edge to the pin is in constraint 2.

## Evidence

The [first pre-layout run](../../verification/records/program-timing.md) and
[comparison with the SRAM bounds](../../verification/records/program-timing-bounds.md)
leave constraint 1 unshown. The timed paths through the loader latch meet
constraint 8. Under constraint 3, the chip enable holds at a clocked session
end, but ordinary writes miss hold. The gated clock arrives late at the memory.
Four input polarities have no check. The latch `RN` pulse and release and several
releases under constraint 6 also remain untimed.

### Mean time between failures (constraint 4)

The evidence does not support a numerical MTBF for either opening synchroniser.
At T1's 15 MHz, `sys_meta` and `sys_arm` sample on falling edges 66.7 ns apart.
At 2 MHz, `ld_meta` and `ld_arm` have 500 ns. The settling time available to
the first stage depends on clock-to-Q, interconnect delay, second-stage setup,
clock skew and uncertainty. Both pairs miss hold at ff, −40 °C (−0.11 ns
pre-layout).

All four map to `gf180mcu_fd_sc_mcu9t5v0__dffnrnq_1`. Its five Liberty
views in the timing run give ordinary clock-to-Q and setup and hold arcs.
They supply neither the metastability decay time constant nor the effective
sampling aperture. We also lack the routed settling times and a rate of
asynchronous changes of the opposite gate at each sampler. Those levels change
at handover, so the two clock frequencies alone cannot give that rate.
An MTBF for opening would still exclude the direct closes and the
asynchronous release of `turn` at session entry.

### Load-and-start and switch tests

`verification/tests/tpi/` drives PB0, PB1 and PB3 as a programmer does, with the
core on a system clock that the tests stop, run at 66.6 ns to 1 µs, and run at the
programmer's own rate. Its tests cover the instructions, the guard time, parity,
frame and collision errors with recovery by BREAK, every erase and write command,
the reset sources of row D11, the cases above, and the load-and-run of row D10,
with the session ended at three phases of each running system clock. A monitor in
the tests checks the chip enable and the pulse widths of the memory clock. All 37
tests pass, and they are in `make cocotb`. It is a zero-delay simulation.

`verification/tests/switch/` drives `sram_port.v` alone and is in `make cocotb`.
It releases the session with the loader's enable left low, at many phases of
running clocks and with either clock stopped high or low. At every edge of the
memory clock it checks the pulse width, that the address source moves only with
the enable high, and that no cycle is taken outside a session. It is a zero-delay
simulation: it shows the order of events, not constraint 3 or 4. Its power-up case
keeps the session low, fills the handover state with ones, and checks that a
power-on reset alone clears it and that the core's clock then reaches the memory,
with either clock starting high or low.

`flow/request-synth-sram-port.json` maps the switch with no inferred latch and two
`latrnq_1`, and `tests/switch/` was run once with those cells at zero delay
(`verification/records/core-area-3.md`, which says what that run left out).

## Consequences

- O14 can close on this record once it is ratified and the constraints above are in
  the static timing of the built part. The load-and-start tests pass.
- The reset block (#33) gets `run_n` to AND with its resets, and must not filter
  RESET for longer than tRST (700 ns at 3 V, DS Table 17-4) before the port sees it.
- During a session the port logic gives PB0 to the port and makes PB1 and PB3
  inputs (DS pp. 104-105). The port's pull-up on PB0 is on for the session.
- The port logic runs on a clock from a pin, so it needs the pin's timing bounds
  as its constraints, and row D10 asks for exactly that.
