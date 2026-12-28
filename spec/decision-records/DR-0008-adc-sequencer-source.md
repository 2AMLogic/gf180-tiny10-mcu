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
   The wrapper runs on `clk_conv`, which keeps running in ADC noise reduction with
   `PRADC` clear even though `clk_io` stops. The gate passes whole pulses under three
   timing conditions. First, its enable, from logic on the rising edge of `clk_conv`,
   must meet setup at the gate's falling-edge flip-flop within the high time of
   `clk_conv`. Record 6 uses 33.35 ns high on a 66.7 ns period. The
   comparator strobe takes the enable as well as the latched one, or it would
   have a short pulse after the last cycle that the gate passes.

   **A second condition is on hold.** `sar_start` and the other signals from flip-flops on
   `clk_conv` into the sequencer are captured by `sar_clk`, the same edge delayed by the gate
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
   within the parent's high time. Its output is also a delayed edge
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
   only its rising edge is used, and each rising edge at its port comes from `clk_conv`.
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
   which says to use the top 8 bits. For an ideal 10-bit result rounded down, let
   `x = 256 × V_IN / V_REF` be the input in 8-bit LSB. The rounded and saturated ideal
   result is `min(floor(x + 0.5), 255)`. The ±0.5 LSB quantization allowance applies
   over `0 ≤ x ≤ 255.5`, or `0 V ≤ V_IN ≤ (511/512) × V_REF`, inclusive. The first
   transition is at 0.5 LSB. Above 255.5 LSB the output stays at 255 and the error
   falls to −1 LSB at `V_REF`. The bench code 4095 represents 255.9375 LSB and returns
   255, for an ideal error of −0.9375 LSB. The bench code at the allowance's upper
   endpoint is 4088.

   The INL, offset and gain terms from the sibling add to `(0.5175 + 2 + 1)/4`
   = 0.879375 LSB at 8 bits. With the 0.5 LSB allowance the subtotal is 1.379375 LSB
   with 0.620625 LSB of margin. Over A1's full proposed range of 0 V through `V_REF`,
   A3 uses 1 LSB for quantization. The estimate is **1.879375 LSB**, leaving
   **0.120625 LSB** against the 2 LSB target, before hold droop. O3 must confirm
   the assumed transfer and the error across the full range in our conditions.

   **The droop of the held charge is not in that estimate.** The sibling records
   0.136 LSB (10 bit, 125 C). That is its net switch leakage, 1.096 nA, over one
   **1 us hold** on a 2.5 pF array
   ([device report](https://github.com/2AMLogic/gf180-sar-adc/blob/7a03c75e8bce3952aa057e756a40f12f5ac3b6f0/sim/device-characterization-report.md),
   section 2.3).
   The same current over our 42.5 us on our 18.254 pF is 0.18 LSB at 8 bits, and over
   the 1.09 ms hold below about 4.7 LSB (*est.*).

   **The isolated off top-plate switch** contributes the excursions below on one
   stationary plate. Its other terminal is at V_CM (half the supply). The deck uses
   the block's switch sizes and 18.254 pF array at ff, 125 °C, 3.6 V, with no sweep
   across corners or Monte Carlo. These samples are at 76 µs, after the 42.5 µs hold
   at a 200 kHz ADC clock.
   [`adc-hold-droop.md`](../../verification/records/adc-hold-droop.md)

   | Initial plate voltage | Plate change at 76 µs | Change in 8-bit LSB |
   |---|---|---|
   | 0 V | +20.6 mV | +1.465 |
   | 0.3, 1.8 and 3.3 V | ≤ 0.03 mV in magnitude | ≤ 0.0022 in magnitude |
   | 3.6 V | −3.9 mV | −0.28 |

   Each plate integrates the signed sum of its currents. The input switch, the 54
   bottom-plate legs and junction leakage can reinforce or cancel this contribution.
   The ADC comparator sees the difference between the two plate voltages as the CDAC
   switches. These one-plate excursions leave the net differential droop and A3's
   compliance open. O3 has to include both plates and their leakage paths during the
   actual switching sequence.

   **DR-0002's other ADC estimates.** It counts 9.5 ADC clocks after sampling; this
   sequencer has 8.5 to the last decision. `spec/calc.py` now uses 8.5: the highest
   V_CM source goes from 8.7 to 7.8 kohm (*est.*). That still spreads the time evenly
   over 12 converter clocks, and the sequencer does not: its shortest phase is half an
   ADC clock, 2.5 us at 200 kHz, and V_CM settles for that less the low time of
   `clk_conv` before gate delays. For a 50% duty cycle the source then has to be below
   5.5 kohm at prescale 2 (`clk_conv` at 400 kHz), or 10.6 kohm at prescale 32
   (6.4 MHz on CLKI) (*est.*). O3 has to use the actual phases.

## Clock high and low times

Call the respective rise-to-fall and fall-to-rise times at each parent clock `H` and
`L`. The clocks pass through separate gates in `rtl/clock_gen.v`.

- **ADC on `clk_conv` (O3).** The rising edge launches the gate enable. At the worst
  corner of [record 6](../../verification/records/adc-gate-timing-6.md), the falling
  edge needs `H ≥ 33.35 − 18.994 = 14.356 ns` for setup with the recorded 0.5 ns
  uncertainty. This is a pre-layout minimum for that path. In the shortest SAR
  phase, one `clk_conv` cycle at ADC prescale 2, `H` is also the nominal CDAC
  settling window and `L` is the nominal `ADC_BLOCK` decision window. Use 31.25 ns
  for each to compare with the sibling's budget. For CDAC settling this asks for
  `H ≥ 31.25 ns` before delays. The routed check starts the interval when
  the CDAC controls reach the macro and ends it when `cmp_clk` strobes. Longer SAR
  phases add whole cycles to settling. The decision still has only the last `L`.
- **ADC decision path with balanced clocks (O3).** At ss, 125 °C record 6 gives
  `33.684 − 4.150 = 29.534 ns` for the `ADC_BLOCK` comparator to decide if
  `sar_clk` is balanced to `clk_conv`. The shortfall from the 33.35 ns low time
  is 3.816 ns,
  including strobe generation, the `dout` path to the sequencer, setup and
  uncertainty. Retaining the sibling's 31.25 ns allocation in that estimate needs
  `L ≥ 31.25 + 3.816 = 35.066 ns` (about 35.07 ns). The 50% waveform at 15 MHz
  misses that comparison. [#87](https://github.com/2AMLogic/gf180-tiny10-mcu/issues/87)
  must check the gate setup and hold on `clk_conv` and report the routed strobe,
  `dout` setup and `sar_clk` skew. O3 must show settling and a valid decision in
  the resulting windows, with the MCU's own source, reference and V_CM. The
  sibling's 9.59 ns derived CDAC settling and 863 ps measured regeneration use a
  25 ohm source, an external reference of 240 ohm and 40 nF, and an ideal V_CM.
  [Sibling timing memo](https://github.com/2AMLogic/gf180-sar-adc/blob/7a03c75e8bce3952aa057e756a40f12f5ac3b6f0/spec/timing-budget-memo.md)
- **Standalone comparator on `clk_io` (O4).** `comparator_dut` evaluates while its
  strobe is high and resets while it is low. `ACD` controls the bias and the strobe
  follows `clk_io` while that clock runs. The minimum high time at the macro must
  cover evaluation. The minimum low time must cover reset, and the input must
  recover from kickback before the next rising edge. The decision must also meet
  setup and hold at the next `clk_io` edge that captures ACO. A 50% waveform gives
  62.5 ns high and low at 8 MHz and 33⅓ ns high and low at 15 MHz. These are
  repeating-strobe test points. O4 must establish minimum evaluation and reset
  times and recovery over the actual routed high and low times of each clock path.
  The available single-decision evidence leaves those minima open.

For a steady source and `CLKPSR` divisor `D`, the following are ideal RTL pulse
widths while the peripheral gates are open. Compare them with the ADC's 14.36 ns
setup estimate and 31.25 ns high / 35.07 ns low analog comparison above, and with
the standalone comparator's 33⅓ ns per-phase reference at 15 MHz.

| Source through `clock_gen` | High and low at `clk_conv` and `clk_io` | Check before routing |
|---|---|---|
| Main oscillator `/6`, then `D = 1…256` | `D` times half the `/6` clock period. The toggling divider gives equal phases for a periodic input. At `D = 1`, 62.5 ns each at 8 MHz, 35.71 ns each at T4's proposed 14 MHz ceiling, and 33⅓ ns each at the 15 MHz T1 reference. | The 8 and 14 MHz cases clear the ADC comparisons and the O4 reference. At 15 MHz the high time clears ADC setup and nominal CDAC settling. The low time misses the ADC decision comparison by 1.73 ns. |
| Watchdog, `D = 1` | High and low times of the watchdog source. T5 gives a frequency range; O2 has no source pulse-width result. | ADC and O4 pulse-width coverage at divide-by-one is open. |
| Watchdog, `D = 2…256` | Each phase spans `D/2` rising-edge intervals. At T5's proposed 225 kHz ceiling, each is at least 4.44 µs for a steady source. | Both phases clear the ADC comparisons and the O4 reference under the T5 assumption. |
| CLKI, `D = 1` | The high and low times of PB1 pass through. A 50% 6.4 MHz clock for A2 gives 78.125 ns each. A 50% 15 MHz clock gives 33⅓ ns each. | The 6.4 MHz example clears the comparisons. The 15 MHz example misses the ADC low-time comparison. Either phase can be shorter with a different duty cycle at the same rate, so coverage needs actual pulse widths. |
| CLKI, `D = 2…256` | Each phase spans `D/2` rising-edge intervals. At 15 MHz input and `D = 2` each is 66.67 ns in steady operation. | Both phases clear the ADC comparisons and the O4 reference for a steady input at or below 15 MHz. |

The table describes steady pulses. The source mux hands off on falling edges and
the prescaler tap changes while both taps are low. The low time at a handoff can
be shorter than the steady divided phase. #87 and O4 must check the shortest
actual high and low times at their respective gates, including source and tap
changes and the pulses passed on stopping or restarting either peripheral clock.
In ADC noise reduction the ADC continues to use `clk_conv` with `PRADC` clear.
Standby and power-down stop both clocks, and `PRADC` stops `clk_conv` alone.
`verification/tests/sysctrl/test_clock.py` checks the asymmetric CLKI waveform
on both peripheral clocks at divide-by-one and the equal phases at divide-by-two.

## Evidence

- **16 phases in 13 clocks.** The ring is sampled at 1, 2, 3.5, 4, 5, ..., 10,
  10.5, 11, ..., 12.5 ADC clocks after the start. The top-plate switch closes at
  the start and opens at 3.5, where Table 14-1 of the data sheet puts the
  sample-and-hold. Seven phases of an ordinary conversion are half a clock (3 and
  10 to 15); six of the initialisation pass are, and nine of the conversion that
  follows it.
- **The gate's enable path.** A netlist estimate of `adc_ctrl.v` with the sequencer, at
  a 66.7 ns clock with 33.35 ns high, has 19.0 ns of setup slack at the worst
  of the five corners (ss, 125 C):
  [`adc-gate-timing-6.md`](../../verification/records/adc-gate-timing-6.md). It has no
  wires and no clock tree. The condition is to be met again on the routed layout
  (#87; #33, which this record was written against, closed without a layout of the ADC).
- **Hold into the sequencer is not met before layout.** The same record has -0.50 to
  -0.64 ns on the paths from the stand-in for `clk_conv` to `sar_clk`, because the
  gate drives every sequencer flip-flop with no clock tree. Setup is met. #87 has
  to balance `sar_clk` against `clk_conv`
  and show hold on the routed layout, with delay buffers on the data paths if balancing
  is not enough; until then it is **not shown**.
- **Hold inside the sequencer has almost no margin.** The worst path from `sar_clk`
  to `sar_clk` in the same record has 0.025 ns of hold slack, at ff, -40 C, with no
  skew inside `sar_clk` modelled: one unbuffered gate drives every flip-flop. A real
  clock tree can use all of it. #87 has to limit the skew within `sar_clk` too, not
  only that between `clk_conv` and `sar_clk`, and show hold on these paths after routing.
- **Hold of the enable at the AND gate is not met before layout, by the constraint set.**
  The same record has -0.031 ns at ff, -40 C; the other four corners are positive. Both
  clock pins are on one net there, and the check compares one falling edge with itself,
  so the 0.5 ns of uncertainty in it is pessimism: without it the slack is 0.469 ns.
  That is also all the margin there is once a clock tree separates the two pins. #87 has
  to show on the routed layout that the AND gate's clock pin does not lag the
  flip-flop's by more; until then it is **not shown**.
- **The held charge.** The sibling's block holds its sample on a floating top
  plate, and a conversion here can hold it far longer than the sibling's own
  1 us one: 8.5 ADC clocks from sampling to the last decision. At ADC prescale 128
  that is 1.09 ms with `CLKPSR` as at reset (1 MHz), 34.8 ms at divide by 256 from
  8 MHz, and 2.18 s at divide by 256 from the 128 kHz clock. On CLKI, or with the
  ADC's clock stopped during a conversion, it has no bound.
  At ff, 125 °C, 3.6 V, the isolated switch contribution on the 0 V plate is
  +91.0 mV at 1.09 ms and +220 mV at 34.8 ms. On the 3.6 V plate it is −35 mV at
  1.09 ms. For the 0.3, 1.8 and 3.3 V starting points, the largest magnitude is
  0.47 mV at 1.09 ms and 14.5 mV at 34.8 ms. At 2.18 s every tested plate voltage
  moves by more than an 8-bit step (14.0625 mV). The full switching circuit and
  the range of clocks and input voltages for A3 accuracy still need O3 evidence.
  [`adc-hold-droop-2.md`](../../verification/records/adc-hold-droop-2.md).
- **The first conversion.** Its 13 extra clocks run the ring once through before
  the conversion, which is the initialisation the data sheet describes and also
  leaves the sequencer's registers, which have no reset, defined. The conversion
  that follows samples at 16.5 and ends at 25, as the table says.
- **A gated clock, not a fractional one.** 16 phases in 13 clocks has no integer
  prescaler. The clock gate keeps each phase a whole number of `clk_conv`
  cycles when the setup and hold conditions in decision 2 are met.
- **Results.** `verification/tests/adc/` counts the clocks of the first and later
  conversions at every prescaler and checks the sampling instant. `test_each_channel`
  checks the selector output for each ADMUX setting, then drives `vinp_code` directly
  and checks the conversion. O3 covers the physical mux and a sweep on each channel.
  The standalone comparator control is in `verification/tests/acomp/`.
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
