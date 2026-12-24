# DR-0006: The ADC's sequencer, and the models of the two analog blocks

- **Status**: proposed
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
  sample-and-hold. Six phases are half a clock; each is at least one clkI/O
  cycle, twice the 62.5 ns the sibling was designed for.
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
