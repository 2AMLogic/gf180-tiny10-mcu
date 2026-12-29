# Timing estimate for row T1

Estimates before layout, not timing closure. Results are not edited: a later run
replaces an earlier one and says why.

## Run 9: run 8 with the stack strobes counted back from the jump

**The core is not shown to meet 15 MHz at ss, 125 °C.** Setup between registers
is positive with no timing derate, by 0.13 ns with 9-track cells. The read
through a peripheral misses with both libraries. This replaces run 8, because
`rtl/control.v` changed.

Review found that with `RET_CLOCKS` above 4, `RET` and `RETI` popped more than
two bytes. `push`, `pull` and `sp_up` are now each asserted in two clocks counted
back from the jump. At the counts we build, the core does the same in every
clock. `CALL_CLOCKS`, `RET_CLOCKS` and `ENTRY_CLOCKS` became parameters, so that
a test can build the other counts. What is timed is as in run 8.

| Corner (cells / SRAM) | 7-track setup / register to register / hold / read loop | 9-track setup / register to register / hold / read loop |
|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | 0.96 / 0.96 / 1.87 / **−1.28** ns | 0.13 / 0.13 / 1.83 / **−3.43** ns |
| ss, −40 °C, 3.00 V / 2.97 V | 20.90 / 21.12 / 1.34 / 16.46 ns | 20.51 / 20.51 / 1.27 / 14.96 ns |
| tt, 25 °C, 3.30 V / 3.30 V | 32.49 / 32.97 / 0.94 / 26.41 ns | 32.47 / 32.67 / 0.93 / 25.70 ns |
| ff, −40 °C, 3.60 V / 3.63 V | 42.66 / 46.78 / 0.51 / 37.58 ns | 43.10 / 46.66 / 0.50 / 37.03 ns |
| ff, 125 °C, 3.60 V / 3.63 V | 37.43 / 37.86 / 0.74 / 30.64 ns | 37.22 / 37.95 / 0.77 / 29.94 ns |

Run on 2026-12-28 with the PDK, SRAM views, Yosys and OpenROAD of run 8, and
`klt` 0.10.15.dev437+g99c35f732e61, which only times the finished layouts here.
[`run-core.sources.sha256`](run-core.sources.sha256) identifies the sources.

- **Against run 8.** At ss, 125 °C the 9-track read loop goes from −0.33 to
  −3.43 ns and its register-to-register slack from 2.08 to 0.13 ns. The 7-track
  read loop goes from −1.52 to −1.28 ns and its register-to-register slack from
  1.76 to 0.96 ns. We have not separated what the RTL change did from what
  placement and repair did.
- **Setup.** `klt sta` gives 2.12 ns (7-track) and 1.23 ns (9-track) of worst
  setup slack at ss, 125 °C, against 0.96 and 0.13 ns in the flow's log. The gap
  of 1.16 and 1.10 ns is still not explained. Both tools report the same start
  and end points (`program_memory/Q[14]` to `_5193_/D` with 7-track cells,
  `_5071_` to `_5083_/D` with 9-track cells). A 5 % derate would be about 3 ns,
  more than any of these figures, and the 0.5 ns of clock uncertainty is
  assumed.
- **Delay from hold repair.** At ss, 125 °C the flow logs show the same
  `dlyc_1` on the worst setup path (also the worst register-to-register path)
  and on the worst read-loop capture path within each library. The cell adds
  5.91 ns (`hold77`) with 7-track cells and 5.01 ns (`hold521`) with 9-track
  cells. The `klt sta` reports give only the endpoints of the worst setup path.
- **The read loop.** Estimated as in run 8, with the same 10.04 ns for the
  peripheral. The latest `io_addr` bit is valid 38.07 ns (7-track) and 39.10 ns
  (9-track) after the top-level `clk` edge, and the loop leaves a peripheral
  8.76 and 6.61 ns. The path from `io_rdata` to the capturing flip-flop takes
  21.80 and 22.87 ns. The limits of this estimate that run 8 lists still apply:
  the repair runs before the loop is constrained, the 10.04 ns has no fanout or
  return wire, and the allowances for `io_addr` and the multiplexer do not fit
  in one clock together.
- **Hold** is met at all five corner pairs in both tools, but is not shown, on
  the assumptions of run 8. The smallest slack, at ff, −40 °C, is on a
  flip-flop's path back to itself (`_5056_` and `_5100_`), 0.51 and 0.50 ns in
  the flow and 0.50 and 0.49 ns in `klt sta`.
- **Area and limits.** The placed standard cells, `nvm_regs` included, take
  113,514 µm² (7-track) and 140,310 µm² (9-track). At 60 % cell use these are
  0.189 and 0.234 mm², **76 % and 94 %** of DR-0005's 0.250 mm². That leaves
  0.061 and 0.016 mm² for what is not in these figures. The 7-track layout has
  one net, `_4301_/ZN`, over its slew limit (16.36 against 15.60 ns) and its
  capacitance limit. The 9-track log lists one capacitance violator, `_2419_/Z`,
  with a slack that prints as -0.00, and no slew violator.
