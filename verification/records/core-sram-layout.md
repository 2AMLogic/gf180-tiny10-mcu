# The first layout: the core beside the program SRAM

Recorded 2026-12-24 (issue #29). The layout is placed and routed, LVS-matched and clean on
the supply ERC, and it meets 66.7 ns at all five corner pairs under the assumptions below.
**It is not DRC-clean: the stock deck reports 123 implant-spacing violations, all between
tap cells and end caps in the row pieces beside the SRAM.** Results here are not edited: a
later record replaces this one and says why.

**[`layout/out/core_sram.gds`](../../layout/out/core_sram.gds) holds 0.636 mm²: 0.414 mm² of
program SRAM and 0.188 mm² of core area below it, in which the core's standard cells take
0.105 mm². DR-0005 allows 0.250 mm² for digital logic, data memory and registers, and counts
the SRAM apart at 0.414 mm².**

![The layout: the program SRAM above, the core below](../../layout/out/render/overview.png)

| Item | Value |
|---|---|
| Top module | `core_sram` ([`flow/core_sram.v`](../../flow/core_sram.v)): `core` of `rtl/` beside one `sram_256x32`, read only |
| RTL | `rtl/` at `c4bb1ac` (merge of #35), all seven files; last changed in #26 |
| Cell library | `gf180mcu_fd_sc_mcu9t5v0` (9-track), open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`, `gf180mcuD` |
| SRAM views | `gf180-sram` at `dbb89b0477770e63eca0e235b73f08e3003eeca1`, each file hash-checked ([`macro-views.lock.json`](../../layout/macro-views.lock.json)) |
| Tools | `klt` `0.10.11.dev996+gb83f9a0a2bd5`, Yosys `0.67+post` (`b8e7da6f`), OpenROAD `26Q3-1510-g6cb3f2b704`, KLayout `0.30.14` |
| Synthesis | Mapped at `ss_125C_3v00` for 66.7 ns: 2,587 cells, 98,011 µm², no latch, loop or net with two drivers |
| GDS | `layout/out/core_sram.gds`, 6,243,022 bytes, sha256 `0667fe2aa3682b6ace5efdbf100aa3aa3bad1d0647c0957dab1a862805359f54` |
| DRC violations, stock deck | 123 |

## Area and utilisation

| Part | Measured | DR-0005 |
|---|---|---|
| Program SRAM | 0.414 mm² (676.53 × 611.625 µm, its LEF) | 0.414 mm² |
| Core's standard cells, as placed | 0.105 mm² (2,587 synthesized cells at 98,011 µm², plus the clock tree, repair buffers, hold buffers and antenna diodes) | with the next row, 0.250 mm² |
| Core area below the SRAM | 0.188 mm² (core 0.602 mm² less the SRAM's footprint), of which the cells fill 56 % | |
| Die | 0.636 mm² (740 × 860 µm), core 0.602 mm² (719.6 × 836.6 µm) | 2.0 mm² for the whole chip, not ratified |

The die is 40 µm wider than the SRAM on each side. The row pieces beside the SRAM hold no
logic: they are 17 µm wide and 10 µm of that is the SRAM's placement keep-out. The place-and-route
response reports 87.9 % utilisation for the whole core, which counts the SRAM as a fixed
instance; the 56 % above is the standard cells over the area that is actually theirs.

## Timing: 66.7 ns at the five corner pairs of DR-0001

Slack in ns against a 66.7 ns clock (15 MHz), from [`klt sta`](../../layout/out/sta/core_sram.sta.report.json)
on the routed layout with the parasitics extracted from its routing, the clock propagated
through the routed tree, 0.5 ns of clock uncertainty, and 20 ns assumed outside the core on
every input and on every output. `trace_valid` and `trace_pc` are not timed: they are for
testbenches, as in the [timing estimate](../../spec/timing-estimate/README.md).

| Corner (cells / SRAM) | Setup slack | Hold slack | Clock skew | Setup / hold violations |
|---|---|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | **+4.56** | +1.73 | 0.78 ns | 0 / 0 |
| ss, −40 °C, 3.00 V / 2.97 V | +11.58 | +1.04 | 0.70 ns | 0 / 0 |
| tt, 25 °C, 3.30 V / 3.30 V | +15.33 | +0.63 | 0.63 ns | 0 / 0 |
| ff, −40 °C, 3.60 V / 3.63 V | +19.87 | +0.16 | 0.57 ns | 0 / 0 |
| ff, 125 °C, 3.60 V / 3.63 V | +16.85 | +0.45 | 0.57 ns | 0 / 0 |

- **The worst setup path is an input-to-output path**, `irq[8]` to `io_wmask_4`, through the
  assumed 20 ns on both sides. The worst hold path is register to register, in
  `u_core/u_control`. Every pin is within the library's transition and capacitance limits at
  every corner.
- **This does not close T1 (O13).** That row is #24's. Three things differ from the estimate's
  run 3, which found −0.76 ns at the slowest corner with 9-track cells: the flow repairs timing
  at `ss_125C_3v00`; the parasitics are extracted from a detailed route rather than estimated
  from a global route; and the trace outputs are not timed. With them timed as 20 ns outputs,
  the same route's own sweep reads −1.82 ns setup and +2.22 ns hold at the slowest corner
  ([`place_and_route.response.json`](../../layout/out/place_and_route.response.json)).
- **SRAM loads are assumed.** The macro's Liberty views declare no pin capacitance, so the
  views timed here are the pinned ones with 200 fF on every input and a 100 fF limit on every
  `Q`, the estimate's assumption ([`fetch-sram-views.sh`](../../layout/fetch-sram-views.sh)
  makes the copies). The views were not regenerated after `gf180-sram` changed the macro GDS
  (its #939): `s_en` and `q_clk` move about 120 ps later at tt, so the real margin at the
  slow corners is smaller by up to about that.
- **The clock tree is in the numbers**: 456 sinks, 3.44 ns of insertion delay at ss, 125 °C.

## Power delivery: the three checks of `flow/README.md`

| Check | Result |
|---|---|
| `power.pdn: true` in the place-and-route response, with a named tapcell master | **Yes.** `gf180mcu_9t_6M` grid: Metal1 rails, Metal4 and Metal5 straps; tap cells `gf180mcu_fd_sc_mcu9t5v0__filltie` every 15 µm, 1,251 of them, 576 end caps, 4,613 fillers. `power.placed.status: complete` |
| `klt lvs` `power_connectivity.status: "match"` with a `gate-level-verilog` reference | **Match.** All 9,081 instances inspected, the SRAM included; no finding |
| `klt erc` supply read: one island per supply, no `missing_tie` | **Clean.** `VDD` 1 island of 1, `VSS` 1 island of 1; `nwell_tie` and `substrate_tie` both checked; 0 findings over 24,655 gate nets |

The ERC run skips the antenna verdict on purpose (`--findings-only`), so its top-level
`status` is `not_checked` and it exits 4; its verdict is `erc_status: clean`.

## LVS: `match`, the SRAM as a black box

[`klt lvs`](../../layout/out/lvs/core_sram.lvs.report.json) compares the GDS with the as-built
gate-level netlist of its own route ([`out/route/core_sram.v`](../../layout/out/route/core_sram.v)).
Every standard cell and the SRAM are pin-only black boxes on both sides. **The SRAM is a black
box, not compared in full**: its own transistor-level LVS is `gf180-sram`'s record. Its pin
order, `VDD` and `VSS` included, is the top `.subckt` of its netlist at the pinned commit.

| | |
|---|---|
| Result | `status: match`, 0 errors; 3,223 matched nets, 603 matched pins |
| Warnings | 11, all `topology`: 6 join the output ports to the nets OpenROAD's resizer renamed, 3 note a device class (`bjt`, `nfet`, `pfet`) with no devices on either side, 1 prunes the 6,440 power-only cells, 1 anchors the top-level pins |
| Pins | 65 on the layout, 63 on the reference: the layout declares `VDD` and `VSS` as pins, which the Verilog does not |

## DRC: 123 violations, all one cause

`klt drc --deck gf180mcu` ([report](../../layout/out/drc/core_sram.drc.report.json)), the stock
deck, no waiver, on the published GDS with its fill (tap cells, end caps and fillers):

| Rule | Count |
|---|---|
| `nplus.space.1` | 62 |
| `pplus.space.1` | 61 |

Every marker is 0.16 µm wide at x = 25.96 to 26.12 µm, between a tap cell and the end cap of
the same row piece, in 61 of the 121 row pieces left of the SRAM. The cells of this library
draw their implants 0.2 µm past their boundary so that abutting cells merge; here
`filler_placement` left the one site between the tap cell and the end cap empty, so two implants
sit 0.16 µm apart. `klt` reports the route as clean (`route_drc_violation_count: 0`, no
warning): that is the router's check of the signal nets, and the deck's is the first to see
these cells. Filed as [klayout-tools#10894](https://github.com/2AMLogic/klayout-tools/issues/10894).

Two floorplans without the row pieces were tried and rejected: a die as wide as the SRAM, and
the same die with `tapcell` cutting the rows 22 µm from the SRAM. In both, OpenROAD's legalizer
did not converge at the place stage (DPL-0701, about 2,500 cells), and `klt` stopped the run.
The remaining 123 violations are between cells that carry no signal, in pieces that hold no
logic; what they do to yield is not known here.

**Not antenna-clean either**: after repair, 1 net still violates the antenna rule
(`antenna_violation_count: 1`). No metal density fill is inserted and no density rule is
evaluated: the flow reports both as unsupported.

## How to repeat it

With the pinned `klt` (checked by `layout/toolchain_pin.py`), `yosys`, `openroad` and an
installed `gf180mcuD`:

```
python3 flow/par.py                 # fetch the SRAM views, synthesize, place and route: about 27 minutes
python3 layout/checks.py collect    # publish the GDS, the route and the reports into layout/out/
python3 layout/checks.py sta        # about 1 minute
python3 layout/checks.py drc        # about 5 minutes
python3 layout/checks.py lvs        # about 20 seconds
python3 layout/checks.py erc        # about 1 minute
python3 layout/checks.py render
```

`python3 layout/checks.py all` runs them in that order; it ends with status 1 because of the
DRC. Each `klt` check also re-hashes its inputs against a committed report, without the PDK
or a new run:

```
klt place-and-route flow/request-par.json --check layout/out/place_and_route.response.json --pdk gf180mcuD
klt sta layout/request-sta.json --check layout/out/sta/core_sram.sta.report.json --pdk gf180mcuD
klt drc --check layout/out/drc/core_sram.drc.report.json
klt lvs --check layout/out/lvs/core_sram.lvs.report.json
klt erc --check layout/out/erc/core_sram.erc-supply.report.json
```

CI has no PDK, so `scripts/check.sh lint` runs `python3 layout/check_layout.py` instead: with
no EDA tool it checks that the committed reports (all but `render.json`, which names no `klt`
version) were made by the pinned `klt` from the committed GDS, netlists, DEF and SPEF, and
that each says what this record says, the DRC excepted. It also checks that
`request-synth-par.json` names the sources the committed synthesis read
([`synthesize.sources.sha256`](../../layout/out/synthesize.sources.sha256)). Where `rtl/` has
changed or grown since, it prints a `NOTE` and does not fail: this record stays one of the RTL
it names.

## What this does not cover

- **RTL added after `c4bb1ac`** is not in this layout: `rtl/port_b.v` (#40) is the first.
- **Equivalence of the routed netlist to the synthesized one** is not checked: LVS compares the
  GDS with the netlist of its own route.
- **Pads, analog blocks and the OTP** are out of scope (#29); the die is a block, not the chip.
- **The programming port does not exist**, so the SRAM's write inputs are tied off and nothing
  is routed to `D`, `WEN` or `GWEN` but constants.
- **One seed, one floorplan, one mapping.** Nothing here says they are the best.
- **The SRAM's own timing views** come from schematic simulation without wire parasitics, and
  are older than its GDS (above).
- **The route is reproducible only up to OpenROAD's own run-to-run variation**: this record
  is of one run; `seed: 1` fixes the placement and routing randomisation.
