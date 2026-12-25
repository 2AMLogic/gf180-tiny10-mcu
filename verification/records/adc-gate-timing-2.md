# Timing of the enable of the ADC's clock gate, after the free running trigger fix

- **Date**: 2026-12-24
- **Supersedes**: [`adc-gate-timing.md`](adc-gate-timing.md). `rtl/adc_ctrl.v` changed: with
  `ADTS2:0` at 0 no trigger source is selected. The mapped netlist changed with it, and so
  did the slack.
- **How**: as in the record it supersedes, with the same requests, clock and library. Tool
  and PDK versions are in the report, [`adc-gate-timing-2.json`](adc-gate-timing-2.json).
  The same host run on the earlier `adc_ctrl.v` gave that record's numbers.
- **Result**: the path into the gate's flip-flop meets setup and hold at all five corners.

| Corner | Setup slack into the gate (ns) | Hold slack into the gate (ns) |
|---|---|---|
| ss, 125 C, 3.0 V | 19.99 | 36.63 |
| ss, -40 C, 3.0 V | 24.16 | 35.49 |
| tt, 25 C, 3.3 V | 26.48 | 34.79 |
| ff, -40 C, 3.6 V | 29.21 | 33.99 |
| ff, 125 C, 3.6 V | 27.47 | 34.48 |

The limits of the earlier record hold here too: a netlist estimate with no wires and an
ideal clock, and no timing of the paths between `adc_ctrl.v` and the sequencer (#33).
