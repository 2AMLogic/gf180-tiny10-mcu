# Timing of the enable of the ADC's clock gate, after the strobe fix

- **Date**: 2026-12-24
- **Supersedes**: [`adc-gate-timing-2.md`](adc-gate-timing-2.md). `rtl/clk_gate.v` changed:
  `strobe` takes the enable as well as the latched enable, so that it has no short pulse
  after the last cycle that the gate passes. The mapped netlist changed with it.
- **How**: as in [`adc-gate-timing.md`](adc-gate-timing.md), with the same requests, clock and
  library. Tool and PDK versions are in the report,
  [`adc-gate-timing-3.json`](adc-gate-timing-3.json). The `klt` version is newer than the
  earlier records'.
- **Netlist**: the one that was timed is [`adc-gate-timing-3.v`](adc-gate-timing-3.v). Its
  sha256 is the report's `provenance.input.content_hash`.
- **Result**: the path into the gate's flip-flop meets setup and hold at all five corners.

| Corner | Setup slack into the gate (ns) | Hold slack into the gate (ns) |
|---|---|---|
| ss, 125 C, 3.0 V | 19.84 | 36.77 |
| ss, -40 C, 3.0 V | 24.05 | 35.59 |
| tt, 25 C, 3.3 V | 26.41 | 34.86 |
| ff, -40 C, 3.6 V | 29.17 | 34.03 |
| ff, 125 C, 3.6 V | 27.41 | 34.53 |

The limits of the first record hold here too: a netlist estimate with no wires and an ideal
clock, and no timing of the paths between `adc_ctrl.v` and the sequencer (#33). Neither
gate output is a timed endpoint, so this run checks no pulse width. That `strobe` has no
short pulse follows from its logic and from the enable being stable while clkI/O is low;
`verification/tests/adc/` checks the pulse widths in a simulation without gate delays. The
routed check (#33) has to cover both.
