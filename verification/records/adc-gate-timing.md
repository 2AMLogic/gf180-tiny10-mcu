# Timing of the enable of the ADC's clock gate

- **Date**: 2026-12-24
- **What**: `u_sar_gate` in `rtl/adc_ctrl.v` takes its enable on the falling edge of
  clkI/O, so the path to it has half a period (DR-0006).
- **How**: `flow/request-synth-adc.json`, then `flow/request-sta-adc.json`
  (`flow/README.md`). Clock 66.7 ns (15 MHz, row T1), 0.5 ns of uncertainty,
  `gf180mcu_fd_sc_mcu9t5v0`. Tool and PDK versions are in the report,
  [`adc-gate-timing.json`](adc-gate-timing.json).
- **Result**: the path into the gate's flip-flop meets setup and hold at all five
  corners. It starts at `adps[2]`.

| Corner | Setup slack into the gate (ns) | Hold slack into the gate (ns) |
|---|---|---|
| ss, 125 C, 3.0 V | 21.63 | 36.63 |
| ss, -40 C, 3.0 V | 25.16 | 35.49 |
| tt, 25 C, 3.3 V | 27.25 | 34.79 |
| ff, -40 C, 3.6 V | 29.59 | 33.99 |
| ff, 125 C, 3.6 V | 28.07 | 34.48 |

## What this does not show

- It is a netlist estimate: no placement, no wire load, an ideal clock.
- The ports are not constrained. The enable depends on flip-flops of `adc_ctrl.v`
  only, so its path does not need them.
- The sequencer is not in the netlist. The paths between `adc_ctrl.v` and it,
  which cross from `clk` to the gated `sar_clk` (among them the hold time of
  `sar_start`), are not timed. They are for the constraints of #33.
