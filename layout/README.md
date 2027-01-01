# layout

The first layout: the CPU core beside the program SRAM (`core_sram`), placed and routed
through `klt` and checked here. The measured figures, and what they do not cover, are in
[`verification/records/core-sram-layout-carry-add.md`](../verification/records/core-sram-layout-carry-add.md).

| File | What |
|---|---|
| `toolchain.json`, `toolchain_pin.py` | the `klt` pin, and the one check of it that every runner makes before anything else |
| `macro-views.lock.json`, `fetch-sram-views.sh` | the SRAM's LEF, GDS, timing views and pin order at the `gf180-sram` commit the lock names, each hash-checked into `build/sram/` |
| `request-drc.json`, `request-lvs.json`, `request-sta.json`, `erc-supply-spec.json` | the checks on the published layout |
| `checks.py` | the runner: `collect`, `sta`, `drc`, `lvs`, `erc`, `render` |
| `gds-source`, `gds.py` | the selected GDS revision and the code that resolves it for lint and replay |
| `check_layout.py` | the same without `klt` or the PDK, for CI: what the committed reports say, and that every net of the routed netlist has a driver (#94) |
| `out/` | the published layout and its evidence |

## What is in `out/`

| File | What |
|---|---|
| `core_sram.gds`, `core_sram.gds.sha256` | the routed layout with the SRAM merged in, and `sha256sum core_sram.gds` from that directory |
| `place_and_route.response.json`, `synthesize.response.json` | the `klt` responses of the run that made it |
| `route/core_sram_synth.v`, `route/core_sram.v` | the netlist the route read and the as-built one it wrote (clock tree, buffers and diodes included) |
| `route/core_sram.def`, `route/core_sram.spef` | the routed DEF, which names the nets and pins, and the parasitics of its routing |
| `drc/`, `lvs/`, `sta/`, `erc/` | the reports, as `klt` wrote them (STA paths rewritten, see below) |
| `lvs/sram_256x32.pinorder.spice` | the SRAM's pin order for LVS: the top `.subckt` of its netlist at the pinned commit, with the hash of that file |
| `synthesize.sources.sha256` | the sha256 of each source the synthesis read; `check_layout.py` ties the request and `synthesize.response.json` to it |
| `render/overview.png` | the image the README shows |

## Repeat a check

Run from the repository root. [`layout/gds-source`](gds-source) selects the published
revision explicitly. Today it contains `git SHA256`. Offline lint checks the tracked
GDS against that digest, the sidecar and the DRC, LVS and supply ERC reports.
For `artifact DESIGN_COMMIT`, lint uses the selected manifest and summary even if
an older GDS and sidecar are still in `out/`. Lint checks the full `klt` commit
in each report with provenance and the `open_pdks` revision wherever the check
uses a PDK. A missing record or conflicting pin fails the check.

```sh
python3 -I layout/check_layout.py
python3 -I layout/check_layout.py --regenerated flow/.klt/place-and-route/core_sram.gds
```

The second command compares an existing regeneration from `python3 flow/par.py`
before collection. Both checks run without `klt`, a PDK or a broker. `collect`
also checks the fresh GDS before it can replace any files or rewrite a sidecar.

To replay physical checks, install the [pinned tools and PDK](../verification/records/core-sram-layout-carry-add.md).
The runner checks the `klt` pin. These checks reuse the published route.

```sh
python3 layout/checks.py drc lvs erc render
```

For a stored revision, run that command on a broker-connected host with
`KLT_ARTIFACT_BROKER` set. Each invocation fetches the named entry with
`klt artifact get`, checks its size and SHA-256 and stages it under the ignored
`layout/.klt/` before opening any report.

STA uses OpenROAD, the published DEF and SPEF, and the SRAM's LEF and five
Liberty views. On a fresh checkout, prepare those views in `build/sram/` before
running `sta` or `all`. The preparation script downloads and verifies the pinned
SRAM files separately. STA alone needs no core GDS or artifact broker.

```sh
layout/fetch-sram-views.sh
python3 layout/checks.py sta
```

`python3 layout/checks.py all` runs all five checks. With Git it first collects
the route from `flow/par.py`. With a stored revision it skips collection and
fetches the GDS before running STA.

To verify **custody**, run `python3 -I layout/check_layout.py --verify-custody` on a
broker-connected host before accepting a stored GDS. It requires the pinned
`klt artifact verify MANIFEST --format json` to exit successfully and report
`ok` for the exact name and digest. Offline lint, `--local`, a summary, a matching
regeneration and a public download cannot establish custody.

### Publish a future stored revision

For future generated files over 5 MB, measure the bytes as produced and use the
artifact store. Compression, splitting and Git LFS cannot replace storage.
Keep each revision's manifest and summary append-only. After routing a clean
design commit, create a fresh directory and a dedicated one-entry manifest.

```sh
set -e
python3 layout/toolchain_pin.py
revision=$(git rev-parse HEAD)
dir=layout/artifacts/$revision
mkdir -p layout/artifacts
mkdir "$dir"
klt artifact put "$(jq -er .gds_path.path flow/build/par.json)" \
  --name layout/out/core_sram.gds --media-type application/octet-stream \
  --commit "$revision" --manifest "$dir/manifest.json"
printf 'artifact %s\n' "$revision" > layout/gds-source
python3 layout/checks.py collect sta drc lvs erc render
```

Explicit collection publishes the other route inputs and leaves the GDS and
sidecar in `out/` alone. Write `$dir/summary.json` from the successful run,
using full commit IDs and the uncompressed SHA-256. Commit both records with
the selector, route inputs and reports after checking custody.

```json
{
  "design_commit": "<design commit>",
  "sha256": "<manifest entry digest>",
  "klt_commit": "<klt_last_verified_commit in layout/toolchain.json>",
  "open_pdks_commit": "<open_pdks commit in the route provenance>",
  "command": "python3 flow/par.py",
  "checks": {"drc_violations": 0, "lvs": "match", "supply_erc": "clean", "sta": "ok"}
}
```

For **public access**, keep both current [README](../README.md) links until the first
change adopting a stored GDS. In that same change, publish the GDS as a public
GitHub release asset (optionally compressed), state its **uncompressed SHA-256**
matching the manifest, and point both the image link and the text link at the
asset. Any public preview that reads GDS bytes must use that asset. The README
can continue to display the rendered PNG.

## Paths in the reports

`klt place-and-route`, `klt drc`, `klt lvs` and `klt erc` write repo-relative paths when asked
(`portable_paths`) or by default. For a GDS fetched into ignored scratch space,
`klt` can report an external path. The input hash still identifies the GDS.
`klt sta` has no such option and wrote the SRAM's LEF and
timing views under the worktree's absolute path; `checks.py sta` rewrites those five strings
to `build/sram/...` before the report is committed. Nothing else in any report is edited.

## Floorplan

[`floorplan.py`](floorplan.py) draws the whole-chip floorplan in two variants: without the OTP,
and with the antifuse array and the charge pump of [DR-0004](../spec/decision-records/DR-0004-program-storage.md).
Every block is drawn with the outline of its sibling layout at the pinned commit, or as a
labelled placeholder with the area [DR-0005](../spec/decision-records/DR-0005-supply-area-sources.md)
allows it. Record of 2026-12-24. A later record replaces this one and says why.

| Variant | Die | Area | Digital at 0.19 to 0.36 mm² | DR-0005's estimate | Row A14, 2.0 mm² (open, O5) |
|---|---|---|---|---|---|
| Without OTP | 1102.63 × 1797.49 µm | **1.982 mm²** | 1.982 to 2.128 mm² | 1.91 mm² | not settled; outside with the routed core: see below |
| With OTP | 1102.63 × 4298.05 µm | **4.739 mm²** | 4.739 to 4.885 mm² | 4.13 mm² (pull request #27) | outside by 2.739 mm² |

The die is drawn with the digital block at its 0.250 mm² allowance. DR-0005's estimates for that
block are 0.19, 0.24 and 0.36 mm², and `floorplan.py` redraws the die at each. At 0.19 and 0.24
the die does not shrink: the reset column, not the digital block and SRAM, then sets its height.
At 0.36 it is 1929.90 µm high and outside row A14.

**Whether the die without OTP fits row A14 is not settled.** As drawn it is 0.018 mm² under
2.0 mm², which is 10.0 µm of die width or 16.4 µm of die height. That is smaller than the
uncertainty of what was assumed:

- **Digital footprint.** The die is drawn with the digital block as wide as the SRAM, 676.53 µm,
  and a 30 µm channel between them. The one routed layout of the two,
  [`core_sram`](../verification/records/core-sram-layout-carry-add.md), is 740 × 860 µm: it is 40 µm
  wider than the SRAM on each side. Drawn in their place, with the reset column's width held, the
  die is 1166.10 µm wide and 2.096 mm²; with the die's width held, the column narrows to 272.63 µm
  and the die is 2.249 mm². Both are outside A14 (with OTP 4.925 and 5.006 mm²). The narrower band
  drawn above is not shown to be routable: the
  [first layout record](../verification/records/core-sram-layout.md) reports that two floorplans
  without the row pieces beside the SRAM, one of them as wide as it, did not legalize.
  `core_sram` is not the whole digital block: it lacks the RTL added after it, starting with the
  ports.
- **Channels and margin.** The column that sets the height holds three channels and the north
  die margin, 30 µm each, all *est.* With all four at 20 or 40 µm, and every width as drawn, the
  die is 1.938 or 2.026 mm² (with OTP 4.695 or 4.783). Those figures move the height only. With
  the east and west die margins at 20 or 40 µm too, the die is 1.903 or 2.063 mm² (with OTP 4.610
  or 4.870), from the outer dimensions. The other channels, which set the reset column's width,
  are held at 30 µm.
- **OTP strap corridor.** With the OTP only: the east margin must be more than 50 µm, not 30 (see
  the power routing plan). At least 20 µm more width makes the die at least 4.825 mm². No other
  OTP figure here includes it.
- **Seal ring.** None is drawn, and the 30 µm die margin reserves no room for one: the analog
  straps use it (see the power routing plan). A 30 µm ring (*est.*, not a PDK figure) outside
  the drawn die makes it 1162.63 × 1857.49 µm, 2.160 mm², outside A14 (with OTP 5.067 mm²).
- **Reset column.** It is 336.10 µm wide, narrower than the sibling's three cells need
  ([gf180-temp-por#836](https://github.com/2AMLogic/gf180-temp-por/issues/836)). Widening it by
  10 µm without lowering the die uses the whole 0.018 mm². At a constant 0.350 mm² a wider
  column would also be shorter, but no reset-only layout exists to say which.

![Floorplan without the OTP](floorplan/no-otp.png)

![Floorplan with the OTP](floorplan/otp.png)

Dashed outlines are placeholders. Blue is digital, green analog, orange pads, red the OTP.
North is up. The scale bar is 100 µm. The vector versions are the two `.svg` files beside the
pictures, and the `.json` files hold every placement.

### How to repeat it

```
python3 layout/floorplan.py                                  # both variants, the pictures and the tables
python3 layout/floorplan.py --check                          # the same, writing nothing: scripts/check.sh lint
python3 layout/floorplan.py --measure --siblings ~/GitHub    # read the pinned files again and compare
python3 -m unittest discover -s layout -p 'test_*.py'
```

The script needs only the standard library. It fails if two outlines overlap, if one falls
outside the die, or if a drawn area differs from the figure in DR-0005 without a reason written
into the script. `--measure` needs `git` and, for GDS outlines, `klt cells`; it reads
`DIR/<sibling>` (with the `klt` that `toolchain.json` pins) at the recorded commit and compares the sha256 of each file and its measured
outline with the record in the script. CI has no sibling checkouts, so `scripts/check.sh lint`
runs the check and the tests only. `--measure` was run here on 2026-12-24 with
`klt 0.10.11.dev996`, and all thirteen outlines matched their files. The pictures are written as
PNG only where Pillow is installed; the committed ones were made that way.

### What is placed

Coordinates are the lower-left corner of each outline in µm, from the die's south-west corner,
y towards north. "Turned" is a rotation of the sibling's layout. No block is mirrored.

| Block | Outline, µm | Placed at | Turned | Outline from |
|---|---|---|---|---|
| Six pads | 75 × 350 each | x 30 to 480, y 0 | | `gf180-io-ring` `1793310`: cells `gpio`, `dvss_pad`, `dvdd_pad` of `layout/gf180_io_ring.gds` |
| Digital logic (placeholder) | 676.53 × 369.53 | (30, 380) | | DR-0005: 0.250 mm² |
| Program SRAM | 676.53 × 611.63 | (30, 779.53) | | `gf180-sram` `dbb89b0`: `views/sram_256x32.lef` |
| Reset (placeholder) | 336.10 × 1041.35 | (736.53, 380) | | DR-0005: 0.350 mm² |
| ADC | 671.71 × 174.80 | (30, 1451.35) | | `gf180-sar-adc` `7a03c75`: `layout/adc-top/adc_block.gds`, cell `ADC_BLOCK` |
| Comparator | 326.10 × 88.20 | (731.71, 1451.35) | 180° | `gf180-comparator` `bfcd2ce`: `layout/comparator.gds` |
| Main oscillator | 1042.63 × 111.34 | (30, 1656.15) | 180° | `gf180-rcosc` `cd2cbf6`: `layout/cells/rcosc_top.gds` |
| Supply threshold 2 (placeholder) | 562.63 × 131.52 | (510, 60) | | DR-0005: 0.074 mm² |
| Watchdog oscillator (placeholder) | 233.50 × 128.48 | (510, 221.52) | | DR-0005: 0.030 mm² |
| ADC switches and V_CM (placeholder) | 233.50 × 128.48 | (773.50, 221.52) | | DR-0005: 0.030 mm² |
| Antifuse array, 8,192 bits (placeholder) | 1042.63 × 1306.31 | (30, 1867.49) | | DR-0005 in pull request #27: 1.362 mm² |
| Charge pump, 10 V | 831.31 × 1034.25 | (241.32, 3233.80) | 180° | `gf180-charge-pump` `581d6ea`: `layout/hv/charge_pump_hv_macro.lef` |

The last two are in the variant with OTP only. Measured for reference and not placed:
`temp_por_top`, the reset with its temperature sensor, 954.5 × 602.5 µm (`gf180-temp-por`
`d9b5905`); and `antifuse_macro`, the 1,024-cell test vehicle, 896 × 1274 µm (`gf180-antifuse`
`b965255`).

| Area, mm² | Drawn | DR-0005 |
|---|---|---|
| Program SRAM | 0.4138 | 0.414 |
| Digital logic | 0.250 | 0.250 |
| Main oscillator | 0.1161 | 0.116 |
| ADC | 0.1174 | 0.117 |
| Reset | 0.350 | 0.350 |
| Supply threshold 2 | 0.074 | 0.074 |
| Comparator | 0.0288 | 0.021 |
| Watchdog oscillator | 0.030 | 0.030 |
| ADC switches and V_CM | 0.030 | 0.030 |
| **Blocks** | **1.410** | **1.402** |
| Six pads | 0.1575 | 0.158 |
| Antifuse array | 1.362 | 1.362 |
| Charge pump | 0.8598 | 0.860 |

- **The comparator** is the one outline that does not match DR-0005. The sibling publishes
  0.0206 mm² for a placement envelope of 325.68 × 63.24 µm. Its GDS cell is 326.1 × 88.2 µm:
  it draws pin stubs 12 µm below that envelope and 13 µm above it. The outline an integrator
  keeps free is the larger one, 40 % more ([gf180-comparator#559](https://github.com/2AMLogic/gf180-comparator/issues/559)).
- **The ADC** is `ADC_BLOCK`, because its area is the 0.117 mm² DR-0005 records. `adc_top.gds`
  at the same commit has no comparator in it and is 653.3 × 174.8 µm.
- **The pump** is read at `581d6ea`, the commit pull request #27 reads. At `1a0d608`, the commit
  in DR-0005's table on `main`, the LEF is 831.31 × 1014.03 µm.
- **The rest of the die**, 0.414 mm² or 21 % without the OTP, is 30 µm channels between blocks,
  30 µm to the die edge and two unused pockets of 0.038 mm² in all. Both spacings are *est.*
  That 21 % counts the pads as used area: 79.1 % filled. DR-0005's estimate applies its 80 % to
  the blocks alone; on that basis, blocks over the die less the pads, the drawn die is 77.3 %
  filled, looser than the estimate assumes.

### Why each block is where it is

The shapes of the placeholders follow from the chip; the fixed outlines are placed around them.

- **Pads.** One open row on the south edge, in the order of row A13 from west to east: 1 PB0,
  2 GND, 3 PB1, 4 PB2, 5 supply, 6 PB3/RESET. The bond openings are at the die edge and the
  core side of each cell faces north, as in the sibling's own south row. There is no closed ring
  (O6).
- **Digital logic and SRAM.** The SRAM's 107 signal pins leave its south edge in the LEF. So the
  digital block is below it and exactly as wide, and every SRAM pin faces it across one 30 µm
  channel. The digital block also sits directly above the pads, which its port logic drives.
- **Reset.** It fills the column east of both, up to the ADC: 336 × 1041 µm for 0.350 mm². The
  die is as wide as the oscillator, which fixes that column's width.
- **ADC and comparator.** The ADC goes above the SRAM and the reset block; it is nearly as wide
  as the SRAM. The comparator fits in what is left east of it.
- **Oscillator.** Along the north edge, as far from the pad drivers and the digital logic as the
  die allows.
- **The three small analog blocks** sit east of the pads, where their inputs come from, in the
  band between the supply's corridor and the digital block. None of them touches a digital block.
- **With the OTP:** the array above the oscillator, across an empty gap, and the pump above the
  array. The pump switches, so it is the farther of the two from the oscillator; the array only
  holds the voltage.

### Pin sides

"Turned" changes only the side a pin is on. Where the side the chip needs is not one a turn can
give, it is reported to the sibling.

| Block | Pins as drawn | In this floorplan | Reported |
|---|---|---|---|
| Pads | Bond opening south; `A`, `IE`, `OE`, `PD`, `PU`, `Y` north; supply rails on both vertical edges | As drawn: core side faces the digital block | [gf180-io-ring#243](https://github.com/2AMLogic/gf180-io-ring/issues/243), comment of 2026-12-24: an open row, and where a core supply strap may land |
| SRAM | Signals south (Metal2); `VDD`, `VSS` along the north edge (Metal3) | As drawn | None differ |
| Digital logic | No layout. Aim: ports south, SRAM bus north, analog control east | | #29 |
| Reset | No layout. Aim: `RESETn` on the west edge, `VDD`, `VSS`, `IBIAS` on the east. The sibling's `temp_por_top` has them the other way round | | [gf180-temp-por#836](https://github.com/2AMLogic/gf180-temp-por/issues/836), comment of 2026-12-24: a 336 µm column is narrower than its three cells |
| ADC | `sel_in`, `vref`, `vcm`, `vdd`, `vss` 265 µm from the west end; `dout`, `doutb`, `cmpclk`, `ibias` 489 to 563 µm; both in the lower 60 µm | As drawn. Both groups are reached from the channel below. The analog nets come up the east margin and then run 440 µm west above the SRAM's supply straps: about 1.8 mm in all | [gf180-sar-adc#1381](https://github.com/2AMLogic/gf180-sar-adc/issues/1381): analog pins at one end, a LEF abstract |
| Comparator | `vinp`, `vinn`, `ibias` west; `dout`, `doutb`, `clk` near the east end | Turned 180°: inputs east, towards the analog side; outputs west, towards the digital block | [gf180-comparator#559](https://github.com/2AMLogic/gf180-comparator/issues/559): the outline, a LEF abstract |
| Oscillator | All eleven labels on the north edge: `vdd` at the west end, `vss`, `t0` to `t7`, `clk` at the east end | Turned 180°: pins face the chip, supply at the east end beside the analog trunk, `clk` at the west end nearest the digital logic | [gf180-rcosc#656](https://github.com/2AMLogic/gf180-rcosc/issues/656): a LEF abstract, supply geometry, legal turns, keep-away |
| Supply threshold 2 | No design. Aim: supply south, trip output north | | Ours |
| Watchdog oscillator | No design. Aim: supply south, clock north | | Ours |
| ADC switches and V_CM | No design. Aim: pad inputs west and south; `vinp`, `vinn`, `vcm`, `vref` north | | Ours |
| Antifuse array | No layout of this size. The test vehicle has `VPP` and its other high-voltage pins on the east edge, its logic on the south edge | Aim: `VPP` on the north edge, east part, at x ≈ 925 µm; logic on the south edge | [gf180-antifuse#922](https://github.com/2AMLogic/gf180-antifuse/issues/922), comment of 2026-12-24 |
| Charge pump | `vdd`, `vss`, `en`, `vout`, `pgood` on the north edge, in the west 200 µm, 20 × 20 µm ports 40 µm apart | Turned 180°: pins on the south edge, east part; `vout` at x ≈ 925 µm, facing the array | [gf180-charge-pump#374](https://github.com/2AMLogic/gf180-charge-pump/issues/374): `vout` on an edge of its own |

The pump is the one block whose pins cannot be made to work by a turn. `vout` has `en` 20 µm to
one side and `pgood` 20 µm to the other. Turned to face the array, `pgood` lies on the far side
of the high-voltage wire and has to pass it to reach the digital logic.

### Power routing plan

The part has one supply pad, pin 5, and one ground pad, pin 2. The plan is a star at those two
pads: three branches, each a pair of straps, joined nowhere else.

- **The pad row is not a trunk.** Each pad cell carries `VDD` and `VSS` through 0.4 µm metal, 16
  to 44 Ω per cell ([gf180-io-ring#253](https://github.com/2AMLogic/gf180-io-ring/issues/253)).
  That feeds the clamps and the drivers. Every core branch leaves the two supply cells directly.
- **Digital branch**: the digital block and the SRAM. It leaves the supply pads north through the
  30 µm channel above the row into the digital block, and reaches the SRAM's `VDD` and `VSS`
  strips, which are on its north edge, through the channel between the SRAM and the reset block.
  It carries the switching current of the core. Widths inside the digital block are the PDN
  geometry of [`flow/request-par.json`](../flow/request-par.json): Metal1 followpins 0.9 µm wide
  every 5.04 µm, Metal4 straps 4.48 µm wide every 44.8 µm, Metal5 straps 4.48 µm wide every
  89.6 µm.
- **Analog branch**: the oscillator, ADC, comparator, input switches and V_CM, reset, second
  threshold and watchdog. It leaves the supply pad east through the channel beside the last pad,
  runs along the die's south edge (y 30 to 60) and up the east margin (x 1072.6 to 1102.6). On
  that way it passes analog blocks only: the three small blocks east of the pads, then the reset
  block and the comparator. Each analog block takes its own tap from it; none is fed through
  another block. Strap width 10 µm on Metal5, *est.*: twice the digital strap, chosen against
  coupling rather than resistance. Its resistance and current limit are under "Strap resistance
  and current" below.
- **Pump branch**, with the OTP only: a third pair beside the analog pair in the east margin,
  10 µm from it (*est.*), continuing past the array to the pump's supply pins, which are at its
  south-east corner. The pump's switching current stays out of both other branches' straps; it shares the pads as above.
  **At 10 µm this pair does not serve the pump**: see below.

The east margin, x 1072.6 to 1102.6, is this corridor and nothing else. It is not also room for a
seal ring: a ring is a wall of metal and vias on every layer, so no strap can share its area. It has
to lie outside the corridor, which adds to the die (see the area figures above). With the OTP the
corridor is also too narrow: two pairs of 10 µm straps (the pump's taken as wide as the analog ones)
with 10 µm between the pairs need more than 50 µm, not 30. That extra width is not in the 4.739 mm²
die: at least 20 µm more makes it at least 4.825 mm².

**Strap resistance and current.** Estimates from the strap lengths, at 10 µm on Metal5, 0.060 Ω
per square and 1.5 mA of DC per µm of width (gf180mcuD 9-track technology LEF, open_pdks
`f6eeac7`). Vias, taps and pad-cell metal are left out, so the resistances are low.

| Pair, supply and ground together | Resistance | What it means |
|---|---|---|
| Analog, pads to the oscillator | 30 Ω | 30 mV per mA. The analog blocks' supply currents are not collected here, so no drop is claimed |
| Pump, pads to its supply pins | 48 Ω | 0.76 V at 15.8 mA, 1.16 V at 24.0 mA |

The pump's currents are its input current at zero load, nominal and at its worst corner, from
`gf180-charge-pump` `spec/hv-variant.md` section 5 at `581d6ea`, measured there with its earlier
output divider. The drop comes off a 3.3 V supply. The pump's thinnest output margin, 93 mV, was
simulated at 2.97 V with ideal conductors (its `layout/hv/README.md`), so a supply lowered this
far is outside what that record covers. Both currents also exceed the 15 mA DC that one 10 µm
strap may carry. Holding the pair to 0.1 V at 15.8 mA would take straps about 75 µm wide, which
the 30 µm corridor cannot hold. The pump branch as planned does not work; a wider one is not drawn
and its area is in no OTP figure here. The digital branch's IR drop, every branch's
electromigration beyond this strap limit, and transient current are not analysed.

How the oscillator, ADC and comparator are kept away from the digital supply:

- They are on the analog branch, so the digital current does not flow through their straps. This
  isolates the straps only, not the circuit. With one supply pad and one ground pad, both branches
  (and the pump's) share each bond wire, pad and whatever part of the supply cell's own metal lies
  before the taps. How much of the 16 to 44 Ω per cell that is has not been extracted. If all of it
  were shared, each 1 mA of digital current would move each supply by 16 to 44 mV (*est.*). That
  is a DC bound only. The faster disturbance is the core's peak di/dt in the bond-wire and pad
  inductance, which every branch shares and which has not been estimated. No decoupling is placed
  on any branch.
- On the die they are at the north end and the digital block at the south, with the SRAM and the
  reset block between. The shortest distance from the digital block is 907 µm to the oscillator,
  702 µm to the ADC and 702 µm to the comparator.
- The digital branch runs west of x = 737 and the analog branch east of x = 1073 over the height
  where both exist. They meet only at the pads.
- The trim lines `t0` to `t7` and `clk` are the only digital nets that reach the oscillator, and
  `sel_in`, `cmpclk` and the data lines the only ones that reach the ADC. They enter through the
  30 µm channel south of each block, on the lowest metal that reaches, with a ground strap
  between them and the analog nets in the same channel (*est.*).

**One gap.** Pin 2 is the second pad from the west end of the row and pin 5 the second from the
east end. The analog ground therefore has no quiet way out: it leaves pin 2 north through the
channel above the pads, beside the digital straps, for about 300 µm before it turns east. The
analog supply leaves pin 5 after passing one signal pad, 75 µm. A second ground pad, or another
pad order, would remove this; both change row A13, so it is reported, not fixed
([gf180-io-ring#243](https://github.com/2AMLogic/gf180-io-ring/issues/243)).

### High-voltage plan, with the OTP

The programming voltage exists only inside the pump, inside the array, and on one wire between
them. No pad carries it. Its value and its pulse plan are in
[DR-0004](../spec/decision-records/DR-0004-program-storage.md); nothing here depends on the exact
figure beyond "about 9.5 V".

- **Route.** One strap from the pump's `vout` to the array's `VPP`, straight across the 60 µm
  channel between the two blocks, at x ≈ 925 µm. That channel carries nothing else. The strap is
  on the top metal, 20 µm wide: the width of the pump's `vout` port. Length 60 µm, plus the stubs
  inside the blocks.
- **Where it is.** At the far end of the die from the digital logic, above an empty gap. The
  array is as wide as the die, so it sits above every block of the base: 100 µm from the
  oscillator, 241 µm from the ADC, 328 µm from the comparator and 446 µm from the reset block,
  all across the gap. Every 100 µm more costs 0.110 mm².
- **Spacing to low-voltage wells.** The gap and the channel have no wells, diffusion or taps:
  nothing of the 3.3 V die lies under the two blocks. Each block keeps its own wells and guard
  rings; the pump's record counts seventy well islands, sixteen of them `vout` deep wells. The
  PDK rules that apply inside them, and would apply to any well placed in the gap, are the
  largest the PDK has for different potentials (gf180mcuD, `libs.tech/klayout/tech/drc/rule_decks/`):

  | Rule | Figure |
  |---|---|
  | DN.2b, deep N-well to deep N-well at different potentials | 5.42 µm |
  | DN.3, every deep N-well directly surrounded by a P+ guard ring | |
  | NW.3, N-well to deep N-well | 3.1 µm |
  | NW.2b, N-well to N-well at different potentials, 3.3 V and 5 V devices | 1.4 µm, 1.7 µm |
  | DV.9, a 3.3 V and a 5 V PMOS may not share an N-well | |
  | MDN.8b, MDN.14, LDMOS drain to N-well, to deep N-well | 2 µm, 6 µm |

  The 100 µm gap is *est.*, our choice against coupling. No rule asks for it. DN.2b is a
  spacing between deep N-wells and bounds nothing about injection through the substrate.
- **Substrate injection is not quantified.** The gap is empty silicon. No substrate guard ring is
  drawn in it, and we have not established that the pump macro has one at its boundary. Distance
  alone attenuates injection through the substrate weakly, so the 100 µm to the oscillator is
  not shown to be enough.
- **Spacing to low-voltage wires.** The PDK's metal rules do not depend on voltage (`M.2a`:
  0.28 µm between Metal2 and Metal5 wires; `MT.2a`: 0.38 or 0.46 µm on the top metal). No
  sibling record gives a figure for a 9.5 V wire. Our choice, *est.*: the high-voltage strap
  keeps 20 µm from every 3.3 V wire, the edge-to-edge distance the pump macro already draws
  between `vout` and its other ports, and no 3.3 V wire crosses under or over it.
- **What does not meet that yet.** The pump's `en` and `pgood` are 20 µm from `vout` on the same
  edge ([gf180-charge-pump#374](https://github.com/2AMLogic/gf180-charge-pump/issues/374)). In
  this floorplan they leave eastwards with the pump's supply and run down the east margin to the
  digital logic; `pgood` has to cross the high-voltage strap's path to do so. The array's `VPP`
  on its north edge is a request, not a layout ([gf180-antifuse#922](https://github.com/2AMLogic/gf180-antifuse/issues/922)).
- **Size of the keep-out.** The empty gap costs 0.110 mm² and the channel 0.066 mm². A further
  0.219 mm² west of the pump is unused: the pump is 831 µm wide in a 1043 µm band, and it is set
  to the east because its supply pins are there.

### What the floorplan does not cover

- **Nothing is drawn below the block level.** Channels are reserved, not routed; their 30 µm is
  an estimate.
- **Well keep-away between analog blocks and their neighbours.** Only the SRAM states it. The
  other siblings have no abstract, so their N-well overhang past the boundary is unknown. The
  SRAM's rule (its `views/README.md`): a neighbour whose well overhangs by 3.0 µm or less may
  abut it at the same potential; the 9-track end cap overhangs 2.93 µm.
- **Decoupling capacitance** is not in DR-0005's table and is not placed. Each branch needs some.
- **The ADC's sequencer**, `sar_ctrl`, 0.008 mm² in the sibling, is not placed separately: it is
  counted inside the digital allowance.
- **A bias source.** The ADC and the comparator take a bias current on an `ibias` pin; on the
  sibling's bench it is forced. DR-0005's table has no block that makes it, and none is placed.
- **Edge structures**: seal ring, edge fill, scribe. The pads sit at the die edge as in the
  sibling's ring; everything else keeps 30 µm (*est.*).
- **The pump's five test pads**, a 20.6 µm strip, are still inside its outline.
- **With check bits** the array would be 1.872 mm² (pull request #27), 0.51 mm² more.
- **Row A14 is open.** 1.982 mm² is 1 % under 2.0 mm², less than the channel estimates or a seal
  ring move it; 2.128 mm² with the higher digital estimate is outside, and so are 2.096 and
  2.249 mm² with the routed `core_sram` outline. It is a floorplan's figure, not a measured one: "measured on the
  final layout" is what the row asks for.