- **Functional check, not timing.** `check.sh cocotb` passed on the same `rtl/`.
  No corner or SDF simulation was run.
- **Evidence.** [`run-9/`](run-9/), laid out as `run-6/`.

## Run 8: run 7 on the core with the NVM registers

**The core is not shown to meet 15 MHz at ss, 125 °C.** Setup between registers
is positive with no timing derate. The read through a peripheral misses with
both libraries. This replaces run 7, because `rtl/` changed.

`main` added the reads of the lock, configuration, calibration and signature
bytes, and the programming port. The core gained the ports `nvm_addr` and
`nvm_rdata`. `core_sram.v` now has `nvm_regs.v` under it, so the path between
those ports is timed through the built logic and needs no assumed delay. The
loader of those registers is stood in for by the ports `nv_strobe` and
`nv_data`, on the core's clock, valid 3 ns after the edge, and the power-on
reset is tied off. `sysctrl.v`, `clk_gate.v`, `gate_latch.v`, `sram_port.v`,
`tpi.v` and `tpi_phy.v` are read but are not under `core_sram`: the gated clock,
the clock gate's insertion delay and enable path, and the SRAM port's switch are
not timed.

| Corner (cells / SRAM) | 7-track setup / register to register / hold / read loop | 9-track setup / register to register / hold / read loop |
|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | 0.95 / 1.76 / 1.76 / **−1.52** ns | 2.08 / 2.08 / 1.98 / **−0.33** ns |
| ss, −40 °C, 3.00 V / 2.97 V | 20.43 / 21.43 / 1.27 / 15.78 ns | 22.25 / 22.25 / 1.37 / 17.25 ns |
| tt, 25 °C, 3.30 V / 3.30 V | 32.31 / 33.83 / 0.90 / 26.08 ns | 33.37 / 33.39 / 0.99 / 27.07 ns |
| ff, −40 °C, 3.60 V / 3.63 V | 42.02 / 47.02 / 0.49 / 37.64 ns | 42.91 / 46.91 / 0.50 / 37.78 ns |
| ff, 125 °C, 3.60 V / 3.63 V | 37.01 / 38.61 / 0.72 / 30.39 ns | 38.11 / 38.11 / 0.83 / 31.26 ns |

Run on 2026-12-25 with `rtl/` at `f4dca81` and the PDK, SRAM views and tools of
run 7.

