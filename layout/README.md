# layout

The first layout: the CPU core beside the program SRAM (`core_sram`), placed and routed
through `klt` and checked here. The measured figures, and what they do not cover, are in
[`verification/records/core-sram-layout-antenna.md`](../verification/records/core-sram-layout-antenna.md).

| File | What |
|---|---|
| `toolchain.json`, `toolchain_pin.py` | the `klt` pin, and the one check of it that every runner makes before anything else |
| `macro-views.lock.json`, `fetch-sram-views.sh` | the SRAM's LEF, GDS, timing views and pin order at the `gf180-sram` commit the lock names, each hash-checked into `build/sram/` |
| `request-drc.json`, `request-lvs.json`, `request-sta.json`, `erc-supply-spec.json` | the checks on the published layout |
| `checks.py` | the runner: `collect`, `sta`, `drc`, `lvs`, `erc`, `render` |
| `check_layout.py` | the same without `klt` or the PDK, for CI: what the committed reports say |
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

```
python3 layout/checks.py all
```

needs the pinned `klt`, `openroad` and an installed `gf180mcuD`; see the record for each step
and its time. `klt <command> --check <report>` re-hashes a committed report's inputs without
rerunning it.

## Paths in the reports

`klt place-and-route`, `klt drc`, `klt lvs` and `klt erc` write repo-relative paths when asked
(`portable_paths`) or by default. `klt sta` has no such option and wrote the SRAM's LEF and
timing views under the worktree's absolute path; `checks.py sta` rewrites those five strings
to `build/sram/...` before the report is committed. Nothing else in any report is edited.
