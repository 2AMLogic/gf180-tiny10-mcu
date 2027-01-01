#!/usr/bin/env python3
"""Arithmetic behind spec/target-spec.md. Standard library only.

Run `python3 spec/calc.py`. It prints every derived figure and exits non-zero
if a bound in the spec no longer covers the figure it rests on. Inputs are
copied from the sources named beside them; the commits are in DR-0005.
"""

import math
import sys

failures = []


def check(name, value, unit, low=None, high=None):
    ok = (low is None or value >= low) and (high is None or value <= high)
    limits = f"[{'-' if low is None else low}, {'-' if high is None else high}]"
    print(f"{'ok  ' if ok else 'FAIL'} {name}: {value:.4g} {unit}  bound {limits}")
    if not ok:
        failures.append(name)


print("# Clocks (DR-0001)")
# Reference part at 125 °C. Interpolate the CPU limit from Atmel 8127D,
# Appendix A, Figure 1-1 (p. 3) and check the two C1 endpoints in DR-0001.
cpu_mhz_per_volt = (10 - 4) / (4.5 - 1.8)
for supply_v, expected_mhz in ((3.0, 6.7), (3.6, 8.0)):
    cpu_mhz = 4 + (supply_v - 1.8) * cpu_mhz_per_volt
    check(f"reference CPU limit at {supply_v} V, 125 C", round(cpu_mhz, 1), "MHz",
          low=expected_mhz, high=expected_mhz)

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
# T1 is open (O13): run 9 of spec/timing-estimate (run-core.sh), ss, 125 C.
# Printed, not checked, because no ratified bound rests on it.
print("note T1 NOT SHOWN: read loop slack at 15 MHz is -1.28 ns (7-track), -3.43 ns (9-track)")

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

# Not in that sum: the sampled charge leaks away between bit trials. The sibling
# records at least 0.136 LSB (10 bit, 125 C) at 62.5 ns per clock. Scaled linearly:
check("hold droop at our clock, 125 C, 8-bit", 0.136 * (window_us / 12) / 0.0625 / 4, "LSB")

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
# Standard cells of the core and NVM registers as placed in timing-estimate run
# 9. The timer, ports, programming port, sysctrl, reset and watchdog are not in
# them, so these are not checked against DR-0005's 0.25 mm2 for all of the
# digital logic: passing that would not show that the rest fits.
check("core only, timing run 9, 7-track cells (information)", 113514 / CELL_USE / 1e6, "mm2")
check("core only, timing run 9, 9-track cells (information)", 140310 / CELL_USE / 1e6, "mm2")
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

print("# Package (DR-0005, O8)")
# DS p. 161, package 6ST1 (JEDEC MO-178 Variation AB): body D 2.80/2.90/3.00 mm by
# E1 1.50/1.60/1.75 mm. No assembler's rule for the die is in hand.
BODY = 2.90 * 1.60
check("SOT-23-6 body footprint, nominal", BODY, "mm2")
check("SOT-23-6 body footprint, at the largest tolerances", 3.00 * 1.75, "mm2")
check("die without OTP as a share of the body footprint", (total / PLACE_USE + PADS) / BODY, "x")
# The array and the pump are routed macros that already hold their own open area
# (9.4 % and 53 %), so their outlines are added as they are, not divided by
# PLACE_USE. No routing or keep-out between them and the rest is counted.
BASE = total / PLACE_USE + PADS
room = BODY - BASE
check("room for OTP blocks in a die the size of the whole body, no clearance", room, "mm2")

