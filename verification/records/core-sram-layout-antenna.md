# The first layout, antenna-clean

Recorded 2026-12-24 (issue #45). **This record replaces
[`core-sram-layout.md`](core-sram-layout.md) as the description of the layout published in
`layout/out/`. That one stays as it was written.** The first layout kept one net violating the
antenna rule after the single repair pass the pinned `klt` makes by default. The request now
asks for up to four passes, and the layout was routed again. It is antenna-clean, and nothing
else moved that the checks can see: it is LVS-matched, clean on the supply ERC, meets 66.7 ns
at all five corner pairs of DR-0001, and **it is still not DRC-clean: the stock deck reports
the same 123 implant-spacing violations, at the same places.**

**[`layout/out/core_sram.gds`](../../layout/out/core_sram.gds) holds 0.636 mm²: 0.414 mm² of
program SRAM and 0.188 mm² of core area below it, in which the core's standard cells take
0.105 mm².** Die and core area are those of the first record.

![The layout: the program SRAM above, the core below](../../layout/out/render/overview.png)

| Item | Value |
|---|---|
| Top module | `core_sram` ([`flow/core_sram.v`](../../flow/core_sram.v)): `core` of `rtl/` beside one `sram_256x32`, read only |
| RTL | the seven files of the first layout, unchanged: [`synthesize.sources.sha256`](../../layout/out/synthesize.sources.sha256) is the same |
| Cell library | `gf180mcu_fd_sc_mcu9t5v0` (9-track), open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`, `gf180mcuD` |
| SRAM views | `gf180-sram` at `dbb89b0477770e63eca0e235b73f08e3003eeca1`, each file hash-checked ([`macro-views.lock.json`](../../layout/macro-views.lock.json)) |
| Tools | `klt` `0.10.11.dev996+gb83f9a0a2bd5`, Yosys `0.67+post` (`b8e7da6f`), OpenROAD `26Q3-1510-g6cb3f2b704`, KLayout `0.30.14` |
| Synthesis | Mapped at `ss_125C_3v00` for 66.7 ns: 2,587 cells, 98,011 µm², no latch, loop or net with two drivers. The same netlist as the first layout, sha256 `621155d7…` |
| GDS | `layout/out/core_sram.gds`, 6,242,630 bytes, sha256 `cf0140ada32b86a4cb4feac097e03a7fb3c1e3ad2fcdf6f74e4246c5a43dc173` |
| DRC violations, stock deck | 123 |

## Antenna: no net violates

[`request-par.json`](../../flow/request-par.json) sets `max_antenna_repair_iterations: 4`.
Without it the pinned `klt` runs one pass of OpenROAD's `repair_antennas` and then routes
again; here it runs four, each a repair followed by a detailed route.

| | Nets violating | Diodes inserted | Nets routed again | Time |
|---|---|---|---|---|
| First route | 3 | | | 8 min |
| Pass 1 | 3 | 3 | 3 | 43 s |
| Pass 2 | 1 | 1 | 1 | 44 s |
| Pass 3 | 0 | 0 | 0 | 25 s |
| Pass 4 | 0 | 0 | 0 | 26 s |
| Last `check_antennas` | **0** | | | |

The rule every one of them broke is the side-area ratio of Metal2, 400. The three nets of the
first route, from `check_antennas -verbose` before the first pass:

| Net | Pin | Metal2 side-area ratio |
|---|---|---|
| `u_core/u_regs/_115_` | `u_core/u_regs/_831_/D` (`dffq_1`) | 731.59 |
| `u_core/u_regs/_121_` | `u_core/u_regs/_879_/D` (`dffq_1`) | 579.26 |
| `u_core/u_regs/regs[1][7]` | `u_core/u_regs/_748_/I1` (`mux2_1`) | 623.41 |

After pass 1, `_121_` still violated: its Metal2 side-area ratio was 679.81, higher than
before the repair, although the net now had a diode. That is the net the first record left.
Pass 2 put a second diode on it, and the count has been 0 since. The as-built netlist
([`out/route/core_sram.v`](../../layout/out/route/core_sram.v)) holds the four diodes,
`ANTENNA_1` to `ANTENNA_4`, two of them on `_121_`.

- **Two passes are enough for this route.** The request keeps 4: OpenROAD's result varies from
  run to run (below), and a pass that finds nothing costs about 25 seconds. The pinned `klt`
  accepts 0 to 8.
- **Where the numbers come from.** `antenna_violation_count: 0` is in the committed
  [`place_and_route.response.json`](../../layout/out/place_and_route.response.json), the
  diodes are in the committed netlist, and `flow/par.py` and `layout/check_layout.py` now
  fail on any count but 0. The count of each pass, the nets and the ratios are transcribed
  from the route log of the run, the `stdout.log` of OpenROAD's `pnr_core_sram_route.tcl`
  invocation, as `check_antennas -verbose` wrote it there. That log is not committed and is
  no longer on disk: `flow/par.py` empties `flow/.klt/` whenever the flow starts again.
  Running the flow again writes a new one under `flow/.klt/place-and-route/openroad-logs/`.
- **No metal density fill is inserted and no density rule is evaluated**: the flow reports
  both as unsupported.

## The rest, measured again

| Check | First record | This layout |
|---|---|---|
| Routing violations, unrouted nets | 0, 0 | 0, 0 |
| Legalization violations | none | none |
| Power grid | `gf180mcu_9t_6M`: 1,251 tap cells, 576 end caps, 4,613 fillers | the same, with 4,612 fillers: the fourth diode takes a site |
| Wirelength | 277,289 µm | 277,288 µm |
| Utilisation | 87.9273 % | 87.9282 % |
| LVS | `match`, 0 errors; 3,223 nets, 603 pins; 11 warnings | the same counts and the same warning categories |
| Power connectivity | `match`, 9,081 instances inspected | the same |
| Supply ERC | `clean`, 0 findings over 24,655 gates; one island per supply | the same |
| DRC, stock deck | 123: `nplus.space.1` 62, `pplus.space.1` 61 | 123, the same two rules: every marker is the same rule at the same place |

The DRC markers are compared one by one with the first layout's report: all 123 are 0.16 µm
wide at x = 25.96 µm, between a tap cell and the end cap of a row piece beside the SRAM
([klayout-tools#10894](https://github.com/2AMLogic/klayout-tools/issues/10894)).

## Timing: 66.7 ns at the five corner pairs of DR-0001

From [`klt sta`](../../layout/out/sta/core_sram.sta.report.json) on this layout, as in the
first record: the parasitics of its routing, the clock propagated through the routed tree,
0.5 ns of clock uncertainty, and 20 ns assumed outside the core on every input and on every
output but `trace_valid` and `trace_pc`.

| Corner (cells / SRAM) | Setup slack | Hold slack | Clock skew | Setup / hold violations |
|---|---|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | **+4.56** | +1.73 | 0.78 ns | 0 / 0 |
| ss, −40 °C, 3.00 V / 2.97 V | +11.58 | +1.04 | 0.70 ns | 0 / 0 |
| tt, 25 °C, 3.30 V / 3.30 V | +15.33 | +0.63 | 0.63 ns | 0 / 0 |
| ff, −40 °C, 3.60 V / 3.63 V | +19.87 | +0.16 | 0.57 ns | 0 / 0 |
| ff, 125 °C, 3.60 V / 3.63 V | +16.85 | +0.45 | 0.57 ns | 0 / 0 |

Every slack is the first record's to 0.01 ns, and the worst paths are the same: `irq[8]` to
`io_wmask_4` for setup at the slow corner, a register-to-register hold path in
`u_core/u_control`. No pin is over the library's transition or capacitance limit at any
corner. The route's own sweep, which times the trace outputs as 20 ns outputs, still reads
−1.82 ns setup and +2.22 ns hold at the slowest corner, so **this does not close T1 (O13)**:
that row is #24's. The SRAM load assumptions of the first record still apply.

## How to repeat it

With the pinned `klt`, `yosys`, `openroad` and an installed `gf180mcuD`:

```
python3 flow/par.py                 # fetch the SRAM views, synthesize, place and route: about 15 minutes
python3 layout/checks.py collect    # publish the GDS, the route and the reports into layout/out/
python3 layout/checks.py sta        # under a minute
python3 layout/checks.py drc        # about 2 minutes
python3 layout/checks.py lvs        # under 20 seconds
python3 layout/checks.py erc        # under 20 seconds
python3 layout/checks.py render     # seconds
```

The times are those of this run, with two threads (`PAR_THREADS`). `python3
layout/checks.py all` runs the steps in that order and ends with status 1 because of the DRC.
`python3 flow/par.py` now ends with status 1 if a net still violates the antenna rule, as it
does on a routing violation, an unrouted net or a missing power grid. It prints a NOTE for a
file of `rtl/` that the synthesis request does not name, and goes on.

CI has no PDK, so `scripts/check.sh lint` runs `python3 layout/check_layout.py`: it holds the
committed reports to this record, including `antenna_violation_count: 0` and the DRC count
above, and checks that they were made by the pinned `klt` from the committed GDS, netlists,
DEF and SPEF.

## What this does not cover

- **RTL added after `c4bb1ac` is not in this layout**: `rtl/port_b.v` (#40) is the first. It
  is not added to the synthesis sources by a re-run; `flow/README.md` says why.
- **The antenna verdict is OpenROAD's `check_antennas` on the route.** The supply ERC skips it
  on purpose (`--findings-only`, so its top-level `status` is `not_checked` and it exits 4),
  and `klt erc --pdk` antenna grading is not run.
- **Equivalence of the routed netlist to the synthesized one** is not checked: LVS compares the
  GDS with the netlist of its own route.
- **Pads, analog blocks and the OTP** are out of scope (#29); the die is a block, not the chip.
- **The programming port does not exist**, so the SRAM's write inputs are tied off and nothing
  is routed to `D`, `WEN` or `GWEN` but constants.
- **One seed, one floorplan, one mapping.** Nothing here says they are the best.
- **The SRAM's own timing views** come from schematic simulation without wire parasitics, and
  are older than its GDS.
- **The route is reproducible only up to OpenROAD's own run-to-run variation**: this record is
  of one run; `seed: 1` fixes the placement and routing randomisation. This run repeated the
  first layout: the as-built netlist differs from that one by a single line, the fourth
  diode, and the DRC markers are the same. A run that routes differently may need more than
  the two passes this one did, which is why the request keeps two more.
