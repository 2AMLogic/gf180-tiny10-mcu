# DR-0001: Clocks and rated temperature

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: decision 4 (rows C2, C3).
  - **Not ratified**: decision 2 with the 8 MHz rating (T1; open row O13), decision 1, with the clock figures with or without
    calibration (T2 to T4; open row O1), decision 3 and the reset time-out (T5, T6; O2), the wake time
    (T7; O11) and all stretch entries.
- **Date**: 2026-12-23
- **Rows**: C2, C3, T1 to T7

## Decision

1. The main clock is `gf180-rcosc` (48 MHz) divided by 6. After calibration it
   holds ± 3 % at 27 °C and ± 11 % from −40 to 85 °C, at 3.0 to 3.6 V.
2. The proposed system clock rating is 8 MHz. Its logic must close timing at 15 MHz, up to 125 °C
   at the ss, tt and ff library corners,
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
  fast end keeps the schematic centre, 48 MHz, and is taken at 125 °C: 13.5 MHz
  (*est.*).
- **Why the fast end does not start from 48.75 MHz.** That is not a centre. It is
  the fastest of the record's 27 points, so it already holds the process, supply
  and −40 to 85 °C spread. Carried on from 85 to 125 °C it gives 8.5 MHz. If the
  whole hand spread is stacked on it all the same, the result is 13.75 MHz: still
  under 14 MHz, but 15 MHz is then only 9 % above it, not 10 %.
- **Why 15 MHz.** The fast end above is an estimate from an open row, so the
  logic bound needs room over it. 15 MHz is 11 % above 13.5 MHz and 7 % above
  the T4 limit of 14 MHz. After reset the documented divide-by-8 (DS p. 29) also
  applies, but a program can switch it off.
- **Can the logic do 15 MHz?** Not yet, so decision 2 and row T1 are not
  ratified (O13). We synthesized the core in `rtl/` with the SRAM macro, placed
  it, built a clock tree and routed it globally
  ([`timing-estimate/`](../timing-estimate/), run 3). Slack at 66.7 ns, *est.*:

  | Corner | 7-track setup / hold | 9-track setup / hold |
  |---|---|---|
  | ss, 125 °C | **−1.80** / 2.14 ns | **−0.76** / 1.68 ns |
  | ss, −40 °C | 7.98 / 1.34 ns | 7.94 / 1.00 ns |
  | tt, 25 °C | 13.01 / 0.81 ns | 12.73 / 0.61 ns |
  | ff, −40 °C | 18.64 / 0.24 ns | 18.38 / 0.04 ns |
  | ff, 125 °C | 14.80 / 0.55 ns | 14.64 / 0.43 ns |

  Between registers alone, the SRAM included, the slowest corner has −1.22 ns
  with 7-track cells and 3.86 ns with 9-track cells. The other paths rest on an
  assumed 20 ns outside the core. The 27.7 ns in
  [`core-area.json`](../../verification/records/core-area.json) does not answer
  the question: it is the mapper's figure for the slowest module alone, the ALU,
  without the SRAM, wires or a clock tree, and mapped for 125 ns. The earlier
  stand-in runs showed margin; run 3 replaces them.
- **Can the logic do 15 MHz now?** Not shown, so decision 2 and row T1 are
  still not ready. Estimate run 9 of 2026-12-28, before detailed routing, has
  0.96 ns (7-track) and 0.13 ns (9-track) of setup slack between registers at
  ss, 125 °C in the flow, and a worst setup slack of 2.12 and 1.23 ns from
  `klt sta` on the same layouts, against 0.96 and 0.13 ns in the flow. It applies
  no timing derate and assumes 0.5 ns of clock uncertainty, and a 5 % derate
  would be about 3 ns, more than any of these figures. It estimates the read loop
  through `io_addr` and `io_rdata` at −1.28 and −3.43 ns. The delays it assumes
  for the peripherals are unverified requirements. The flow logs show hold repair
  cells on the worst setup path and the worst read-loop capture path in each
  library. The multiplexer delay assumed for the read loop is optimistic (run 9).
  The read loop figure is a composite, worst-case estimate.
  The latest `io_addr` bit arrives 38 to 40 ns after the top-level clock edge,
  already too late to guarantee `io_rdata` within 12 ns of the reference
  flip-flop's clock edge. The estimate does not time the system control or the
  gated clock. It replaces run 8, which timed the core before a fix to the stack
  strobes.
- **Which cell library?** Open. `flow/` and the estimate use 9-track. At 15 MHz
  and ss, 125 °C, the 9-track read loop met its budget in run 7. Both libraries
  missed in runs 8 and 9, with a smaller shortfall for 7-track in run 9.
  The [flow logs](../timing-estimate/) give these slacks.

  | Run | 7-track read-loop slack (ns) | 9-track read-loop slack (ns) |
  |---|---:|---:|
  | 7 | −2.53 | +2.27 |
  | 8 | −1.52 | −0.33 |
  | 9 | −1.28 | −3.43 |

  Area favours 7-track. At 60 % cell use the core and
  NVM registers take 76 % of DR-0005's digital allowance with 7-track cells and
  94 % with 9-track cells, before the timer, ports, programming port and system
  control. That leaves 0.016 mm², about 9,700 µm² of 9-track cells, for those
  blocks, which this figure does not measure; if they do not fit in it, 9-track
  does not fit DR-0005. The sibling `gf180-riscv-soc` names 7-track as its target and 9-track
  as its fallback on this PDK (its `spec/soc.md`, Part B, and
  `cell-library-decision.md`), with the same five corners. Leaving the choice open
  here neither adopts nor rejects that. The sibling takes 9-track only by a
  decision record. The 9-track default here is not one, and this record does not
  justify it. A decision record has to choose before
  row T1 is ratified, and has to say why if it differs.
- **The 8 MHz rating and the logic bound.** The ATtiny10 is our binary-compatibility
  reference. Its industrial grade (−40 to 85 °C) supports an 8 MHz CPU clock
  throughout C1 (3.0 to 3.6 V). This is the basis for our proposed rating.
  See Microchip DS40002060A, pp. 2 and 12 and Figure 17-1 on p. 125.

  For the extended-temperature grade at 125 °C, the CPU limit is about 6.7 MHz
  at 3.0 V and reaches 8 MHz at 3.6 V. Its 10 MHz ordering grade requires a
  supply above C1. The external clock input (CLKI) accepts 8 MHz from 2.7 V.
  The system prescaler can divide that input before it reaches the CPU
  (DS40002060A, p. 29), so the pin can accept a faster clock than the CPU can
  run. The CPU curve therefore governs the speed comparison. See Figure 1-1
  on p. 3 (CPU) and Table 1-3 on p. 4 (CLKI) of
  [Atmel 8127D, Appendix A](https://ww1.microchip.com/downloads/en/DeviceDoc/8127_125.pdf).

  Running the logic at 8 MHz across all of C1 at 125 °C is this design's open
  T1 target. Run 8 uses 66.7 ns for the separate 15 MHz logic requirement.
  Verifying the proposed 8 MHz rating directly would require a 125 ns run.
  For market context, the newer 8-pin ATtiny202-SSF is rated at 16 MHz from
  2.7 V over −40 to 125 °C (ATtiny202/204/402/404/406 data sheet, online
  edition, ordering information, §35.1).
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
