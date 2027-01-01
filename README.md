# gf180-tiny10-mcu

An ATtiny10-compatible microcontroller on the [gf180mcu](https://github.com/google/gf180mcu-pdk) open PDK,
designed by AI agents driving
[klayout-tools](https://github.com/2AMLogic/klayout-tools) and the open-source
flow — cocotb + Icarus and Yosys/OpenROAD on the digital side, xschem + ngspice
on the analog side.

It is an original 8-bit microcontroller small enough for a 6-pin package: four
I/O pins, a 16-bit timer, a small ADC and 1 KB of program memory. The goal is to
run programs compiled for Microchip's ATtiny10 without changing them.

**Compatible, not copied.** The design is written from public documentation,
chiefly the [ATtiny4/5/9/10 data sheet (DS40002060A)](https://ww1.microchip.com/downloads/en/DeviceDoc/ATtiny4-5-9-10-Data-Sheet-DS40002060A.pdf).
It uses no Microchip source code, netlist, layout or die image. This project is
not affiliated with or endorsed by Microchip. ATtiny10, AVR and tinyAVR are
Microchip's names, used here only to say what the chip aims to be compatible
with.

## Status

```
Area (measured, post-layout): 0.636 mm²
Design stage: layout-DRC-LVS-clean
```

<!-- The two fields above are correct as they stand for a repo where nothing is
     built yet, so there is nothing to fill in here — only to keep current. They
     are a fixed-location summary a chip-level integrator reads without parsing
     the prose below, so the keys, their spelling, and their order do not change.

     Area (measured, post-layout): the as-built area of a DRC-clean,
     LVS-matched layout, as a number with units (e.g. 1.059 mm²), taken from
     this repo's own committed measurement. Never a target, a plan, or an
     estimate — the ratified bound is the AREA row of the target-specification
     table below. Until a layout exists, the literal "not yet measured".

     Design stage: exactly one token, from this ladder, in order —
     spec | schematic-sim | layout-DRC-LVS-clean | extracted-verified | silicon
     — describing what this repo has produced and recorded evidence for, never
     what it is aiming at. One token; not a range, not a hedge, not prose. -->

**Early digital design.** The CPU core is written in [`rtl/`](rtl/) and runs the
[compatibility programs](verification/README.md) in logic simulation. Its mapped
cell area, with that of the port logic and the timer, is
[estimated before layout](verification/records/core-area-2.md).
Nothing has been taped out, and nothing has been measured on silicon.

**The first layout exists**: the core beside the program SRAM, placed and routed
through the open flow ([`layout/`](layout/README.md)). It takes 0.636 mm², of which
0.414 mm² is the SRAM. Extracted timing meets 66.7 ns at all five corner pairs of DR-0001
with the functional I/O constrained. The router's sweep also constrains the trace outputs
and misses setup by 0.63 ns at the slowest corner. [Timing record](verification/records/core-sram-layout-carry-add.md#timing-at-667-ns).

The layout is clean on the stock DRC deck with no waiver. LVS matches its netlist, each
supply forms one island, and no net violates the antenna rule. The status line above
counts the core and the program SRAM, with no pads, analog blocks or OTP.

[![The first layout: the program SRAM above, the core's standard cells below](layout/out/render/overview.png)](layout/out/core_sram.gds)

The program SRAM is the block above; below it are the core's standard cells, its clock tree
and its wiring, on a power grid of Metal1 rails and Metal4 and Metal5 straps. The GDS is
[`layout/out/core_sram.gds`](layout/out/core_sram.gds).

**What the first version is for:** development, teaching, and boards with a host
processor. The program is lost at power-off, so something on the board has to
load it each time.

Known gaps, stated up front:

- **No flash.** gf180mcu has none, so this part cannot be reprogrammed in place
  the way an ATtiny10 can. Programs load into SRAM over the pins. A plan to add
  one-time-programmable (OTP) memory for standalone use is proposed and not
  built; see the next item.
- **The OTP is planned, not built.** 1 KB of antifuse OTP from
  [gf180-antifuse](https://github.com/2AMLogic/gf180-antifuse), programmed by an
  on-chip pump from [gf180-charge-pump](https://github.com/2AMLogic/gf180-charge-pump)
  and copied to SRAM at start-up, is proposed with six check bits per word
  ([DR-0004](spec/decision-records/DR-0004-program-storage.md)). Its pulse plan
  waits for breakdown data from silicon. As laid out, the array and the pump
  take the die from 1.9 to 4.6 mm² (estimate), over the area bound and as
  large as the whole SOT-23-6 body ([DR-0005](spec/decision-records/DR-0005-supply-area-sources.md)).
  A blank or failed OTP leaves the SRAM path as it is, unless both cells of its
  valid flag break down unasked.
- **Narrower supply.** The ATtiny10 runs from 1.8 V to 5.5 V. The first version
  here targets 3.0 V to 3.6 V, the range its oscillator block is specified for.
  [DR-0005](spec/decision-records/DR-0005-supply-area-sources.md) says what would
  have to change to widen it.
- **Lower rated temperature, and no ESD rating yet.** Both are in the list of
  [known differences](spec/target-spec.md#6-known-differences-from-the-attiny10).
- **Not planned:** the 12 V reset-pin programming mode, capacitive-touch
  library support, and matching the ATtiny10's current consumption.

## Built agent-native

Every specification, decision record, testbench, and line of documentation in
this repo is produced by AI agents working from a ratified spec and an
append-only evidence trail — not human-authored work that agents merely
assisted with. Verification is the product: every claim traces to a recorded
result. Where the agents hit friction with the open-source tooling — most often
[klayout-tools](https://github.com/2AMLogic/klayout-tools) — that friction gets
filed as a public issue against the tool itself, so the fix benefits everyone
using gf180mcu, not just this repo.

## Target specification

PR #11, which carries the partial ratification, is merged. Rows marked *open* and
the whole Stretch column are **not ratified**; the status line of
[`spec/target-spec.md`](spec/target-spec.md) lists exactly what is.

This is a summary. The full spec, with how each row is checked, the open rows
and every known difference from the ATtiny10, is
[`spec/target-spec.md`](spec/target-spec.md). If the two disagree, that file wins.

| Parameter | Target | Stretch (not ratified) |
|---|---|---|
| Instruction set | the instructions in the ATtiny10 data sheet's summary table, on 16 registers, with its cycle counts. *Open:* the timing of six instructions, and whether `BREAK` exists, because Microchip's documents disagree | |
| Software compatibility | unmodified binaries built by `avr-gcc -mmcu=attiny10` pass a fixed [conformance set](spec/conformance-set.md). Code that depends on real time needs a calibrated clock | |
| Program memory | 1 KB, readable by programs from data address 0x4000 | |
| Program storage | load into SRAM over the programming pins at each power-up. Every board needs a loader, so this suits development, teaching and boards with a host processor. *Planned, not ratified and not built (O9):* 1 KB of on-chip antifuse OTP with an on-chip pump and six check bits per word, copied to SRAM at boot. As sized it is over the area bound and as large as the whole SOT-23-6 body | |
| Data memory | 32 bytes | |
| System clock | *open:* 8 MHz at 3.0–3.6 V, −40 to 125 °C. The logic must close timing at 15 MHz, to cover an uncalibrated clock; an estimate on the core misses this at 125 °C | 12 MHz |
| Main clock accuracy | *open:* after calibration, ± 3% at 27 °C and ± 11% from −40 to 85 °C; without it, 4 to 14 MHz and no accuracy specification | |
| Watchdog clock | *open:* 75 to 225 kHz, nominal 128 kHz | |
| Timer | one 16-bit timer with input capture and two PWM outputs | |
| ADC | 8-bit, 4 channels, 9.6 kSPS at 8 MHz. 15 kSPS needs a 6.4 MHz external clock, which uses one ADC pin and leaves 3 channels. *Open:* supply as reference, ± 2 LSB total error | |
| Comparator | *open:* offset at most 15 mV, sampled on every I/O clock | |
| Other peripherals | watchdog, power-on reset, supply monitor. *Open:* reset thresholds, and one useful monitor level near 2.8 V | |
| Sleep | idle, ADC noise reduction, standby and power-down behave as documented. *Open:* waking by the watchdog or supply monitor, up to 10 µs more to wake, and turning the main oscillator off | |
| Pins | 6: four I/O, supply and ground, in the ATtiny10 SOT-23 order | |
| Programming | the documented programming interface on the same pins as the ATtiny10, at 3.3 V. The user supplies a 3.3 V programmer; its software needs a device entry for our signature, which this repo will supply. Standard 5 V programmers may damage the part. *Open:* loading while the system clock runs, and the signature's value | |
| Supply | 3.0 to 3.6 V | 5 V ± 10% |
| Rated temperature | −40 to 85 °C; logic and SRAM also simulated to 125 °C | 125 °C for every row |
| AREA | *open:* at most 2.0 mm² including pads (estimate 1.9) | 1.5 mm² |

## Blocks to reuse

Each is taken by a pinned reference, not redesigned here. The commits read are
in [DR-0005](spec/decision-records/DR-0005-supply-area-sources.md).

| Need | Sibling | Fit |
|---|---|---|
| Program SRAM | [gf180-sram](https://github.com/2AMLogic/gf180-sram) | 256 × 32 bits, exactly 1 KB, 0.414 mm² |
| Main clock | [gf180-rcosc](https://github.com/2AMLogic/gf180-rcosc) | 48 MHz, divides by 6 to 8 MHz. It does not yet meet its own accuracy targets, and it has no enable input for power-down |
| Watchdog clock | none | new design; no sibling makes a low-power 128 kHz clock |
| ADC | [gf180-sar-adc](https://github.com/2AMLogic/gf180-sar-adc) | 10-bit; 8 are used. It expects external capacitors that a 6-pin part cannot have |
| Comparator | [gf180-comparator](https://github.com/2AMLogic/gf180-comparator) | clocked; used as a sampled comparator. Known only at one input voltage |
| Power-on reset | [gf180-temp-por](https://github.com/2AMLogic/gf180-temp-por) | thresholds fit. We need a version without the temperature sensor. The second threshold needs a design of its own |
| Pads and ESD | [gf180-io-ring](https://github.com/2AMLogic/gf180-io-ring) | 5 V, with a 3.3 V fallback. It has no pad that is both analog and digital |
| OTP (planned, O9) | [gf180-antifuse](https://github.com/2AMLogic/gf180-antifuse) | 1,024 bits in a test array today; 11,264 needed with check bits. Its breakdown voltage is modelled, not measured, and it has open DRC findings |
| Programming voltage (planned, O9) | [gf180-charge-pump](https://github.com/2AMLogic/gf180-charge-pump) | its pump on 10 V devices holds 8.09 to 8.75 V over nine corners in 24 µs simulations, which the model says programs the cell with long pulses. It fails its body-junction screen and takes 0.86 mm² |
| CPU core | none | written here; see [DR-0003](spec/decision-records/DR-0003-cpu-core.md) |

A change to this spec goes through review. A separate EE reviewer and a
separate market reviewer, neither the author of the PR or of the design, read centrally pinned
instructions and record their reviews against the PR's current head; the
operator then ratifies, and the `2am/ratification` status turns green. The
review instructions are not stored in this repo, and a new push to the PR
starts the reviews over.

## Repo layout

```
design/        schematics (xschem)
flow/          synthesis + place-and-route (Yosys, OpenROAD)
layout/        the first layout (core and program SRAM): the pinned klt, its checks, and the published GDS in layout/out/
measurements/  silicon characterization (empty until tape-out)
rtl/           Verilog sources
scripts/       environment setup, checks and reference-simulator fetch
sim/           analog testbenches + PVT corner results
spec/          ratified spec + decision records
verification/  cocotb testbenches + the compatibility harness (programs built with avr-gcc, run on a reference simulator)
WORK_PLAN.md   snapshot of the issue and pull request queues
WORK_LOG.md    merged pull requests and closed issues
```

## License

Apache License 2.0 — see [LICENSE](LICENSE).
