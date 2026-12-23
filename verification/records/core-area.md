# Mapped cell area of the CPU core

Recorded 2026-12-23. This is an estimate before layout. Results here are not edited: a later
record replaces this one and says why.

**The core maps to 97,277 µm² (0.097 mm²) of standard cells, with no latches.**

| Item | Value |
|---|---|
| RTL | `rtl/` at `8b5da4487b4ce1d5e7becccb516c0a7376f4470e`, all seven files, unchanged since |
| Top module | `core`, no parameters |
| Cell library | `gf180mcu_fd_sc_mcu9t5v0`, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7` |
| Corner | `ss_125C_3v00` |
| Clock target | 125 ns |
| `klt` | `0.10.11.dev670+ge2af956e0845` |
| Yosys | 0.67+post |
| Latches | 0 |
| Combinational loops, nets with two drivers | 0, 0 |
| Cells | 2,521, of which 455 are flip-flops |

| Part | Cell area | How it is built |
|---|---|---|
| Data RAM, 32 × 8 | 38,210 µm² | 256 flip-flops and their multiplexers |
| Registers R16 to R31, 16 × 8 | 25,571 µm² | 128 flip-flops and their multiplexers |
| Everything else in the core | 33,496 µm² | logic and 71 flip-flops |
| **Whole core** | **97,277 µm²** | |
| Program store, 1 KB | not included | outside `core`, which has only the port for it. In simulation it is `verification/models/prog_sram.v` |

No module is a black box, so nothing inside the core is left out of the total.

## How to repeat it

```
python3 flow/core_area.py
```

It runs `klt synthesize` on `flow/request-synth.json` and prints these numbers.
[`core-area.json`](core-area.json) is the report that `klt` wrote. It has the hashes of the RTL
and of the cell library. This compares a new run with it:

```
klt synthesize flow/request-synth.json --check verification/records/core-area.json --rerun
```

The compiled programs run on the same files: `scripts/check.sh compat-core`. That run passes
192 of its 196 checks. Three are open differences and one is incomplete, as
[`verification/README.md`](../README.md#the-programs-on-the-core) explains.

## What the number does not cover

- **Other blocks.** The timer, watchdog, port logic, programming interface and analog blocks are
  not built.
- **Layout.** There is no clock tree, wiring, filler or free space between cells.
- **Timing.** The clock target only steers the mapping. Nothing here shows that the core runs at
  8 MHz.
- **The order of declarations.** The mapper's result depends on the order of the `reg` lines in
  the source. Eight random orders within each module, made with a one-off script, gave 97,144 to
  97,807 µm² and 2,511 to 2,554 cells. So a difference of less than about 1 % means nothing.
  `klt` can measure this only for the top module, which has one such line
  ([klayout-tools#10756](https://github.com/2AMLogic/klayout-tools/issues/10756)).

The areas of the parts come from Yosys's statistics, because the `klt` report has only the total
([klayout-tools#10755](https://github.com/2AMLogic/klayout-tools/issues/10755)).

## For the floorplan

Issue [#1](https://github.com/2AMLogic/gf180-tiny10-mcu/issues/1) sets the AREA row. Its proposal,
[DR-0005](https://github.com/2AMLogic/gf180-tiny10-mcu/blob/c34311030f38edc10617a0d3da83b6c915faa357/spec/decision-records/DR-0005-supply-area-sources.md),
is not ratified. It allows 0.250 mm² for all digital logic, the data memory and the registers, and
counts the program SRAM apart, at 0.414 mm². The core takes 0.097 mm² of the 0.250, which leaves
0.153 mm² for the digital logic that is not built yet.
