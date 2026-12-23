# Timing estimate for row T1

An estimate, not a result for this design. `datapath.v` is a stand-in for the
core's longest one-clock paths. `run.sh` synthesizes and places it beside the
SRAM macro and reports the setup and hold slack at 15 MHz. It is not timing
closure of the core.

## Run 2: five corner pairs, loaded SRAM inputs

This supersedes run 1 below, which covered setup only, at 2 of the 5 corner pairs
of [DR-0001](../decision-records/DR-0001-clocks.md), with no load on the SRAM
inputs.

| Corner (cells / SRAM) | 7-track setup / hold slack | 9-track setup / hold slack |
|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | 11.7 / 3.08 ns | 19.5 / 2.41 ns |
| ss, −40 °C, 3.00 V / 2.97 V | 28.3 / 2.16 ns | 33.5 / 1.66 ns |
| tt, 25 °C, 3.30 V / 3.30 V | 38.9 / 1.51 ns | 41.3 / 1.20 ns |
| ff, −40 °C, 3.60 V / 3.63 V | 43.0 / 0.84 ns | 43.6 / 0.69 ns |
| ff, 125 °C, 3.60 V / 3.63 V | 41.1 / 1.20 ns | 42.0 / 1.00 ns |

Run on 2026-12-23 with Yosys 0.67+post (`b8e7da6f`), OpenROAD
26Q3-1510-g6cb3f2b704, and the same PDK and SRAM commits as run 1.

- **SRAM loads are assumed.** The macro's views declare no pin capacitance, so
  `run.sh` adds 200 fF to every SRAM input. That is our assumption, not a figure
  from the macro. It also limits each `Q` pin to 100 fF, where its table ends;
  no `Q` pin exceeded that.
- **The loads are not why the slack rose.** Run 1's script, repeated with this
  tool build, gives the same four setup figures as above. The difference from run
  1 (8.2 to 11.7 ns at the worst corner) comes with the tool build.
- **Limit violations.** Three of the ten runs, all 9-track, end with one
  standard-cell output over the library's load limit, by 0.02 pF or less.
- **Hold** is with an ideal clock, so it says little about hold after a clock
  tree. The `rst_n` input is not constrained.

**Left out:** interrupts, the timer, the programming port, multi-cycle control,
the clock tree and routing. The SRAM timing views come from schematic simulation
without wire parasitics.

## Run 1: setup only, two slow corners

| Cells | Corner (cells / SRAM) | Slack in 66.7 ns | Limit |
|---|---|---|---|
| 7-track | ss, 125 °C, 3.00 V / 2.97 V | 8.2 ns | 17.1 MHz |
| 7-track | ss, −40 °C, 3.00 V / 2.97 V | 20.1 ns | 21.4 MHz |
| 9-track | ss, 125 °C, 3.00 V / 2.97 V | 13.3 ns | 18.7 MHz |
| 9-track | ss, −40 °C, 3.00 V / 2.97 V | 22.6 ns | 22.7 MHz |

Run on 2026-12-23 with Yosys 0.72+post (`ce77108c`), OpenROAD
26Q3-2056-g41a28926b9, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7` and
`gf180-sram` at `dbb89b0477770e63eca0e235b73f08e3003eeca1`.
