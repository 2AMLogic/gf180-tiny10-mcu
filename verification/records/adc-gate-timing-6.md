# Timing of the ADC with the rounded result

- **Date**: 2026-12-25
- **Supersedes**: [`adc-gate-timing-5.md`](adc-gate-timing-5.md) and the table of slacks in
  [`adc-gate-timing-4.md`](adc-gate-timing-4.md). `rtl/adc_ctrl.v` now rounds the sequencer's
  10-bit code to the 8-bit result (DR-0008), which adds logic on the path from the sequencer
  to `adc_ctrl` and changes the mapped netlist.
- **How**: `python3 flow/sta_adc.py`. Report: [`adc-gate-timing-6.json`](adc-gate-timing-6.json),
  netlist: [`adc-gate-timing-6.v`](adc-gate-timing-6.v). The method, hold condition and limits
  of records 4 and 5 still apply.

Worst slack in ns at 66.7 ns, setup / hold:

| Path | ss -40 C | ss 125 C | tt 25 C | ff -40 C | ff 125 C |
|---|---|---|---|---|---|
| `adc_ctrl` to sequencer (clk to `sar_clk`) | 59.26 / **-0.58** | 55.78 / **-0.50** | 61.16 / **-0.60** | 63.43 / **-0.64** | 61.96 / **-0.58** |
| inside the sequencer (`sar_clk`) | 62.56 / 0.74 | 60.96 / 1.31 | 63.50 / 0.41 | 64.60 / 0.03 | 63.89 / 0.27 |
| sequencer to `adc_ctrl` (`sar_clk` to clk) | 55.88 / 4.57 | 51.16 / 6.74 | 58.60 / 3.25 | 61.74 / 1.75 | 59.79 / 2.62 |
| into the gate's flip-flop (half a period) | 23.45 / 35.24 | 18.99 / 36.33 | 26.01 / 34.60 | 28.96 / 33.86 | 27.13 / 34.34 |
| latched enable at the AND gate | 31.61 / 0.60 | 31.08 / 1.07 | 31.96 / 0.30 | 32.33 / **-0.03** | 32.11 / 0.16 |

Setup is met on every path. **Hold from clkI/O into `sar_ctrl_a` is still not met at any
corner** (#33). The comparator's figures (`cmp_clk` rise, `sar_clk` delay and the time left)
are unchanged from record 5: no margin is shown at 15 MHz. The delay of the gate is unchanged,
so on the worst path (ff, -40 C) the largest `sar_clk` skew that meets hold is 0.74 ns.

**Hold at the AND gate, -0.03 ns at ff, -40 C, is a miss by the constraint set.** As in record
4, the check compares one falling edge with itself, so the 0.5 ns of uncertainty in it is
pessimism before layout, where both clock pins are on one net: without it the slack is
0.47 ns. It says nothing about a clock tree. After routing, the AND gate's clock pin must not
lag the clock pin of the enable's flip-flop by more than that, or the gated clock can get a
short or cut pulse. #87 has to show it; #33 closed without a layout of the ADC.
