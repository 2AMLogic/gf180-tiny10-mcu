# DR-0001: Clocks and rated temperature

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: the 8 MHz system clock and decision 4 (rows C2, C3, T1).
  - **Not ratified**: decisions 1 and 2, with the clock figures with or without
    calibration (T2 to T4; open row O1), decision 3 and the reset time-out (T5, T6; O2), the wake time
    (T7; O11) and all stretch entries.
- **Date**: 2026-12-23
- **Rows**: C2, C3, T1 to T7

## Decision

1. The main clock is `gf180-rcosc` (48 MHz) divided by 6. After calibration it
   holds ± 3 % at 27 °C and ± 11 % from −40 to 85 °C, at 3.0 to 3.6 V.
2. The logic must outrun the clock of a part with no calibration byte. The
   interim timing target for builders is 14 MHz up to 125 °C.
3. The watchdog has its own small, untrimmed oscillator: 75 to 225 kHz.
4. The part is rated to 85 °C. Logic and SRAM are also simulated to 125 °C.

## Evidence

- **Main clock.** The data sheet promises ± 10 % from the factory and ± 1 % if
  the user calibrates at a fixed voltage and temperature (DS p. 126). The
  sibling's budget is −2.9/+2.0 % at 27 °C and −10.8/+8.8 % over −40 to 85 °C.
  Both are stated at 3.0 to 3.6 V, which is our supply range (C1).
  Our bounds enclose it, so the part is close to the factory figure but cannot
  match the ± 1 % one.
- **The sibling is not there yet.** Its accuracy rows are recorded as not met.
  Its post-layout record of 2026-12-19 finds the clock 27 to 32 % slow at every
  one of 27 points, at a fixed trim code: 28.30 to 48.75 MHz, or 4.7 to 8.1 MHz
  after our divider.
- **Can calibration still reach 8 MHz after layout?** For three simulated dies,
  yes. For every die, the evidence does not say.
  - The merged records (its DR-0044, DR-0056) show typical, fast and slow dies
    calibrating close to 48 MHz, but on a model with the timing resistors
    shortened by 30 %. The committed layout does not have that change.
  - Its open [PR #619](https://github.com/2AMLogic/gf180-rcosc/pull/619) uses the
    resistors as drawn. The three dies reach 47.80, 47.85 and 47.95 MHz at 27 °C
    and 3.3 V. The slow die then drifts further with supply than the sibling
    allows (5.09 points against 4.9).
  - Its open [PR #639](https://github.com/2AMLogic/gf180-rcosc/pull/639) reports
    that the resistor layout breaks two PDK design rules, so it may change again.
  - A spread of dies on the final layout is still to come (sibling issue #317).
- **Before calibration (T4).** The first draft used the schematic spread alone
  and gave 5.2 to 12.8 MHz. The extracted record falls below that. Applying the
  same spread to the extracted typical clock gives 4.0 MHz at the slow end. The
  fast end keeps the schematic centre and is taken at 125 °C: 13.5 MHz (*est.*).
- **14 MHz.** A freshly powered part has no calibration, so its logic must
  survive the fast end at the hottest temperature the logic covers. That fast
  end is an estimate from an open row, so 14 MHz stays open with it (O1). After reset
  the documented divide-by-8 (DS p. 29) also applies.
- **Watchdog.** Dividing the main clock would work, but `gf180-rcosc` draws
  hundreds of microamps, which defeats power-down. It also has no enable input
  (its DR-0024), so even a stopped clock leaves that current flowing (O11). With the same resistor and
  capacitor spread, an untrimmed 128 kHz oscillator spans 83 to 217 kHz
  (*est.*). The reset time-out of 8,192 cycles then stays inside the documented
  32 to 128 ms.
- **Temperature.** The data sheet's electrical tables stop at 85 °C (DS
  pp. 124–128), and so does the sibling's accuracy budget.

## Consequences

Serial code needs a calibrated clock, and over the full temperature range even
that may not be enough. An external clock on CLKI has no such limit.
A second oscillator is new design work; no sibling provides one (O2).
