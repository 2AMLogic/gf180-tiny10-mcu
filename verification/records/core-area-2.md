# Mapped cell area of the core, the port logic and the timer

Recorded 2026-12-24 (issue #43). **This record replaces [`core-area.md`](core-area.md). That
one stays as it was written.** It was measured when `rtl/` held seven files, all of them the
core, and two of its sentences were about the whole of `rtl/`: "all seven files, unchanged
since" and "the timer, watchdog, port logic, programming interface and analog blocks are not
built". Since then `rtl/port_b.v` (#40) and `rtl/timer.v` (#49) were added.

**The core still maps to 97,277 µm² (0.097 mm²) of standard cells, with no latches: the
same netlist as in the first record.** The port logic maps to 6,667 µm² and the timer to
38,619 µm², each measured alone. **Neither is in the core's total.**

| Item | Value |
|---|---|
| RTL | `rtl/` at `607e337823a131dfb66add57b5b4c9c4716b984d` on `main`, nine files: [the seven of the first record, unchanged, and two more](#the-files) |
| Top modules | `core`, `port_b` and `timer`, no parameters, each mapped alone |
| Cell library | `gf180mcu_fd_sc_mcu9t5v0`, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7` |
| Corner | `ss_125C_3v00` |
| Clock target | 125 ns |
| `klt` | `0.10.11.dev996+gb83f9a0a2bd5`, the commit [`layout/toolchain.json`](../../layout/toolchain.json) pins |
| Yosys | 0.67+post |

| Module | Cell area | Cells | Flip-flops | Latches | Loops, nets with two drivers | Report |
|---|---|---|---|---|---|---|
| `core` | **97,277 µm²** | 2,521 | 455 | 0 | 0, 0 | [`core-area-2.json`](core-area-2.json) |
| `port_b` | **6,667 µm²** | 197 | 39 | 0 | 0, 0 | [`core-area-2-port-b.json`](core-area-2-port-b.json) |
| `timer` | **38,619 µm²** | 1,344 | 157 | 0 | 0, 0 | [`core-area-2-timer.json`](core-area-2-timer.json) |

No module is a black box in any of the three, so nothing inside a top is left out of its
total. Of the 39 flip-flops of the port logic, 16 reset without a clock and 4 are clocked on
the falling edge, as [`rtl/port_b.v`](../../rtl/port_b.v) writes them. The timer has 2 on the
falling edge and none that resets without a clock.

## Why the core's total has not moved

`core` instantiates `core_fetch`, `regfile`, `alu`, `data_access` and `control`, and
`data_access` instantiates `data_ram`. It does not instantiate `port_b` or `timer`, and
nothing does: the two are tops of their own until a module ties the core to its peripherals.

The seven files of the core are unchanged since `8b5da44`, the commit of the first record,
and the pinned `klt` maps them to the same netlist. [`core-area-2.json`](core-area-2.json)
has the first record's `netlist_sha256`, `fc518dec…`, its source hash and every count by cell
type. The first record's `klt` was built from `e2af956e`; the pin, set with #29, is
`b83f9a0a`.

So the parts of the core are the first record's:

| Part | Cell area | How it is built |
|---|---|---|
| Data RAM, 32 × 8 | 38,210 µm² | 256 flip-flops and their multiplexers |
| Registers R16 to R31, 16 × 8 | 25,571 µm² | 128 flip-flops and their multiplexers |
| Everything else in the core | 33,496 µm² | logic and 71 flip-flops |
| **Whole core** | **97,277 µm²** | |
| Program store, 1 KB | not included | outside `core`, which has only the port for it. In simulation it is `verification/models/prog_sram.v` |

## What naming an unused file does

Since #40, `flow/request-synth.json` also named `rtl/port_b.v`, and since #49 `rtl/timer.v`,
because `flow/core_area.py` asked for exactly the files of `rtl/`. Yosys removes a module that
nothing under the top instantiates before it maps anything, so neither added a cell to the
core's total. But the total moved. Measured once for this record, on the same files, library,
corner and `klt`, with `flow/request-synth.json` as it was at `607e337`:

| The request names | Cell area | Cells | Netlist |
|---|---|---|---|
| the seven files of the core | 97,277 µm² | 2,521 | the first record's |
| those, `port_b.v` and `timer.v` | 98,107 µm² | 2,571 | another |

That is 830 µm² more, 0.85 %, all of it in `alu`, `control` and `data_access`. Yosys alone
gives both netlists on the script `klt` wrote, so `klt` passes on what Yosys does. The
first record found that the mapper's result depends on the order of the `reg` lines, and that
a difference of less than about 1 % means nothing. So the number was not in question. But
this is noise made by files that are not in the design, and nothing in the report said that
a named file went unused
([klayout-tools#10945](https://github.com/2AMLogic/klayout-tools/issues/10945)).
`python3 flow/core_area.py` at `607e337` prints the second row.

## What the request names from here

**`flow/request-synth.json` names the files of `rtl/` that `core` uses, and only those.**
This settles the question #43 left open:

- A file that nothing under the top uses adds no cell, and it moves the number.
- Under the old rule, every new file of `rtl/` forced an edit of the request and gave the
  core a new number, although the core had not changed. That is how the first record went
  stale.
- A peripheral is measured by its own request, on the same library, corner and clock target
  as the core: `request-synth-port-b.json` and `request-synth-timer.json`.

`flow/core_area.py` now fails if the request names a file that nothing under `core` uses, or
one outside `rtl/`, and prints a NOTE for every file of `rtl/` that is not under `core`. The
statistics of Yosys say which files those are: they list the modules under the top, and a
file is used when it declares one of them.

## How to repeat it

With the pinned `klt`, `yosys` and an installed gf180mcu PDK:

```
python3 flow/core_area.py
klt synthesize flow/request-synth.json --check verification/records/core-area-2.json --rerun
klt synthesize flow/request-synth-port-b.json --check verification/records/core-area-2-port-b.json --rerun
klt synthesize flow/request-synth-timer.json --check verification/records/core-area-2-timer.json --rerun
```

The first line maps the core and prints its numbers. Each `--check` maps its module again
and compares the new report with the committed one. It prints `status: match` and ends with
0 when nothing moved, and `status: drifted` with 3 otherwise. Each took about 10 seconds
here, on a loaded host.

The committed reports are the ones `klt` wrote. Each has the hash of its RTL and of the cell
library. A module without a report to check against is mapped with
`klt synthesize <request> --format json`. That writes to `flow/build/<module>/`, which must
not exist: `klt` refuses a directory with old output.

The compiled programs run on these files: the instruction chunks on the seven of the core
alone, and the C programs on them with `port_b.v` and `timer.v`.
[`verification/README.md`](../README.md#the-programs-on-the-core) says what passes.

The port logic was mapped five times for this record. The first run ended with status 1
before it wrote anything, and its message was not kept. The other four wrote byte-identical
reports; the committed one is the last of them.

## The files

`sha256sum rtl/*.v` at `607e337`:

```
caff7a3c4eea61deffe7d8d2160a2f32f3262598330ac858f3f7bcea376d09dd  rtl/alu.v
e814ef82298a38770112dc93d51782f244e6ad50a56ec7799bb1319d2fa057b8  rtl/control.v
0d17bda30c439cde8ddfbba4ce7717ba85abdfce11e70f11fa8368e1cf44d1bf  rtl/core.v
18b33e7a74c3f16fe9b211329472c6a6019897bcad4df857c76813e36a5026b2  rtl/core_fetch.v
556488a5116cb69643eb3ad5bac92cec4b0af38d259491025345f2acdb5922ad  rtl/data_access.v
e5493d03ca5e6e76c5154ae0340832ebb6cce753258b2e29cfc5e7c752171dab  rtl/data_ram.v
5203061ab1c656d23f0569a0c01cf860c521d01c23edc16acc069b7207f55036  rtl/port_b.v
ddc3743b75cc3df9194cb51d398c4a3b0bf3c907c6146d8d70491a25f139b0ac  rtl/regfile.v
846b98148c29a990e293d2ab70ab27ce84c23657f4e5c6c3a193053b1d0edf5a  rtl/timer.v
```

| File | What it is | Under |
|---|---|---|
| `core.v` | The CPU core and the status register | `core` |
| `alu.v` | The register, ALU and status-bit instructions | `core` |
| `data_access.v` | The load, store, stack and I/O instructions, and the stack pointer | `core` |
| `control.v` | The jump, branch, skip, call and return instructions, and interrupt entry | `core` |
| `data_ram.v` | The 32 bytes of data memory | `core` |
| `regfile.v` | The registers R16 to R31 | `core` |
| `core_fetch.v` | Instruction fetch and byte reads of the program image | `core` |
| `port_b.v` | Port B, with INT0 and the pin change interrupt | `port_b` |
| `timer.v` | The 16-bit timer, with input capture and two compare outputs | `timer` |

## What the numbers do not cover

- **Blocks not yet built.** `rtl/` at `607e337` holds the core, port B with INT0 and the pin
  change interrupt, and the 16-bit timer. No other digital block is in it. Not built: clock
  control, reset, the sleep modes and the watchdog (#33); the programming port that loads the
  program SRAM, with the lock, configuration, calibration and signature bytes (#32); the
  control logic of the ADC and the comparator, and the digital input disable of the pins
  (#34); the other alternate functions of the pins (#32, #33); and the interrupts that the CPU
  ignores after a write to CCP. `SLEEP` and `WDR` take their clock and change nothing. No
  module ties the core to its peripherals yet. The OTP is a stretch goal (#23). The analog
  blocks, the pads and the program SRAM are sibling blocks, and are not in `rtl/`.
- **Later changes to `rtl/`.** This record is of `607e337`. PR #38 (#24) was open when it was
  written. It edits three files of the core and adds `carry_add.v`. When it merges, this
  record still describes `607e337`, not the new `main`.
- **The three numbers do not add up to a design.** Each module was mapped alone. Mapped
  together, each may move, as the core moved when two unused files were named.
- **Layout.** There is no clock tree, wiring, filler or free space between cells.
  [`core-sram-layout-antenna.md`](core-sram-layout-antenna.md) has the core as it was placed
  and routed.
- **Timing.** The clock target only steers the mapping. Nothing here shows that any of the
  three runs at 8 MHz. The 27.7 ns that DR-0001 takes from `core-area.json` is in
  [`core-area-2.json`](core-area-2.json) too: the netlist is the same.
- **The order of declarations.** The first record's measurement stands for the core. The port
  logic and the timer have one mapping each, as written: their order sensitivity was not
  measured.
- **Why the port logic differs from PR #40's figure.** PR #40 quoted 6,618 µm² and 193 cells
  for `port_b`. `rtl/port_b.v` has changed since, in #52 and #49, and so has `klt`. This
  record does not say which of the two moved the number.

## For the floorplan

Issue #1 sets the AREA row.
[DR-0005 at `607e337`](https://github.com/2AMLogic/gf180-tiny10-mcu/blob/607e337823a131dfb66add57b5b4c9c4716b984d/spec/decision-records/DR-0005-supply-area-sources.md)
is partially ratified: its supply row is, its floorplan is not. It allows 0.250 mm² for all
digital logic, the data memory and the registers, and counts the program SRAM apart, at
0.414 mm². The core, the port logic and the timer add up to 0.143 mm² of the 0.250, each
mapped alone. That leaves 0.107 mm² for the digital logic that is not built yet.
