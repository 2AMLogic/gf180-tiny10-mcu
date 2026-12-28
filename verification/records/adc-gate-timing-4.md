# Timing of the ADC's clock gate and of the paths into the sequencer

- **Date**: 2026-12-25
- **Supersedes**: [`adc-gate-timing-3.md`](adc-gate-timing-3.md), which mapped `adc_ctrl.v`
  alone with an ideal clock, so it timed no path into `sar_ctrl_a` and did not count the
  delay of the gate. The netlist now holds both modules (`flow/adc_top.v`).
- **How**: `python3 flow/sta_adc.py`. OpenSTA, 66.7 ns, 0.5 ns uncertainty, clock
  **propagated**, at the five corners of DR-0001. Tool and PDK versions, the source hashes
  and the netlist's hash are in [`adc-gate-timing-4.json`](adc-gate-timing-4.json); the
  timed netlist is [`adc-gate-timing-4.v`](adc-gate-timing-4.v).
- **Result**: setup is met on every path below. **Hold from clkI/O into `sar_ctrl_a` is not
  met at any corner.**

Worst slack in ns, setup / hold:

| Path | ss -40 C | ss 125 C | tt 25 C | ff -40 C | ff 125 C |
|---|---|---|---|---|---|
| `adc_ctrl` to sequencer (clk to `sar_clk`) | 60.03 / **-0.62** | 56.82 / **-0.55** | 61.64 / **-0.63** | 63.64 / **-0.66** | 62.24 / **-0.60** |
| inside the sequencer (`sar_clk`) | 62.56 / 0.74 | 60.96 / 1.31 | 63.50 / 0.41 | 64.60 / 0.03 | 63.89 / 0.27 |
| sequencer to `adc_ctrl` (`sar_clk` to clk) | 60.66 / 4.22 | 58.22 / 6.21 | 62.12 / 2.98 | 63.75 / 1.60 | 62.79 / 2.39 |
| into the gate's flip-flop (half a period) | 24.22 / 35.59 | 20.04 / 36.77 | 26.48 / 34.86 | 29.17 / 34.03 | 27.41 / 34.54 |
| latched enable at the AND gate | 31.61 / 0.60 | 31.08 / 1.07 | 31.96 / 0.30 | 32.33 / **-0.03** | 32.11 / 0.16 |

## The hold condition

A flip-flop on clk and one on `sar_clk` take the same edge of clkI/O, the second one later
by the gate and its clock tree. With `skew` the arrival of the edge at the capturing
sequencer flip-flop minus its arrival at the launching one:

`skew <= clock-to-Q(min) + logic(min) - hold time - uncertainty`

Here the gate is one `and2_1` that drives every sequencer flip-flop with no buffers, and the
launching flip-flops see an ideal clock, so `skew` is the whole delay of that cell. The
right-hand side on the worst path is what a clock tree has to stay under:

| Corner | Delay of the gate here (ns) | Largest skew that meets hold (ns) |
|---|---|---|
| ss, -40 C | 2.87 | 2.25 |
| ss, 125 C | 4.15 | 3.60 |
| tt, 25 C | 2.22 | 1.59 |
| ff, -40 C | 1.38 | 0.72 |
| ff, 125 C | 1.89 | 1.29 |

So the block relies on clock tree synthesis balancing `sar_clk` against clk through
`u_sar_gate`. That is **not shown**: it is #33's to meet on the routed layout.

The -0.03 ns at the AND gate compares one falling edge with itself, so the 0.5 ns of
uncertainty in it is pessimism there.

## Limits

No wires, no clock tree, no fanout buffers. The comparator's decision (`dout`, an input) is
not timed: the analog block launches it. `cmp_clk` is an output, so no pulse width is
checked (see [`adc-gate-timing-3.md`](adc-gate-timing-3.md), whose reasoning is unchanged).
In a chip the ADC's clock may itself come from a gate of `clock_gen.v`; that chain is not
timed here.
