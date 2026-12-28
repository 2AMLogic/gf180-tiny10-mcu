#!/usr/bin/env python3
"""Arithmetic behind spec/target-spec.md. Standard library only.

Run `python3 spec/calc.py`. It prints every derived figure and exits non-zero
if a bound in the spec no longer covers the figure it rests on. Inputs are
copied from the sources named beside them; the commits are in DR-0005.
"""

import sys

failures = []


def check(name, value, unit, low=None, high=None):
    ok = (low is None or value >= low) and (high is None or value <= high)
    limits = f"[{'-' if low is None else low}, {'-' if high is None else high}]"
    print(f"{'ok  ' if ok else 'FAIL'} {name}: {value:.4g} {unit}  bound {limits}")
    if not ok:
        failures.append(name)


print("# Clocks (DR-0001)")
# gf180-rcosc README: untrimmed -27.7/+47.6 % at fixed supply and temperature;
# temperature -7.91 % at -40 C, +6.84 % at 85 C; supply -2.07/+1.17 %.
SLOW, FAST = 1 - 0.277, 1 + 0.476
COLD = 1 - 0.0791  # the hot side uses HOT_125 below
SUPPLY_LOW, SUPPLY_HIGH = 1 - 0.0207, 1 + 0.0117
# Its post-layout record of 2026-12-19 (27 points, one fixed trim code, three
# process corners, -40 to 85 C, 3.0 to 3.6 V) is slower: 28.30 to 48.75 MHz,
# and 36.96 MHz at the typical corner, 27 C and 3.3 V.
EXTRACTED_TYP, EXTRACTED_MIN, EXTRACTED_MAX = 36.96, 28.30, 48.75
HOT_125 = 1 / (1 - 1200e-6 * (125 - 27))  # -1200 ppm/K resistor, 98 K above 27 C
check("extracted record, slowest point", EXTRACTED_MIN / 6, "MHz", low=4.0)
check("extracted record, fastest point", EXTRACTED_MAX / 6, "MHz", high=14.0)
# Slow end: extracted centre with the full hand spread. Fast end: 48 MHz centre
# at 125 C, the hottest temperature the logic covers (C3).
check("main clock before calibration, low", EXTRACTED_TYP / 6 * SLOW * COLD * SUPPLY_LOW, "MHz", low=4.0)
fastest = 48 / 6 * FAST * HOT_125 * SUPPLY_HIGH
check("main clock before calibration, high, 125 C", fastest, "MHz", high=14.0)
check("15 MHz logic timing (T1) over fastest uncalibrated clock, 125 C", 15 / fastest, "x", low=1.1)
check("15 MHz logic timing (T1) over the T4 upper bound", 15 / 14, "x", low=1.05)
# The extracted record's fastest point is not a centre: it already holds process,
# supply and -40 to 85 C spread. Carry it on from 85 to 125 C only. The second
# figure stacks the whole hand spread on it as well, for information (DR-0001).
HOT_85_TO_125 = 1 / (1 - 1200e-6 * (125 - 85))
check("15 MHz over the extracted fastest point at 125 C", 15 / (EXTRACTED_MAX / 6 * HOT_85_TO_125), "x", low=1.1)
check("stacked: extracted fastest point as a centre, 125 C", EXTRACTED_MAX / 6 * FAST * HOT_125 * SUPPLY_HIGH, "MHz", high=14.0)
# T1 is open (O13): run 3 of spec/timing-estimate (run-core.sh), ss, 125 C.
# Printed, not checked, because no ratified bound rests on it.
print("note T1 NOT MET: worst setup slack at 15 MHz is -1.80 ns (7-track), -0.76 ns (9-track)")

# Watchdog oscillator: no sibling exists. Assume the same resistor and
# capacitor spread, untrimmed, and take the resistor to 125 C (98 K, -1200 ppm/K).
check("watchdog clock, low", 128 * SLOW * COLD * SUPPLY_LOW, "kHz", low=75)
check("watchdog clock, high", 128 * FAST * HOT_125 * SUPPLY_HIGH, "kHz", high=225)
# Reset time-out is 64 ms at 128 kHz, so 8192 cycles; DS p. 127 gives 32-128 ms.
check("reset time-out, shortest", 8192 / 225, "ms", low=32)
check("reset time-out, longest", 8192 / 75, "ms", high=128)
check("shortest watchdog setting, fastest clock", 2048 / 225, "ms")
check("shortest watchdog setting, slowest clock", 2048 / 75, "ms")

