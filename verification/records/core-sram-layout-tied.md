# The layout with every input of the core connected

Recorded 2026-12-28 (issue #94). **This record replaces
[`core-sram-layout-drc.md`](core-sram-layout-drc.md) as the description of the layout published
in `layout/out/`. That one stays as it was written.** One thing changed, and the layout was
routed again for it:

- **The top connects every input of the core.** `flow/core_sram.v` left `stall` and `nvm_rdata`
  of the `core` instance unconnected. Synthesis turns each into a net that cells read and
  nothing drives; place and route, LVS, the DRC and the ERC pass it, and on gates the core
  reads it as unknown, so the programs failed
  ([`core-sram-gates-restored.md`](core-sram-gates-restored.md)). The wrapper now ties `stall`
  to 0 and `nvm_rdata` to 0xFF, the unprogrammed byte: this block has no `sysctrl.v` and no NVM
  bytes. The RTL of `rtl/` is unchanged: the seven files the request names are those of the
  previous record, at `42a40f1`.

**The layout is clean on the stock `gf180mcu` deck, with no waiver and no rule left out: 0
violations.** It is LVS-matched, clean on the supply ERC, antenna-clean, and meets 66.7 ns at all
five corner pairs of DR-0001. Every net read by a cell or assignment and every top-level
output has a driver, which `layout/check_layout.py` now checks.

**[`layout/out/core_sram.gds`](../../layout/out/core_sram.gds) holds 0.636 mm²: 0.414 mm² of
program SRAM and 0.188 mm² of core area below it, in which the core's standard cells take
0.107 mm².** Die and core area are unchanged.

![The layout: the program SRAM above, the core below](../../layout/out/render/overview.png)

| Item | Value |
|---|---|
| Top module | `core_sram` ([`flow/core_sram.v`](../../flow/core_sram.v)): `core` of `rtl/` beside one `sram_256x32`, read only; every input of the core connected |
| RTL | `rtl/` at `42a40f1`, the seven files the request names ([`synthesize.sources.sha256`](../../layout/out/synthesize.sources.sha256)); `flow/core_sram.v` sha256 `7ade73d391a3aa92ca3b9d1eec93a8ac76af8092ce026dc9a54943f3e441e211` |
| Cell library | `gf180mcu_fd_sc_mcu9t5v0` (9-track), open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`, `gf180mcuD` |
| SRAM views | `gf180-sram` at `dbb89b0477770e63eca0e235b73f08e3003eeca1`, each file hash-checked ([`macro-views.lock.json`](../../layout/macro-views.lock.json)) |
| Tools | `klt` `0.10.13.dev226+g65d6c66254ff`, Yosys `0.67+post` (`b8e7da6f`), OpenROAD `26Q3-1510-g6cb3f2b704`, KLayout `0.30.14` |
| Synthesis | Mapped at `ss_125C_3v00` for 66.7 ns: 2,692 cells, 100,616 µm², no latch, loop or net with two drivers |
| Routed netlist | [`out/route/core_sram.v`](../../layout/out/route/core_sram.v), 540,336 bytes, sha256 `9baaf73284adfc1e4b39f753e65b2232c731dda1abc163e564173e4e153a6b8f`; synthesized one sha256 `4ad86464ae1602c11cb5f9a853487a9c4313eaf3c19b8fc918cdc582fbf32636` |
| GDS | `layout/out/core_sram.gds`, 6,350,460 bytes, sha256 `aee3b1e7d201aed43d2681f04ab4d17ccb1aadd2400acce8012fed5aa2def06f` |
| DRC violations, stock deck | 0 |

## What the open inputs were, and what reports them

`flow/core_sram.v` instantiated `core` without `stall` and without the two NVM ports. #33 gave
the core `stall`, and `fc13b4f` its NVM bytes, after the wrapper was written for a core that had
neither; nothing connected the new inputs, and nothing said so:

- Yosys elaborates an unconnected instance input as a constant X driver
  (`assign \u_core/stall = 1'hx` after `hierarchy -check`, `flatten` and `opt -full`), and its
  own `check -assert` passes on that design: "Found and reported 0 problems". After `synth`,
  `setundef -zero` and `clean`, the written netlist declares `wire \u_core/stall ;` with no
  driver, and six cells read it; the eight bits of `\u_core/nvm_rdata` are the same, one reader
  each.
- `klt synthesize` answers `status: ok` with `latches`, `comb_loops` and `multi_driven` at 0;
  `klt place-and-route` routes the net and reports 0 unrouted nets; `klt lvs` matches, since the
  net is on both sides. Filed as
  [klayout-tools#11674](https://github.com/2AMLogic/klayout-tools/issues/11674).
- On the previous netlist nine nets were read and driven by nothing; on this one none is.
  `layout/check_layout.py` now fails on any such net, and `scripts/check.sh lint` runs it in CI.

With `stall` held at 0 at the net level in the previous netlist, in a diagnostic run outside
the committed commands, the programs passed; with it open they failed;
[`core-sram-gates-restored.md`](core-sram-gates-restored.md) has the comparison.

## DRC: clean on the stock deck

[`klt drc --deck gf180mcu`](../../layout/out/drc/core_sram.drc.report.json), the stock deck of
the pinned `klt`, no waiver, no `--rules` subset, on the published GDS: `status: clean`,
`violation_count: 0`. The same 83 rules were checked over the same 19 layers, and the same 53
are inapplicable because their layers are not in the layout. `nplus.space.1` and `pplus.space.1`
are among those checked.

## Antenna: two diodes again

The request still sets `max_antenna_repair_iterations: 4`. This route needed one pass:

| | Nets violating | Diodes inserted | Nets routed again |
|---|---|---|---|
| First route | 2 | | |
| Pass 1 | 2 | 2 | 2 |
| Passes 2 to 4 | 0 | 0 | 0 |
| Last `check_antennas` | **0** | | |

The rule is the Metal2 side-area ratio, 400. `u_core/u_data/u_ram/mem[8][1]`, four pins,
worst at `u_core/u_data/u_ram/_0820_/I1` (`mux2_1`): 721.13. `u_core/u_regs/regs[5][5]`, five
pins, worst at `u_core/u_regs/_613_/I0` (`mux2_1`): 705.79. Those are the cumulative side-area
ratios the route log gives for the worst pin of each net, transcribed from that log, as the
previous records' were; the log is not committed, and `flow/par.py` empties `flow/.klt/` when
the flow starts again. The as-built netlist holds `ANTENNA_1` and `ANTENNA_2`.

## The rest, measured again

| Check | Previous layout | This layout |
|---|---|---|
| Synthesized cells, cell area | 2,683, 100,514 µm² | 2,692, 100,616 µm² |
| Standard cells as placed | 0.106 mm²: 2,714 cells, of which 33 clock tree buffers, 23 dummy clock loads and 2 diodes | 0.107 mm²: 2,735 cells, of which 33 clock tree buffers, 26 dummy clock loads, 4 delay buffers and 2 diodes |
| Nets read and driven by nothing in the routed netlist | 9 | **0** |
| Routing violations, unrouted nets | 0, 0 | 0, 0 |
| Open pins after routing | none: `pin_connectivity` checked 2,740 nets | none: `pin_connectivity` checked 2,757 nets |
| Legalization violations | none | none |
| Power grid | `gf180mcu_9t_6M`: 1,251 tap cells, 576 end caps, 5,024 fillers | the same preset: 1,251, 576, **5,027** fillers |
| Wirelength | 283,460 µm | 283,901 µm |
| Utilisation | 88.07 % | 88.26 % |
| DRC, stock deck | 0 | **0** |
| LVS | `match`, 0 errors; 3,279 nets, 577 pins; 11 notes | `match`, 0 errors; 3,296 nets, 582 pins; the same 11 notes |
| Power connectivity | `match`, 9,566 instances inspected | `match`, 9,590 instances inspected, no finding |
| Supply ERC | `clean`, 0 findings; one island per supply | the same: `VDD` 1 of 1, `VSS` 1 of 1, both ties checked |
| Clock tree | 465 sinks, 3.49 ns of insertion delay at ss, 125 °C | 465 sinks, 3.48 ns |

The synthesized netlist grew by the nine tie cells that now drive `stall` and the eight bits of
`nvm_rdata`; the rest is OpenROAD's run-to-run variation on a loaded host. The 11 LVS notes are
the same 11 as before: 6 join the output ports to the nets the resizer renamed, 3 note a device
class with no devices on either side, 1 prunes the power-only cells, 1 anchors the top-level
pins. The layout declares `VDD` and `VSS` as pins and the Verilog does not, so 65 pins against
63. **The SRAM is still a black box in LVS**, pin-only on both sides. The ERC run still skips
the antenna verdict on purpose, so its top-level `status` is `not_checked` and it exits 4.

## Timing: 66.7 ns at the five corner pairs of DR-0001

From [`klt sta`](../../layout/out/sta/core_sram.sta.report.json) on this layout, as in the
earlier records: the parasitics of its routing, the clock propagated through the routed tree,
0.5 ns of clock uncertainty, and 20 ns assumed outside the core on every input and on every
output but `trace_valid` and `trace_pc`.

| Corner (cells / SRAM) | Setup slack | Hold slack | Clock skew | Setup / hold violations |
|---|---|---|---|---|
| ss, 125 °C, 3.00 V / 2.97 V | **+4.26** | +1.74 | 0.81 ns | 0 / 0 |
| ss, −40 °C, 3.00 V / 2.97 V | +11.38 | +1.05 | 0.73 ns | 0 / 0 |
| tt, 25 °C, 3.30 V / 3.30 V | +15.18 | +0.64 | 0.64 ns | 0 / 0 |
| ff, −40 °C, 3.60 V / 3.63 V | +19.82 | +0.17 | 0.59 ns | 0 / 0 |
| ff, 125 °C, 3.60 V / 3.63 V | +16.75 | +0.46 | 0.59 ns | 0 / 0 |

- **The worst setup slack is 0.47 ns higher than the previous layout's**, +3.79 to +4.26 at the
  slow corner. The worst setup path is still an input-to-output path through the assumed 20 ns
  on both sides, `irq[1]` to `io_wmask_7`, at every corner. The worst hold path is still a
  register-to-register path on `u_core/u_fetch/_269_` (`instr_valid`), at every corner; 0.17 ns
  is the smallest margin, at ff, −40 °C. No pin is over the library's transition or
  capacitance limit at any corner.
- **This still does not close T1 (O13).** The route's own sweep, which times the trace outputs
  as 20 ns outputs, reads **−2.70 ns** setup and +2.25 ns hold at the slowest corner, against
  −3.19 and +2.25 before. That row is #24's.
- **SRAM loads are still assumed**, as the first record says: 200 fF on every input, a 100 fF
  limit on every `Q`, and timing views older than the macro's GDS.

## How to repeat it

The worker's provisioned `klt` is not the pin, so the flow was run from a throwaway environment
of the pinned commit, next to the checkout, with `yosys`, `openroad` and an installed
`gf180mcuD` on `PATH`:

```
uv venv .venv-klt --python 3.13
uv pip install --python .venv-klt/bin/python "klayout-tools @ git+https://github.com/2AMLogic/klayout-tools@65d6c66254ff7b5bbb2c665961a7113db6f43d4f"
export PATH="$PWD/.venv-klt/bin:$PATH"
python3 layout/toolchain_pin.py
```

Then:

```
python3 flow/par.py                 # fetch the SRAM views, synthesize, place and route: 45 minutes on a loaded host
python3 layout/checks.py all        # publish, then every check in order: 9 minutes
```

Both ended with status 0. The times are those of this run, with two threads (`PAR_THREADS`) on
a host at a load average near 30; the previous run took 29 and 5 minutes. `flow/par.py` ends
with status 1 on a routing violation, an unrouted net, an antenna violation or a missing power
grid; it does not fail on the route's own sweep, whose one setup violation is the trace output
above.

CI has no PDK, so `scripts/check.sh lint` runs `python3 layout/check_layout.py`: it holds the
committed reports to this record, **0 DRC violations** included, checks that they were made by
the pinned `klt` from the committed GDS, netlists, DEF and SPEF, that the DRC was the whole
stock deck with no waiver, and that the routed netlist drives every load and top-level output.
The checker also flags a net driven by multiple cell outputs.

## What this does not cover

- **No metal density fill, no density check**, as before.
- **RTL not in the request is not in the layout**: 15 files of `rtl/`, `port_b.v` the first.
- **The layout is a block, not the chip**: no pads, analog blocks or OTP.
- **The NVM bytes read 0xFF here**, the unprogrammed value, because this block has none; a top
  with `nvm_regs.v` connects them, as `flow/program_top.v` does.
- **The antenna verdict is OpenROAD's `check_antennas` on the route**; `klt erc` antenna grading
  is not run.
- **Equivalence of the routed netlist to its RTL is not checked.** The programs on gates are
  the functional check of the netlist, and they pass on this one
  ([`core-sram-gates-restored.md`](core-sram-gates-restored.md)).
- **One seed, one floorplan, one mapping**, and the route is reproducible only up to OpenROAD's
  run-to-run variation.
- **The SRAM's own timing views** come from schematic simulation without wire parasitics, and
  are older than its GDS.