print("# OTP (DR-0004)")
# gf180-efuse-otp and gf180-antifuse macros, mm2.
check("eFuse macro scaled to 8192 bits", 0.962244 * 8192 / 256, "mm2")
A32 = 0.170215      # array_32x32: 1,024 cells and 128 selector pairs, compact macro
A32_DEV = 0.151162  # its device bounding rectangle, 9.36 % open
A32_OPEN = 0.014156  # open area inside that rectangle (compact/evidence.json)
MACRO = 896.0 * 1274.0 / 1e6  # antifuse_macro on Run 3: a fixed test outline
PUMP = 831.31 * 1034.25 / 1e6  # 10 V-device pump, routed, with its five pads
PUMP_DEV = 0.815357  # its device rectangle (layout/hv/record.json)
PUMP_OPEN = 0.435278  # open area inside that rectangle, 53.38 % (same file)
WORDS, WORD = 512, 16
BITS = WORDS * WORD
ECC_BITS = WORDS * (WORD + 6)
check("array_32x32, per bit", A32 / 1024 * 1e6, "um2")
check("array_32x32 device rectangle, per bit", A32_DEV / 1024 * 1e6, "um2")
check("antifuse_macro on Run 3, per bit", MACRO / 1024 * 1e6, "um2")
array = A32 * BITS / 1024
check("array_32x32 scaled to 8192 bits", array, "mm2")
check("array_32x32 scaled to 11264 bits, six check bits per word", A32 * ECC_BITS / 1024, "mm2")
check("array_32x32 scaled to 16384 bits, two cells per bit", A32 * 2 * BITS / 1024, "mm2")
check("pump, 10 V devices, routed, with pads", PUMP, "mm2")
otp_die = BASE + array + PUMP
check("array plus pump", array + PUMP, "mm2")
check("array plus pump minus the room in a body-sized die; above 0 is a shortfall", array + PUMP - room, "mm2")
check("die with the 8192-bit array and the pump", otp_die, "mm2")
array_ecc = A32 * ECC_BITS / 1024
check("die with check bits", BASE + array_ecc + PUMP, "mm2")
check("room left in a body-sized die, with check bits", room - array_ecc - PUMP, "mm2")
check("pump share of what the array with check bits and the pump add", PUMP / (array_ecc + PUMP), "x")
check("die with check bits and no pump (external programming voltage, out of scope, #23)", BASE + array_ecc, "mm2")
check("die with two cells per bit", BASE + A32 * 2 * BITS / 1024 + PUMP, "mm2")
check("die with OTP minus the 2.0 mm2 bound (A14)", otp_die - 2.0, "mm2")
check("die with OTP as a share of the body footprint", otp_die / BODY, "x")
# Both blocks on one basis: first their device rectangles, then only the
# functional polygons inside those rectangles. The second is a floor, not a layout.
rects = BASE + A32_DEV * BITS / 1024 + PUMP_DEV
check("die with both blocks cut to their device rectangles", rects, "mm2")
func_array = (A32_DEV - A32_OPEN) * BITS / 1024
func_pump = PUMP_DEV - PUMP_OPEN
check("array functional polygons, 8192 bits", func_array, "mm2")
check("pump functional polygons", func_pump, "mm2")
check("functional polygons of both blocks", func_array + func_pump, "mm2")
check("die with functional polygons only", BASE + func_array + func_pump, "mm2")
check("share of the pump device rectangle that is open", PUMP_OPEN / PUMP_DEV, "x")

print("# OTP programming (DR-0004): oxide model, constants assumed")
# gf180-antifuse docs/breakdown-oxide-model.md, thin NMOS cap, 1 um2 cell, V_off 0:
#   V_q = E0 * tox + (tox / gamma) * (log10(TREF / t) + log10(-ln(1 - q) / ln 2) / beta)
# gamma in decades per MV/cm, beta 3.2 intrinsic and 1.5 extrinsic bound.
TOX_CM, GAMMA, TREF, BETA = 8e-7, 3.0, 1e-6, 3.2
# The plan targets 99.99 % of cells, and defective cells set that tail, so every
# pulse and array time uses the model's defect bound. Voltages (v_bd) stay
# intrinsic unless a beta is passed, as in the sibling's tables.
BETA_DEFECT = 1.5
DECADE = TOX_CM * 1e6 / GAMMA


def v_bd(e0, t, q, beta=BETA):
    return e0 * TOX_CM * 1e6 + DECADE * (math.log10(TREF / t) + math.log10(-math.log(1 - q) / math.log(2)) / beta)


def pulse(e0, v_cell, q=0.9999, beta=BETA_DEFECT):
    decades = (v_cell - e0 * TOX_CM * 1e6) / DECADE - math.log10(-math.log(1 - q) / math.log(2)) / beta
    return TREF / 10 ** decades


