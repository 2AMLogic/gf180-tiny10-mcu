# spec

- [`target-spec.md`](target-spec.md): what the chip must do, the open rows, and
  the known differences from the ATtiny10. **Status: partially
  ratified once pull request #11 is ratified and merged; proposed until then.**
  Open rows O1 to O14 and all stretch entries are not ratified.
- [`decision-records/`](decision-records/): why each bound was chosen.
- [`calc.py`](calc.py): the arithmetic. `python3 spec/calc.py` fails if a bound
  stops covering its estimate.
- [`conformance-set.md`](conformance-set.md): the programs that row D3 is judged
  by. Items can be added; removing or weakening one needs a decision record.
- [`timing-estimate/`](timing-estimate/): the logic timing estimates behind row T1.

| Record | Covers | Not ratified |
|---|---|---|
| [DR-0001](decision-records/DR-0001-clocks.md) | clock accuracy, watchdog clock, rated temperature | the 8 MHz rating and 15 MHz timing (O13), main clock figures (O1), watchdog clock and reset time-out (O2), wake time (O11) |
| [DR-0002](decision-records/DR-0002-analog-blocks.md) | ADC reference, comparator, supply monitor | ADC reference and accuracy (O3), comparator (O4), reset and monitor thresholds (O5) |
| [DR-0003](decision-records/DR-0003-cpu-core.md) | CPU core, register and data memory storage, cycle counts | disputed cycle counts and `BREAK` (O10) |
| [DR-0004](decision-records/DR-0004-program-storage.md) | program loading, trim and signature bytes, OTP | load with the system clock running (O14), signature value (O12), OTP (O9) |
| [DR-0005](decision-records/DR-0005-supply-area-sources.md) | supply, area, and the sibling commits used | area (O5), package fit (O8), 5 V |
| [DR-0006](decision-records/DR-0006-timer-known-differences.md) | the timer's known differences (K24 to K28) | nothing, once pull request #63 is ratified and merged; all of it until then |
| [DR-0007](decision-records/DR-0007-programming-port.md) | proposed, not ratified: the programming port and the switch of the memory clock | all of it, with O14 |
| [DR-0008](decision-records/DR-0008-adc-sequencer-source.md) | The ADC's sequencer taken from gf180-sar-adc, and the models of the two analog blocks | no bound is changed; the clock gate's hold conditions are not met before layout (#87), and A3 is not shown with hold droop (O3) |