- **Setup.** `klt sta` gives 1.92 ns (7-track) and 3.06 ns (9-track) of worst
  setup slack at ss, 125 °C, against 0.95 and 2.08 ns in the flow's log. The
  gap of about 1 ns (0.97 ns with 7-track cells and 0.98 ns with 9-track cells,
  to the 0.01 ns the flow's log prints) is still not explained. Both tools report
  the same start and end points (`stall` to `_5310_/D` with 7-track cells,
  `program_memory/Q[12]` to `_5315_/D` with 9-track cells). The flow's log lists
  the pins and transitions between them; the `klt sta` reports do not, so the
  committed evidence cannot say whether the two tools take the same path. The
  request gives `klt sta` one clock latency figure in
  place of a reference pin, but the 9-track path runs from the SRAM to a
  flip-flop and uses no port delay, so that figure alone does not explain it.
  With 7-track cells the worst path starts at
  the port `stall`, so it rests on the assumed 3 ns there. On that path 5.75 ns
  is `hold81`, a delay cell that the repair added for hold against the assumed
  earliest arrival of 0.4 ns. A 5 % derate on
  about 63 ns of data delay would be about 3.2 ns, more than any of these
  figures, and the 0.5 ns of clock uncertainty is assumed.
- **Delay cells from the hold repair are on the worst paths of both libraries.**
  With 9-track cells both setup figures (2.08 ns) and the read loop (−0.33 ns)
  go through `hold108`, a 5.09 ns `dlyc_1` just before `_5315_/D`. With 7-track
  cells the 0.95 ns path goes through `hold81`; the register-to-register path
  (1.76 ns) and the read loop go through no such cell. So neither the 9-track
  margin nor the 7-track worst setup figure is that of the logic alone.
- **The read loop.** This is a composite, worst-case estimate: the latest
  arrival of any `io_addr` bit plus 10.04 ns is applied to every `io_rdata` bit,
  and the worst capture is reported. It shows a shortfall in the worst-case
  budget, not the timing of each read. The latest `io_addr` bit is valid 41.63 ns
  (7-track) and 39.81 ns (9-track) after the top-level `clk` edge at ss, 125 °C. That leaves a
  peripheral 8.52 ns and 9.71 ns from `io_addr` to `io_rdata`, against the
  assumed 10.04 ns. A return within 12 ns of the clock edge at the reference
  flip-flop cannot be guaranteed for all reads.
- **The register figures depend on that unmet allowance.** `repair_timing` runs
  with `io_rdata` at 12 ns after the reference flip-flop's clock edge, and the
  loop is timed only afterwards.
  The setup and register-to-register figures are therefore of a layout repaired
  for an arrival that is not guaranteed for all reads. Constraining the loop
  before the repair is not done.
- **The loop figure is optimistic on its own budget.** The 10.04 ns is six
  `mux2_1` levels of 1.59 ns, taken from the library table and not from this
  layout, and 0.5 ns of wire. Single `mux2_1` stages in this run's own paths
  take 2.03 ns (7-track) and 2.26 ns (9-track). Six of those and the wire would
  be 12.7 and 14.1 ns, 2.6 and 4.0 ns more than assumed. That is arithmetic,
  not timing, but it means that −0.33 ns is not a near miss. It has no fanout of `io_addr` to the 64
  peripherals, no select tree and no wire back.
- **The two bus allowances cannot both hold.** Before clock uncertainty,
  `out_bus` allows 56.70 ns for `io_addr` after the rising edge at the
  reference flip-flop (66.70 ns period less 10 ns). At ss, 125 °C that clock
  edge follows the top-level `clk` edge by 3.3701 ns (7-track) or 2.8990 ns
  (9-track). The nominal address deadlines measured from the top-level edge
  are therefore 60.07 ns and 59.60 ns, respectively. If the address arrives at
  its deadline, the assumed 10.04 ns in the peripheral puts `io_rdata` at
  66.74 ns from the reference flip-flop's edge, already 0.04 ns past its next
  edge. An `IN` takes one clock, and the path from `io_rdata` to the
  capturing flip-flop takes a further 18.59 ns (7-track) and 19.05 ns (9-track)
  in these layouts. One split of the cycle among `io_addr`, the multiplexer and
  the capture has to be chosen before the next repair.
- **The estimate moves by several ns between layouts.** The loop slack was −2.53
  and 2.27 ns in run 7. We have not separated what the RTL changes did from what
  placement did.
- **Hold** is met at all five corner pairs in both tools, but is not shown, as
  setup is not. No timing derate is applied, and no clock skew between the core
  and a peripheral is allowed for. The port paths assume that no input changes
  earlier than 0.4 ns after the clock edge arrives at the core's flip-flops. The
  smallest slack, at ff, −40 °C, is not on such a path: it is on a flip-flop's
  path back to itself (`_5202_` with 7-track cells, `_5330_` with 9-track
  cells), 0.49 and 0.50 ns in the flow and 0.48 and 0.49 ns in `klt sta`. It
  has no delay cell, and follows from the cell delays and the assumed 0.5 ns of
  clock uncertainty, not from the input assumption. It is about the 0.5 ns that
  the last repair is told to keep, while the logs report 0.64 and 0.59 ns of
  setup skew.
- **Area and limits.** The placed standard cells, `nvm_regs` included, take
  115,419 µm² (7-track) and 144,134 µm² (9-track). At 60 % cell use these are
  0.192 and 0.240 mm², **77 % and 96 %** of DR-0005's 0.250 mm². That leaves
  0.058 mm² with 7-track cells and 0.010 mm² with 9-track cells for the timer,
  port logic, programming port, clock, reset and watchdog logic. Much of the
  area is added by the repair after global routing: the placed area goes from
  90,256 to 115,419 µm² (7-track) and from 116,023 to 144,134 µm² (9-track).
  Neither log
  lists a slew violator. The 9-track log lists one capacitance violator,
  `program_memory/Q[3]`, with a slack that prints as -0.00.
- **Functional check, not timing.** `check.sh cocotb` passed on the same `rtl/`.
  No corner or SDF simulation was run.
- **Evidence.** [`run-8/`](run-8/), laid out as `run-6/`.

## Run 7: run 6 on the merged core, with sleep and the watchdog

**The core is not shown to meet 15 MHz at ss, 125 °C.** Setup between registers
is positive with no timing derate. The read through a peripheral misses with
7-track cells. With 9-track cells it has positive slack in this layout, by less
than a 5 % derate would take. This replaces run 6, because `rtl/` changed.

`main` added clock control, reset, sleep and the watchdog. The core gained the
ports `stall`, `sleep` and `wdr`, and `core_sram.v` now brings them out.
`run-core.sh` gives them delays outside the core, assumed like the others:
`stall` is valid 3 ns after the edge (a flip-flop of `sleep_ctrl.v`), and `sleep`
and `wdr` 4 ns before the next edge (two gates and a flip-flop). `sysctrl.v` and
the modules under it are read but are not under `core_sram`, so they and a
gated clock are not timed.

| Corner (cells / SRAM) | 7-track setup / register to register / hold / read loop | 9-track setup / register to register / hold / read loop |
|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | 2.33 / 2.33 / 1.79 / **−2.53** ns | 3.94 / 3.94 / 1.83 / 2.27 ns |
| ss, −40 °C, 3.00 V / 2.97 V | 21.65 / 21.65 / 1.29 / 15.15 ns | 23.42 / 23.42 / 1.26 / 18.80 ns |
| tt, 25 °C, 3.30 V / 3.30 V | 33.11 / 33.11 / 0.91 / 25.92 ns | 33.49 / 33.75 / 0.92 / 27.91 ns |
| ff, −40 °C, 3.60 V / 3.63 V | 44.59 / 46.39 / 0.50 / 36.97 ns | 44.03 / 46.66 / 0.49 / 38.04 ns |
| ff, 125 °C, 3.60 V / 3.63 V | 37.91 / 37.91 / 0.74 / 29.76 ns | 37.55 / 37.67 / 0.78 / 31.34 ns |

Run on 2026-12-25 with `rtl/` at `fe91956`, the PDK, SRAM views, Yosys and
OpenROAD of run 6, and `klt` 0.10.12.dev16+g9ff9a5764e1a.

- **Between registers.** `klt sta` gives 3.81 ns (7-track) and 4.86 ns (9-track)
  of setup slack at ss, 125 °C, against 2.33 and 3.94 ns in the flow's log. The
  difference is still not explained. A 5 % derate would be about 3 ns, and the
  0.5 ns of clock uncertainty is assumed.
- **The read loop.** `io_addr` is valid 36.04 ns (7-track) and 34.61 ns
  (9-track) after the edge at ss, 125 °C. That leaves a peripheral 7.51 ns and
  12.31 ns from `io_addr` to `io_rdata`, against the assumed 10.04 ns. The 12 ns
  after the edge allowed at `io_rdata` still cannot be met for a read.
- **The estimate moves by several ns between layouts.** The 9-track loop slack
  was −2.41 ns in run 6. We have not separated what the RTL changes did from
  what placement did, so the 2.27 ns is not evidence that the loop is closed.
- **Hold** is met at all five corner pairs in the flow.
- **Area and limits.** The placed standard cells, summed from their LEF sizes,
  take 109,055 µm² (7-track) and 135,848 µm² (9-track). DR-0005's 0.250 mm² is
  a placed-area allowance, with cells taking 60 % of it (`CELL_USE` in
  [`calc.py`](../calc.py)), so these are 0.182 and 0.226 mm², **73 % and 91 %**
  of it. That leaves 0.068 mm² with 7-track cells and only 0.024 mm² with
  9-track cells, for the timer, port logic, programming port, clock, reset and
  watchdog logic, none of which is in these figures. An earlier form of this
  line gave 44 % and 54 %, which compared cell area with the allowance. Neither
  log lists a slew or capacitance violator.
- **Functional check, not timing.** On the same `rtl/`, `check.sh cocotb` and
  `check.sh compat-core` passed (193 checks passed, 3 open differences, 0
  failed). No corner or SDF simulation was run.
- **Evidence.** [`run-7/`](run-7/), laid out as `run-6/`.

## Run 6: port delays counted from the clock at the flip-flops

**The core is not shown to meet 15 MHz at ss, 125 °C.** Between registers the
estimate now has positive setup slack, with no timing derate. The read through a
peripheral still misses. This replaces run 5. `rtl/` and the delays outside the
core are the same.

`run-core.sh` changes in three ways, after the EE review of run 5.

- **Source latency at the ports.** Run 5 counted each port delay from an ideal
  clock, while the core's flip-flops get the clock about 3 ns later at ss,
  125 °C. The hold repair then put delay cells on paths that are also the longest
  in setup. Each port delay now counts from the clock as it arrives at one
  flip-flop of the core (`set_input_delay -reference_pin`). This assumes
  peripherals on the same clock tree. `klt sta` has no reference pin, so it now
  has one request per corner, with that corner's latency added to the input
  delays and taken from the output delays
  ([klayout-tools#11037](https://github.com/2AMLogic/klayout-tools/issues/11037)). The latency is 3.31, 2.41, 1.72, 1.04
  and 1.44 ns (7-track) and 2.88, 2.06, 1.52, 0.93 and 1.29 ns (9-track), in the
  order of the corners below.
- **Trace ports.** `trace_valid` and `trace_pc` were false paths. They now have
  an output delay of zero, in the flow and in `klt sta`. All ten reports say the
  constraints are complete.
- **Liberty digests.** `run-6/<library>.liberty.sha256` pins the liberty files
  each layout was timed with: the cell libraries as installed, and the SRAM
  views with the assumed input load and `Q` limit added. The `klt sta` report
  does not digest the latter
  ([klayout-tools#11038](https://github.com/2AMLogic/klayout-tools/issues/11038)).

| Corner (cells / SRAM) | 7-track setup / register to register / hold / read loop | 9-track setup / register to register / hold / read loop |
|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | 2.01 / 2.01 / 2.06 / **−3.31** ns | 3.18 / 3.18 / 1.85 / **−2.41** ns |
| ss, −40 °C, 3.00 V / 2.97 V | 21.53 / 21.53 / 1.38 / 14.86 ns | 22.38 / 22.81 / 1.28 / 15.38 ns |
| tt, 25 °C, 3.30 V / 3.30 V | 34.11 / 34.11 / 0.98 / 26.29 ns | 33.19 / 33.85 / 0.93 / 25.38 ns |
| ff, −40 °C, 3.60 V / 3.63 V | 43.93 / 47.39 / 0.51 / 37.72 ns | 42.91 / 47.14 / 0.50 / 36.77 ns |
| ff, 125 °C, 3.60 V / 3.63 V | 39.02 / 39.02 / 0.81 / 30.99 ns | 37.91 / 38.53 / 0.77 / 29.84 ns |

Run on 2026-12-24 with the PDK, SRAM views, Yosys and OpenROAD of run 5, and
`klt` 0.10.11.dev1179+g480134872dfc.

- **Between registers.** `klt sta` gives 3.26 ns (7-track) and 3.88 ns (9-track)
  of setup slack at ss, 125 °C, against 2.01 and 3.18 ns in the flow's log. The
  difference is still not explained. Both are positive. Neither applies a
  `set_timing_derate`, and the 0.5 ns of clock uncertainty is assumed. A 5 %
  derate on about 63 ns of data delay would be about 3 ns, the size of this
  slack, so this does not show the chip to meet 15 MHz between registers.
- **The read loop.** `io_addr` is valid 40.40 ns (7-track) and 39.32 ns
  (9-track) after the edge at ss, 125 °C, and the core uses `io_rdata` in the
  same clock. That leaves a peripheral 6.73 ns (7-track) and 7.63 ns (9-track)
  from `io_addr` to `io_rdata`, select tree included. With the assumed 10.04 ns
  the loop misses by 3.31 and 2.41 ns. So the 12 ns after the edge allowed at
  `io_rdata` cannot be met for a read: the address it answers is not yet valid.
- **Run 5's "already shown unmeetable" is withdrawn** as far as it rested on
  12.02 and 10.04 ns. Those come from cell delays with no recorded slew or load,
  and differ from the allowances by 0.02 and 0.04 ns. Only the one-cycle loop
  above is claimed. The 10.04 ns in the loop is from the same lookup: it is an
  assumption, and no peripheral is built.
- **Hold** is met at all five corner pairs in both tools.
- **Area and limits.** Standard cells take 109,393 µm² (7-track) and 135,464 µm²
  (9-track). *Corrected:* at 60 % cell use these are 73 % and 90 % of DR-0005's
  0.250 mm², not the 44 % and 54 % first written here. The 7-track layout has no
  slew or capacitance violator; the 9-track one has two capacitance violators,
  `_2321_/ZN` and `_2447_/ZN`, with slacks that print as -0.00.
- **Evidence.** [`run-6/`](run-6/) has the flow's logs, the liberty digests, and
  the `klt sta` request and report for each library and corner. The read loop and
  register-to-register figures are only in the logs.
- **Not done:** detailed routing and timing after it, the functional suite at
  each corner, and a post-route simulation with SDF delays.

## Run 5: run 4 with its EE review's corrections

**The core is not shown to meet 15 MHz at ss, 125 °C.** The read through a
peripheral fails in the estimate. Between registers the setup slack is at zero
within the error of the estimate: neither met nor missed. This replaces run 4,
whose slacks left out the path through a peripheral and back, allowed an input
to stay later than a flip-flop guarantees, and timed cells that were not at
legal sites. `rtl/` is the same.

`run-core.sh` changes in four ways. After the last repair the cells are moved to
legal sites, the design is routed again and the parasitics are extracted again.
The earliest change at an input is 0.4 ns (`dffq_1`, 9-track, ff, −40 °C),
not 1 ns. Every output is now held to the clock edge. And the read loop is timed
as one path at each corner: `io_rdata` is valid 10.04 ns (six levels of
`mux2_1` and 0.5 ns of wire) after the latest `io_addr`.

| Corner (cells / SRAM) | 7-track setup / register to register / hold / read loop | 9-track setup / register to register / hold / read loop |
|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | **−0.18** / **−0.18** / 2.21 / **−11.44** ns | 0.16 / 0.16 / 2.70 / **−10.68** ns |
| ss, −40 °C, 3.00 V / 2.97 V | 19.96 / 19.96 / 1.40 / 9.16 ns | 20.25 / 20.53 / 1.79 / 9.59 ns |
| tt, 25 °C, 3.30 V / 3.30 V | 32.91 / 33.09 / 1.02 / 22.41 ns | 31.60 / 32.18 / 1.16 / 21.24 ns |
| ff, −40 °C, 3.60 V / 3.63 V | 42.85 / 46.91 / 0.50 / 35.62 ns | 42.13 / 46.06 / 0.51 / 34.40 ns |
| ff, 125 °C, 3.60 V / 3.63 V | 38.06 / 38.40 / 0.82 / 28.03 ns | 36.46 / 37.06 / 0.85 / 26.35 ns |

"Setup" uses the per-interface allowances of run 4, and "read loop" replaces the
one at `io_rdata`. "Register to register" counts the SRAM as a register. Run on
2026-12-24 with the tools, PDK and SRAM views of run 4. The sources read are
`core_sram.v` and `rtl/*.v`. `port_b.v` and `timer.v` are among them, but they
are not under `core_sram`, so synthesis drops them. The committed digests and
`run-5/` are from the run after `main` added `timer.v` and changed `port_b.v`;
the figures did not change.

- **No verdict between registers.** At ss, 125 °C the worst setup path in the
  flow's log is between registers, with both libraries: −0.18 ns (7-track) and
  0.16 ns (9-track). `klt sta`, on the DEF and the written SPEF of the same
  layouts with the same clock and port constraints, gives 1.07 and 0.87 ns. For
  7-track cells the worst path ends at the same flip-flop and the sign differs.
  We have not found the cause of the difference. The estimate also applies no
  `set_timing_derate`, and its 0.5 ns of clock uncertainty is assumed and not
  derived. Each of these is larger than the 0.34 ns between the two libraries,
  so the figures give no verdict for either one and do not rank them.
- **The read loop fails.** `io_addr` is combinational from the instruction and is
  valid 39.2 to 40.4 ns after the edge at ss, 125 °C. The core uses `io_rdata`
  in the same clock. So the 12 ns at `io_rdata` and the 10 ns at `io_addr` of
  run 4 cannot both be met by any peripheral. The loop slack is an estimate and
  not a bound. It is too low where static timing pairs the latest `io_addr` with
  the latest use of `io_rdata` without checking that one instruction does both,
  and where it counts the clock insertion delay (about 3 ns) in `io_addr` and
  takes `io_rdata` from the ideal edge. It is too high because the 10.04 ns
  leaves out the select tree of the multiplexer.
- **The set of allowances is already shown unmeetable.** Run 4 says they come
  from the library tables. They are requirements on peripherals that are not
  built, and two of them cannot be met with these cells. By run 4's own cell figures a 64-to-1
  multiplexer behind a flip-flop takes 12.02 ns at `io_rdata`, over the 12
  allowed, and 10.04 ns from `io_addr`, over the 10 allowed. Neither figure has
  the select tree or its buffers: the first level alone loads its select with 32
  `mux2_1` inputs.
- **Cells.** 9-track cells are kept because `flow/` names them. Run 5 does not
  separate the libraries, and replaces run 4's reasons.
- **Evidence.** [`run-5/`](run-5/) has, for each library, the flow's log, the
  `klt sta` request and its report (setup and hold at the five corner pairs).
  The read loop and register-to-register figures are only in the log: `klt sta`
  cannot express them
  ([klayout-tools#10952](https://github.com/2AMLogic/klayout-tools/issues/10952)).
  `run-core.sh` stops unless the sources, the liberty and
  LEF files it reads, the SRAM views and the versions of Yosys, OpenROAD and
  `klt` match [`run-core.sources.sha256`](run-core.sources.sha256) and
  [`run-core.tools.txt`](run-core.tools.txt).
- **What each correction does.** With the new legalisation and route alone
  (1 ns at the inputs, no hold clause at the outputs), ss, 125 °C gives a setup
  slack of 1.88 ns (7-track) and 1.97 ns (9-track), and a loop slack of −9.32 and
  −8.77 ns. The rest of the loss comes with the hold corrections, which add delay
  cells.
- **Hold is pessimistic at the ports.** An input or output delay is counted from
  an ideal clock, and the core's flip-flops from the clock at the end of its
  tree. A peripheral on that tree would not need all of the delay cells.
- **No margin for detailed routing** is left at ss, 125 °C.
- **Area and limits.** Standard cells take 109,119 µm² (7-track) and 135,746 µm²
  (9-track), so 9-track costs 24 % more. *Corrected:* at 60 % cell use these are
  73 % and 90 % of DR-0005's 0.250 mm², not the 44 % and 54 % first written here.
  The 7-track layout has no slew or capacitance violator. The 9-track one has no
  slew violator and two capacitance violators, `_2321_/ZN` and `_2447_/ZN`,
  with slacks that print as -0.01 and -0.00.
- **Not done:** detailed routing and timing after it, which row T1 asks for, and
  which the sibling SoC blocks ask for before they quote a clock. Meeting the
  loop needs a change that this run does not choose: a shorter path to
  `io_addr`, or a registered bus and new cycle counts.

## Run 4: the same core, after the late paths were shortened

**The core meets 15 MHz at all five corner pairs, with 9-track cells and with
7-track cells**, in setup and in hold. This replaces run 3.

`run-core.sh` is run 3's script with three changes: the delays allowed outside
the core are set per interface (below), timing is repaired once more after
global routing, and that repair keeps 2 ns of setup slack and 0.5 ns of hold
slack, for detailed routing.

| Corner (cells / SRAM) | 7-track setup / register to register / hold | 9-track setup / register to register / hold |
|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | **2.10** / 2.10 / 1.30 ns | **1.99** / 1.99 / 1.40 ns |
| ss, −40 °C, 3.00 V / 2.97 V | 21.60 / 21.60 / 0.97 ns | 22.06 / 22.06 / 0.97 ns |
| tt, 25 °C, 3.30 V / 3.30 V | 34.07 / 34.15 / 0.83 ns | 33.16 / 33.16 / 0.86 ns |
| ff, −40 °C, 3.60 V / 3.63 V | 42.97 / 47.41 / 0.50 ns | 42.92 / 46.68 / 0.50 ns |
| ff, 125 °C, 3.60 V / 3.63 V | 38.85 / 39.07 / 0.71 ns | 37.79 / 37.79 / 0.78 ns |

Run on 2026-12-24 with `rtl/` at `d1a60084ffc090a74b385b2ca533099fa81e1356`
(the later commits of this change do not touch `rtl/`), Yosys 0.67+post
(`b8e7da6f`), OpenROAD 26Q3-1510-g6cb3f2b704 (image `openroad/orfs`,
`sha256:bb7f3169…`), and the same open_pdks and `gf180-sram` commits as run 3.
Run 3's figures were printed again by its script on this host before any change.

- **Where the slack comes from.** Three things changed. Each was measured with
  the others as they were:

  | State of `rtl/`, script | 7-track setup / register to register | 9-track setup / register to register |
  |---|---|---|
  | Run 3 | −1.80 / −1.22 ns | −0.76 / 3.86 ns |
  | Run 3 `rtl/`, repair after global routing | 0.00 / 0.38 ns | 0.42 / 3.62 ns |
  | New `rtl/`, repair after global routing | 0.02 / 5.19 ns | 0.57 / 10.40 ns |
  | New `rtl/`, this script | 2.10 / 2.10 ns | 1.99 / 1.99 ns |

  The first two rows and the third keep run 3's 20 ns on every input and
  output, and have no hold clause or repair margin. So the repair after routing
  is worth 1.8 ns of setup slack with 7-track cells, the change to `rtl/` a
  further 4.8 ns on the register-to-register path. The last row is lower than
  the third because the last repair stops at its margin, and because the hold
  repair puts delay cells at the inputs of `instr_valid`.
- **Mapping settings.** None of these changed a figure, with run 3's `rtl/`
  and 20 ns outside: ABC's delay target (`abc -D`, tried from 35000 to 66700
  and at 60, 50 and 40) gives the same netlist and the same slack at every
  value, and `-timing_driven` and `-routability_driven` placement give the
  same 0.00 ns as without them. The gain from the tools is the repair after
  global routing.
- **What changed in `rtl/`.** No clock count changed: `scripts/check.sh cocotb`
  passes 548 of 548 tests on the core and 146 timing paths. The instruction
  arrives from the SRAM 6 to 9 ns after the clock edge, and a request from a
  peripheral later still, so both now go through fewer gates:
  - `data_access.v` finds the data space of each address source on its own (X,
    Y, Z and SP from the registers, an address in the instruction from its bits)
    and the decoder only selects. Before, the bit test of `SBIC` and `SBIS`
    waited for the address to be decoded, which was the worst register-to-register
    path with 7-track cells.
  - `control.v` compares `waited` with each kind's own count instead of
    subtracting, and the request path has a prefix tree for the lowest request
    and no priority chain to the vector.
  - `carry_add.v` replaces the ripple carries of the three adders (jump target,
    pointer update, ALU) with parallel ones.
- **Delays allowed outside the core.** Run 3 assumed 20 ns on every input and
  output. These are what is there, at ss, 125 °C in 9-track cells, from the
  library tables of `dffq_1`, `and2_1` and `mux2_1` (a clock-to-Q of 1.98 ns, a
  gate of 1.18 ns, a multiplexer of 1.59 ns, a set-up of 0.66 ns) with 0.5 ns
  for any wire of a die under 1.5 mm on a side (A14). Each is a bound on the
  peripheral, not on the core:

  | Interface | Allowance | What is outside the core |
  |---|---|---|
  | `irq` in | 4 ns after the edge | a flag flip-flop, an enable flip-flop and one gate |
  | `rst_n` in | 3 ns after the edge | a flip-flop of this clock |
  | `io_rdata` in | 12 ns after the edge | a flip-flop and a read multiplexer of 64 to 1 |
  | `io_addr`, `io_read` out | 10 ns before the next edge | a read multiplexer of 64 to 1 |
  | `io_wmask`, `io_wdata` out | 4 ns before the next edge | two gates and a flip-flop |
  | `irq_ack` out | 4 ns before the next edge | a gate and the flag flip-flop |
  | every input, for hold | not before 1 ns after the edge | a flip-flop of this clock |

  The outputs get less time than in run 3 and `io_rdata` comes earlier; `irq`
  comes much earlier. Row T1 and O13 of the target spec carry this table.
- **The worst path by stage**, 9-track cells, ss, 125 °C: from the SRAM to the
  `instr_valid` flip-flop, through the bit test of `SBIC` and `SBIS`.

  | Stage | Ends at | Time | Delay |
  |---|---|---|---|
  | Clock tree to the SRAM | `CLK` of the SRAM | 2.90 ns | 2.90 ns |
  | SRAM access | `Q[15]` | 9.15 ns | 6.25 ns |
  | Instruction select | `instr` | 11.16 ns | 2.01 ns |
  | Decode | class of `instr` | 21.34 ns | 10.18 ns |
  | Address source and read select | `rdata` | 39.24 ns | 17.90 ns |
  | Bit test | `taken` | 50.45 ns | 11.21 ns |
  | Jump | `jump` | 56.83 ns | 6.38 ns |
  | Fetch, and a hold delay cell | `instr_valid` D | 66.57 ns | 9.74 ns |

  With run 3's `rtl/` the ten worst paths at ss, 125 °C all began at `irq[1]`
  to `irq[3]`: with 7-track cells four ended at `instr_valid` (−1.80 to
  −0.90 ns), five at `fetch_pc` (−1.05 to −0.52 ns) and one at `io_wmask[3]`
  (−0.53 ns); with 9-track cells all ten ended at `io_wmask` (−0.76 to
  −0.45 ns). With the new `rtl/` and run 3's 20 ns, the worst is
  `irq[3]` to `io_wmask[7]` (0.02 and 0.57 ns) and the worst register-to-register
  path ends at a pointer register with 7-track cells (5.19 ns) and at
  `instr_valid` with 9-track cells (10.40 ns).
- **Cells.** 9-track cells stay: `flow/` names them already, their
  register-to-register margin is the larger when no margin is forced on the
  repair (10.40 against 5.19 ns above), and both libraries meet the bound here.
  At the end of the script the design, SRAM macro included, takes 548,964 µm²
  with 9-track cells and 522,792 µm² with 7-track cells (`report_design_area`,
  added to a scratch copy of the script; `openroad` prints it as "Design
  area"). The macro is 413,783 µm² of each and has its own line in
  [DR-0005](../decision-records/DR-0005-supply-area-sources.md). The standard
  cells alone are the difference:

  | Cells | Standard-cell area | Placed at 60 % cell use, of DR-0005's 0.250 mm² for digital logic, data memory and registers |
  |---|---|---|
  | 7-track | 109,009 µm² (0.109 mm²) | 0.182 mm², 73 % |
  | 9-track | 135,181 µm² (0.135 mm²) | 0.225 mm², 90 % |

  *Corrected:* the last column first read 44 % and 54 %, which compared cell
  area with a placed-area allowance. The choice of library is open (DR-0001).

  So 9-track cells cost 26,172 µm², 24 % more standard-cell area. The figures
  include the clock tree and the buffers of every repair. They do not include
  the parts left out below, which the same 0.250 mm² has to hold, and the
  buffers of the last repair are not moved to legal sites.
- **Limit violations.** The report after the last repair lists no slew or
  capacitance violator with 7-track cells. With 9-track cells it lists no slew
  violator and two capacitance violators, `_2321_/ZN` and `_2447_/ZN`, each
  with a limit and a load that both print as 0.19 and a slack of -0.00. Run 3's
  9-track layout also ended with two load-limit findings, on `Q[3]` of the SRAM
  and on one flip-flop output.
- **The compiled programs** give the same result as on `main`:
  `scripts/check.sh compat-core` passes 192 of its 196 checks, with the same
  three open differences and the one incomplete check
  ([`verification/`](../../verification/README.md#the-programs-on-the-core)).
- **Left out**, as in run 3: the timer, port logic and programming port,
  detailed routing and a power grid.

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
