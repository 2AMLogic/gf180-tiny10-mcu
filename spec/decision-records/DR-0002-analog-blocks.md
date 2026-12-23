# DR-0002: ADC reference, comparator and supply monitor

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: the ADC's 8-bit result, its channels and its conversion timing
    (rows A1, A2).
  - **Not ratified**: the ADC reference, input range, accuracy and on-chip V_CM
    (A1, A3 to A5; open row O3), the comparator (A6, A7; O4), and the reset and
    supply monitor thresholds (A8, A9; O5).
- **Date**: 2026-12-23
- **Rows**: A1 to A9

## Decision

1. **ADC.** Use the top 8 bits of `gf180-sar-adc`. The supply is the reference,
   as on the ATtiny10 (DS p. 91). V_CM is half the supply, made on chip.
2. **Comparator.** Use `gf180-comparator`, sampled on every I/O clock. The
   sample takes the place of the first synchronizer stage.
3. **Supply monitor.** Keep the reset thresholds of `gf180-temp-por`. Add one
   threshold of our own at 2.67 to 2.93 V for level 2. Levels 1 and 3 have no useful
   threshold at 3.3 V.

## Evidence

- **ADC rate.** 15 kSPS needs an ADC clock of at least 195 kHz, and the
  documented limit for full resolution is 200 kHz (DS p. 93). Both prescalers
  divide by powers of two (DS pp. 32, 102), so an 8 MHz system clock gives
  125 kHz (9.6 kSPS) or 250 kHz, never 200 kHz. An external 6.4 MHz clock and
  prescale 32 give 200 kHz. The same limits apply to the ATtiny10.
- **ADC channels.** The external clock comes in on PB1, which is also ADC
  channel 1 (DS pp. 8, 58). PB2 and channel 2 carry the clock *output*, CLKO
  (DS p. 59). So 15 kSPS is available on three channels, 9.6 kSPS on four.
- **ADC speed.** One conversion leaves 9.5 ADC clocks after sampling. At 200 kHz
  that is 47.5 µs for the sibling's 12 remaining clocks, about 4 µs each. The
  sibling is designed for 62.5 ns.
- **ADC source.** A 10 kΩ source and 21 pF settle for 35 time constants in the
  sampling time (*est.*). V_CM settles if its source is below about 8.7 kΩ
  (*est.*).
- **ADC error.** Half an LSB of quantization, 0.13 of INL, 0.5 of offset and
  0.25 of gain add to 1.4 LSB at 8 bits (*est.*). The offset and gain terms are
  the sibling's limits. The rows it misses, ENOB and SFDR, are set for 10-bit use.
- **ADC droop, not in that sum.** The sampled charge leaks between bit trials. The
  sibling records at least 0.136 LSB at 10 bits, at 125 °C and its own clock. Our
  clock is about 63 times slower, which would be about 2 LSB at 8 bits if it
  scales in proportion (*est.*). It should be smaller at 85 °C. The sibling has
  since [tried one case](https://github.com/2AMLogic/gf180-sar-adc/issues/1359) and saw much less, but not as a recorded result, and the
  PDK models leave out junction leakage. So ± 2 LSB may not hold (O3).
- **ADC gap.** The sibling expects 40 nF on V_REF and V_CM and at least 100 pF on
  each input. We have no pins for them. Nobody has simulated it without them (O3).
- **Data sheet conflict.** INL is 0.5 LSB on p. 91 and 1.0 LSB on p. 128. We use
  the table on p. 128.
- **Comparator.** The documented status bit already lags by 1 to 2 clocks
  (DS pp. 89, 128), so programs that poll it see the same timing. What is lost
  is a pulse that falls between two samples.
- **Comparator offset.** The sibling's 15 mV limit is inside the documented
  40 mV (DS p. 128). Its offset result, 3.0 to 3.8 mV, comes from the schematic
  at 1.65 V, includes a hand estimate for the load resistors, and leaves out
  kickback. The two together, from a real source, may
  pass 15 mV, so the whole row stays open (O4).
- **Comparator rate.** The sibling measured kickback for one decision, into 1 kΩ,
  and missed its limit (8.5 to 14.6 mV against 5 mV). Nothing shows that an input
  recovers within one I/O clock, so the sampling rate stays open (O4).
- **Monitor.** Reset can assert as high as 2.63 V and the supply can be as low as
  3.0 V. The new threshold sits between them, 40 mV above the first and 70 mV
  below the second. The
  documented level 2 is 2.5 V typical and level 3 is 3.7 V typical (DS p. 127).
  The first is inside our reset range; the second is above our supply.
- **Who builds the monitor.** We asked `gf180-temp-por`, and it
  [declined for now](https://github.com/2AMLogic/gf180-temp-por/blob/4803d8a6d4bab981dc4eeea406dd21b8201152af/spec/decision-records/DR-034-supply-monitor-refusal.md): its reset comparator is known to trip early when
  the supply falls fast, and our request gave no clearing level or fall rate. So
  the threshold needs its own design, and those two limits, before O5 can close.

## Rejected

A continuous comparator of our own would remove difference K11, but it would be
a second design of a block that exists. Reopen this if a test program needs it.
