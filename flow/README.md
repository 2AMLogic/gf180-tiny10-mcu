# flow

Synthesis and place-and-route recipes (Yosys, OpenROAD), driven through klt.

The programs are run on the routed netlist with `make -C verification gates`: see
[verification/README.md](../verification/README.md#the-programs-on-a-gate-netlist).

## Synthesis of the CPU core

```
python3 flow/core_area.py
```

This runs `klt synthesize` on `request-synth.json` and prints the mapped cell area. It
fails if the netlist has a latch, a combinational loop or a net with two drivers, or if the
request does not name exactly the files of `rtl/` that `core` uses. Those are the files that
the compiled programs run on. It prints a NOTE for every other file of `rtl/`. It needs
`klt`, `yosys` and an installed gf180mcu PDK. CI has no PDK, so CI does not run it. The
output goes to `flow/build/`, which Git ignores.

- **Library and corner:** `gf180mcu_fd_sc_mcu9t5v0`, the library of `request-par.json`, at
  `ss_125C_3v00`. That is the slowest corner supplied for the 3.3 V range. There is none at
  2.97 V.
- **Clock target:** 125 ns, the 8 MHz of the draft specification. It only steers the
  mapping. Timing closure is a later step.
- **Memories:** the data RAM and the registers are in `rtl/` and become flip-flops. The
  program store is not in `rtl/`: `core` has only the port for it, so the area leaves it out.
- **Sources:** the request names what the top uses, and nothing else. Yosys drops a module
  that nothing under `core` instantiates before it maps anything, so `rtl/port_b.v` and
  `rtl/timer.v` add no cell to the total. Naming them still moved it: 97,277 µm² and 2,521
  cells became 98,107 µm² and 2,571. A peripheral that `core` does not instantiate is left
  out and gets its own request, as below. Adding such a file to `rtl/` changes neither this
  request nor the core's number.

[`verification/records/core-area-3.md`](../verification/records/core-area-3.md) has the
recorded result. It replaces the core figure of
[`core-area-2.md`](../verification/records/core-area-2.md).

## Synthesis of a peripheral alone

```
klt synthesize flow/request-synth-port-b.json --check verification/records/sysctrl-area-port-b.json --rerun
klt synthesize flow/request-synth-timer.json --check verification/records/core-area-2-timer.json --rerun
klt synthesize flow/request-synth-sram-port.json --check verification/records/core-area-3-sram-port.json --rerun
klt synthesize flow/request-synth-sysctrl.json --check verification/records/sysctrl-area.json --rerun
```

The `sram-port` one maps the handover of the program memory clock. Its request takes
`gate_latch_latrnq.v`, next to this file, in place of `rtl/gate_latch.v`: each of the two
gates is one latch of the library, which synthesis would not infer.

The `sysctrl` one maps clock control, reset, sleep, protected writes, the watchdog and the
supply monitor logic. The block has several clocks, so the single clock target is not a
timing result. [`verification/records/sysctrl-area.md`](../verification/records/sysctrl-area.md)
has its result and the sum against the digital allowance.

Each request maps one module of `rtl/` that `core` does not instantiate, alone, on the same
library, corner and clock target as the core. It needs what synthesis of the core needs.
`--check <report> --rerun` maps again and compares the new report with a committed one: it
prints `status: match` and ends with 0 when nothing moved, and `status: drifted` with 3
otherwise. For a first mapping, without a report to check against, run
`klt synthesize <request> --format json`. It writes to `flow/build/<module>/`, which must
not exist: `klt` refuses a directory with old output.

## Static timing of the programming logic and the handover

```
layout/fetch-sram-views.sh
python3 flow/sta_program.py --check verification/records/program-timing.json
```

This maps `program_top.v`, next to this file, on `request-synth-program.json`: the
programming port, the switch of the program memory clock, port B, the core and one
`sram_256x32`. It then times that netlist with OpenSTA inside `openroad` at the five corner
pairs of DR-0001, with TPICLK 200 ns high and 300 ns high, and both clocks constrained. It
writes `flow/build/program-sta.json`. It needs `klt`, `yosys`, `openroad` and the PDK, so CI
does not run it. It takes under two minutes.

- **What fails it:** a tool error, a query that finds no path, a difference from the report
  given to `--check`, or a path between the two clocks that its `CROSSINGS` table does not
  explain. That table is the list of timing exceptions, each with its reason. A missed
  timing path is a result, and does not change the exit status.
- **What the figures are:** pre-layout, with no wire load, ideal clock nets, unbuffered
  reset nets and no pad. [`verification/records/program-timing.md`](../verification/records/program-timing.md)
  has the recorded result and what it does not cover.
- **Not `klt sta`:** it cannot declare TPICLK's two shapes
  ([klayout-tools#11012](https://github.com/2AMLogic/klayout-tools/issues/11012)).

## Place and route of the core beside the program SRAM

```
python3 flow/par.py
```

This synthesizes `core_sram.v`, next to this file, on `request-synth-par.json`: the core of
`rtl/` beside one `sram_256x32`, the program SRAM, as a hard macro. It then places and routes
the netlist on `request-par.json` and prints what the route came to. It fails if the netlist
has a latch, a loop or a net with two drivers, if the synthesis request names a file outside
`rtl/` and `core_sram.v` or a missing one, if a stage stops, if a routing, legalization,
antenna or unrouted-net problem remains, or if no power grid was built. It needs what synthesis
needs and `openroad`, and takes 15 to 30 minutes with two threads (`PAR_THREADS`, the default,
on a shared host), by how loaded the host is. The output goes to `build/` and `.klt/` here,
which Git ignores; `layout/checks.py collect` publishes the GDS and the route into `layout/out/`.
[`verification/records/core-sram-layout-tied.md`](../verification/records/core-sram-layout-tied.md)
has the recorded result.

- **Stale request: `flow/par.py` fails at synthesis.** `rtl/alu.v`, `rtl/control.v` and
  `rtl/data_access.v` instantiate `rtl/carry_add.v`, which `request-synth-par.json` does not
  name. The committed layout in `layout/out/` was made before that module existed. The
  request changes together with a new layout run
  ([#59](https://github.com/2AMLogic/gf180-tiny10-mcu/issues/59)); the NOTE that the flow and
  `layout/check_layout.py` print for `carry_add.v` means this.
- **Sources:** the request names the RTL the layout holds. A file of `rtl/` that it does not
  name is not in the layout: the flow prints a NOTE and goes on, so the layout can be routed
  again as it is. Adding new RTL to the layout is an edit of the request, not a side effect of
  a re-run, because adding even an unused file to `sources` changes the mapped netlist (measured
  for `rtl/port_b.v`, which nothing instantiates: 2,587 cells became 2,622 and the place stage
  then did not legalize).

- **SRAM views:** `layout/fetch-sram-views.sh` fetches the SRAM's LEF, GDS and timing views
  at the commit in `layout/macro-views.lock.json` and hash-checks them. The timing views it
  hands to the flow carry the loads the timing estimate assumes, 200 fF on every input and a
  100 fF limit on every Q, because the macro's own views declare no pin capacitance.
- **Floorplan:** explicit, 740 × 860 µm, with the SRAM at the top, its pins facing the logic,
  a 2 µm halo for the power grid and a 10 µm placement keep-out. The row pieces beside the
  SRAM are what OpenROAD's legalizer needs to converge here; the request's `_comment` says why.
  At the current pin every site of those pieces is filled
  ([klayout-tools#11041](https://github.com/2AMLogic/klayout-tools/pull/11041)). At the
  previous one the site between a tap cell and an end cap stayed empty under the keep-out, and
  the stock deck reported 123 implant-spacing violations there
  ([klayout-tools#10894](https://github.com/2AMLogic/klayout-tools/issues/10894)).
- **Cells:** the same library, repaired at `ss_125C_3v00`, the slowest corner, for 66.7 ns
  (15 MHz, the bound of DR-0001). `library.dont_use` names the eight masters wider than the
  gap between two tap cells, which the legalizer cannot place ([klayout-tools#10883](https://github.com/2AMLogic/klayout-tools/issues/10883)).
  None is in the synthesized netlist.
- **Antenna:** `max_antenna_repair_iterations: 4`. Without it the pinned `klt` makes one pass
  of OpenROAD's `repair_antennas` and a re-route, which left one net of the first layout
  violating. One pass cleared the route of the current record, two the one before it; the
  record has the count at each pass. `flow/par.py` fails if a net still violates.
- **Timing views:** the SRAM's are keyed one per cell corner, in the five pairs of DR-0001,
  and `pdk.sweep_corners` is those five. The response's `corners[]` time every output as a
  20 ns output, the trace outputs included; the record's table is `klt sta` on the routed
  layout (`layout/request-sta.json`), which does not.
- **Outputs:** `trace_valid` and `trace_pc` stay ports of `core_sram`, so the layout holds all
  of the core. They are single wires there, not a bus, as are the other outputs, because of
  [klayout-tools#10885](https://github.com/2AMLogic/klayout-tools/issues/10885).
- **Inputs of the core:** `core_sram.v` connects every port of the `core` instance (#94). It
  ties `stall` to 0 and `nvm_rdata` to 0xFF, the unprogrammed byte, because this block has no
  `sysctrl.v` and no NVM bytes, and leaves the outputs it does not use, `nvm_addr`, `sleep` and
  `wdr`, empty on purpose. An input left out of the instance is a wire that nothing drives:
  synthesis, place and route and LVS pass it
  ([klayout-tools#11674](https://github.com/2AMLogic/klayout-tools/issues/11674)), and on
  gates the programs fail with unknown values at the ports. `layout/check_layout.py` fails on a
  routed netlist with a net that cells read and nothing drives.

## Structural power delivery (T1 item 11)

**Every `klt place-and-route` request in this directory carries a `power`
block, and every digital claim built on one is gated on three reads, not
one.** Without `request.power`, `klt place-and-route` still reaches
`target_stage: "route"` and reports `status: "ok"` having run no `tapcell`,
no `global_connect`, no `pdngen` and no filler placement — the routed DEF
has no `SPECIALNETS` section at all, and gate-level LVS still reports
`match`, because a signal-only compare has nothing to say about power. That
is the exact shape `sky130-fpga#41` and `sky130-usb2-phy#59` shipped with.

**`power.row_rail.emitted: true` in a response is not evidence of a PDN
either.** It is a `sky130_fd_sc_hd`-only routing-obstruction fallback
(klayout-tools issue #1442): a real, drawn row-rail shape that keeps the
router from treating a standard cell's own `VPWR`/`VGND` rail as open space
even when `request.power` was omitted entirely. It draws no strap grid, runs
no `tapcell`, and inserts no filler — `emitted: true` only means the
fallback fired, never that a PDN exists.

The three gates, and where each is read:

1. **`power.pdn: true`** in the P&R response, with a named tapcell master.
2. **`power_connectivity.status: "match"`** in a `klt lvs` response — which
   requires `reference.form: "gate-level-verilog"`, the only reference form
   for which `klt lvs` runs the power/ground half of the compare at all.
   Gate on **both** `status` and `power_connectivity.status`; the exit code
   reflects the signal verdict only.
3. **A `klt erc` supply read** declaring `power_net`/`ground_net` as
   `"kind": "supply"` over every strap layer, reporting one electrical
   island per supply and zero `missing_tie`.

`request-par.json` in this directory carries the `power` block — gate 1
above — as the preset `gf180mcu_9t_6M`: Metal1 rails, Metal4 and Metal5
straps, the geometry of OpenROAD-flow-scripts' own 9-track grid. Gate 2
is `layout/request-lvs.json`, a `klt lvs` request with
`reference.form: "gate-level-verilog"`, and gate 3 is
`layout/erc-supply-spec.json`, a `klt erc` supply spec; `layout/checks.py`
runs both on the routed layout.

**Correction of 2026-12-24 (issue #29).** The earlier starter's hand-written
block ended its Metal1-to-Metal4 connect with `split_cuts: {Metal3: 0.128}`,
copied from that grid's configuration file, and this README said the block
needed no per-block edits. It did: that tuning draws vias whose cuts overlap
and land off grid, and `klt drc --deck gf180mcu` reports them (thousands on
a small block; klayout-tools#4301, #9239). The preset leaves it out for that
reason, and the request now uses the preset.
