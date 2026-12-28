# The first layout, clean on the stock deck

Recorded 2026-12-26 (issue #29). **This record replaces
[`core-sram-layout-antenna.md`](core-sram-layout-antenna.md) as the description of the layout
published in `layout/out/`. That one stays as it was written.** Two things moved since it was
written, and the layout was routed again for both:

- **The `klt` pin.** The 123 implant-spacing violations of the first two layouts were the
  flow's: `tapcell` paid no heed to the macro keep-out and put a tap cell and an end cap inside
  a row piece beside the SRAM, `filler_placement` honoured it and left the site between the two
  empty ([klayout-tools#10894](https://github.com/2AMLogic/klayout-tools/issues/10894)). The fix
  merged as [klayout-tools#11041](https://github.com/2AMLogic/klayout-tools/pull/11041), and
  `layout/toolchain.json` now pins its merge commit, `65d6c66254ff`.
- **The RTL.** `rtl/` at `42a40f1`, the head of `main` when this was run, not `c4bb1ac`: four
  of the seven files the request names changed in between, in the system-control logic
  (`b316044`) and the NVM bytes and port override (`fc13b4f`). The flow reads the files as
  they are. The other 15 files of `rtl/` are still not in the layout, as before.

**The layout is clean on the stock `gf180mcu` deck, with no waiver and no rule left out: 0
violations.** It is LVS-matched, clean on the supply ERC, antenna-clean, and meets 66.7 ns at all
five corner pairs of DR-0001. Every criterion of #29 is met, "with fill" read as the first record
read it: the standard-cell fill, not metal density fill, which is still not inserted (below).

**[`layout/out/core_sram.gds`](../../layout/out/core_sram.gds) holds 0.636 mm²: 0.414 mm² of
program SRAM and 0.188 mm² of core area below it, in which the core's standard cells take
0.106 mm².** Die and core area are those of the first record, and DR-0005's split is unchanged:
0.250 mm² for digital logic, data memory and registers, the SRAM counted apart at 0.414 mm².

![The layout: the program SRAM above, the core below](../../layout/out/render/overview.png)

| Item | Value |
|---|---|
| Top module | `core_sram` ([`flow/core_sram.v`](../../flow/core_sram.v)): `core` of `rtl/` beside one `sram_256x32`, read only |
| RTL | `rtl/` at `42a40f1`, the seven files the request names ([`synthesize.sources.sha256`](../../layout/out/synthesize.sources.sha256)); last changed in `fc13b4f` |
| Cell library | `gf180mcu_fd_sc_mcu9t5v0` (9-track), open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`, `gf180mcuD` |
| SRAM views | `gf180-sram` at `dbb89b0477770e63eca0e235b73f08e3003eeca1`, each file hash-checked ([`macro-views.lock.json`](../../layout/macro-views.lock.json)) |
| Tools | `klt` `0.10.13.dev226+g65d6c66254ff`, Yosys `0.67+post` (`b8e7da6f`), OpenROAD `26Q3-1510-g6cb3f2b704`, KLayout `0.30.14` |
| Synthesis | Mapped at `ss_125C_3v00` for 66.7 ns: 2,683 cells, 100,514 µm², no latch, loop or net with two drivers |
| GDS | `layout/out/core_sram.gds`, 6,371,058 bytes, sha256 `bd56350a3d35122d7f4d6c5eacea53bde8dc974d89f17b5bf0c2474823c88aee` |
| DRC violations, stock deck | 0 |

## DRC: clean on the stock deck

[`klt drc --deck gf180mcu`](../../layout/out/drc/core_sram.drc.report.json), the stock deck of
the pinned `klt`, no waiver, no `--rules` subset, on the published GDS: `status: clean`,
`violation_count: 0`, `rule_counts: {}`. The two rules the first layouts failed,
`nplus.space.1` and `pplus.space.1`, are among the 83 rules the deck checked; 53 more are
skipped because their layers are not in the layout (`esd`, `sab`, `mim`, `metaltop`, `pad` and
the rest), the same 53 as before. The deck's content hash differs from the earlier reports
because the pin moved; its rule set does not: 83 rules checked over the same 19 layers.

**What the fix does.** In the route stage, `klt` now destroys each keep-out blockage it wrote
immediately before its `filler_placement` call and re-creates it, unchanged, immediately after
(`pnr_core_sram_route.tcl`, the route Tcl `klt` generated for this run, lines 349 to 354). By
then no movable cell is placed any more, and fillers are physical-only, which is not what the
blockage exists to keep out. So every site of a row piece is filled, the one between the tap cell
and the end cap included. The row piece of the issue, row 44 at y = 231.84 µm, left of the SRAM:

| Instance | Cell | x, µm | Previous layout |
|---|---|---|---|
| `PHY_EDGE_ROW_44_1_Left_287` | `endcap` | 10.08 to 11.20 | the same |
| `FILLER_44_2` | `fill_16` | 11.20 to 20.16 | the same |
| `FILLER_44_18` | `fill_8` | 20.16 to 24.64 | `fill_2`, ending at 21.28; empty to 24.64 |
| `TAP_TAPCELL_ROW_44_1_1764` | `filltie` | 24.64 to 25.76 | the same |
| `FILLER_44_28` | `fill_1` | 25.76 to 26.32 | **empty: the 0.16 µm implant gap** |
| `PHY_EDGE_ROW_44_1_Right_121` | `endcap` | 26.32 to 27.44 | the same |

Read from the committed DEF with each master's width from the library LEF: the 242 row pieces
beside the SRAM (121 on each side, every one bounded by two end caps) hold **0 empty sites**.
The place-and-route response counts 5,024 fillers, 412 more than the previous layout, with the
same 1,251 tap cells and 576 end caps. The blockage is still in the DEF, unchanged: logic stays
out of the keep-out. A few small cells do sit in the pieces now, in the 11.65 µm between the core
edge and the blockage, which is not keep-out: 61 `mux2_1`, 21 tie cells, one `aoi22_2` and one
diode in all.

**What "with fill" covers here.** The standard-cell fill: tap cells, end caps and fillers, now
at every site. **No metal density fill is inserted and no density rule is evaluated**: the flow
reports both as unsupported, and the stock curated deck checks no density rule. Whether this
layout would pass the PDK's density rules is not known.

## Antenna: two diodes this time

The request still sets `max_antenna_repair_iterations: 4`. This route needed one pass:

| | Nets violating | Diodes inserted | Nets routed again |
|---|---|---|---|
| First route | 2 | | |
| Pass 1 | 2 | 2 | 2 |
| Passes 2 to 4 | 0 | 0 | 0 |
| Last `check_antennas` | **0** | | |

The rule again is the Metal2 side-area ratio, 400. `u_core/net104`, a net of 34 pins, at
`u_core/u_data/u_ram/_0840_/I1` (`mux2_1`): 428.72. `u_core/u_regs/_053_` at
`u_core/u_regs/_832_/D` (`dffq_1`): 655.99. The as-built netlist
([`out/route/core_sram.v`](../../layout/out/route/core_sram.v)) holds `ANTENNA_1` and
`ANTENNA_2`. The nets and ratios are transcribed from the route log of the run, as the previous
record's were; that log is not committed and `flow/par.py` empties `flow/.klt/` when the flow
starts again.

## The rest, measured again

| Check | Previous layout | This layout |
|---|---|---|
| Synthesized cells, cell area | 2,587, 98,011 µm² | 2,683, 100,514 µm² |
| Standard cells as placed | 0.105 mm² | 0.106 mm²: 2,714 cells, of which 33 clock tree buffers, 23 dummy clock loads and 2 diodes |
| Routing violations, unrouted nets | 0, 0 | 0, 0 |
| Legalization violations | none | none |
| Power grid | `gf180mcu_9t_6M`: 1,251 tap cells, 576 end caps, 4,612 fillers | the same preset: 1,251, 576, **5,024** fillers |
| Wirelength | 277,288 µm | 283,460 µm |
| Utilisation | 87.93 % | 88.07 % |
| DRC, stock deck | 123: `nplus.space.1` 62, `pplus.space.1` 61 | **0** |
| LVS | `match`, 0 errors; 3,223 nets, 603 pins; 11 warnings | `match`, 0 errors; 3,279 nets, 577 pins; the same 11 topology notes |
| Power connectivity | `match`, 9,081 instances inspected | `match`, 9,566 instances inspected, no finding |
| Supply ERC | `clean`, 0 findings; one island per supply | the same: `VDD` 1 of 1, `VSS` 1 of 1, both ties checked |
| Clock tree | 456 sinks, 3.44 ns of insertion delay at ss, 125 °C | 465 sinks, 3.49 ns |

The 11 LVS notes are the same as the earlier records' 11 warnings, under the heading this `klt`
gives them: 6 join the output ports to the nets the resizer renamed, 3 note a device class with
no devices on either side, 1 prunes the power-only cells, 1 anchors the top-level pins. The
layout declares `VDD` and `VSS` as pins and the Verilog does not, so 65 pins against 63. **The
SRAM is still a black box in LVS**, not compared in full: pin-only on both sides, its pin order
the top `.subckt` of its netlist at the pinned commit. The ERC run still skips the antenna
verdict on purpose, so its top-level `status` is `not_checked` and it exits 4.

## Timing: 66.7 ns at the five corner pairs of DR-0001

From [`klt sta`](../../layout/out/sta/core_sram.sta.report.json) on this layout, as in the
earlier records: the parasitics of its routing, the clock propagated through the routed tree,
0.5 ns of clock uncertainty, and 20 ns assumed outside the core on every input and on every
output but `trace_valid` and `trace_pc`.

| Corner (cells / SRAM) | Setup slack | Hold slack | Clock skew | Setup / hold violations |
|---|---|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | **+3.79** | +1.74 | 0.83 ns | 0 / 0 |
| ss, −40 °C, 3.00 V / 2.97 V | +11.02 | +1.04 | 0.74 ns | 0 / 0 |
| tt, 25 °C, 3.30 V / 3.30 V | +14.93 | +0.64 | 0.65 ns | 0 / 0 |
| ff, −40 °C, 3.60 V / 3.63 V | +19.59 | +0.17 | 0.59 ns | 0 / 0 |
| ff, 125 °C, 3.60 V / 3.63 V | +16.51 | +0.46 | 0.60 ns | 0 / 0 |

- **The worst setup slack is 0.77 ns lower than the previous layout's**, +4.56 to +3.79 at the
  slow corner: the RTL grew by 96 cells. The worst setup path is still an input-to-output path
  through the assumed 20 ns on both sides, now `irq[1]` to `io_wmask_7` at the slow corners and
  `irq[4]` to `io_wmask_7` at the others. The worst hold path is a register-to-register path on
  `u_core/u_fetch/_269_` (`instr_valid`), at every corner; 0.17 ns is the smallest margin, at
  ff, −40 °C. No pin is over the library's transition or capacitance limit at any corner.
- **This still does not close T1 (O13).** The route's own sweep, which times the trace outputs
  as 20 ns outputs, reads **−3.19 ns** setup and +2.25 ns hold at the slowest corner, against
  −1.82 and +2.22 before. That row is #24's.
- **SRAM loads are still assumed**, as the first record says: 200 fF on every input, a 100 fF
  limit on every `Q`, and timing views older than the macro's GDS.

## How to repeat it

The worker's provisioned `klt` at the time of this record, `30cb0af6b79c`, is an ancestor of the
fix and does not contain it, so the pin does not follow it. The flow was run from a throwaway
environment of the pinned commit, next to the checkout:

```
uv venv .venv --python 3.13
uv pip install --python .venv/bin/python "klayout-tools @ git+https://github.com/2AMLogic/klayout-tools@65d6c66254ff7b5bbb2c665961a7113db6f43d4f"
export PATH="$PWD/.venv/bin:$PATH"
python3 layout/toolchain_pin.py
```

Then, with `yosys`, `openroad` and an installed `gf180mcuD`:

```
python3 flow/par.py                 # fetch the SRAM views, synthesize, place and route: about 29 minutes
python3 layout/checks.py all        # publish, then every check in order: under 5 minutes
```

`python3 layout/checks.py all` runs `collect`, `sta`, `drc`, `lvs`, `erc`, `render` and **now
ends with status 0**. The times are those of this run, with two threads (`PAR_THREADS`) on a
shared host. `flow/par.py` ends with status 1 on a routing violation, an unrouted net, an
antenna violation or a missing power grid; it does not fail on the route's own sweep, whose one
setup violation is the trace output above. `scripts/check.sh lint` picks `.venv/bin` up by
itself.

CI has no PDK, so `scripts/check.sh lint` runs `python3 layout/check_layout.py`: it holds the
committed reports to this record, **0 DRC violations** included, and checks that they were made
by the pinned `klt` from the committed GDS, netlists, DEF and SPEF, and that the DRC was the
whole stock deck with no waiver.

## What this does not cover

- **No metal density fill, no density check**, as above.
- **RTL not in the request is not in the layout**: 15 files of `rtl/`, `port_b.v` the first.
  Adding one is an edit of the request, not a side effect of a re-run (`flow/README.md`).
- **The layout is a block, not the chip**: no pads, analog blocks or OTP (#29's scope).
- **The programming port does not exist**, so the SRAM's write inputs are tied off.
- **The antenna verdict is OpenROAD's `check_antennas` on the route**; `klt erc` antenna grading
  is not run.
- **Equivalence of the routed netlist to the synthesized one** is not checked: LVS compares the
  GDS with the netlist of its own route.
- **One seed, one floorplan, one mapping**, and the route is reproducible only up to OpenROAD's
  run-to-run variation.
- **The SRAM's own timing views** come from schematic simulation without wire parasitics, and
  are older than its GDS.
