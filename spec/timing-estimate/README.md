# Timing estimate for row T1

Estimates before layout, not timing closure. Results are not edited: a later run
replaces an earlier one and says why.

## Run 3: the core of `rtl/`, with a clock tree and global routing

**The core does not meet 15 MHz at ss, 125 °C.** This replaces runs 1 and 2,
which timed a stand-in (`datapath.v`) with an ideal clock and showed margin.

`run-core.sh` maps `rtl/` with the SRAM macro (`core_sram.v`), once for each cell
library, at ss, 125 °C for 66.7 ns. It places the result, builds a clock tree,
repairs setup and hold, routes globally, and times that one layout at all five
corner pairs.

| Corner (cells / SRAM) | 7-track setup / register to register / hold | 9-track setup / register to register / hold |
|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | **−1.80** / **−1.22** / 2.14 ns | **−0.76** / 3.86 / 1.68 ns |
| ss, −40 °C, 3.00 V / 2.97 V | 7.98 / 20.21 / 1.34 ns | 7.94 / 23.92 / 1.00 ns |
| tt, 25 °C, 3.30 V / 3.30 V | 13.01 / 31.99 / 0.81 ns | 12.73 / 34.81 / 0.61 ns |
| ff, −40 °C, 3.60 V / 3.63 V | 18.64 / 46.14 / 0.24 ns | 18.38 / 47.76 / 0.04 ns |
| ff, 125 °C, 3.60 V / 3.63 V | 14.80 / 36.84 / 0.55 ns | 14.64 / 38.90 / 0.43 ns |

All figures are slack. "Setup" is the worst of all constrained paths. "Register
to register" counts the SRAM as a register and uses no assumption about what is
outside the core.

Run on 2026-12-23 with `rtl/` at `8b5da4487b4ce1d5e7becccb516c0a7376f4470e`,
Yosys 0.67+post (`b8e7da6f`), OpenROAD 26Q3-1510-g6cb3f2b704, open_pdks
`f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7` and `gf180-sram` views at
`dbb89b0477770e63eca0e235b73f08e3003eeca1`.

- **Assumed:** 20 ns outside the core on every input (`rst_n` included) and every
  output, 0.5 ns of clock uncertainty, and 200 fF on every SRAM input, because
  the macro's views declare no pin capacitance.
- **Not timed:** `trace_valid` and `trace_pc`, which are for testbenches. With
  them constrained, an earlier try of this script gave −5.57 and −0.78 ns at the
  slowest corner.
- **Left out:** the timer, port logic and programming port, detailed routing and
  a power grid. The SRAM timing views come from schematic simulation without wire
  parasitics.
- **Limit violations:** the 9-track layout ends with `Q[3]` of the SRAM 10 fF over
  the 100 fF where its table ends, and one flip-flop output at its load limit.
- **Not tried:** other mapping or placement settings. This run does not show that
  the logic has to change.

## Run 2: stand-in, five corner pairs, loaded SRAM inputs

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
