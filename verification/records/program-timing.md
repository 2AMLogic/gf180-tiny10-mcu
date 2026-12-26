# Pre-layout static timing of the programming logic and the handover

Recorded 2026-12-25 (issue #32). The full result is
[`program-timing.json`](program-timing.json). This is the first static timing of
[DR-0007](../../spec/decision-records/DR-0007-programming-port.md) (proposed). It does not
ratify that record or close O14.

**Outcome.** Setup, recovery and the pin figures pass where they are timed. **Hold at the
memory's inputs is missed**, and so is hold on the two arm flip-flops at one corner.
Everything that rests on the memory's own bounds is **unshown**
([gf180-sram#1006](https://github.com/2AMLogic/gf180-sram/issues/1006) is open).

## What was run

| Item | Value |
|---|---|
| Netlist | [`flow/program_top.v`](../../flow/program_top.v) and `flow/sta_program.py` at `49737e741e4f5ebd291209900ed9996b44ab307e`, on the branch of this record's PR: `tpi`, `sram_port` with two `latrnq_1`, `port_b`, `core`, one `sram_256x32`; 3,981 cells. The JSON has each source's hash |
| Cells | `gf180mcu_fd_sc_mcu9t5v0`, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`; mapped at `ss_125C_3v00` |
| Memory views | gf180-sram `dbb89b0477770e63eca0e235b73f08e3003eeca1`, with the assumed loads of `layout/fetch-sram-views.sh` |
| Tools | `klt` 0.10.12.dev16+g9ff9a5764e1a, Yosys 0.67+post, OpenROAD 26Q3-1510-g6cb3f2b704. This `klt` is not the one `layout/toolchain.json` pins |
| Corners | The five pairs of DR-0001, each with TPICLK 200 ns high and 300 ns high |
| Clocks | TPICLK 500 ns; system clock 66.7 ns with equal halves (the 15 MHz of row T1); 0.5 ns uncertainty on both |
| Pin | Input changes up to 450 ns and no sooner than 100 ns after a rising edge (50 ns setup, 100 ns hold). Reply due 200 ns after a falling edge. 0.2 pF assumed on the output, no pad |

To repeat: `layout/fetch-sram-views.sh`, then
`python3 flow/sta_program.py --check verification/records/program-timing.json`. It was run
twice from an empty `flow/build/` and matched.

**Later change to the sources (PR #38).** The figures here are those of the RTL at
`49737e74`. `rtl/` has changed since and the request now also names `rtl/carry_add.v`, so
the command above no longer matches: a trial run with the changed sources ended with status 3,
drifted in `cells` (3,981 to 4,029) and `runs`. To repeat the recorded figures, run it at
`488fa2517f6c534d9a3eae4a56aea81ed77d7e90`. That is the commit that added this record and its
JSON, directly after `49737e74`, which lacks the JSON; only documentation and the record
differ between the two, so `49737e74` remains the measured source revision. This record was
not re-measured.

**Pre-layout means:** no wire load, ideal clock nets with no tree, and no fanout buffers on
reset nets. `session` leaves one gate for more than a hundred loads: 50 ns of slew at
ss, 125 °C, beyond the library's 13.2 ns limit (about 60 pins are over a limit at every
corner). Delays through it are extrapolated and are not those of a built part.
`klt synthesize`'s buffer repair could not prove its netlist equivalent for this design
([klayout-tools#11118](https://github.com/2AMLogic/klayout-tools/issues/11118)).

## Results

Slack in ns, the worst of the two TPICLK shapes. A "delay" row is a data path delay with no
requirement to hold it against. Columns are the corners in this order:
**A** ss −40 °C, **B** ss 125 °C, **C** tt 25 °C, **D** ff −40 °C, **E** ff 125 °C. The names
in the first column are those of the JSON.

### Constraint 2, the pin

| Path | A | B | C | D | E |
|---|---|---|---|---|---|
| `c2.pin_to_port.max` (setup) | 45.13 | 42.97 | 46.26 | 47.63 | 46.71 |
| `c2.pin_to_port.min` (hold) | 99.60 | 99.66 | 99.57 | 99.54 | 99.55 |
| `c2.reply` (valid 200 ns after the falling edge) | 194.00 | 191.50 | 195.20 | 196.90 | 195.70 |

The reply figure is the logic's share only: the pad is not in it.

### Constraint 8, both edges of TPICLK

| Path | A | B | C | D | E |
|---|---|---|---|---|---|
| `tx_state`, `tx_shift` to `data_out`, `data_oe`, `prev_bit` | 193.70 | 191.30 | 195.30 | 197.00 | 196.00 |
| `data_oe` to `collision`, `tx_state`, `tx_bit` | 193.50 | 190.50 | 195.10 | 197.00 | 195.80 |
| Any rising-edge to falling-edge flip-flop, hold | 200.90 | 201.50 | 200.50 | 200.10 | 200.30 |
| Any falling-edge to rising-edge flip-flop, hold | 201.30 | 202.10 | 200.80 | 200.20 | 200.60 |
| `ld_arm` through the latch, enable settled before TPICLK rises | 197.54 | 196.62 | 198.04 | 198.61 | 198.20 |
| `sys_arm` through the latch, enable settled before the system clock rises | 30.99 | 30.13 | 31.50 | 32.08 | 31.71 |
| Latch output through the selects to the memory's inputs, setup: **unshown** | 194.60 | 192.40 | 195.90 | 197.40 | 196.40 |

The tool infers no clock gating check on the gate that forms the memory clock (an
AND-OR-invert cell). The two "enable settled" rows are computed by the script instead: the
path to the latch's `D` plus the latch's `D` to `Q`, against the low time of the clock.

### Constraint 4, the two latches

Minimum high pulse on `E`, against the worst figure the library states for it (the tool
itself checks the smaller one, for `D` high):

| Gate | A | B | C | D | E |
|---|---|---|---|---|---|
| System clock: required / slack | 0.866 / 32.49 | 1.246 / 32.09 | 0.617 / 32.73 | 0.347 / 33.00 | 0.509 / 32.85 |
| TPICLK: required / slack | 0.866 / 199.14 | 1.246 / 198.74 | 0.617 / 199.38 | 0.347 / 199.65 | 0.509 / 199.50 |

**Not checked, on both gates:**

| Arc | Why |
|---|---|
| Minimum low pulse on `RN` (0.731 ns at B) | The tool checks pulse widths on clock pins only. `RN` is a data net. The force lasts as long as `session` and `late` (system gate) or the low `session` (TPICLK gate) do, so a very short pulse on RESET is the case to worry about |
| Recovery of `RN` against `E` | `RN` is released by the other domain (`late` or `session`; `quiet` or `session`) or by `por_n`. No fixed phase relates them to the latch's clock, so a slack would mean nothing |
| Removal of `RN` against `E` | The same |

The argument that no release changes `Q`, because `D` is low when `shut` is released, stays
an argument from the source. The forced close itself is not timed against `E` by the
library. Delays from its source to `RN`, at B: 1.07 ns from `late`, 1.99 ns from `quiet`,
0.61 and 1.32 ns from `por_n`.

### Constraint 5, `run_n`

| Term | Result | A | B | C | D | E |
|---|---|---|---|---|---|---|
| `quiet[2]` to port B's asynchronous resets | recovery | 59.10 | 55.90 | 60.87 | 63.01 | 61.62 |
| | removal | 3.44 | 5.14 | 2.42 | 1.26 | 1.97 |
| `quiet[2]` to the flip-flops that sample `run_n` | setup | 56.92 | 52.66 | 59.30 | 62.10 | 60.27 |
| | hold | 3.44 | 5.14 | 2.42 | 1.26 | 1.97 |
| `session` from the RESET pin | delay; asynchronous, it asserts `run_n` | 31.88 | 48.81 | 25.49 | 15.40 | 23.79 |
| `session` from `nvmen`, `busy`, `erase_tail` | delay; excepted, masked by `quiet` | 31.97 | 48.91 | 25.40 | 15.31 | 23.56 |
| `ld_loaded` | delay; excepted, set only while `session` holds `run_n` low | 7.26 | 10.55 | 5.41 | 3.24 | 4.67 |
| `por_n` | delay; asynchronous, it only asserts (its release does not raise `run_n`) | 11.71 | 17.07 | 9.07 | 5.49 | 8.17 |

The delay rows end wherever the path through `run_n` is longest, which can be a memory input
behind the core. **Not checked:** the minimum pulse on the resets of port B when a very
short RESET pulse gives a short pulse on `run_n` (the pin has no stated pulse here, and the
tool does not check data nets). `run_n` is joined to the resets by one AND gate in
`program_top.v`: `rtl/` still has no chip top that does it through `sysctrl.v`.

### Constraint 6, the asynchronous clears

| Clear | Result | A | B | C | D | E |
|---|---|---|---|---|---|---|
| `session` (from its flip-flops) to `turn`, `late` | recovery | 476.40 | 466.90 | 482.30 | 489.00 | 485.30 |
| | removal | 21.04 | 29.90 | 15.57 | 9.33 | 12.77 |
| `turn` to `ld_meta`, `ld_arm` | recovery | 198.10 | 197.40 | 198.50 | 198.90 | 198.60 |
| | removal | 200.50 | 201.00 | 200.30 | 200.00 | 200.20 |
| `session` (from its flip-flops) to the registers of `tpi` and `tpi_phy` | recovery | 160.00 | 142.40 | 170.50 | 181.70 | 174.80 |
| | removal | 16.06 | 22.42 | 11.47 | 7.10 | 9.53 |
| `turn` to `sys_meta`, `sys_arm` | delay; excepted | 0.47 | 0.70 | 0.35 | 0.20 | 0.30 |
| `session` (from its flip-flops) to `quiet` | delay; excepted | 24.52 | 38.23 | 19.96 | 12.08 | 18.99 |
| `session` from the RESET pin to `quiet` | delay | 22.77 | 35.78 | 18.69 | 11.33 | 17.98 |
| `session` from the RESET pin to `tpi`, `tpi_phy` | delay | 20.22 | 28.79 | 15.29 | 9.71 | 12.93 |
| `por_n` to the handover | delay | 0.96 | 1.36 | 0.71 | 0.43 | 0.61 |

The rows "from its flip-flops" are what the tool computes for a change on TPICLK. Such a
change ends a session, which asserts these resets. They are released when a session starts,
and that is from the pin (next table).

**Not timed:**

| Release | Why |
|---|---|
| `session` at the start of a session, against TPICLK (`turn`, `late`, `tpi`, `tpi_phy`) | The RESET pin has no phase against TPICLK. In `tpi` and `tpi_phy` the receiver waits 16 clocks, and the other registers reload their reset value while nothing is taken. `turn` does not: its `D` is 1, so a TPICLK edge at the release can leave it undecided, and it opens the way to the system clock gate's close. Nothing here excludes such an edge |
| `session` and `turn` against the system clock (`sys_meta`, `sys_arm`, `quiet`) | No fixed phase. `sys_meta` is the synchroniser's first stage |
| `por_n` against both clocks | It comes from the analog block, with no timing |

### Constraint 3, RESET and the memory: **unshown**

Figures against the memory views, which are not a ratified bound.

| Path | A | B | C | D | E |
|---|---|---|---|---|---|
| RESET pin to `CEN`, delay | 31.88 | 48.81 | 25.49 | 15.40 | 23.79 |
| RESET pin to `GWEN`, delay | 25.50 | 39.15 | 20.43 | 12.40 | 18.89 |
| Session ended on TPICLK to `CEN`, `GWEN`: setup | 467.30 | 450.20 | 473.90 | 484.10 | 475.70 |
| the same, hold | 0.46 | 1.12 | **−0.09** | **−0.60** | **−0.27** |
| Any TPICLK flip-flop to the memory's inputs: setup | 467.30 | 450.20 | 473.90 | 484.10 | 475.70 |
| the same, hold | **−0.51** | **−0.22** | **−0.79** | **−1.02** | **−0.83** |

The RESET pin reaches no address, data or mask pin: the latch alone selects those. A change
of RESET near a rising edge of the open clock cannot be timed, as the record says.

### Constraint 1, pulses at the memory: **unshown**

The narrowest pulse the tool finds at the memory's clock pin, over the corners, is 33.1 ns,
from the free-running system clock (TPICLK's are declared 200 ns or more), against 8 ns high
and 6 ns low at most in the views. The long pulse that a forced close leaves, and a short one
from an undecided latch, are not seen by static timing.

### Constraint 7, the quasi-static bytes

`cfg`, `cal` to the core: 2.58 ns at B, excepted (the core is held, constraint 5). The reader
of `cfg_byte`, `calibration` and `cal_valid` on the system clock is not in the netlist.

## Missed paths

43 end points miss hold at one corner or more. All are recorded as missed.

| End points | Clock | Worst, ns, at A / B / C / D / E |
|---|---|---|
| `GWEN` | TPICLK | −0.51 / −0.22 / −0.79 / −1.02 / −0.83 |
| `A[7:0]` | TPICLK and system | met / met / −0.31 / −0.75 / −0.47 |
| `D[31:0]` | TPICLK | −0.07 / met / −0.43 / −0.49 / −0.42 |
| `sys_arm`, `ld_arm` `D` | its own | met / met / met / −0.11 / met |

- **The memory inputs.** The memory's clock passes through the gate, so it arrives some
  nanoseconds after the flip-flops' clock, which here is the bare port. DR-0007 constraint 3
  calls this "the ordinary hold of the memory's inputs". It is not met as mapped. A clock
  tree that delays the flip-flops to match the memory's clock pin, or delay on the data, is
  needed, and the static timing of the built part has to show it. The system clock's side of
  it is a path of row T1, not only of the port.
- **The arm flip-flops.** A flip-flop straight into the next, with no wire: the margin is
  smaller than the 0.5 ns of uncertainty assumed.

## Timing exceptions

The two clocks are declared asynchronous. Before that, the script lists every end point of a
path between them and fails on one that its `CROSSINGS` table does not explain. The table,
with the reason for each entry, is in the JSON as `exceptions`. One of them is not safe by
timing and is only a stated risk: `turn` and the forced close reach the system clock gate
with no synchroniser.

There is one more exception: flip-flops on rising edges of TPICLK to PB0 are not held to the
reply's 200 ns. A reply bit leaves at a falling edge. A rising edge changes the pin only when
the port takes or releases it (40.2 ns at B, through `session`).

## Other checks

The worst paths of each clock that do not end in a latch: system clock setup 3.26 ns at B,
from the memory's output to the core's program counter (a path of row T1, pre-layout, not
a result for it); TPICLK setup 42.97 ns at B, the pin above; recovery as tabled.

## What this does not cover

- Anything after layout: wires, clock trees, buffers, the pad, on-chip variation.
- The memory's bounds: constraint 1 and the memory parts of 3 and 8 stay unshown until
  gf180-sram#1006 is settled, so DR-0007 stays `proposed` and O14 open.
- The mean time between failures of the synchronisers, and a latch left undecided.
- `clock_gen.v`'s selects, dividers and gates: the system clock is one port here. `sysctrl.v`,
  `timer.v` and the chip top are not in the netlist.
- The simulation of the netlist: this is timing only.
