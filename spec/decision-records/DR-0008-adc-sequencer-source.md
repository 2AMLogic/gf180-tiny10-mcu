# DR-0008: The ADC's sequencer, and the models of the two analog blocks

- **Status**: RATIFIED
- **Date**: 2026-12-24
- **Rows**: no bound changes. It says how rows A1, A2 and A6 are built, which
  DR-0002 already decided. It edits the estimate in row A3, which stays open
  (O3), and adds to what the open rows O3 and O4 have to show.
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
   The gate is free of glitches on these conditions. First, its enable, which comes from
   logic on flip-flops of clkI/O's rising edge, must reach the gate's falling-edge
   flip-flop within half a clkI/O period (33.35 ns at the 15 MHz of T1). The
   comparator strobe takes the enable as well as the latched one, or it would
   have a short pulse after the last cycle that the gate passes.

   **A second condition is on hold.** `sar_start` and the other signals from flip-flops on
   clkI/O into the sequencer are captured by `sar_clk`, the same edge delayed by the gate
   and its clock tree. That skew must not exceed clock-to-output plus logic delay, less
   the hold time and the uncertainty: 0.74 ns on the worst path at the ff, -40 C corner.

   **A third is on the gate itself.** The latched enable changes a clock-to-output delay
   after the falling edge, and the AND gate's clock pin must be low by then. If that pin
   sees the edge later than the flip-flop's clock pin by more than that delay, the gated
   clock can get a short or a cut pulse, so the gate is free of glitches only if this
   hold is met too. It is open (below).

   **The library's clock gating cell (`icgtp`) is not used.** A latch-based cell would leave the
   enable of the gated clock nearly a full period. The strobe is made beside it: `cmp_clk`
   rises at the falling edge and takes the enable, so the enable would still have to settle
   in half a period, and the 33.35 ns would not lengthen. Its output is also a delayed edge
   that the clock tree has to balance, so it does not remove the hold condition. Against
   that, it would need a second model for simulation and a stand-in at synthesis, as
   `gate_latch.v` has, or would change all the other gates of `clk_gate.v` with it. The
   price of the hand-built gate is that the tools do not know it as a clock cell: the
   timing and clock tree set-up of #87 has to treat `u_sar_gate` as one.

   [gf180-riscv-soc](https://github.com/2AMLogic/gf180-riscv-soc/blob/20539a967f81820a9665ec384b6d74aac8c7af5c/spec/clock-gate-decision.md)
   decided for `icgtp_2`. Its case differs: the gate is a latch inside a core it keeps
   unmodified, the latch would not map to a library cell and blocked place and route, and
   it needs a gated clock only. Here the gate is our own, is built from a flip-flop and
   gates that all map, and also makes the strobe. Its other argument applies here too:
   clock tree synthesis and timing treat a library clock gating cell more cleanly. That is
   the cost #87 takes on, and if #87 cannot meet timing with this gate, the cell is the
   first thing to try again.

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
   one file above. The ADC model leaves out four of the block's 70 pins, the internal
   nodes it brings out: `XCMP_pon`, `XCMP_pop`, `topn` and `topp`.

4. **The 8-bit result is the sequencer's 10 bits rounded to 8**, held at 0xFF at
   the top. `adc_ctrl.v` adds bit 1 of the code to its top 8 bits, which is adding 2
   to the code before dropping the two low bits. This changes one detail of DR-0002,
   which says to use the top 8 bits. If the sequencer's code is the input rounded
   down to 10 bits, the top 8 alone are the input rounded down to 8, an error of 0 to
   -1 LSB. Rounded, the error is within half an LSB either way, with the first
   transition at half an LSB, where offset error is usually measured from. The other
   terms of the estimate can have either sign, so this lowers the worst case by half
   an LSB: from 1.9 to 1.4 LSB (*est.*) against the 2 LSB of row A3, before droop.
   The cost is one 8-bit incrementer. O3 has to confirm that the converter's 10-bit
   code is the rounded-down one in our conditions.

   **The droop of the held charge is not in that estimate.** The sibling records
   0.136 LSB (10 bit, 125 C). That is its net switch leakage, 1.096 nA, over one
   **1 us hold** on a 2.5 pF array
   ([device report](https://github.com/2AMLogic/gf180-sar-adc/blob/7a03c75e8bce3952aa057e756a40f12f5ac3b6f0/sim/device-characterization-report.md),
   section 2.3), not a figure per converter clock, and by that report a lower bound.
   The same current over our 42.5 us on our 18.254 pF is 0.18 LSB at 8 bits, and over
   the 1.09 ms hold below about 4.7 LSB (*est.*).

   **The table below covers one leakage path only**: the channel current of one side's
   off top-plate switch, with its far side at V_CM (half the supply), at our block's
   switch sizes and array. The input switch, the 54 bottom-plate legs and junction
   leakage are not in it, so it is not the droop of the converter and sets no limit on
   it. In particular its small figures from 0.3 to 3.3 V do not replace the sibling's
   net switch current above, which gives more than 80 times as much in 42.5 us (a plate at
   V_CM has no voltage across the one switch simulated). One corner (ff, 125 C,
   3.6 V), no sweep, no Monte Carlo, by 76 us, which is past the 42.5 us hold of a
   200 kHz ADC clock ([`adc-hold-droop.md`](../../verification/records/adc-hold-droop.md)):

   | Plate held at | Change from this path, LSB at 8 bits |
   |---|---|
   | 0.3 to 3.3 V | at most 0.002 |
   | 3.6 V | 0.28 |
   | 0 V | 1.5 |

   The estimate has 0.62 LSB of margin, and this one path alone exceeds it for a plate
   held at 0 V. **A3 is not shown with droop at any plate voltage.** The CDAC's trials,
   which move the plate during a conversion, are not simulated. A slower ADC clock
   holds longer (below). O3 has to include every path onto the held plate, the input
   switch's current among them.

   **DR-0002's other ADC estimates.** It counts 9.5 ADC clocks after sampling; this
   sequencer has 8.5 to the last decision. `spec/calc.py` now uses 8.5: the highest
   V_CM source goes from 8.7 to 7.8 kohm (*est.*). That still spreads the time evenly
   over 12 converter clocks, and the sequencer does not: its shortest phase is half an
   ADC clock, 2.5 us at 200 kHz, and V_CM settles for that less half a clkI/O period.
   The source then has to be below 5.5 kohm at prescale 2 (clkI/O 400 kHz), or
   10.6 kohm at prescale 32 (6.4 MHz on CLKI) (*est.*). O3 has to use the real phases.

## What this imposes on the pinned comparator

`comparator_dut` is strobed by clkI/O undivided, and `ACD` turns off its bias
only, not the strobe. So from reset, while clkI/O runs, it resets and decides in
every cycle: 62.5 ns each at the 8 MHz of the rating and **33.3 ns each at the
15 MHz of T1**. The sibling is characterised for single decisions, so neither
rate is shown. Row O4 has to close at every clkI/O rate up to that of T1.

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

  These are nominal figures, with no delay in the gate:

  | clkI/O | Shortest phase | CDAC settling | Comparator |
  |---|---|---|---|
  | 8 MHz (rating) | 125 ns | 62.5 ns | 62.5 ns |
  | 15 MHz (T1) | 66.7 ns | 33.3 ns | 33.3 ns |

  The sibling allocates 31.25 ns to each. At 8 MHz the margin is about 2x. **At 15 MHz
  no margin is shown.** With the gate's delays the comparator has 33.3 to 33.7 ns as
  mapped, but 29.5 to 31.9 ns if `sar_clk` is balanced against clkI/O, which hold asks
  for: under 31.25 ns at three of the five corners
  ([`adc-gate-timing-5.md`](../../verification/records/adc-gate-timing-5.md)). #87 sets
  the skew and O4 has to close the comparator in the time left. Nothing is claimed above
  15 MHz. A larger prescale lengthens
  the settling time, not the comparator's half period. The sibling's timing budget
  memo at the same commit has a worst CDAC settling of 9.59 ns (derived) and a
  worst comparator regeneration of 863 ps (measured there). **Both figures are
  conditional for this part**: the sibling's deck (`design/adc-top/gen_adc_top.py`)
  has a 25 ohm source, an external reference of 240 ohm and 40 nF, and an ideal V_CM,
  none of which a 6-pin part has. They are not evidence for this part until row O3
  is closed with its own source, reference and V_CM.
- **The gate's enable path.** A netlist estimate of `adc_ctrl.v` with the sequencer, at
  a 66.7 ns clock, has 19.0 ns of setup slack on the half-cycle path at the worst
  of the five corners (ss, 125 C):
  [`adc-gate-timing-6.md`](../../verification/records/adc-gate-timing-6.md). It has no
  wires and no clock tree. The condition is to be met again on the routed layout
  (#87; #33, which this record was written against, closed without a layout of the ADC).
- **Hold into the sequencer is not met before layout.** The same record has -0.50 to
  -0.64 ns on the paths from clkI/O to `sar_clk`, because the gate drives every sequencer
  flip-flop with no clock tree. Setup is met. #87 has to balance `sar_clk` against clkI/O
  and show hold on the routed layout, with delay buffers on the data paths if balancing
  is not enough; until then it is **not shown**.
- **Hold inside the sequencer has almost no margin.** The worst path from `sar_clk`
  to `sar_clk` in the same record has 0.025 ns of hold slack, at ff, -40 C, with no
  skew inside `sar_clk` modelled: one unbuffered gate drives every flip-flop. A real
  clock tree can use all of it. #87 has to limit the skew within `sar_clk` too, not
  only that between clkI/O and `sar_clk`, and show hold on these paths after routing.
- **Hold of the enable at the AND gate is not met before layout, by the constraint set.**
  The same record has -0.031 ns at ff, -40 C; the other four corners are positive. Both
  clock pins are on one net there, and the check compares one falling edge with itself,
  so the 0.5 ns of uncertainty in it is pessimism: without it the slack is 0.469 ns.
  That is also all the margin there is once a clock tree separates the two pins. #87 has
  to show on the routed layout that the AND gate's clock pin does not lag the
  flip-flop's by more; until then it is **not shown**.
- **The held charge.** The sibling's block holds its sample on a floating top
  plate, and a conversion here can hold it far longer than the sibling's own
  1 us one: 8.5 ADC clocks from sampling to the last decision. The longest hold comes
  from the slowest clkI/O, not the fastest: at prescale 128 it is 1.09 ms with `CLKPSR` as
  at reset (1 MHz), 34.8 ms at divide by 256 from 8 MHz, and 2.18 s from the 128 kHz
  clock. On CLKI, or with the ADC's clock stopped during a conversion, it has no bound.
  The one path simulated (the off top-plate switch's channel leakage, decision 4),
  at one corner (ff, 125 C, 3.6 V, expected to be the leakiest but not shown to be; no
  sweep, no Monte Carlo), changes a plate between 0.3 and 3.3 V by under 0.5 mV in
  1.09 ms, by up to 14.5 mV in 34.8 ms and by more than an 8-bit step (14 mV) at every
  voltage tried in 2.18 s. At 0 V and 3.6 V it is already 91 and 35 mV at 1.09 ms.
  These are lower bounds on leakage: the small ones do not show that the sample holds.
  **So the sample is not shown to hold at the slow clocks the part allows, at any
  voltage.** This record sets no limit on the clock: row O3 (ADC accuracy) is open and
  has to settle it:
  [`adc-hold-droop-2.md`](../../verification/records/adc-hold-droop-2.md).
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
- **The switch legs.** The model takes the block's `rel_*`, `hi_*` and `lo_*` pins as
  active high, and the bench drives them from the sequencer's `rel_n_*`, `sel_hi_n_*`
  and `sel_lo_n_*` of the matching weight and side. The polarity is read from the pinned
  netlist (`layout/adc-top/adc_block.spice`): each of the 54 pins gates the nfet of a
  transmission gate to V_CM, V_REF or ground, and through an inverter its pfet (for
  `rel_256_p`: `M$6`, and `M$2`, `M$165`, `M$170`, `M$171`), so a high pin closes it.
  Which sequencer output goes to which pin is **not checked by these benches**, which
  hold the mapping they would have to catch. It follows the sibling's own decks, which
  weight `rel_n_*` by V_CM and `sel_hi_n_*` by V_REF (`design/adc-top/gen_adc_top.py`).

## Rejected

- **A sequencer of our own.** It would be a second design of a block that exists
  (CLAUDE.md, reuse before designing).
- **Running the ring at 16/13 of the ADC clock.** No power-of-two prescaler makes
  that, and a fractional clock adds jitter where the analog block settles.
