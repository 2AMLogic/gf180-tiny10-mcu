# flow

Synthesis and place-and-route recipes (Yosys, OpenROAD), driven through klt.

## Synthesis of the CPU core

```
python3 flow/core_area.py
```

This runs `klt synthesize` on `request-synth.json` and prints the mapped cell area. It
fails if the netlist has a latch, a combinational loop or a net with two drivers, or if the
request does not name exactly the files of `rtl/`. Those are the files that the compiled
programs run on. It needs `klt`, `yosys` and an installed gf180mcu PDK. CI has no PDK, so CI
does not run it. The output goes to `flow/build/`, which Git ignores.

- **Library and corner:** `gf180mcu_fd_sc_mcu9t5v0`, the library of `request-par.json`, at
  `ss_125C_3v00`. That is the slowest corner supplied for the 3.3 V range. There is none at
  2.97 V.
- **Clock target:** 125 ns, the 8 MHz of the draft specification. It only steers the
  mapping. Timing closure is a later step.
- **Memories:** the data RAM and the registers are in `rtl/` and become flip-flops. The
  program store is not in `rtl/`: `core` has only the port for it, so the area leaves it out.

[`verification/records/core-area.md`](../verification/records/core-area.md) has the
recorded result.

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

`request-par.json` in this directory is a starter request carrying this
PDK's default PDN strap geometry in its `power` block (`power_net`/
`ground_net` plus `straps[]`, layers listed bottom-to-top) — gate 1
above. Fill in the `<!-- FILL: ... -->` markers (netlist path, top-level
module, floorplan utilization, IO layers, clock constraints) once synthesis
is wired up; the `power` block itself needs no per-block edits. Gates 2
and 3 still need their own requests — a `klt lvs` request with
`reference.form: "gate-level-verilog"` and `options.power_connectivity`,
and a `klt erc` supply spec — once there is a routed layout to check.
