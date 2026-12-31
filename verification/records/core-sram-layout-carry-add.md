# The routed core with the carry adder

Recorded 2026-12-31 for #59. This run replaces [the previous layout record](core-sram-layout-tied.md)
for the files published in `layout/out/`. The layout synthesis request now
includes `rtl/carry_add.v`, which the ALU, control and data-access logic instantiate.
With the previous request Yosys stopped at `alu.u_add` during elaboration.

## Inputs and synthesis

The run used the eight RTL files and `flow/core_sram.v` from `ab4db0c`.
The [source manifest](../../layout/out/synthesize.sources.sha256) identifies the
exact inputs. The wrapper ties `stall` low and `nvm_rdata` to 0xFF. The
peripherals, including port B and the timer, are outside this block.

| Input | Revision or setting |
|---|---|
| Tools | `klt 0.10.13.dev226+g65d6c66254ff`, KLayout 0.30.14, Yosys `0.67+post (b8e7da6f)`, OpenROAD `26Q3-1510-g6cb3f2b704` |
| PDK | open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`, 9-track `gf180mcu_fd_sc_mcu9t5v0` cells, `gf180mcuD` for the layout |
| Program SRAM | One `sram_256x32` at the [locked revision](../../layout/macro-views.lock.json) of `gf180-sram`, `dbb89b0477770e63eca0e235b73f08e3003eeca1` |
| Floorplan | 740 × 860 µm, with the program SRAM above the core logic |
| Constraints | 66.7 ns clock, mapping and repair at `ss_125C_3v00`, route seed 1, two threads |

[Synthesis](../../layout/out/synthesize.response.json) mapped 2,719 cells
covering 102,422 µm², compared with 2,692 cells and 100,616 µm² in the
previous layout. The SRAM was the only black box. The structural checks
found zero latches, combinational loops and multiply driven nets.

## Route and physical checks

The [GDS](../../layout/out/core_sram.gds) is 6,371,488 bytes, SHA-256
`c65621425acd2513736f3c0c9002c506928a16ca4de9888251a5f8ac6a4fbe77`.
The [route report](../../layout/out/place_and_route.response.json) covers
0.6364 mm² of die, including 0.4138 mm² of program SRAM. The route uses
278,810 µm of wire. The `gf180mcu_9t_6M` power grid has 1,251 tap cells,
576 end caps and 5,034 fillers.

| Route check | Result |
|---|---|
| Routing, legalization and unrouted nets | 0 violations, 0 illegal placements, 0 unrouted nets |
| Pin connectivity | 2,773 nets checked, 0 open nets |
| Antenna | 2 violating nets after the first route. Pass 1 inserted 2 diodes. Passes 2–4 and the final check each found 0 violating nets. |
| DRC violations, stock deck | 0 |
| Gate-level LVS | Signal comparison matched with 0 errors. Power connectivity matched across 9,623 instances. |
| Supply ERC | 0 findings. VDD and VSS each form one island, with both well and substrate ties checked. |

The [DRC report](../../layout/out/drc/core_sram.drc.report.json) covers 83 rules on
19 layers of the stock `gf180mcu` deck, with no waiver or rule filter. The
[LVS comparison](../../layout/out/lvs/core_sram.lvs.report.json) uses the routed
gate netlist and treats the SRAM as a pin-only black box. The
[ERC report](../../layout/out/erc/core_sram.erc-supply.report.json) grades the supplies.
OpenROAD checks the antenna rules during routing.

## Timing at 66.7 ns

[Post-route STA](../../layout/out/sta/core_sram.sta.report.json) used the extracted
SPEF, a propagated clock with 0.5 ns uncertainty, and 20 ns input and output
delays. The trace outputs are excluded from the output-delay constraints. The
SRAM views assume 200 fF per input and a 100 fF limit on each Q.

| DR-0001 corner (cells / SRAM) | Setup slack (ns) | Hold slack (ns) | Setup / hold violations |
|---|---:|---:|---:|
| ss, 125 °C, 3.00 / 2.97 V | +5.92 | +1.65 | 0 / 0 |
| ss, −40 °C, 3.00 / 2.97 V | +12.39 | +0.98 | 0 / 0 |
| tt, 25 °C, 3.30 / 3.30 V | +15.92 | +0.59 | 0 / 0 |
| ff, −40 °C, 3.60 / 3.63 V | +20.18 | +0.14 | 0 / 0 |
| ff, 125 °C, 3.60 / 3.63 V | +17.36 | +0.41 | 0 / 0 |

The worst setup path runs from `irq[3]` to `io_wmask_4` at every corner.
The minimum setup margin increased from +4.26 ns on the previous layout to
+5.92 ns here. The router's sweep assigns 20 ns output delays to the trace
ports as well. It still misses setup at ss, 125 °C, with −0.63 ns slack
compared with −2.70 ns on the previous layout.

## Gate simulation

`make -C verification gates` ran against the [as-built netlist](../../layout/out/route/core_sram.v),
SHA-256 `ccdf6b0fa706f61098673cf8c284ca36b4b2aacb538cfd2a76f21b800554f091`.
Of 200 checks, 193 passed and zero failed. Three flash post-increment loads
retain the open O10 cycle-count differences. S6–S9 account for the four
incomplete checks because this gate bench has no system controller.
The programs ran with zero delays and the harness's usual register initialization.
With `GATES_REGISTERS_UNKNOWN=1`, `blink` produced an unknown `trace_valid` at
clock 34 after reset and the run failed.
The negative control changed ALU cell `u_core/u_alu/_271_` from NAND to NOR
in a copy of the netlist. The suite caught the wrong register and SREG values.

## Reproduce the run

Put the listed Yosys and OpenROAD builds on `PATH` and install the locked
open_pdks revision. The OpenROAD binary used here came from the linux/amd64
`openroad/orfs` image at
`sha256:bb7f31697fb8466ab61852fc796376cc16d9df38f762ccb733218b8a5e55824b`.
The synthesis and route took 41 min 47 s. Collecting the artifacts and running
STA, DRC, LVS, supply ERC and the render took 6 min 51 s. Both commands exited
successfully. Run the commands below from the repository root with Python 3.12
and `uv`.

```sh
uv venv .venv --python 3.12
uv pip install --python .venv/bin/python "klayout-tools @ $(jq -r .klt_install layout/toolchain.json)" 'klayout==0.30.14' 'cocotb==2.0.1'
export PATH="$PWD/.venv/bin:$PATH"
python3 layout/toolchain_pin.py
python3 flow/par.py
python3 layout/checks.py all
scripts/check.sh lint
make -C verification gates gates-control
```
