# Programming clock handover against the SRAM bounds

Recorded 2027-01-02 for [DR-0007](../../spec/decision-records/DR-0007-programming-port.md)
and issue #32. **Hold is missed on writes.** The clocked end of a session meets
chip-enable hold. The loader latch paths meet the setup and hold arcs that exist.
Operation at our pulse widths and timing for four input polarities remain **unshown**.
DR-0007 stays proposed and O14 open.

## What changed since the [December run](program-timing.md)

- Replaying `488fa2517f6c534d9a3eae4a56aea81ed77d7e90` reproduced
  [the original JSON](program-timing.json) byte for byte. That 3,981-cell run
  missed hold on `GWEN` (−1.018 ns), `A` (−0.75 ns), `D` (−0.49 ns) and both
  arms (−0.11 ns). Its worst session-end slack was −0.599 ns on **`GWEN`**.
  The new run reports `CEN` separately.
- The tables below use a fresh mapping of `program_top` at
  `5b842b6aafbea77febcef497d1c515e2da929164` (4,047 cells after changes to the
  core), with December's tools, PDK and constraints. Both runs of each corner
  use a 66.7 ns system clock with equal halves, TPICLK high/low of 200/300 or
  300/200 ns, and 0.5 ns uncertainty. All figures are pre-layout, without
  routing, clock trees or pads. Unbuffered reset paths still exceed slew
  limits (50.66 ns against 13.20 ns at ss 125 °C in the pinned run).
  Their extrapolated delays need checking after layout.
