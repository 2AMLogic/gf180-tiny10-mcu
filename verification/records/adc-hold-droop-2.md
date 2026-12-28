# Droop of the ADC's held charge at slow clocks

- **Date**: 2026-12-25
- **Supersedes**: the longest hold that [`adc-hold-droop.md`](adc-hold-droop.md) covers. It took
  the hold from an 8 MHz clkI/O, the fastest rated one. The slowest clock is the worst case.
- **Deck**: [`adc-hold-droop-2.sp`](adc-hold-droop-2.sp), with its output in
  [`adc-hold-droop-2.txt`](adc-hold-droop-2.txt). The circuit, models and corner of the first
  record (ff, 125 C, 3.6 V), run to 3.8 s. Run it the same way.

## The longest hold

The hold is 8.5 ADC clocks, at most prescale 128, and clkI/O is its source divided by up to
256 (`CLKPSR`):

| Source | clkI/O | Longest hold |
|---|---|---|
| 8 MHz, `CLKPSR` as at reset (divide by 8) | 1 MHz | 1.09 ms |
| 8 MHz, divide by 256 | 31.25 kHz | 34.8 ms |
| 128 kHz, divide by 256 | 500 Hz | 2.18 s |
| 75 kHz (the low end of T5), divide by 256 | 293 Hz | 3.71 s |
| CLKI | any | no bound |

There is also no bound if the ADC's clock stops during a conversion, by standby, power-down or
`PRADC`: the sample stays on the plate until the clock returns. A hold of 152 us or less needs
an ADC clock of 56 kHz or more.

## Result

Change of the plate voltage in mV, counted from its value at 1 us in the first record's
output (the long run saves no point that early, so its own 1 us measures report errors). The
152 us column repeats that record's run within 0.06 mV.

| Plate held at (V) | 152 us | 1.09 ms | 34.8 ms | 2.18 s | 3.71 s |
|---|---|---|---|---|---|
| 0 | 33.9 | 91.0 | 220 | 802 | 1058 |
| 0.1 | 3.5 | 20.1 | 123 | 702 | 959 |
| 0.3 | 0.07 | 0.47 | 14.5 | 532 | 782 |
| 1.8 | 0.01 | 0.07 | 2.2 | 125 | 197 |
| 3.3 | -0.02 | -0.12 | -3.8 | -196 | -306 |
| 3.5 | -0.49 | -3.4 | -52 | -330 | -450 |
| 3.6 | -7.4 | -35 | -143 | -429 | -549 |

A step of 8 bits is 14 mV at 3.6 V. At 1.09 ms the change is under 0.5 mV from 0.3 to 3.3 V,
and more than a step near a rail. At 34.8 ms it is more than a step at 0.3 V. At 2.18 s it is
more than a step at every voltage tried. **The sample does not hold over the slow clocks the
part allows.**

## Limits

- **One corner.** ff, 125 C, 3.6 V was chosen as the lowest threshold voltage, the highest
  temperature and the highest supply of the range, where an off switch should leak most. No
  sweep checks that, and there is no Monte Carlo, so the spread between dies and between the
  two sides is not known.
- The other limits of the first record apply: no extracted parasitics, bottom-plate switches,
  comparator or mismatch, and no CDAC trials.
- This is a model leakage run far longer than anything it has been checked against. Row O3
  (ADC accuracy) is open and has to settle the range of clocks and input voltages.

## Correction (2026-12-28): isolated switch contribution

The measured voltages in both records are signed excursions of one stationary
plate driven by the isolated off top-plate switch. This supersedes the conclusion
that the sample fails to hold at slow clocks. Both plates integrate other signed
currents, which can reinforce or cancel the measured contribution. O3 needs the
net differential excursion during CDAC switching. See
[DR-0008](../../spec/decision-records/DR-0008-adc-sequencer-source.md).
