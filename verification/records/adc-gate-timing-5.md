# Timing of the comparator's half of the cycle, with the ADC's clock gate

- **Date**: 2026-12-25
- **Supersedes**: [`adc-gate-timing-4.md`](adc-gate-timing-4.md), which timed no path to
  `cmp_clk` or from `dout`. The sources and the netlist are the same, and so are all the
  slacks of that record, including **hold from clkI/O into `sar_ctrl_a`, which is not met at
  any corner**. Its table, hold condition and limits still apply.
- **How**: `python3 flow/sta_adc.py`, which now also reports `cmp_clk_rise`, `dout_to_sar`
  and `comparator_time`. Report: [`adc-gate-timing-5.json`](adc-gate-timing-5.json), netlist:
  [`adc-gate-timing-5.v`](adc-gate-timing-5.v).

The comparator decides between the rise of `cmp_clk` and the next rise of `sar_clk`. At a
66.7 ns clock, in ns:

- `cmp_clk` rise: after the falling edge, through the `dffnq`, `nand2` and `nor2`.
- `sar_clk` delay: the `and2_1`, after the rising edge.
- Time as mapped: from the rise of `cmp_clk` to when `dout` must be stable. It is the slack
  of `dout` to the sequencer (`dout` changing at the falling edge) less the `cmp_clk` rise,
  so the logic on `dout`, the setup time and 0.5 ns of uncertainty are taken off.
- Time with `sar_clk` balanced: the same less the `sar_clk` delay, for a clock tree that
  brings `sar_clk` to the flip-flops with no skew against clkI/O. This is arithmetic on the
  figures of this netlist, not a timed netlist.

| Corner | `cmp_clk` rise | `sar_clk` delay | Time as mapped | Time with `sar_clk` balanced |
|---|---|---|---|---|
| ss, -40 C | 1.66 | 2.87 | 33.59 | **30.72** |
| ss, 125 C | 2.39 | 4.15 | 33.68 | **29.53** |
| tt, 25 C | 1.20 | 2.22 | 33.39 | **31.17** |
| ff, -40 C | 0.69 | 1.38 | 33.26 | 31.88 |
| ff, 125 C | 1.00 | 1.89 | 33.26 | 31.37 |

**The sibling's 31.25 ns is not shown to be met at 15 MHz.** As mapped, the time is longer
only because `sar_clk` is late, which is the same delay that fails hold. A clock tree that
fixes hold takes some or all of it back: balanced, three corners are under 31.25 ns. Where a
routed design lands depends on the skew, which #33 sets. At 8 MHz the half period is 29 ns
longer and every corner has more than 31.25 ns.

The 31.25 ns is what the sibling allocates, not what its comparator was measured to need.
Row O4 has to close the comparator at this rate with the time the routed design leaves.

## Limits

As in the earlier record: no wires, no clock tree, no buffers. Also no load on `cmp_clk`, so
its real rise is later, and nothing is timed inside the analog block.
