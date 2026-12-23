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
COLD, HOT = 1 - 0.0791, 1 + 0.0684
SUPPLY_LOW, SUPPLY_HIGH = 1 - 0.0207, 1 + 0.0117
check("main clock before calibration, low", 48 / 6 * SLOW * COLD * SUPPLY_LOW, "MHz", low=5.2)
fastest = 48 / 6 * FAST * HOT * SUPPLY_HIGH
check("main clock before calibration, high", fastest, "MHz", high=12.8)
check("logic timing limit over fastest uncalibrated clock", 13 / fastest, "x", low=1.0)

# Watchdog oscillator: no sibling exists. Assume the same resistor and
# capacitor spread, untrimmed, and take the resistor to 125 C (98 K, -1200 ppm/K).
HOT_125 = 1 / (1 - 1200e-6 * (125 - 27))
check("watchdog clock, low", 128 * SLOW * COLD * SUPPLY_LOW, "kHz", low=75)
check("watchdog clock, high", 128 * FAST * HOT_125 * SUPPLY_HIGH, "kHz", high=225)
# Reset time-out is 64 ms at 128 kHz, so 8192 cycles; DS p. 127 gives 32-128 ms.
check("reset time-out, shortest", 8192 / 225, "ms", low=32)
check("reset time-out, longest", 8192 / 75, "ms", high=128)
check("shortest watchdog setting, fastest clock", 2048 / 225, "ms")
check("shortest watchdog setting, slowest clock", 2048 / 75, "ms")

print("# ADC (DR-0002)")
check("rate at 200 kHz ADC clock, 13 cycles", 200 / 13, "kSPS", low=15)
# After sampling at cycle 3.5, 9.5 ADC cycles remain for the converter's
# 10 bit trials and 2 reset/output clocks.
window_us = 9.5 / 0.2
check("time per converter clock", window_us / 12, "us")
check("system clocks in that window at the smallest ADC prescale (2)", 9.5 * 2, "clocks", low=12)
# Settling to half an 8-bit LSB takes ln(512) time constants.
SETTLE = 6.24
C_IN = 18.254e-12
check("10 kohm source: time constants in 1.5 ADC cycles", 7.5e-6 / (10e3 * (C_IN + 3e-12)), "tau", low=SETTLE)
check("highest V_CM source resistance, half a converter clock", window_us / 12 / 2 * 1e-6 / (SETTLE * 2 * C_IN) / 1e3, "kohm")
# 10-bit LSBs divided by 4. INL measured (extracted); offset and gain are the
# sibling's limits, not results.
check("absolute error, 8-bit", 0.5 + 0.5175 / 4 + 2 / 4 + 1.0 / 4, "LSB", high=2)

print("# Supply monitor (DR-0002)")
check("room above highest reset assert level", 2.67 - 2.63, "V", low=0.039)
check("room below lowest supply", 2.97 - 2.93, "V", low=0.039)
check("ATtiny10 rated speed at 3.3 V (DS p. 125)", 8 + (3.3 - 2.7) / (4.5 - 2.7) * 4, "MHz")

print("# Area (DR-0005)")
CELL_USE, PLACE_USE = 0.6, 0.8
# Cell areas from the PDK LEF. Bit and gate counts are estimates.
cells = (256 + 128) * 63.66 + 450 * 74.64 + 5000 * 10.98
check("digital, from estimated counts", cells / CELL_USE / 1e6, "mm2", high=0.25)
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
    "reset cells only": 0.2229,
    "supply monitor allowance": 0.0738,
    "watchdog oscillator allowance": 0.03,
    "ADC mux and V_CM allowance": 0.03,
}
total = sum(blocks.values())
PADS = 6 * 75 * 350 / 1e6
check("blocks", total, "mm2")
check("die, six pads, no corners", total / PLACE_USE + PADS, "mm2", high=2.0)
check("die at the higher digital estimate", (total - 0.25 + digital_high) / PLACE_USE + PADS, "mm2", high=2.0)
check("die if the whole gf180-temp-por is used", (total + 0.5751 - 0.2229) / PLACE_USE + PADS, "mm2")
check("die if four ring corners are added", total / PLACE_USE + PADS + 4 * 0.355**2, "mm2")

print("# OTP (DR-0004)")
check("eFuse macro scaled to 8192 bits", 0.962244 * 8192 / 256, "mm2")
check("antifuse macro scaled to 8192 bits", 0.172185 * 8192 / 1024, "mm2")
check("antifuse macro plus high-voltage pump", 0.172185 * 8 + 0.842973, "mm2")

if failures:
    sys.exit("bound does not cover: " + ", ".join(failures))