# The sibling's tables, to 0.01 V.
check("model: nominal median at 1 us (8.0)", v_bd(10, 1e-6, 0.5), "V", low=7.99, high=8.01)
check("model: nominal median at 1 ms (7.2)", v_bd(10, 1e-3, 0.5), "V", low=7.19, high=7.21)
check("model: nominal 99.9 % at 1 ms (7.28)", v_bd(10, 1e-3, 0.999), "V", low=7.27, high=7.29)
check("model: nominal 0.1 % at 1 ms (6.96)", v_bd(10, 1e-3, 0.001), "V", low=6.95, high=6.97)
check("model: nominal median over 10 years (4.13)", v_bd(10, 365.25 * 86400 * 10, 0.5), "V", low=4.12, high=4.14)
intrinsic = v_bd(10, 1e-6, 0.999) - v_bd(10, 1e-6, 0.001)
check("model: 0.1 % to 99.9 % at 1 us, intrinsic (0.32)", intrinsic, "V", low=0.31, high=0.33)
extrinsic = v_bd(10, 1e-6, 0.999, 1.5) - v_bd(10, 1e-6, 0.001, 1.5)
check("model: 0.1 % to 99.9 % at 1 us, extrinsic (0.683)", extrinsic, "V", low=0.67, high=0.69)
check("model: E0 + 2 median at 1 ms (8.8)", v_bd(12, 1e-3, 0.5), "V", low=8.79, high=8.81)


def e0_variant_b(gamma, rate=1.0):
    """E0 that puts the median at S1's typical 9.0 V under an assumed ramp in V/s (model 5.2)."""
    ramp = rate / TOX_CM / 1e6  # MV/cm per second
    t_eff = 1 / (gamma * math.log(10) * ramp)
    return 9.0 / (TOX_CM * 1e6) + math.log10(t_eff / TREF) / gamma


E0_NOMINAL, E0_HIGH = 10.0, 12.0
E0_B = e0_variant_b(GAMMA)
check("model: variant B re-anchored E0 (12.9)", E0_B, "MV/cm", low=12.85, high=12.95)
check("model: variant B median at 1 us (10.4)", v_bd(E0_B, 1e-6, 0.5), "V", low=10.3, high=10.45)
V_LOW, V_NOM, V_HIGH = 8.09, 8.49, 9.5
check("V lost per decade of pulse width", DECADE, "V")
check("pulse time per 0.1 V lost in the selector and limiter", 10 ** (0.1 / DECADE), "x")
for case, e0 in (("nominal", E0_NOMINAL), ("E0 + 2", E0_HIGH), ("variant B", E0_B)):
    for v_name, v in (("8.09 V", V_LOW), ("8.49 V", V_NOM), ("9.5 V", V_HIGH)):
        t = pulse(e0, v)
        check(f"pulse for 99.99 % of cells: {case}, cell at {v_name}", t, "s")
        check(f"time for the 11264-bit array: {case}, cell at {v_name}", t * ECC_BITS / 3600, "h")
for t in (1e-6, 1e-3, 1e-2, 0.1, 1.0, 10.0):
    for case, e0 in (("nominal", E0_NOMINAL), ("E0 + 2", E0_HIGH), ("variant B", E0_B)):
        check(f"V for {t:g} s, {case}, median", v_bd(e0, t, 0.5), "V")
        check(f"V for {t:g} s, {case}, 99.99 %", v_bd(e0, t, 0.9999), "V")
# gamma is assumed (2 to 4). The sibling's S3 lifetime screen, with the nominal E0,
# needs at least 3.27 for this cell (its model, section 5.3), so carry 3.27 and 4.
for gamma in (3.0, 3.27, 4.0):
    DECADE = TOX_CM * 1e6 / gamma
    cases = (("nominal", E0_NOMINAL), ("E0 + 2", E0_HIGH), ("variant B", e0_variant_b(gamma)))
    check(f"gamma {gamma}: V lost per decade", DECADE, "V")
    check(f"gamma {gamma}: pulse time per 0.1 V of drop", 10 ** (0.1 / DECADE), "x")
    for case, e0 in cases:
        for v in (V_LOW, V_NOM, V_HIGH):
            t = pulse(e0, v)
            check(f"gamma {gamma}: {case}, {v} V, pulse", t, "s")
            check(f"gamma {gamma}: {case}, {v} V, array", t * ECC_BITS / 3600, "h")