print("# ADC (DR-0002)")
# The ADC prescaler and the system prescaler divide by powers of two (DS pp. 32,
# 102), so 200 kHz needs a suitable external clock.
check("6.4 MHz on CLKI, prescale 32: ADC clock", 6400 / 32, "kHz", low=195, high=200)
check("rate at 200 kHz ADC clock, 13 cycles", 200 / 13, "kSPS", low=15)
check("8 MHz, prescale 64: ADC clock", 8000 / 64, "kHz", high=200)
check("rate from an 8 MHz system clock", 8000 / 64 / 13, "kSPS", low=9.6)
check("8 MHz, prescale 32: ADC clock, above the 200 kHz limit", 8000 / 32, "kHz", low=200)
# Sampling is at cycle 3.5 and the last decision 8.5 ADC cycles later (DR-0008;
# DR-0002 counted 9.5). Spread evenly over the converter's 12 clocks.
window_us = 8.5 / 0.2
check("time per converter clock", window_us / 12, "us")
check("system clocks in that window at the smallest ADC prescale (2)", 8.5 * 2, "clocks", low=12)
# Settling to half an 8-bit LSB takes ln(512) time constants.
SETTLE = 6.24
C_IN = 18.254e-12
check("10 kohm source: time constants in 1.5 ADC cycles", 7.5e-6 / (10e3 * (C_IN + 3e-12)), "tau", low=SETTLE)
check("highest V_CM source resistance, half a converter clock", window_us / 12 / 2 * 1e-6 / (SETTLE * 2 * C_IN) / 1e3, "kohm")
# The sequencer's shortest phase is half an ADC cycle, not a twelfth of the window.
# V_CM settles for that phase less the low time of clk_conv. Assume a 50%
# duty cycle here: ADC prescale 2 uses 400 kHz and prescale 32 uses 6.4 MHz.
for scale in 2, 32:
    check(f"the same, shortest phase at prescale {scale}",
          0.5 / 0.2 * (1 - 1 / scale) * 1e-6 / (SETTLE * 2 * C_IN) / 1e3, "kohm")
# 10-bit LSBs divided by 4. INL measured (extracted); offset and gain are the
# sibling's limits, not results. The rounding term is half an LSB through
# 255.5 LSB of input. At V_REF the ideal input is 256 LSB and the output clips
# at 255. Both estimates exclude hold droop (DR-0008, decision 4).
analog_error = (0.5175 + 2 + 1.0) / 4
error_target = 2
rounded_error = analog_error + 0.5
full_range_error = analog_error + (256 - 255)
check("input ceiling for half-LSB quantization", 255.5 / 256 * 100, "% V_REF")
check("absolute error through 255.5 LSB", rounded_error, "LSB", high=error_target)
check("margin through 255.5 LSB", error_target - rounded_error, "LSB")
check("absolute error over 0 V to V_REF", full_range_error, "LSB", high=error_target)
check("margin over 0 V to V_REF", error_target - full_range_error, "LSB")

# One stationary plate at 76 us (verification/records/adc-hold-droop.md):
# signed contribution from one off switch at ff, 125 C, 3.6 V.
step_mv = 3.6 / 256 * 1e3
check("isolated switch, largest magnitude at tested points from 0.3 to 3.3 V", 0.03 / step_mv, "LSB")
check("isolated switch, plate at 3.6 V", -3.9 / step_mv, "LSB")
check("isolated switch, plate at 0 V", 20.6 / step_mv, "LSB")
# The sibling's 0.136 LSB (10 bit, 3.3 V, 125 C) is a net leakage of 1.096 nA
# for one 1 us hold on 2.5 pF, not a figure per converter clock. The same
# current over our hold on our array:
check("sibling's leakage over our hold", 1.096e-9 * (window_us * 1e-6) / C_IN * 1e3 / step_mv, "LSB")

print("# Supply monitor (DR-0002)")
# Limits sit 1 mV under the intended 40 and 70 mV to absorb floating-point error.
check("room above highest reset assert level", 2.67 - 2.63, "V", low=0.039)
check("room below lowest supply", 3.0 - 2.93, "V", low=0.069)

print("# Area (DR-0005)")
CELL_USE, PLACE_USE = 0.6, 0.8
# Cell areas from the PDK LEF. Bit and gate counts are estimates.
cells = (256 + 128) * 63.66 + 450 * 74.64 + 5000 * 10.98
check("digital, from estimated counts, 7-track cells", cells / CELL_USE / 1e6, "mm2", high=0.25)
cells_9t = (256 + 128) * 79.03 + 450 * 90.32 + 5000 * 14.11
check("digital, from estimated counts, 9-track cells", cells_9t / CELL_USE / 1e6, "mm2", high=0.25)
# Second estimate: gf180-riscv-soc cell area per register, 834 registers
# (384 for the two memories in flip-flops, 450 for everything else).
digital_high = 834 * 735489 / 2815 / CELL_USE / 1e6
check("digital, from SoC area per register", digital_high, "mm2")
blocks = {
    "SRAM": 0.4138,
    "digital allowance": 0.25,
    "main oscillator": 0.1161,
    "ADC": 0.1174,
    "comparator": 0.0206,
    # The three cells add up to 0.2229. Their owner expects 0.33 to 0.35 once
    # placed and wired (gf180-temp-por issue 834).
    "reset cells only": 0.35,
    "supply monitor allowance": 0.0738,
    "watchdog oscillator allowance": 0.03,
    "ADC mux and V_CM allowance": 0.03,
}
total = sum(blocks.values())
PADS = 6 * 75 * 350 / 1e6
check("blocks", total, "mm2")
check("die, six pads, no corners", total / PLACE_USE + PADS, "mm2", high=2.0)
check("die at the higher digital estimate, over the bound", (total - 0.25 + digital_high) / PLACE_USE + PADS, "mm2")
check("die if the whole gf180-temp-por is used", (total + 0.5751 - 0.35) / PLACE_USE + PADS, "mm2")
check("die if four ring corners are added", total / PLACE_USE + PADS + 4 * 0.355**2, "mm2")

print("# OTP (DR-0004)")
check("eFuse macro scaled to 8192 bits", 0.962244 * 8192 / 256, "mm2")
check("antifuse macro scaled to 8192 bits", 0.172185 * 8192 / 1024, "mm2")
check("antifuse macro plus high-voltage pump", 0.172185 * 8 + 0.842973, "mm2")

if failures:
    sys.exit("bound does not cover: " + ", ".join(failures))
