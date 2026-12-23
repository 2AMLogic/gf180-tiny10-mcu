# spec

- [`target-spec.md`](target-spec.md): what the chip must do, the open rows, and
  the known differences from the ATtiny10. **Status: proposed.**
- [`decision-records/`](decision-records/): why each bound was chosen.
- [`calc.py`](calc.py): the arithmetic. `python3 spec/calc.py` fails if a bound
  stops covering its estimate.

| Record | Settles |
|---|---|
| [DR-0001](decision-records/DR-0001-clocks.md) | clock accuracy, watchdog clock, rated temperature |
| [DR-0002](decision-records/DR-0002-analog-blocks.md) | ADC reference, comparator, supply monitor |
| [DR-0003](decision-records/DR-0003-cpu-core.md) | CPU core and cycle counts |
| [DR-0004](decision-records/DR-0004-program-storage.md) | program loading, trim and signature bytes, OTP |
| [DR-0005](decision-records/DR-0005-supply-area-sources.md) | supply, area, and the sibling commits used |
