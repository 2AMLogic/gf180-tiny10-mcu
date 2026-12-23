# Timing estimate for row T1

An estimate, not a result for this design. `datapath.v` is a stand-in for the
core's longest one-clock paths. `run.sh` synthesizes and places it beside the
SRAM macro and reports the setup slack at 15 MHz.

| Cells | Corner (cells / SRAM) | Slack in 66.7 ns | Limit |
|---|---|---|---|
| 7-track | ss, 125 °C, 3.00 V / 2.97 V | 8.2 ns | 17.1 MHz |
| 7-track | ss, −40 °C, 3.00 V / 2.97 V | 20.1 ns | 21.4 MHz |
| 9-track | ss, 125 °C, 3.00 V / 2.97 V | 13.3 ns | 18.7 MHz |
| 9-track | ss, −40 °C, 3.00 V / 2.97 V | 22.6 ns | 22.7 MHz |

Run on 2026-12-23 with Yosys 0.72+post (`ce77108c`), OpenROAD
26Q3-2056-g41a28926b9, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7` and
`gf180-sram` at `dbb89b0477770e63eca0e235b73f08e3003eeca1`.

**Left out:** interrupts, the timer, the programming port, multi-cycle control,
the clock tree, routing, and the hold check. The SRAM timing views come from
schematic simulation without wire parasitics.