DECADE = TOX_CM * 1e6 / GAMMA
# The cell above is the model's 1 um2 placeholder. The sibling's decided minimum
# thin-oxide capacitor is 1.0 x 0.28 um. Weakest-link area scaling:
for beta, name in ((BETA, "intrinsic"), (1.5, "extrinsic")):
    check(f"0.28 um2 cell, median rise, {name}", DECADE * math.log10(1 / 0.28) / beta, "V")
    check(f"0.28 um2 cell, pulse time factor, {name}", (1 / 0.28) ** (1 / beta), "x")
check("variant B, median cell, at 8.53 V", pulse(E0_B, 8.53, 0.5), "s")
check("99.99 % point above the median, intrinsic", v_bd(10, 1e-6, 0.9999) - v_bd(10, 1e-6, 0.5), "V")
check("99.99 % point above the median, extrinsic", v_bd(10, 1e-6, 0.9999, 1.5) - v_bd(10, 1e-6, 0.5, 1.5), "V")
check("0.1 % point below the median, extrinsic", v_bd(10, 1e-6, 0.5, 1.5) - v_bd(10, 1e-6, 0.001, 1.5), "V")

# Fourth reading: oxide thickness. The model (section 3) gives an electrical tox
# of 6.39 to 10.2 nm from the Cox limits, E0 held fixed. beta stays at 3.2.
for tox_nm in (6.39, 10.2):
    TOX_CM = tox_nm * 1e-7
    for t in (1e-6, 1e-3, 1e-2, 0.1, 1.0, 10.0):
        DECADE = TOX_CM * 1e6 / GAMMA
        check(f"tox {tox_nm} nm: V for {t:g} s, nominal, median", v_bd(E0_NOMINAL, t, 0.5), "V")
        check(f"tox {tox_nm} nm: V for {t:g} s, nominal, 99.99 %", v_bd(E0_NOMINAL, t, 0.9999), "V")
    for gamma in (3.0, 3.27, 4.0):
        DECADE = TOX_CM * 1e6 / gamma
        for case, e0 in (("nominal", E0_NOMINAL), ("E0 + 2", E0_HIGH), ("variant B", e0_variant_b(gamma))):
            for v in (V_LOW, V_NOM, V_HIGH):
                t = pulse(e0, v)
                check(f"tox {tox_nm} nm, gamma {gamma}: {case}, {v} V, pulse", t, "s")
                check(f"tox {tox_nm} nm, gamma {gamma}: {case}, {v} V, array", t * ECC_BITS / 3600, "h")
TOX_CM = 8e-7
DECADE = TOX_CM * 1e6 / GAMMA

# Fifth reading: the oxide-voltage offset V_off, assumed 0 by the model within
# +-1 V (its sections 2 and 6). E = (V - V_off) / tox, so it shifts every V_bd
# rigidly. Variant B is anchored on a voltage, so its E0 takes V_off up entirely.
for v_off in (-1.0, 1.0):
    for gamma in (3.0, 3.27, 4.0):
        DECADE = TOX_CM * 1e6 / gamma
        for case, e0 in (("nominal", E0_NOMINAL), ("E0 + 2", E0_HIGH)):
            for v in (V_LOW, V_NOM, V_HIGH):
                t = pulse(e0, v - v_off)
                check(f"V_off {v_off:+g} V, gamma {gamma}: {case}, {v} V, pulse", t, "s")
                check(f"V_off {v_off:+g} V, gamma {gamma}: {case}, {v} V, array", t * ECC_BITS / 3600, "h")
        anchored = e0_variant_b(gamma) - v_off / (TOX_CM * 1e6)
        check(f"V_off {v_off:+g} V, gamma {gamma}: variant B re-anchored, 8.09 V, pulse",
              pulse(anchored, V_LOW - v_off), "s")
DECADE = TOX_CM * 1e6 / GAMMA

# Sixth reading: the 1/E law (model section 6), which has the E-model's value and
# slope at one matching point and predicts longer times below that field. Nominal
# and E0 + 2 match at (TREF, E0) as the model does. Variant B matches at its
# anchor (9.0 V, the ramp's effective time), so that it still meets the anchor.


def pulse_1e(e_match, t_match, gamma, v_cell, q=0.9999, beta=BETA_DEFECT):
    e = v_cell / (TOX_CM * 1e6)
    g = gamma * math.log(10) * e_match**2
    median = t_match * math.exp(g * (1 / e - 1 / e_match))
    return median * (-math.log(1 - q) / math.log(2)) ** (1 / beta)


