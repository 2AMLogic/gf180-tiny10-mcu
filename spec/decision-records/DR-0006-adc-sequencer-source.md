# DR-0006: The ADC's sequencer, and the models of the two analog blocks

- **Status**: RATIFIED
- **Date**: 2026-12-24
- **Rows**: none. A process record: it changes no spec row or bound. It says how
  rows A1, A2 and A6 are built, which DR-0002 already decided.
- **Issue**: #34

## Decision

1. **The sequencer is the sibling's.** `rtl/sar_ctrl.v` is
   `design/sar-logic/rtl/sar_ctrl.v` of [gf180-sar-adc](https://github.com/2AMLogic/gf180-sar-adc)
   at `7a03c75e8bce3952aa057e756a40f12f5ac3b6f0`, the commit DR-0005 lists, copied
   verbatim: sha256 `3b6f34fe70cc2fd70d953125f2428a194e8ef8aed4e5f2ff9eeb6bd4fda83287`.
   That repository is under the Apache License 2.0. `scripts/check.sh lint` fails
   if the file moves from that hash.
2. **`rtl/adc_ctrl.v` wraps it and does not change it.** The sequencer has 16
   phases and no clock enable, and row A2 gives a conversion 13 ADC clocks. So the
   wrapper makes the sequencer's clock from the clocks it needs, through the
   glitch-free gate of `rtl/clk_gate.v`, and starts the ring at each conversion.
   The gate is free of glitches on one condition: its enable, which comes from
   logic on flip-flops of clkI/O's rising edge, must reach the gate's falling-edge
   flip-flop within half a clkI/O period (33.35 ns at the 15 MHz of T1). The
   comparator strobe takes the enable as well as the latched one, or it would
   have a short pulse after the last cycle that the gate passes.

   **This departs from the wording of the sibling's
   [DR-0008](https://github.com/2AMLogic/gf180-sar-adc/blob/7a03c75e8bce3952aa057e756a40f12f5ac3b6f0/spec/decision-records/DR-0008-sar-logic-synchronous.md)**,
   which the copied file's header gives as one clock, rising edges only, no gated
   or inverted clock anywhere. The wrapper gives the sequencer a gated clock and
   the comparator an inverted one (`cmp_clk`). We read it as within that record's
   intent, which chose synchronous logic over self-timed and handshaked control: an
   external clock steps the 16-phase ring, and nothing depends on how long the
   comparator takes. That still holds. Inside `sar_ctrl_a` there is one clock and
   only its rising edge is used, and every edge at its port is an edge of clkI/O.
   What differs is that the edges are not evenly spaced (half an ADC clock to one
   and a half), so no phase may be assumed to have the sibling's 62.5 ns. The
   inverted strobe is what the sibling's own decks give the comparator, the same
   clock shifted half a cycle (`design/adc-top/gen_adc_top.py`, `CMP_STROBE_NS`).
   The sequencer has no such split inside it (timing budget memo, section 3.0).
3. **The analog blocks are models of their pinned interfaces.**
   `verification/models/adc_block.v` has the pin names of `ADC_BLOCK`
   (`layout/adc-top/adc_block.spice`, same commit) and
   `verification/models/comparator_dut.v` those of `comparator_dut`
   ([gf180-comparator](https://github.com/2AMLogic/gf180-comparator) at
   `bfcd2ce2c658bad514c4267cf86b67f51d5f8969`, also Apache 2.0). The macros take
   their place at the top level; nothing of either repository is copied beyond the
   one file above.

## Evidence

- **16 phases in 13 clocks.** The ring is sampled at 1, 2, 3.5, 4, 5, ..., 10,
  10.5, 11, ..., 12.5 ADC clocks after the start. The top-plate switch closes at
  the start and opens at 3.5, where Table 14-1 of the data sheet puts the
  sample-and-hold. Seven phases of an ordinary conversion are half a clock (3 and
  10 to 15); six of the initialisation pass are, and nine of the conversion that
  follows it.
- **The time the analog block gets.** A phase is at least one clkI/O cycle. In it
  the CDAC settles until `cmp_clk` rises, half a clkI/O period before the next
  sequencer edge, and the comparator has that half period. The shortest of each,
  at prescale 2:

  | clkI/O | Shortest phase | CDAC settling | Comparator |
  |---|---|---|---|
  | 8 MHz (rating) | 125 ns | 62.5 ns | 62.5 ns |
  | 15 MHz (T1) | 66.7 ns | 33.3 ns | 33.3 ns |

  The sibling allocates 31.25 ns to each, so the margin is 2x at 8 MHz and only
  1.07x at 15 MHz; nothing is claimed above 15 MHz. A larger prescale lengthens
  the settling time, not the comparator's half period. The sibling's timing budget
  memo at the same commit has a worst CDAC settling of 9.59 ns (derived) and a
  worst comparator regeneration of 863 ps (measured there).
- **The gate's enable path.** A netlist estimate of `adc_ctrl.v` with the gate, at
  a 66.7 ns clock, has 19.8 ns of setup slack on the half-cycle path at the worst
  of the five corners (ss, 125 C):
  [`adc-gate-timing-3.md`](../../verification/records/adc-gate-timing-3.md). It has no
  wires and no clock tree. The condition is to be met again on the routed layout
  (#33).
- **The held charge.** The sibling's block holds its sample on a floating top
  plate, and a conversion here can hold it far longer than the sibling's own
  1 us one: 76 us at prescale 64 and 152 us at prescale 128, from 8 MHz. At one
  corner (ff, 125 C, 3.6 V) a plate between 0.3 and 3.3 V moves less than 0.1 mV
  in 152 us. Near a rail it moves more: up to 34 mV in 152 us at 0 V with the
  CDAC left still. **So the sample is not shown to hold for a plate within 0.3 V
  of a rail, nor for a hold longer than 152 us.** Row O3 (ADC accuracy) is open
  and has to settle both:
  [`adc-hold-droop.md`](../../verification/records/adc-hold-droop.md).
- **The first conversion.** Its 13 extra clocks run the ring once through before
  the conversion, which is the initialisation the data sheet describes and also
  leaves the sequencer's registers, which have no reset, defined. The conversion
  that follows samples at 16.5 and ends at 25, as the table says.
- **A gated clock, not a fractional one.** 16 phases in 13 clocks has no integer
  prescaler. A gate that passes whole clkI/O cycles keeps every phase a whole
  number of them and keeps the clock free of glitches by construction.
- **Results.** `verification/tests/adc/` counts the clocks of the first and later
  conversions at every prescaler, finds the sampling instant where the table puts
  it, and gets the result right for each channel. The comparator is in
  `verification/tests/acomp/`.
- **Not checked here: the switch leg mapping.** The model takes the block's
  `rel_n_*`, `sel_hi_n_*` and `sel_lo_n_*` legs as active high and drives them from
  the sequencer's legs of the matching names. That reading is checked against the
  sibling's own decks, not by these benches: the model holds the mapping it would
  have to catch.

## Rejected

- **A sequencer of our own.** It would be a second design of a block that exists
  (CLAUDE.md, reuse before designing).
- **Running the ring at 16/13 of the ADC clock.** No power-of-two prescaler makes
  that, and a fractional clock adds jitter where the analog block settles.