- **Pinned** uses [DR-0005's views](../../layout/macro-views.lock.json) at
  `dbb89b0477770e63eca0e235b73f08e3003eeca1` with the flow's 200 fF input loads
  and 100 fF output limit. **Amended** times the same netlist with only the
  SRAM Liberty file replaced by [the corresponding view at `624884d`](https://github.com/2AMLogic/gf180-sram/tree/624884dccc426037c8e97f536ac9988c43adb2b8/views/liberty).
  It supplies its own pin capacitances (about 13 fF on `CLK`, 21–24 fF on
  the other inputs) and different output delays. The old load substitution
  would duplicate the input capacitance attributes. The layout pin is unchanged.

The [SRAM decision and amendments](https://github.com/2AMLogic/gf180-sram/blob/624884dccc426037c8e97f536ac9988c43adb2b8/spec/clock-pulse-bound-decision.md)
resolve [#1006](https://github.com/2AMLogic/gf180-sram/issues/1006).
All 14 input setup and hold timing groups per view match byte for byte across
the two revisions, including conditions and polarities. Thus the old slacks
can be read against the stated arcs **at the assumed loads**. The separate
run with amended views accounts for changes in the clock pairs and pin loads.

## Constraint 1 · Pulse widths

**Met** for the numerical Liberty checks on both running clocks.
**Unshown** for operation at these widths. Values in ns at `program_memory/CLK`.
The last two columns use the amended views. The TPICLK entries are the shortest
high and shortest low from **different** waveforms.

| Corner, cell / SRAM voltage | Pinned limit | Amended tested pair | System high/low | TPICLK shortest high/low |
|---|---:|---:|---:|---:|
| ss −40 °C, 3.00 / 2.97 V | 6/4 | 8/6 | 33.50/33.08 | 200.15/199.76 |
| ss 125 °C, 3.00 / 2.97 V | 8/6 | 10/6 | 33.56/32.95 | 200.24/199.63 |
| tt 25 °C, 3.30 / 3.30 V | 6/4 | 6/4 | 33.45/33.16 | 200.11/199.83 |
| ff −40 °C, 3.60 / 3.63 V | 4/4 | 4/4 | 33.40/33.26 | 200.06/199.91 |
| ff 125 °C, 3.60 / 3.63 V | 6/4 | 6/4 | 33.43/33.21 | 200.09/199.87 |

The shortest phase at the memory in December was 33.14 ns. The amended tables
use pairs that passed together at the layout-derived bit-line capacitance.
Nine of 27 corners failed when both individual minima were applied together.
In particular, 8/6 failed at ss,
2.97 V, 125 °C. The shortest clock shown across all corners was 10/6 ns.
The sweeps establish no minimum period or guarantee for every wider pulse.

The uniform sweeps reached only 14 ns high and 10 ns low. Neither the T1 clock
nor the programmer's 200 ns phases were tested there. At ss 125 °C, a 200 ns
low at the programmer pin becomes 199.63 ns at the memory. The 200 ns limit
applies at the pin. The SRAM pulse checks apply even with `CEN` high.
Static timing of periodic clocks cannot show an isolated
stretched pulse on forced closure or a runt pulse from an undecided latch.

## Input bounds for constraints 3 and 8

The SRAM record §6 gives these checks at the rising edge of `CLK`, in ns.
Each run uses its own corner. A negative setup permits arrival after the edge.

| Input | Setup | Hold | Unshown |
|---|---:|---:|---|
| `A`, `GWEN` | 0 | 0.75 | |
| `CEN` | 0 falling | 0.75 rising | Rising setup, falling hold |
| `D` | −0.60 to −0.20 | 0.30 to 0.80 | |
| `WEN` | −0.60 to −0.20 falling | 0.40 to 0.70 rising | Rising setup, falling hold |

Neither run checks the four missing polarities. Setup and hold at the
layout-derived bit-line load also remain **unshown**
([gf180-sram#1013](https://github.com/2AMLogic/gf180-sram/issues/1013)).
The input arcs used a reduced array, 20 fF per bit line, a 10/10 ns clock
and one 0.1 ns input ramp. The measured pin capacitances do not change
those internal test conditions. The SRAM trials moved addresses as a group
and never toggled bits 2, 5 or 6. Each data and mask bit supplied one offset.
Timing every bit in STA assumes the bus arcs apply to all bits.

## Constraint 3 · RESET and ordinary input hold

Worst slack in ns over both waveforms, all bits and all five corners.
For the arcs above, positive slack means **met** and bold negative slack means **missed**.
The worst setup is at ss 125 °C and the worst hold at ff −40 °C in each row.

| Source and input | Pinned setup | Pinned hold | Amended setup | Amended hold |
|---|---:|---:|---:|---:|
| Session controls to `CEN` | 449.816 | 0.999 | 449.747 | 0.300 |
| Session controls to `GWEN` | 459.563 | **−0.471** | 459.421 | **−0.119** |
| Port to `CEN` | 449.816 | 0.268 | 449.747 | **−0.431** |
| Port to `GWEN` | 459.563 | **−1.018** | 459.421 | **−0.612** |
| Port to `A` | 492.190 | **−0.754** | 491.256 | **−0.487** |
| Port to `D` | 493.077 | **−0.489** | 492.930 | **−0.197** |
| Port to `WEN` | 494.964 | 0.084 | 493.515 | 0.146 |
| System clock to `CEN` | 10.001 | 1.525 | 12.753 | 0.824 |
| System clock to `A` | 27.320 | **−0.613** | 29.326 | **−0.322** |

- **Clocked session end.** The `session_end_to_memory` query starts at
  `nvmen`, `busy` and `erase_tail`. The required hold on rising `CEN` is
  **met**, worst from `erase_tail`. The query also sees the direct write
  control from `busy`. When `busy` drops after the last erase write,
  `erase_tail` keeps the session on for a read. Rising `GWEN` already misses
  hold at that write (−0.163 ns pinned, −0.119 ns amended). The pinned
  −0.471 ns in the table is for falling `GWEN`.
- **Ordinary writes.** The port query also includes `mem_wr`. When it drops,
  rising `GWEN` misses hold (−0.657 ns pinned, −0.612 ns amended). In the
  amended run it arrives at 0.914 ns. The gated clock arrives at 0.276 ns,
  so hold plus uncertainty requires 0.276 + 0.750 + 0.500 = 1.526 ns.
  Rising `CEN` from the same register also misses with the amended loads.
  The pinned −1.018 ns is for falling `GWEN`. No clock tree balances the
  gated and ungated paths yet.
- **Asynchronous RESET.** Setup and hold are **unshown** against either
  clock. RESET reaches `CEN` and `GWEN` with delays up to 48.90 and 39.15 ns
  respectively in the pinned run. There is no phase reference. The
  interrupted read remains undefined under constraint 3.

## Constraint 8 · Loader latch to the memory

**Met** for the timed arcs. The worst slacks from the TPICLK latch through
the selects are below, in ns. Setup is tightest with 200 ns low, hold with
200 ns high. The four missing polarities remain **unshown**.

| Input | Pinned setup | Pinned hold | Amended setup | Amended hold |
|---|---:|---:|---:|---:|
| `CEN` | 192.758 | 200.512 | 192.689 | 199.813 |
| `GWEN` | 193.936 | 199.263 | 192.565 | 199.688 |
| `A` | 192.418 | 199.189 | 191.914 | 199.559 |
| `D` | 193.077 | 199.865 | 192.929 | 200.274 |
| `WEN` | 194.064 | 200.046 | 192.615 | 200.103 |

The gate enable also settles before TPICLK rises. At ss 125 °C with 200 ns low,
TPICLK falls at 300.000 ns, `ld_arm/Q` changes at 301.972 ns, the latch `D` at
302.620 ns and its `Q` at 304.896 ns. The next rise is at 500 ns, so
500 − 304.896 − 0.500 = **194.604 ns** remain. This is the tightest corner for
both enable edges, and the two SRAM views give the same figure.

**Correction to December.** `flow/sta_program.py` left out the launching
flip-flop's clock-to-Q delay, both at `488fa251` and at `5b842b6`. The two
"enable settled" rows of the December record are therefore too large: at
ss 125 °C, 196.62 ns for `ld_arm` and 30.13 ns for `sys_arm`. Its "delay" rows
that start at a flip-flop, and its delays from `late` and `quiet` to `RN`, are
too small for the same reason. Slacks reported by the tool and delays from a pin
are not affected. The script now counts from the clock pin. On this netlist it
gives 194.62 ns and 28.12 ns. Its JSON input has four significant digits, which
accounts for the 0.016 ns difference from the expanded path.

## Remaining handover risks

The pinned run again misses hold at both `sys_arm/D` and `ld_arm/D`
(−0.11 ns, ff −40 °C). Neither this comparison nor zero-delay simulation
times the latch `RN` pulse, recovery or removal, or rules out an undecided
`turn` when a session starts. See DR-0007 for the MTBF limits.
The [routed core and SRAM](core-sram-layout-carry-add.md) exclude
`tpi` and `sram_port`. O14 still needs these constraints in the static
timing of the built part.

## How to repeat the comparison

At MCU `5b842b6`, use the [December tools and PDK](program-timing.md#what-was-run)
with `klt` at `9ff9a5764e1a851bc813c0cbf17bd64e9a45ee85`. Set `SRAM` to a
local gf180-sram repository containing the amendment. Run from the MCU root.
The first two commands build the pinned netlist and check the clock crossings.
The loop keeps the clocks and exceptions, reports each endpoint separately
and repeats the hold queries for rising inputs.

```bash
set -eu
layout/fetch-sram-views.sh
python3 flow/sta_program.py
out=flow/build/bounds
rev=624884dccc426037c8e97f536ac9988c43adb2b8
mkdir -p "$out"
for f in flow/build/program-sta/*.tcl; do
    lib=$(awk '/^read_liberty .*sram_256x32/ {print $2}' "$f")
    git -C "$SRAM" show "$rev:views/liberty/${lib##*/}" > "$out/${lib##*/}"
    for view in pinned amended; do
        file="$out/${f##*/}.$view"
        mem=$lib
        if [ "$view" = amended ]; then mem="$out/${lib##*/}"; fi
        awk -v mem="$mem" '
          /^read_liberty .*sram_256x32/ {$2=mem}
          /^puts "@@ dq[.]sys/ {reports=1}
          !reports || /^set_clock_groups|^set_false_path/ {print}
          /^puts "@@ (c3[.](session_end|port)|c8[.]ld_latch)/ {
            label=$0; print; getline
            sub(/-format json/, "-group_path_count 100 -format end -digits 3"); print
            if (label ~ /c3.*min/) {
              sub(/min/, "min_rise", label); print label
              sub(/-path_delay min /, "-path_delay min_rise "); print
            }
          }' "$f" > "$file.tcl"
        cat >> "$file.tcl" <<'TCL'
foreach delay {min max} {
    puts "@@ core.$delay"
    report_checks -from [get_clocks clk] -to [get_pins {program_memory/CEN program_memory/A*}] \
        -path_delay $delay -sort_by_slack -group_path_count 100 -format end -digits 3
}
puts "@@ pulse"
report_check_types -min_pulse_width -format end -max_count 100000
TCL
        openroad -no_init -exit -threads 1 "$file.tcl" > "$file.log"
    done
done
```

For each view, take the smallest slack per row from the ten logs under
`flow/build/bounds/`. Expect 74 endpoints each for `port_to_memory` and
`ld_latch_to_memory`, two for `session_end_to_memory`, nine for `core` and four
pulse rows for `program_memory/CLK` per log. To inspect launches and arrivals,
replace `-format end -digits 3` with `-format full_clock_expanded -digits 3`.
In `c8.ld_latch_to_memory.max`, the arrival at `u_switch/u_ld_gate/u_latch/Q` in
the `high300` logs gives the time left for the gate enable.