check("model: 1/E nominal median pulse at 6.67 V (1 s)", pulse_1e(10, TREF, 3.0, 8 / 1.2, q=0.5), "s", low=0.99, high=1.01)
for gamma in (3.0, 3.27, 4.0):
    t_anchor = 1 / (gamma * math.log(10) / TOX_CM / 1e6)
    points = (("nominal", E0_NOMINAL, TREF), ("E0 + 2", E0_HIGH, TREF),
              ("variant B", 9.0 / (TOX_CM * 1e6), t_anchor))
    for case, e_match, t_match in points:
        for v in (V_LOW, V_NOM, V_HIGH):
            t = pulse_1e(e_match, t_match, gamma, v)
            check(f"1/E, gamma {gamma}: {case}, {v} V, pulse", t, "s")
            check(f"1/E, gamma {gamma}: {case}, {v} V, array", t * ECC_BITS / 3600, "h")

TOX_CM = 6.39e-7
DECADE = TOX_CM * 1e6 / 3.0
check("tox 6.39 nm, V_off -1 V: intact cell breaks down in 1 s, nominal, median", v_bd(E0_NOMINAL, 1.0, 0.5) - 1.0, "V")
TOX_CM = 8e-7
DECADE = TOX_CM * 1e6 / GAMMA

print("# OTP pump load (DR-0004)")
# gf180-charge-pump layout/hv README: lowest whole-hold output at low_line.
for gamma in (3.0, 4.0):
    for load, v in (("0.5 mA", 7.82), ("1.0 mA", 7.21)):
        check(f"gamma {gamma}: pulse time factor, {load} load instead of 250 uA", 10 ** ((V_LOW - v) * gamma / (TOX_CM * 1e6)), "x")
check("250 uA shared by every cell of the array", 250e-6 / ECC_BITS * 1e9, "nA")

print("# OTP coverage of the 100 s reach (DR-0004)")
check("pulse time factor, defect bound over intrinsic spread, 99.99 % of cells",
      pulse(E0_HIGH, V_LOW) / pulse(E0_HIGH, V_LOW, beta=BETA), "x")
AREA_FACTOR = (1 / 0.28) ** (1 / BETA_DEFECT)  # 1.0 x 0.28 um cell instead of 1 um2
for gamma in (3.0, 3.27, 4.0):
    DECADE = TOX_CM * 1e6 / gamma
    # Pump load: the lowest whole-hold output at each recorded load point.
    for load, v in (("250 uA", V_LOW), ("0.5 mA", 7.82), ("1.0 mA", 7.21)):
        for case, e0 in (("E0 + 2", E0_HIGH), ("variant B", e0_variant_b(gamma))):
            t = pulse(e0, v)
            check(f"gamma {gamma}: {case}, {load}, pulse", t, "s")
            check(f"gamma {gamma}: {case}, {load}, pulse, 0.28 um2 cell", t * AREA_FACTOR, "s")
    # Variant B's one input that is not the foundry's: the ramp behind 9.0 V.
    for rate in (0.01, 100.0):
        for v in (V_LOW, V_NOM, V_HIGH):
            t = pulse(e0_variant_b(gamma, rate), v)
            check(f"gamma {gamma}: variant B at {rate:g} V/s, {v} V, pulse", t, "s")
            check(f"gamma {gamma}: variant B at {rate:g} V/s, {v} V, array", t * ECC_BITS / 3600, "h")
        t_match = rate ** -1 / (gamma * math.log(10) / TOX_CM / 1e6)
        t = pulse_1e(9.0 / (TOX_CM * 1e6), t_match, gamma, V_HIGH)
        check(f"1/E, gamma {gamma}: variant B at {rate:g} V/s, 9.5 V, pulse", t, "s")
        check(f"1/E, gamma {gamma}: variant B at {rate:g} V/s, 9.5 V, array", t * ECC_BITS / 3600, "h")
# The 1/E law under load, E0 + 2.
for gamma in (3.0, 3.27, 4.0):
    for load, v in (("0.5 mA", 7.82), ("1.0 mA", 7.21)):
        check(f"1/E, gamma {gamma}: E0 + 2, {load}, pulse", pulse_1e(E0_HIGH, TREF, gamma, v), "s")
