# Target specification

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: C1 to C3, D1 to D12 except the disputed timings below, T1, T4,
    T6, T7, A1, A2, A6, A7 (at 1.65 V only) and A13.
  - **Not ratified**: `BREAK` (D1), the cycle counts marked *open* in D2 and the
    return from interrupt (D6). Microchip's documents disagree on them.
  - **Not ratified**: T2, T3, T5, A3 to A5, A7 away from 1.65 V, A8 to A12 and
    A14. Their bounds are proposals, marked *open* in the tables. Section 5
    says what would settle each one.
  - **Not ratified**: every stretch entry, and open rows O1 to O10.
- **Date**: 2026-12-23 (issue #1)
- **PDK**: gf180mcu, variant `gf180mcuD`, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`
- **Replaces**: the draft table in `README.md`

This part aims to run programs compiled for the ATtiny10 without changing them.
It is an original design. "DS" below means the ATtiny4/5/9/10 data sheet,
DS40002060A, with the page number. "DR" means a record in
[`decision-records/`](decision-records/).

Nothing here has been built or simulated. Figures marked *est.* are our
estimates; [`calc.py`](calc.py) shows the arithmetic. Sibling block figures are
those blocks' own recorded results, at the commits listed in
[DR-0005](decision-records/DR-0005-supply-area-sources.md).

## 1. Conditions

| # | Item | Bound | Stretch (not ratified) |
|---|---|---|---|
| C1 | Supply | 2.97 to 3.63 V (3.3 V ± 10 %) | 4.5 to 5.5 V |
| C2 | Rated temperature | −40 to 85 °C; every row applies here unless it says otherwise | 125 °C for every row |
| C3 | Digital logic, SRAM and reset | also simulated to 125 °C | |

## 2. Digital rows

| # | Item | Bound | How it is checked |
|---|---|---|---|
| D1 | Instructions | Every row of the DS summary table (pp. 159–160), with registers R16 to R31 only. *Open, O10:* whether `BREAK` exists. Any other opcode is undefined. | One directed test per mnemonic and addressing mode, including flags |
| D2 | Cycle counts | The DS summary, with the readings in [DR-0003](decision-records/DR-0003-cpu-core.md). *Open, O10:* `LDS` 1, `PUSH` 2, `POP` 2, `RET` and `RETI` 4, and `LD` with post-increment from program memory 3. The core sets each open count in one place. | Cycle counter in the same tests; the open counts are listed separately |
| D3 | Software compatibility | Binaries from an unmodified `avr-gcc -mmcu=attiny10` pass all of this repo's test programs | Simulation of the compiled binary |
| D4 | Program memory | 1,024 bytes; programs can read it from data address 0x4000 (DS p. 25) | Directed test, first and last byte |
| D5 | Data memory | 32 bytes at 0x0040 to 0x005F (DS p. 25) | Directed test |
| D6 | Interrupts | 11 vectors in DS order (p. 45). Response takes 4 cycles, plus 4 from sleep (DS p. 21). *Open, O10:* return takes 4. | Cycle counter, each source |
| D7 | Timer | One 16-bit timer: all documented modes, input capture, two compare outputs | Test per mode against the DS description |
| D8 | Ports | Four I/O pins with the documented direction, pull-up, toggle and break-before-make behaviour (DS pp. 51–60) | Directed test per pin |
| D9 | Sleep | Idle, ADC noise reduction, standby and power-down stop the documented clocks and wake from the documented sources (DS p. 33), except K7 | Test per mode and wake source |
| D10 | Programming | The documented programming interface on the same pins (DS p. 104), clock up to 2 MHz (DS p. 129), at C1 | Load, read back and run a program through the pins |
| D11 | Program storage | SRAM, loaded over D10 after each power-up. It survives every reset except power-on. | Load, then reset from each source |
| D12 | Configuration, calibration, signature | At the documented addresses, stored as in [DR-0004](decision-records/DR-0004-program-storage.md) | Read and write through the pins |

Stretch for D11 (not ratified): 1 KB of OTP, copied to SRAM at start-up.

## 3. Clock rows

| # | Item | Bound | How it is checked |
|---|---|---|---|
| T1 | System clock, internal or on CLKI | 8 MHz, over C1, −40 to 125 °C and all process corners | Static timing at 13 MHz, so an uncalibrated clock (T4) cannot outrun the logic |
| T2 | Main clock after calibration, 27 °C, 3.0 to 3.6 V | *Open, O1:* 8 MHz ± 3 % | Oscillator simulation, all corners |
| T3 | Main clock after calibration, −40 to 85 °C, 3.0 to 3.6 V | *Open, O1:* 8 MHz ± 11 % | Same |
| T4 | Main clock before calibration | 5.0 to 13.0 MHz (*est.* 5.2 to 12.8) | Same, at the default code |
| T5 | Watchdog clock, C1, −40 to 125 °C | *Open, O2:* 75 to 225 kHz, nominal 128 kHz (*est.* 83 to 217) | Same; it must run in power-down |
| T6 | Reset time-out | 32 to 128 ms (DS p. 127) | 8,192 watchdog clocks: 36 to 109 ms if T5 (open) holds |
| T7 | Wake from power-down | at most 10 µs plus 6 clock cycles | Simulation with the oscillator model |

Stretch for T1 (not ratified): 12 MHz on CLKI.

## 4. Analog and pin rows

| # | Item | Bound | How it is checked |
|---|---|---|---|
| A1 | ADC format | 8 bits, 4 channels, 0 V to supply, with the supply as reference | Code sweep |
| A2 | ADC speed | At least 15 kSPS at a 200 kHz ADC clock. Conversions take 13 ADC clocks, or 25 for the first (DS pp. 91–97). | Cycle counter |
| A3 | ADC total error | *Open, O3:* ± 2 LSB including quantization (*est.* 1.4) | Post-layout simulation across PVT |
| A4 | ADC linearity | *Open, O3:* INL and DNL each within ± 1 LSB | Same |
| A5 | ADC input | *Open, O3:* meets A3 from a source of up to 10 kΩ, with no external parts | Same |
| A6 | Comparator timing | Inputs sampled on every I/O clock; the result reaches the status bit within 2 I/O clocks | Mixed-signal simulation |
| A7 | Comparator offset | at most 15 mV (3 σ), both inputs at 1.65 V. *Open, O4:* any other input voltage | Sibling Monte Carlo record |
| A8 | Power-on reset | *Open, O5:* releases at 2.47 to 2.73 V rising; asserts at 2.22 to 2.63 V falling | Sibling corner record, re-run in the assembled chip |
| A9 | Supply monitor, level 2 | *Open, O5:* trips at 2.67 to 2.93 V falling | Corner simulation |
| A10 | Digital input levels | *Open, O6:* low at or below 0.3 × supply, high at or above 0.7 × supply | Pad simulation |
| A11 | Output drive | *Open, O6:* low at most 0.4 V while sinking 2 mA | Pad simulation |
| A12 | Pull-ups | *Open, O6:* 25 to 100 kΩ | Pad simulation |
| A13 | Pins | 1 PB0, 2 GND, 3 PB1, 4 PB2, 5 supply, 6 PB3/RESET (DS p. 8) | Pad order in the layout |
| A14 | AREA | *Open, O5:* at most 2.0 mm² including six pads (*est.* 1.75). Stretch (not ratified): 1.5 mm² | Measured on the final layout |

## 5. Open rows

None of these is ratified. Each has a proposed bound that current evidence does
not support, or no bound yet. None of them blocks the digital core.

| # | Row | Why it is open | What closes it |
|---|---|---|---|
| O1 | T2, T3 | `gf180-rcosc` does not meet its own accuracy rows after layout | A sibling record that meets them |
| O2 | T5 | No sibling makes a low-power 128 kHz clock | A design and its decision record |
| O3 | A3 to A5 | `gf180-sar-adc` is characterised with external reference parts and a low-resistance source, which a 6-pin part cannot have | A simulation in our conditions, with on-chip V_CM |
| O4 | A7 away from 1.65 V | `gf180-comparator` is characterised at one input voltage, and its kickback misses its own target | Offset against input voltage, and kickback into 10 kΩ |
| O5 | A8, A9, A14 | `gf180-temp-por` has no version without the temperature sensor, and only one threshold | A reset-only layout with a second threshold, or our own recorded design |
| O6 | A10 to A12 | `gf180-io-ring` has no pad that is both analog and digital, and is not ESD-rated | Such a pad, and a stated ESD target |
| O7 | Supply current | No bound. Leakage of the SRAM and logic in power-down is unknown. | Post-synthesis leakage, then a bound by decision record |
| O8 | Fit in a SOT-23-6 package | The package body is 1.60 mm wide (DS p. 161); no assembly house rules are in hand | Die size limits from an assembler |
| O9 | OTP (stretch) | See [DR-0004](decision-records/DR-0004-program-storage.md) | The three results listed there |
| O10 | `BREAK` in D1; the listed counts in D2; the return in D6 | The data sheet and the newer instruction set manual disagree (DR-0003). We build to the data sheet. | A timing measurement on a real part, or better public evidence |

## 6. Known differences from the ATtiny10

This is the one list. Add to it when a test finds another. Figures here that
come from an open row are proposals too.

| # | ATtiny10 | This part | Who notices |
|---|---|---|---|
| K1 | Flash, keeps its program | SRAM, reloaded after each power-up. The CPU stays in reset until a program is loaded. | Everyone |
| K2 | 1.8 to 5.5 V | 2.97 to 3.63 V | 5 V boards, coin cells and other batteries that fall below 2.97 V |
| K3 | Programmed at 5 V | Programmed at 3.3 V. A programmer that applies 5 V may damage it. | Users of standard programmers |
| K4 | 12 V on RESET recovers a part whose reset pin is disabled | No 12 V mode. A power cycle clears that setting instead. | Programs that use PB3 as I/O |
| K5 | Signature 1E 90 03 | A different signature (DR-0004) | Programming software, which needs a new device entry |
| K6 | Up to 12 MHz at 4.5 V, and about 9.3 MHz at 3.3 V (DS p. 125) | 8 MHz | Programs that overclock through CLKI or OSCCAL |
| K7 | Wakes from power-down in 6 cycles | Up to 10 µs more | Programs that time their first instructions after waking |
| K8 | Factory calibrated to ± 10 % at 3 V, 25 °C (DS p. 126) | Calibrated only if the loader writes a calibration byte; otherwise 5 to 13 MHz | Serial and timing code |
| K9 | OSCCAL step size and range as in the DS curves | Different steps; a higher code is expected to be faster, as documented | Programs with fixed OSCCAL values |
| K10 | Watchdog clock typically 100 to 109 kHz (DS p. 149) | 75 to 225 kHz | Programs that use the watchdog as a timer |
| K11 | Comparator runs continuously | Sampled once per I/O clock; shorter pulses can be missed | Fast pulse detection |
| K12 | ADC total error 1 LSB typical (DS p. 128) | ± 2 LSB limit | Precision measurements |
| K13 | Four monitor levels, up to 4.5 V typical | Level 1 (both settings) never trips before reset; level 2 trips near 2.8 V, not 2.5 V; level 3 always reads low | Programs that use the supply monitor |
| K14 | Reset holds down to 1.1 to 1.6 V (DS p. 127) | Reset asserts at 2.22 to 2.63 V | Slow supply dips |
| K15 | Sinks 5 mA at 3 V; input high at 0.6 × supply (DS p. 124) | 2 mA; 0.7 × supply | LEDs driven from a pin |
| K16 | Lock bits block reading | Lock bits ignored; the program can be read back | Anyone relying on read protection |
| K17 | Memory words must be erased before writing | A write replaces the old value; erase commands still work | Programming software tests |
| K18 | Published supply current | Not matched; no figure yet (O7) | Battery products |
| K19 | Capacitive-touch library supported | Not supported | Touch products |
| K20 | Timing of `LDS`, `PUSH`, `POP`, `RET`, `RETI` and some program-memory loads is unclear: Microchip's documents disagree | Follows the data sheet, so it may differ from a real part (O10) | Cycle-counted code, such as delay loops and software serial ports |
