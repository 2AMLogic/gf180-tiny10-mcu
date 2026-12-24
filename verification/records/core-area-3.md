# Mapped cell area of the core with the reads of the non-volatile bytes, and of the memory switch

Recorded 2026-12-24 (issue #32). **This record replaces the core figure and the "no latches"
of [`core-area-2.md`](core-area-2.md). That one stays as it was written**: it is of `rtl/` at
`607e337`. Since then three of the seven files of the core changed, in #33 and in #32. Its
figures for the port logic and the timer were not measured again.

| Item | Value |
|---|---|
| RTL | `rtl/` and `flow/gate_latch_latrnq.v` at `e1efbe04c86532126ba27693ee55f2b8b7529d9e`, on the branch of PR #68 |
| Top modules | `core` and `sram_port`, no parameters, each mapped alone |
| Cell library | `gf180mcu_fd_sc_mcu9t5v0`, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7` |
| Corner | `ss_125C_3v00` |
| Clock target | 125 ns |
| `klt` | `0.10.11.dev996+gb83f9a0a2bd5`, the commit [`layout/toolchain.json`](../../layout/toolchain.json) pins |
| Yosys | 0.67+post |

| Module | Cell area | Cells | Flip-flops | Latches inferred | Loops, nets with two drivers | Report |
|---|---|---|---|---|---|---|
| `core` | **99,780 µm²** | 2,617 | 464 | 0 | 0, 0 | [`core-area-3.json`](core-area-3.json) |
| `sram_port` | **3,469 µm²** | 128 | 9 | 0 | 0, 0 | [`core-area-3-sram-port.json`](core-area-3-sram-port.json) |

`sram_port` also has **two latch cells, `gf180mcu_fd_sc_mcu9t5v0__latrnq_1`**, one per gate
of the handover. They are instances, from [`flow/gate_latch_latrnq.v`](../../flow/gate_latch_latrnq.v),
which stands in for [`rtl/gate_latch.v`](../../rtl/gate_latch.v) at synthesis. So they are
not counted as inferred latches. Mapped from the behavioural `rtl/gate_latch.v` instead, the
two stay as `$_DLATCH_NP0_`, which is no cell of the library: measured with the pinned `klt`.
Its `latch_map` takes plain latches only
([klayout-tools#11072](https://github.com/2AMLogic/klayout-tools/issues/11072)).

## The switch with the library cells, at zero delay

`tests/switch/` was also run once on `rtl/sram_port.v`, `flow/gate_latch_latrnq.v` and the
Verilog models of the PDK (`-DFUNCTIONAL`, a `1ns/1ps` timescale), with cocotb 2.0.1: all 14
tests passed. **One step was left out of that run**: the power-up case cannot fill the state
of a latch cell with ones, so the two lines that do it for the two gates were removed. That
power-on reset clears a gate that woke up open is therefore shown on the behavioural latch
only. This is RTL with two library cells, not a netlist of the whole switch, and it says
nothing about timing.

## How to repeat it

```
python3 flow/core_area.py
klt synthesize flow/request-synth.json --check verification/records/core-area-3.json --rerun
klt synthesize flow/request-synth-sram-port.json --check verification/records/core-area-3-sram-port.json --rerun
```

Both `--check` runs printed `status: match` when this was recorded.

## The files

```
caff7a3c4eea61deffe7d8d2160a2f32f3262598330ac858f3f7bcea376d09dd  rtl/alu.v
bdc9f1637148bb54b2f35d3d396c299913b859c953821985420995cb8c968784  rtl/control.v
4d262a6916a83f5c83c94df2d1fd9e0d675bf0227f9a31ac7949129ea86ab7c2  rtl/core.v
ff4e3436fb07559e271374987cf39b7e2fd56dce38f4501ad22c4f6af5b0acce  rtl/core_fetch.v
720153d52bf0f96622c9433a4916a8384aa3ff3c2a2d991bcc51b3d49e41ba95  rtl/data_access.v
e5493d03ca5e6e76c5154ae0340832ebb6cce753258b2e29cfc5e7c752171dab  rtl/data_ram.v
ddc3743b75cc3df9194cb51d398c4a3b0bf3c907c6146d8d70491a25f139b0ac  rtl/regfile.v
4516e1bf714558032d7e4ad96748aa9f46d0527ccbac29c40e65c9e2e24d911e  rtl/sram_port.v
b10d1696775b29b3eab82a49e3bb96601e86b1c97b682ba623c2c677c80c2dac  rtl/gate_latch.v
af1fdabbe65d5ee298c896c215fff367c2e0d2dd89bf5a621577ac30dbc9c7e8  flow/gate_latch_latrnq.v
```

## What the numbers do not cover

- The programming port (`tpi.v`, `tpi_phy.v`, `nvm_regs.v`) and the blocks of #33 were not
  mapped.
- There is no static timing, layout or clock tree. The switch's clocks and latches have no
  constraints yet ([DR-0007](../../spec/decision-records/DR-0007-programming-port.md),
  timing constraints).
