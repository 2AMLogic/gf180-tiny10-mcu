# DR-0001: Clocks and rated temperature

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: decisions 2 and 4, and dividing `gf180-rcosc` by 6 (rows C2,
    C3, T1, T4, T6, T7).
  - **Not ratified**: the accuracy figures in decision 1 (T2, T3; open row O1),
    decision 3 (T5; O2) and all stretch entries.
- **Date**: 2026-12-23
- **Rows**: C2, C3, T1 to T7

## Decision

1. The main clock is `gf180-rcosc` (48 MHz) divided by 6. After calibration it
   holds ± 3 % at 27 °C and ± 11 % from −40 to 85 °C, at 3.0 to 3.6 V.
2. Logic timing closes at 13 MHz, although the part is rated at 8 MHz.
3. The watchdog has its own small, untrimmed oscillator: 75 to 225 kHz.
4. The part is rated to 85 °C. Logic, SRAM and reset are also simulated to 125 °C.

## Evidence

- **Main clock.** The data sheet promises ± 10 % from the factory and ± 1 % if
  the user calibrates at a fixed voltage and temperature (DS p. 126). The
  sibling's budget is −2.9/+2.0 % at 27 °C and −10.8/+8.8 % over −40 to 85 °C.
  Both are stated at 3.0 to 3.6 V, slightly narrower than our supply range.
  Our bounds enclose it, so the part is close to the factory figure but cannot
  match the ± 1 % one.
- **The sibling is not there yet.** Its accuracy rows are recorded as not met,
  and the extracted clock runs 27 to 32 % slow at a fixed trim code. The rows
  stay open (O1).
- **13 MHz.** Untrimmed, the sibling spans −27.7/+47.6 %. With temperature and
  supply added, the divided clock spans 5.2 to 12.8 MHz (*est.*). A freshly
  powered part has no calibration, so its logic must survive the fast end.
  After reset the documented divide-by-8 (DS p. 29) also applies.
- **Watchdog.** Dividing the main clock would work, but `gf180-rcosc` draws
  hundreds of microamps, which defeats power-down. With the same resistor and
  capacitor spread, an untrimmed 128 kHz oscillator spans 83 to 217 kHz
  (*est.*). The reset time-out of 8,192 cycles then stays inside the documented
  32 to 128 ms.
- **Temperature.** The data sheet's electrical tables stop at 85 °C (DS
  pp. 124–128), and so does the sibling's accuracy budget.

## Consequences

Serial code needs a calibrated clock, and over the full temperature range even
that may not be enough. An external clock on CLKI has no such limit.
A second oscillator is new design work; no sibling provides one (O2).
