# DR-0006: The timer's known differences

- **Status**: RATIFIED on merge of pull request #63, after the operator ratifies it. Until then: proposed.
- **Date**: 2026-12-24 (issue #55)
- **Rows**: K24 to K28

## Decision

1. Five of the ten timer readings in `rtl/README.md` say what this part does
   where the data sheet is silent, or says something else. The five that a
   program can meet get a row in section 6 of the target spec: K24 to K28.
2. The other five get no row. Each has its reason below.
3. The readings stay in `rtl/README.md`, and the rows cite them. No reading
   changes. One note is added there, under the reading on the block after a
   write to `TCNT0`: this record supersedes what it says of the data sheet.
4. Nothing changes in `rtl/`. These rows come from readings of the data sheet,
   not from a test that failed. This record names what is already built, so
   that a user is told before a program meets it.
5. The data sheet states what the ATtiny10 does for two of the five, K24 and
   K26. K26 differs from that statement where ICR0 is TOP in a PWM mode, and
   its row says it may differ from a real part. The statement does not reach
   CTC with ICR0 as TOP (mode 12), which K26 covers too. K24 is listed conservatively (below). For the
   other three a real part's behaviour is unknown, and the row says it may
   differ, as K20 does.

## What earns a row

A reading earns a row when both hold:

- a program reads the consequence: a pin, a register, a flag, a count or an
  interrupt; and
- the data sheet does not prepare a program for it. It is silent, it marks the
  setting reserved, or it says the ATtiny10 does something else.

A reading does not earn a row when it moves something by one clock inside a
timing that the data sheet itself leaves that coarse, or when it only withholds
a spurious event that a program should not have had.

## The ten readings

The readings are in `rtl/README.md`, under "Readings of the data sheet". They
were taken when the timer was built (#49). This is the order they are in there.

| Reading | What a program sees | Row |
|---|---|---|
| Mode 13 is built as mode 14 | A timer in fast PWM with ICR0 as TOP, with its outputs and flags | K27 |
| "At TOP" and "at BOTTOM" are the ends of those cycles | A flag that reads 1 one timer clock earlier or later than on a part that picks the other edge | none |
| A match at TOP or at BOTTOM counts as made in the direction the counter takes next | The constant levels that the data sheet gives for OCR0x at TOP and at BOTTOM | none |
| The block after a write to TCNT0 covers the OCR0x compares | A counter written onto TOP that turns or clears, or that runs on to 0xFFFF | K26 |
| `COM0B1:0 = 01` with WGM03 set toggles OC0B | OC0B toggles at each match, and the pin is taken from the port | K28 |
| The synchronisers of T0 and ICP0 always run | No false count when the clock is selected, and no capture when the mode changes | none |
| A change of ICNC0 is not a capture | No capture at the change | none |
| A pin that is high when the reset ends is one rising edge | One capture, or one count, after a reset | K25 |
| TSM holds the prescaler, not the counter | A counter that goes on counting under `TSM` | K24 |
| A capture on a timer clock copies the counter before its own update | An `ICR0` that is one count away from a part that copies after the update | none |

## The five with a row

### K24: `TSM` holds the prescaler

The data sheet says that `TSM` keeps the prescaler reset asserted, and that
this halts the timer while it is configured (DS p. 87). `PSR` is cleared at
once unless `TSM` is set (DS p. 88). That holds a counter that is clocked
through the prescaler. One on undivided `clkI/O`, or on T0, is not behind the
prescaler, and here it goes on counting.

This is a conservative row. The mechanism the data sheet names, a held
prescaler reset, gives the same result as this part, so a real part may well
do the same. The row is kept because the data sheet also says that the timer is
halted, without excepting these clock selects, and a program that relies on
that sentence sees the counter move. That this part counts on is certain and
tested. What a real part does is not stated.

### K25: a pin that is high when the reset ends

Both input synchronisers start from 0. A pin that is high when the reset ends
is therefore a rising edge, seen three clocks later. A program that selects
rising edges in its first clocks gets one capture from ICP0, with `ICF0` set,
or one count from T0. The data sheet tells a program to clear `ICF0` after it
changes the trigger source or the edge (DS pp. 67-68). Of the first clocks after
a reset it says nothing. A real part may start its synchronisers from 0 as
well, or not.

### K26: a write of TOP into `TCNT0`

The data sheet tells a program not to write TOP into `TCNT0` in a PWM mode with
a variable TOP, because on the ATtiny10 the TOP is then lost and the counter
runs on to 0xFFFF (DS p. 70). That is what happens here when OCR0A is the TOP,
in modes 9, 11 and 15: there the TOP is the compare that the write blocks.

With ICR0 as the TOP, in modes 8, 10 and 14, and in mode 13, which runs as 14
(K27), the TOP is not a compare here. The counter still turns or clears, and
the flags of the TOP are still set. Only the matches on OCR0x in that clock are
lost.

Mode 12, CTC with ICR0 as TOP, does the same here: a write of TOP into `TCNT0`
keeps the TOP, the counter clears and `ICF0` is set. In mode 4, CTC with OCR0A
as TOP, the same write loses the TOP and the counter runs on. The sentence at
p. 70 is about PWM modes, so it does not prepare a program for mode 12, and the
row names it.

The reading in `rtl/README.md` says that the data sheet does not say what
happens where ICR0 is TOP. This record supersedes that statement: the sentence
at p. 70 covers every PWM mode with a variable TOP by its wording, ICR0
included. In mode 12, which is not a PWM mode, the reading's statement stands.
What the reading says this part does is unchanged.

### K27: mode 13

Table 12-5 lists mode 13 as reserved, with no TOP, no update point and no
overflow point (DS p. 83). In `rtl/timer.v` the mode bits are decoded so that
13 goes with 14. It runs as mode 14: fast PWM with ICR0 as TOP, and ICP0
disconnected. A program reaches it with one write. What a real part does is
not published.

### K28: `COM0B1:0 = 01` with WGM03 set

The compare output tables for the PWM modes say that this setting toggles OC0A
when WGM03 is set, and mark OC0B reserved (Tables 12-3 and 12-4, DS p. 82).
Both channels are built alike here, so OC0B toggles at each match and the pin
is taken from the port. What a real part does is not published.

The issue names Table 12-5 for this setting. Table 12-5 is the list of modes.
The row cites Tables 12-3 and 12-4.

## Why the other five have no row

- **"At TOP" and "at BOTTOM" are the ends of those cycles.** In fast PWM the
  data sheet sets the flag in the cycle the counter is cleared (DS p. 73),
  which is this reading. In the dual-slope modes it leaves the edge open, and
  a part that picks the other edge shows the flag one timer clock earlier or
  later. A program sees that only by holding a flag against the counter to one
  clock.
- **A match at TOP or at BOTTOM counts as made in the direction the counter
  takes next.** It is what gives the constant levels that the data sheet states
  for OCR0x at TOP and at BOTTOM (DS pp. 74, 76, 78). A program sees those
  levels, not the reading.
- **The synchronisers of T0 and ICP0 always run.** It withholds two events
  that a real part may give. One is a false clock pulse when the T0 clock is
  enabled while T0 is moving, of which the data sheet warns (DS p. 65). The
  other is a capture when a program leaves a mode that uses ICR0 as TOP, in
  which the data sheet says the input is off (DS p. 68). A program can notice
  only an event that fails to appear, and that it should not have had.
- **A change of ICNC0 is not a capture.** The data sheet says that a change of
  trigger source can capture (DS p. 67), and nothing about the canceler. Here
  nothing captures. As above, a program can notice only by missing an event
  that it should not have had.
- **A capture on a timer clock copies the counter before its own update.**
  `ICR0` then reads one count away from a part that copies after the update,
  and only when the capture falls in the clock of a count. One count is the
  resolution of a capture in any case: the pin is sampled once per system
  clock and the synchroniser takes 2.5 to 3.5 clocks (DS pp. 65, 67), so an
  edge moved by part of a clock can already change the count. The difference
  is inside that.

## Evidence

The tests are in `verification/tests/timer/test_timer.py`. The whole file, 68
cases, passed on `make -C verification timer` with Icarus Verilog 13.0 and
cocotb 2.0.1 at commit `ee86ae2`. Line numbers are those of `rtl/timer.v` at
that commit.

| Row | `rtl/timer.v` | Held by |
|---|---|---|
| K24 | lines 90-102: `tick` and the prescaler reset | undivided `clkI/O`: `test_timer_synchronization_mode`; T0: `test_tsm_does_not_hold_the_external_clock` |
| K25 | lines 80-88 and 145-162: both synchronisers reset to 0 | ICP0: `test_pin_high_at_the_end_of_reset`; T0: `test_t0_high_at_the_end_of_reset` |
| K26 | lines 105-107 and 130-133: `top_here` and the block | CTC with OCR0A as TOP: `test_compare_match_blocked`; mode 12 and the PWM modes, with OCR0A or ICR0 as TOP, mode 13 among them: `test_top_written_into_tcnt0` |
| K27 | lines 62-71: the mode decode | `test_reserved_mode_13_runs_as_mode_14` |
| K28 | lines 247-257 and 288: `match_action` and `oc0b_over` | modes 14 and 15: `test_fast_pwm_toggle_and_disconnected`; modes 8 to 11: `test_dual_slope_toggle_on_oc0b` |

The only timer item of the conformance set is S5: mode 5, with the output on
OC0A and no write to `TCNT0`. It uses none of the five settings, so row D3 is
not affected.

## Consequences

A program that sets `TSM` to hold a timer on undivided `clkI/O` or on T0 will
see it advance. Such a timer starts from a known count when `TCNT0` is written
in the clock before the write that selects the clock, with or without `TSM`.

A program that selects rising edges in its first clocks after a reset, with
the pin high, gets one capture or one count too many here. It has to clear
`ICF0` or the counter afterwards. The data sheet asks for the same after a
change of trigger or edge (DS pp. 67-68).

A program that keeps to the documented modes and settings, and does not write
TOP into `TCNT0`, meets none of the five.

Each row is a reading, not a measurement. A measurement on a real part that
differs from one supersedes it in section 6, by a later record that says so.