DECADE = TOX_CM * 1e6 / GAMMA
for rate in (0.01, 100.0):
    check(f"variant B at {rate:g} V/s, median cell, at 8.53 V", pulse(e0_variant_b(GAMMA, rate), 8.53, 0.5), "s")

print("# OTP unselected-cell exposure (DR-0004)")
# A cell on a shared line takes every pulse given to its neighbours on that line.
NEIGHBOURS = 127
LADDER = 1 + 10 + 100  # s, one neighbour that needs all three pulses
for name, t in (("1 ms pulses", 1e-3), ("1 s pulses", 1.0), ("80 s pulses", 80.0), ("the whole retry ladder", LADDER)):
    check(f"half-select time, {NEIGHBOURS} neighbours, {name}", NEIGHBOURS * t, "s")
TOX_CM = 6.39e-7
DECADE = TOX_CM * 1e6 / GAMMA
for t in (NEIGHBOURS * 1.0, NEIGHBOURS * LADDER):
    check(f"tox 6.39 nm: V for {t:g} s, nominal, median", v_bd(E0_NOMINAL, t, 0.5), "V")
TOX_CM = 8e-7
DECADE = TOX_CM * 1e6 / GAMMA

print("# OTP retention of unprogrammed cells (DR-0004)")
# The sibling's S3 screen (model section 5.3): 3.63 V DC, E0 nominal, 1e-4 failing
# over 1e7 um2, 10 years. The model scales the intrinsic shape with thickness
# (0.4 per nm, 3.2 at 8 nm); 3.2 held is also shown. Our array: 1 um2 per cell.
for tox_nm in (8.0, 6.39):
    TOX_CM = tox_nm * 1e-7
    for gamma in (2.0, 3.0, 3.27, 4.0):
        DECADE = TOX_CM * 1e6 / gamma
        for beta in dict.fromkeys((0.4 * tox_nm, BETA)):
            for area, name in ((1e7, "1e7 um2"), (ECC_BITS, "our 11264 um2")):
                t = pulse(E0_NOMINAL, 3.63, q=1e-4, beta=beta) / area ** (1 / beta)
                check(f"tox {tox_nm} nm, gamma {gamma}, beta {beta:.3g}: life at 3.63 V, {name}",
                      t / (365.25 * 86400), "years")
                if (tox_nm, gamma, area) == (8.0, 3.0, 1e7):
                    check("model: S3 lifetime at gamma 3 (9.99e6 s)", t, "s", low=9.9e6, high=10.1e6)
TOX_CM = 8e-7
DECADE = TOX_CM * 1e6 / GAMMA

print("# OTP error correction (DR-0004)")
# Bad bits independent, same rate in both directions. A 22-bit word fails on two.
for rate in (1e-3, 1e-4, 1e-5):
    word = 1 - (1 - rate) ** (WORD + 6) - (WORD + 6) * rate * (1 - rate) ** (WORD + 5)
    check(f"parts with a bad bit, 1 bad bit in {1 / rate:.0e}, no check bits", 1 - (1 - rate) ** BITS, "x")
    check(f"parts with an uncorrectable word, 1 bad bit in {1 / rate:.0e}, six check bits", 1 - (1 - word) ** WORDS, "x")
# The programming check reads raw bits. Pass rule: at most one wrong bit per word.
rate = 1e-4
n = WORD + 6
spent = WORDS * n * rate * (1 - rate) ** (n - 1)
check("words per part with their correction used, 1 bad bit in 1e+04", spent, "words")
check("chance one later bad bit lands in such a word", spent * (n - 1) / ECC_BITS, "x")
for rate in (1e-4, 1e-5):
    check(f"parts rejected if any raw bit is wrong, 1 bad bit in {1 / rate:.0e}", 1 - (1 - rate) ** ECC_BITS, "x")
# The valid flag has no check bits. It counts only if all its cells read blown.
for cells in (1, 2):
    check(f"parts with the flag set unasked, 1 bad bit in 1e+03, {cells} independent cell(s)", 1e-3 ** cells, "x")

if failures:
    sys.exit("bound does not cover: " + ", ".join(failures))
