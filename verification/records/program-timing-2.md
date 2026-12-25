# Programming logic timing, with port B as merged with the ADC (#34)

- **Date**: 2026-12-25
- **Supersedes**: [`program-timing.json`](program-timing.json) for the figures only.
  `rtl/port_b.v` gained the `DIDR0` input disable and the flag events, so the mapped design
  went from 3981 to 4016 cells and the recorded report no longer reproduces.
  `flow/program_top.v` ties the disable off.
- **How**: as in [`program-timing.md`](program-timing.md); the report is
  [`program-timing-2.json`](program-timing-2.json).
- **Result**: path delays and slacks move by 1.23 ns at most (the asynchronous minimum path), and no
  compared slack changes sign. The port B crossing from TPICLK to clk has one more endpoint.
  What [`program-timing.md`](program-timing.md) concludes and leaves open is unchanged.
