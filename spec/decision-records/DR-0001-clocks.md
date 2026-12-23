# DR-0001: Clocks and rated temperature

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: the 8 MHz system clock and decisions 2 and 4 (rows C2, C3, T1).
  - **Not ratified**: decision 1, with the clock figures with or without
    calibration (T2 to T4; open row O1), decision 3 and the reset time-out (T5, T6; O2), the wake time
    (T7; O11) and all stretch entries.
- **Date**: 2026-12-23
- **Rows**: C2, C3, T1 to T7

## Decision

1. The main clock is `gf180-rcosc` (48 MHz) divided by 6. After calibration it
   holds ± 3 % at 27 °C and ± 11 % from −40 to 85 °C, at 3.0 to 3.6 V.
2. The part is rated at 8 MHz. Its logic must close timing at 15 MHz, up to 125 °C,
   to outrun the clock of a part with no calibration byte. This figure is fixed.
   If the uncalibrated clock turns out faster, the oscillator or its default code
   has to change, not the logic.
3. The watchdog has its own small, untrimmed oscillator: 75 to 225 kHz.
4. The part is rated to 85 °C. Logic and SRAM are also simulated to 125 °C.

## Evidence

- **Main clock.** The data sheet promises ± 10 % from the factory and ± 1 % if
  the user calibrates at a fixed voltage and temperature (DS p. 126). The
  sibling's budget is −2.9/+2.0 % at 27 °C and −10.8/+8.8 % over −40 to 85 °C.
  Both are stated for 3.0 to 3.6 V, which is our supply range (C1).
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
- **Why 15 MHz.** The fast end above is an estimate from an open row, so the
  logic bound needs room over it. 15 MHz is 11 % above 13.5 MHz and 7 % above
  the T4 limit of 14 MHz. After reset the documented divide-by-8 (DS p. 29) also
  applies, but a program can switch it off.
- **Can the logic do 15 MHz?** By estimate, yes. It is not timing closure of
  this design. We synthesized and placed a stand-in for the core's longest paths
  ([`timing-estimate/`](../timing-estimate/)) at all five corner pairs below,
  with the SRAM macro's own timing and an assumed 200 fF on each of its inputs.
  It has no interrupts, timer or programming port, an ideal clock, no clock tree
  and no routing.

  | Corner | 7-track setup / hold slack (*est.*) | 9-track setup / hold slack (*est.*) |
  |---|---|---|
  | ss, 125 °C | 11.7 / 3.08 ns | 19.5 / 2.41 ns |
  | ss, −40 °C | 28.3 / 2.16 ns | 33.5 / 1.66 ns |
  | tt, 25 °C | 38.9 / 1.51 ns | 41.3 / 1.20 ns |
  | ff, −40 °C | 43.0 / 0.84 ns | 43.6 / 0.69 ns |
  | ff, 125 °C | 41.1 / 1.20 ns | 42.0 / 1.00 ns |

  An earlier run with a newer tool build gave 8.2 ns at the worst corner, not
  11.7. We plan on the lower figure. The SRAM takes at most 6.7 ns from clock to
  data (ss, 125 °C, 2.97 V, 100 fF). 16 MHz would have left the 7-track library
  only 4 ns in that earlier run for everything the estimate leaves out, so we did
  not choose it.
- **Corners for the timing check.** The cell libraries and the SRAM macro were
  characterised at slightly different supplies. We pair them as
  `gf180-riscv-soc` plans to: each macro view goes with the nearest library
  corner, and the offset is stated, with no derating or interpolation.

  | Corner | Cell library view | SRAM view (`sram_256x32__…`) | SRAM offset |
  |---|---|---|---|
  | ss, −40 °C | `ss_n40C_3v00` | `ss_n40C_2v97` | −30 mV |
  | ss, 125 °C | `ss_125C_3v00` | `ss_125C_2v97` | −30 mV |
  | tt, 25 °C | `tt_025C_3v30` | `tt_025C_3v30` | none |
  | ff, −40 °C | `ff_n40C_3v60` | `ff_n40C_3v63` | +30 mV |
  | ff, 125 °C | `ff_125C_3v60` | `ff_125C_3v63` | +30 mV |

  At the slow corners the SRAM view is at the lower supply, so it is the slower
  and safer choice for setup. At the fast corners it is faster, which is the
  safer choice for hold. The SRAM views come from schematic simulation without
  wire parasitics. Both cell libraries, 7-track and 9-track, have these corners.
  The choice between them is not made here; the starter request in `flow/` names
  the 9-track one.
- **Watchdog.** Dividing the main clock would work, but `gf180-rcosc` draws
  hundreds of microamps, which defeats power-down. It also has no enable input
  (its DR-0024), so even a stopped clock leaves that current flowing (O11). With
  the same resistor and capacitor spread, an untrimmed 128 kHz oscillator spans
  83 to 217 kHz (*est.*). The reset time-out of 8,192 cycles then stays inside the documented
  32 to 128 ms.
- **Temperature.** The data sheet's electrical tables stop at 85 °C (DS
  pp. 124–128), and so does the sibling's accuracy budget.

## Consequences

Serial code needs a calibrated clock, and over the full temperature range even
that may not be enough. An external clock on CLKI has no such limit.
A second oscillator is new design work; no sibling provides one (O2).
