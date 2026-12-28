# Droop of the ADC's held charge over a conversion

- **Date**: 2026-12-24
- **Why**: the pinned analog block holds its sample on a floating top plate from the sampling
  instant to the last decision. Here that is up to 9.5 ADC clocks: 76 us at prescale 64 and
  152 us at prescale 128, from 8 MHz.
- **Deck**: [`adc-hold-droop.sp`](adc-hold-droop.sp), with its output in
  [`adc-hold-droop.txt`](adc-hold-droop.txt). ngspice 47, the gf180mcu models of open_pdks
  `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`, one corner: ff, 125 C, 3.6 V.
- **What is modelled**: one side's 18.254 pF and its off top-plate switch, with the device
  sizes of the extracted block. The plate is released at one voltage and nothing else moves.
- **Result**: the change of the plate voltage, counted from 1 us (before that the simulator's
  initial condition settles).

| Plate held at (V) | Change by 76 us (mV) | Change by 152 us (mV) |
|---|---|---|
| 0 | 20.6 | 33.9 |
| 0.1 | 1.8 | 3.5 |
| 0.3 | 0.03 | 0.07 |
| 1.8 | below 0.01 | 0.01 |
| 3.3 | -0.01 | -0.02 |
| 3.5 | -0.24 | -0.49 |
| 3.6 | -3.9 | -7.4 |

For scale, at 3.6 V a step of 10 bits is 3.5 mV and a step of 8 bits is 14 mV. So from 0.3 V
to 3.3 V the droop is small against either. Near a rail it is not.

**Limits**: one corner, expected to be the leakiest but not shown to be; no extracted
parasitics, bottom-plate switches, comparator or mismatch; the CDAC's trials, which move the
plate during a real conversion, are not simulated. Nothing is shown for a hold longer than
152 us, which a slower clkI/O gives. The accuracy of the converter is row O3, which is open.

## Correction (2026-12-25): the longest hold

The interval above, up to 9.5 ADC clocks, is too long. The last decision is taken at the
end of phase 13, 12 ADC clocks after the start, and sampling is at 3.5: **8.5 ADC clocks**,
68 us at prescale 64 and 136 us at prescale 128, from 8 MHz. The simulated figures are not
changed, and the 76 us and 152 us columns bound the two cases from above.

## Superseded (2026-12-25): the longest hold is at the slowest clock

The holds above are from an 8 MHz clkI/O. Slower clocks hold far longer:
[`adc-hold-droop-2.md`](adc-hold-droop-2.md).
