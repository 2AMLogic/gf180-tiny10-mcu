# Target specification

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: C1 to C3, D1 to D12 except the parts below, the result
    format in A1, the conversion timing in A2, and A13. These are what the
    digital core and its tests need.
  - **Not ratified**: `BREAK` (D1), the cycle counts marked *open* in D2 and the
    return from interrupt (D6). Microchip's documents disagree on them.
  - **RATIFIED on merge of pull request #63**, after the operator ratifies it,
    and proposed until then: the timer rows K24 to K28
    ([DR-0006](decision-records/DR-0006-timer-known-differences.md)).
  - **Not ratified**: waking by the watchdog or the supply monitor and turning
    the main oscillator off (D9), pin voltages in D8 and D10, the signature's
    value (D12), a load over D10 while the system clock runs, T1 to T7, the ADC reference and input range in A1, A3 to A12
    and A14. They are marked *open* in the tables. Section 5 says what would
    settle each one.
  - **Not ratified**: the OTP plan under D11, proposed with #23 (O9), every stretch entry, and open rows O1 to O14.
- **Main limit**: the program is lost at power-off, so the first version cannot
  start on its own. Something on the board must load it at each power-up (D11).
  The OTP plan (O9) would lift this. It is not built.
- **Date**: 2026-12-23 (issue #1)
- **PDK**: gf180mcu, variant `gf180mcuD`, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`
- **Replaces**: the draft table in `README.md`

This part aims to run programs compiled for the ATtiny10 without changing them.
It is an original design. "DS" below means the ATtiny4/5/9/10 data sheet,
DS40002060A, with the page number. "DR" means a record in
[`decision-records/`](decision-records/).

Nothing here has been measured on silicon. No clock, timing, accuracy or area
bound has been shown. The timing estimate for T1 does not show its figure at
ss, 125 °C with either cell library: the read loop misses by 1.28 ns with 7-track
cells and by 3.43 ns with 9-track cells (run 9, O13). Logic simulation of the core in `rtl/` gives early results for parts of
D1, D2 and D4 to D6 ([`verification/`](../verification/README.md)); no row is
complete. Figures marked *est.* are our estimates, and figures marked *model* are
outputs of the antifuse oxide model, whose constants are assumed; [`calc.py`](calc.py) shows the arithmetic. Sibling block figures are
those blocks' own recorded results, at the commits listed in
[DR-0005](decision-records/DR-0005-supply-area-sources.md).

## 1. Conditions

| # | Item | Bound | Stretch (not ratified) |
|---|---|---|---|
| C1 | Supply | 3.0 to 3.6 V | 4.5 to 5.5 V |
| C2 | Rated temperature | −40 to 85 °C; every row applies here unless it says otherwise | 125 °C for every row |
| C3 | Digital logic and SRAM | also simulated to 125 °C | |

## 2. Digital rows

These rows are about logic. Their tests use behavioural models of the oscillators,
ADC, comparator, reset and pads, so they do not wait for the open analog rows.

| # | Item | Bound | How it is checked |
|---|---|---|---|
| D1 | Instructions | Every row of the DS summary table (pp. 159–160), with registers R16 to R31 only. *Open, O10:* whether `BREAK` exists. Any other opcode is undefined. | One directed test per mnemonic and addressing mode, including flags |
| D2 | Cycle counts | The DS summary, with the readings in [DR-0003](decision-records/DR-0003-cpu-core.md). *Open, O10:* `LDS` 1, `PUSH` 2, `POP` 2, `RET` and `RETI` 4, and `LD` with post-increment from program memory 3. The core sets each open count in one place. | Cycle counter in the same tests; the open counts are listed separately |
| D3 | Software compatibility | Binaries from an unmodified `avr-gcc -mmcu=attiny10` pass every item of the [conformance set](conformance-set.md), run on our core. Items may be added freely; removing or weakening one needs a decision record. A result that depends on an open row is reported separately and does not count as a pass. Programs that depend on real time, such as serial ports and delays, also need a calibrated clock (T2, T3, open) or an accurate one on CLKI. | Simulation of the compiled binary |
| D4 | Program memory | 1,024 bytes; programs can read it from data address 0x4000 (DS p. 25) | Directed test, first and last byte |
| D5 | Data memory | 32 bytes at 0x0040 to 0x005F (DS p. 25), built from flip-flops ([DR-0003](decision-records/DR-0003-cpu-core.md)) | Directed test |
| D6 | Interrupts | 11 vectors in DS order (p. 45). Response takes 4 cycles, plus 4 from sleep (DS p. 21). Oscillator start-up comes on top (T7, open). *Open, O10:* return takes 4. | Cycle counter, each source |
| D7 | Timer | One 16-bit timer: all documented modes, input capture, two compare outputs | Test per mode against the DS description |
| D8 | Ports | The logic of four I/O pins: documented direction, pull-up control, toggle and break-before-make behaviour (DS pp. 51–60). *Open, O6:* pad cells and voltage levels. | Directed test per pin |
| D9 | Sleep | Idle, ADC noise reduction, standby and power-down stop the documented clocks and wake from the documented sources (DS p. 33), except K7. *Open:* waking by the watchdog (O2) or the supply monitor (O5), and turning the main oscillator off (O11). | Test per mode and wake source |
| D10 | Programming | The documented programming protocol on the same pins (DS p. 104). The programming logic is clocked by the programmer's clock and does not sample it with the system clock ([DR-0004](decision-records/DR-0004-program-storage.md)). A load made with the system clock stopped works at any rate up to 2 MHz. *Open, O14:* a load while the system clock runs, and the handover of the SRAM clock between the two clocks. *Open, O6:* pin voltage levels. The user must supply a programmer that works at 3.3 V. Its software needs a new device entry, which this repo will supply once the signature is chosen (O12). Standard programmers do not work unmodified: the documented procedure uses 5 V, which may damage this part (K3, K5). | Load, read back and run a program through the pins, at 2 MHz, with the system clock stopped during the load; static timing of the programming clock |
| D11 | Program storage | SRAM, loaded over D10 after each power-up. It survives every reset except power-on, while the supply stays within C1. Keeping it through a brown-out is **unverified**: the power-on reset and supply monitor act below C1 (A8, A9), where the SRAM and logic have not been checked (O5). Reload after any dip below C1. Every board therefore needs something to load the program, so this version suits development, teaching and boards with a host processor. | Load, then reset from each source |
| D12 | Configuration, calibration, signature | Readable at the documented addresses (DS p. 25), stored as in [DR-0004](decision-records/DR-0004-program-storage.md). The signature differs from Microchip's 1E 90 03. *Open, O12:* its value. | Read through the pins and by a program; write configuration and calibration through the pins |

Planned for D11 (not ratified, O9): 1 KB of antifuse OTP made on chip from `gf180-antifuse`, programmed by an on-chip pump from `gf180-charge-pump` and copied to SRAM at start-up, with six check bits per word. A blank or failed array leaves the part as D11 describes, unless both of its valid-flag cells break down unasked. The plan waits for the Run 3 breakdown data, and as sized it is far over A14 and, with check bits, as large as the whole SOT-23-6 body (O8) ([DR-0004](decision-records/DR-0004-program-storage.md)).

## 3. Clock rows

| # | Item | Bound | How it is checked |
|---|---|---|---|
| T1 | System clock the logic supports, internal or on CLKI | *Open, O13:* proposed system clock rating of 8 MHz. The logic must close timing at 15 MHz (66.7 ns), so that a part without a calibration byte still runs correctly. Both apply over C1, −40 to 125 °C, at the ss, tt and ff library corners. These are requirements. *Open, O13:* an [estimate](timing-estimate/) on the built core (run 9), before detailed routing, does not show the second one. At ss, 125 °C the setup slack between registers is positive with no timing derate (O13), but the read from `io_addr` out to `io_rdata` back, timed as one path, is estimated at −1.28 ns (7-track) and −3.43 ns (9-track). The delays assumed for the peripherals are unverified requirements, and the system control, clock gate and gated clock are not timed (O13). | Static timing of the routed chip with its peripherals must meet setup and hold at 15 MHz for all five corner pairs. The full functional suite must pass at each corner and must also pass on the routed gate-level netlist with SDF back-annotation (klayout-tools design evidence tiers, Digital items 5 and 7). The clock uncertainty and timing derate of that analysis are derived and recorded, not assumed |
| T2 | Main clock after calibration, 27 °C, 3.0 to 3.6 V | *Open, O1:* 8 MHz ± 3 % | Oscillator simulation, all corners |
| T3 | Main clock after calibration, −40 to 85 °C, 3.0 to 3.6 V | *Open, O1:* 8 MHz ± 11 % | Same |
| T4 | Main clock before calibration | *Open, O1:* 4 to 14 MHz (*est.* 4.0 to 13.5). A part with no calibration byte has no clock accuracy specification. | Same, at the default code, −40 to 125 °C |
| T5 | Watchdog clock, C1, −40 to 125 °C | *Open, O2:* 75 to 225 kHz, nominal 128 kHz (*est.* 83 to 217) | Same; it must run in power-down |
| T6 | Reset time-out | *Open, O2:* 32 to 128 ms (DS p. 127) | 8,192 watchdog clocks: 36 to 109 ms if T5 holds |
| T7 | Wake from power-down | *Open, O11:* at most 10 µs plus 6 clock cycles | Simulation with the oscillator model |

Stretch for T1 (not ratified): 12 MHz on CLKI.

## 4. Analog and pin rows

| # | Item | Bound | How it is checked |
|---|---|---|---|
| A1 | ADC format | 8-bit result, 4 channels (DS p. 91). Clocking the part from CLKI uses the channel 1 pin (PB1, DS pp. 8, 58) and leaves 3. *Open, O3:* input range 0 V to supply, with the supply as reference. | Register test per channel; code sweep once O3 closes |
| A2 | ADC conversion timing | 13 ADC clocks, or 25 for the first (DS pp. 91–97). From the 8 MHz system clock that is 9.6 kSPS on 4 channels, at prescale 64. The headline 15 kSPS (DS p. 91) needs a 200 kHz ADC clock, which prescalers that divide by powers of two cannot make from 8 MHz. It takes 6.4 MHz on CLKI and prescale 32, which leaves 3 channels. The ATtiny10 has the same limits (DR-0002). Accuracy at either rate is open (A3). | Cycle counter |
| A3 | ADC total error | *Open, O3:* ± 2 LSB including quantization (*est.* 1.4) | Post-layout simulation across PVT |
| A4 | ADC linearity | *Open, O3:* INL and DNL each within ± 1 LSB | Same |
| A5 | ADC input | *Open, O3:* meets A3 from a source of up to 10 kΩ, with no external parts | Same |
| A6 | Comparator timing | *Open, O4:* inputs sampled on every I/O clock; the result reaches the status bit within 2 I/O clocks | Mixed-signal simulation |
| A7 | Comparator offset | *Open, O4:* at most 15 mV (3 σ) | Monte Carlo and kickback simulation from a stated source |
| A8 | Power-on reset | *Open, O5:* releases at 2.47 to 2.73 V rising; asserts at 2.22 to 2.63 V falling | Sibling corner record, re-run in the assembled chip |
| A9 | Supply monitor, level 2 | *Open, O5:* trips at 2.67 to 2.93 V falling | Corner simulation |
| A10 | Digital input levels | *Open, O6:* low at or below 0.3 × supply, high at or above 0.7 × supply | Pad simulation |
| A11 | Output drive | *Open, O6:* low at most 0.4 V while sinking 2 mA | Pad simulation |
| A12 | Pull-ups | *Open, O6:* 25 to 100 kΩ | Pad simulation |
| A13 | Pins | 1 PB0, 2 GND, 3 PB1, 4 PB2, 5 supply, 6 PB3/RESET (DS p. 8) | Pad order in the layout |
| A14 | AREA | *Open, O5:* at most 2.0 mm² including six pads (*est.* 1.9). Stretch (not ratified): 1.5 mm². The OTP plan (O9) would make the die 4.1 mm², or 4.6 mm² with check bits (*est.*); that area is reported, and the bound does not change (operator direction, #23). The drawn floorplan with the OTP, without check bits, is 4.739 mm² | Measured on the final layout |

## 5. Open rows

None of these is ratified. Each has a proposed bound that current evidence does
not support, or no bound yet. None of them blocks the digital core.

| # | Row | Why it is open | What closes it |
|---|---|---|---|
| O1 | T2 to T4 | `gf180-rcosc` runs 27 to 32 % slow after layout at a fixed code and has not met its own accuracy rows. Its newest data, not yet merged, says a typical, fast and slow die can still be calibrated close to 48 MHz. Nothing shows this for a spread of dies. See [DR-0001](decision-records/DR-0001-clocks.md). | A merged sibling record on its final layout: calibration, accuracy, a spread of dies, and an uncalibrated clock that stays below the 15 MHz in T1 ([#633](https://github.com/2AMLogic/gf180-rcosc/issues/633), [#634](https://github.com/2AMLogic/gf180-rcosc/issues/634), [#317](https://github.com/2AMLogic/gf180-rcosc/issues/317)) |
| O2 | T5, T6; watchdog wake in D9 | No sibling makes a low-power 128 kHz clock | A design and its decision record |
| O3 | A3 to A5; reference and input range in A1 | `gf180-sar-adc` is characterised with external reference parts and a low-resistance source, which a 6-pin part cannot have. At our slow clock its sampled charge also has about 60 times longer to leak, which the A3 estimate leaves out. | A simulation in our conditions, with on-chip V_CM and hold droop to 85 °C |
| O4 | A6, A7 | `gf180-comparator` is characterised at one input voltage (1.65 V) and for single decisions. Its offset, 3.0 to 3.8 mV (3 σ), comes from the schematic and includes a hand estimate for the load resistors. Its kickback into 1 kΩ is 8.5 to 14.6 mV against its own 5 mV limit, and nothing shows the input recovers before the next sample. | A stated source impedance, and an error budget for the whole input path that adds offset, kickback and layout effects, across input voltage and with a repeating 8 MHz strobe |
| O5 | A8, A9, A14; monitor wake in D9 | `gf180-temp-por` has no version without the temperature sensor, and only one threshold. It has [declined](https://github.com/2AMLogic/gf180-temp-por/blob/4803d8a6d4bab981dc4eeea406dd21b8201152af/spec/decision-records/DR-034-supply-monitor-refusal.md) to add a second one for now. It does not promise a reset for a dip shorter than 30 µs. Our logic and SRAM are not verified between 3.0 V and the point where reset asserts. With the OTP planned in the die is 4.6 mm² with check bits (*est.*), over the bound (O9). | A reset-only layout with a measured area, and our own recorded design for the second threshold; logic and SRAM checked down to 2.22 V; for the OTP, the bound stays and its area is reported (operator direction, #23) |
| O6 | A10 to A12; pin voltages in D8 and D10 | `gf180-io-ring` has no pad that is both analog and digital, and is not ESD-rated. A six-pad version is [proposed](https://github.com/2AMLogic/gf180-io-ring/blob/93c18f6ec692ea3fbedadd2f2825ca0883fde013/spec/decisions/0009-six-pad-support.md) there; no cell exists yet. | Such a pad, and a stated ESD target |
| O7 | Supply current | No bound. Leakage of the SRAM and logic in power-down is unknown, and the main oscillator cannot be turned off (O11). | Post-synthesis leakage, then a bound by decision record |
| O8 | Fit in a SOT-23-6 package | The body is 2.90 × 1.60 mm (DS p. 161), a footprint of 4.64 mm², and we found no public rule for the die. Without the OTP the die is 41 % of that footprint (*est.*); with it, 89 %, or 100 % with check bits, and the drawn floorplan, 1.10 × 4.30 mm, does not fit the body | Die size limits from an assembler, or a larger package chosen by the operator; by the operator's direction on #23 this stays open and does not hold up design work ([DR-0005](decision-records/DR-0005-supply-area-sources.md)) |
| O9 | OTP plan (D11) | Planned, not built. The cell's breakdown voltage is modelled with assumed constants, so the pulse per bit at the pump's voltage is not known: for 99.99 % of cells with the model's defect spread, 2.6 to 200 s with its higher breakdown field and 28 minutes to 4.8 hours with the field anchored on the foundry's figure, at a 250 µA pump load and 8.09 V, a figure from a 24 µs simulation. The anchor's assumed ramp rate moves the latter 100 times either way, and a heavier load, a thicker film, a positive voltage offset or the 1/E lifetime law make either longer. The planned reach is 100 s. The programming check reads raw bits, and a part passes with at most one wrong bit per word (proposed). The array's total leakage, and so the pump load, is not bounded. The array sibling's ratified decision keeps the programming supply off the die. No bound on programming time per part is committed. The pump fails its body-junction screen at every corner, and no simulation holds it for more than 24 µs. The array has open DRC findings. Retention is not shown for programmed or unprogrammed cells; on a 6.39 nm film at 3.63 V unprogrammed cells miss the model's 10 year screen, and the plan is void without a retention result. As laid out, array and pump with check bits take the die to 4.6 mm² (*est.*), over A14, with no room left within O8. Run 3 carries the 5 V pump, not the 10 V one, and has no long-pulse test | The Run 3 results listed in [DR-0004](decision-records/DR-0004-program-storage.md); the array sibling allowing an on-die supply; a bounded pump load; an 11,264-bit array that passes DRC with a measured area; a pump that meets the OTP load within its device limits; read margin and retention, the thin-film case included; an assembler's limit or the operator's package; then the EE review, the market review and the operator |
| O10 | `BREAK` in D1; the listed counts in D2; the return in D6 | The data sheet and the newer instruction set manual disagree (DR-0003). We build to the data sheet. The reference simulator also differs on `SBI`, `CBI` and post-increment loads from SRAM or I/O. Those counts are not in this row, because both Microchip documents agree on them (DR-0003). | A timing measurement on a real part, or better public evidence |
| O11 | T7; main oscillator off in D9 | `gf180-rcosc` has no enable input, so power-down can stop the clock but not the oscillator's current, over 500 µA at worst. The 10 µs start-up is its target; the runs that met it used an older version of the design. | An enable input or a supply switch, and start-up simulated again on the final layout ([#635](https://github.com/2AMLogic/gf180-rcosc/issues/635)) |
| O12 | Signature value in D12 | The first byte must not be zero, and no value has been chosen. | The operator picks one from the options in [DR-0004](decision-records/DR-0004-program-storage.md) |
| O13 | T1 | The core in `rtl/` is not shown to meet 15 MHz. In our [estimate](timing-estimate/) (run 9), before detailed routing, at ss, 125 °C the in-flow setup slack between registers is 0.96 ns (7-track) and 0.13 ns (9-track), and these are also the worst setup slacks of any path; `klt sta`, timing the same layouts from their written parasitics, gives 2.12 and 1.23 ns for the latter. Both report the same start and end points for the worst path (`program_memory/Q[14]` to `_5193_/D` with 7-track cells, `_5071_` to `_5083_/D` with 9-track cells). The gap of about 1 ns (1.16 and 1.10 ns, to the 0.01 ns the flow's log prints) is not explained: the committed `klt sta` reports give no pins or arrivals between those points, so whether the two tools take the same path is not known. Which tool T1 is judged on is not decided, and until then the lower figure is the one to read. These layouts were repaired with `io_rdata` 12 ns after the reference flip-flop's clock edge, which is not guaranteed for all reads, and the loop was timed only afterwards. The estimate has no timing derate and an assumed, underived 0.5 ns of clock uncertainty, and a 5 % derate on about 63 ns of data delay would be about 3 ns, more than any of these setup figures. At ss, 125 °C the flow logs show a hold-repair cell on both the worst setup path and the worst read-loop capture path in each library. It contributes 5.91 ns (`hold77`) with 7-track cells and 5.01 ns (`hold521`) with 9-track cells. The estimate times the core, the NVM registers and the SRAM: `sysctrl.v`, `clk_gate.v`, the gated clock (its insertion delay and enable path), the SRAM port switch and the programming port are not timed. The read loop through `io_addr` and `io_rdata` is a composite, worst-case estimate of −1.28 and −3.43 ns: the latest arrival of any `io_addr` bit plus 10.04 ns is applied to every `io_rdata` bit, and the worst capture is reported. The latest `io_addr` bit is valid 38.07 and 39.10 ns after the top-level `clk` edge and the core uses `io_rdata` in the same clock, which leaves a peripheral 8.76 and 6.61 ns. The 10.04 ns assumed for the peripheral has no address fanout to 64 peripherals and no return wire, so the loop figures are optimistic: its six multiplexer levels at the 2.31 ns that a single stage takes on the 7-track paths of this layout would be about 4 ns slower. The allowances for `io_addr` (10 ns before the next edge at the reference flip-flop) and for the multiplexer (10.04 ns) do not fit in one clock together. The delays assumed for the peripherals are unverified requirements, and the 12 ns allowed at `io_rdata` after the reference flip-flop's clock edge cannot be guaranteed for all reads. Hold is met at the five corner pairs only on the assumption that no input changes earlier than 0.4 ns after the clock edge arrives at the core's flip-flops, with no allowance for clock skew between the core and a peripheral, and no timing derate. The smallest hold slack, at ff, −40 °C, is on a flip-flop's path back to itself (0.51 and 0.50 ns) and follows from the assumed clock uncertainty, not from that input assumption; hold is no more shown than setup. The bound is unchanged. | Static timing of the routed chip with its peripherals must meet setup and hold at 15 MHz for all five corner pairs. The full functional suite must pass at each corner and must also pass on the routed gate-level netlist with SDF back-annotation (klayout-tools design evidence tiers, Digital items 5 and 7). Before T1 is ratified: a derived clock uncertainty and timing derate, one split of the cycle among `io_addr`, the read multiplexer and the capture that fits; and a layout repaired with the read loop so constrained |
| O14 | Load while the system clock runs (D10) | The programming logic and the core share one SRAM port on two clocks. A switch is proposed in [DR-0007](decision-records/DR-0007-programming-port.md), not ratified; its load-and-start tests pass in zero-delay simulation, and its timing is not checked. The D10 check stops the system clock. A real part's clock runs unless the chip gates it, so this must close before the port is built. | A specified clock switch, its timing constraints, and a load and start simulated with the system clock running at several rates and phases |

## 6. Known differences from the ATtiny10

This is the one list. Add to it when a test finds another. Figures here that
come from an open row are proposals too. K24 to K28 are decided in
[DR-0006](decision-records/DR-0006-timer-known-differences.md), which also
lists five timer readings that get no row, each with its reason.

| # | ATtiny10 | This part | Who notices |
|---|---|---|---|
| K1 | Flash, keeps its program | SRAM, reloaded after each power-up. The CPU stays in reset until a program is loaded. The OTP plan (O9) is not built. Keeping it through a brown-out is unverified (D11). | Everyone |
| K2 | 1.8 to 5.5 V | 3.0 to 3.6 V. [DR-0005](decision-records/DR-0005-supply-area-sources.md) says what would have to change to widen it. | 5 V boards, coin cells and other batteries that fall below 3.0 V |
| K3 | Programmed at 5 V | Programmed at 3.3 V. A programmer that applies 5 V may damage it. | Users of standard programmers |
| K4 | 12 V on RESET recovers a part whose reset pin is disabled | No 12 V mode. A power cycle clears that setting instead. | Programs that use PB3 as I/O |
| K5 | Signature 1E 90 03 | A different signature; value open (O12) | Programming software, which needs a new device entry |
| K6 | Industrial grade (−40 to 85 °C) supports 8 MHz from 2.7 V and 12 MHz from 4.5 V (DS pp. 2, 125, Figure 17-1). At 125 °C the CPU limit is about 6.7 MHz at 3.0 V (Atmel 8127D, Appendix A, Figure 1-1, p. 3). | Proposed 8 MHz rating across C1, including a logic target at 125 °C (T1, O13). No 12 MHz grade. | Programs that need more than 8 MHz |
| K7 | Wakes from power-down in 6 cycles | Up to 10 µs more (O11) | Programs that time their first instructions after waking |
| K8 | Factory calibrated to ± 10 % at 3 V, 25 °C (DS p. 126) | Calibrated only if the loader writes a calibration byte. Otherwise 4 to 14 MHz with no accuracy specification. That calibration reaches 8 MHz on every die is not yet shown (O1). | Serial and timing code |
| K9 | OSCCAL step size and range as in the DS curves | Different steps. A higher code is usually faster, but the clock drops at a few codes, by up to 13 % in the sibling's record. | Programs with fixed OSCCAL values, or that search for one |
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
| K21 | Also sold in a −40 to 125 °C grade, at 10 MHz (DS p. 12) | Rated to 85 °C | Hot environments, such as engine bays |
| K22 | Two die revisions are listed at 1,000 V, human body model (DS p. 166) | No ESD rating yet (O6) | Anyone who handles or assembles the part |
| K23 | The calibration byte is set at the factory and is read-only (DS p. 115) | The loader writes it | Loader authors |
| K24 | States that `TSM` halts the timer while it is configured, by keeping the prescaler reset set (DS p. 87) | Holds the prescaler only, so a timer on undivided `clkI/O` or on T0 goes on counting under `TSM`. Listed conservatively: the timer is not halted as stated, but a held prescaler reset gives this same result, and the data sheet does not say what a real part does with such a timer | Programs that hold the timer with `TSM` while they set it up, clocked from undivided `clkI/O` or from T0 |
| K25 | Not stated: the data sheet says nothing about an input that is high when a reset ends | Both inputs start from 0, so a high pin is one rising edge, three clocks later. A program that selects rising edges in its first clocks gets one capture from ICP0 or one count from T0. It may differ from a real part | Programs that capture or count edges from the first clock after a reset: one event too many |
| K26 | A write of TOP into `TCNT0` in a PWM mode with a variable TOP loses the TOP: the counter runs on to 0xFFFF (DS p. 70) | The same when OCR0A is TOP (modes 9, 11 and 15). When ICR0 is TOP (modes 8, 10 and 14, and mode 13, which runs as 14: K27) the counter still turns or clears, so it may differ from a real part. So it does in CTC with ICR0 as TOP (mode 12), of which that statement says nothing | Programs that write TOP into `TCNT0` in one of those PWM modes, which the data sheet tells them not to do, or in mode 12 |
| K27 | Mode 13 is reserved: no TOP, no update point and no overflow point are given (DS p. 83) | Runs as mode 14, fast PWM with ICR0 as TOP. It may differ from a real part | Programs that select mode 13 |
| K28 | `COM0B1:0 = 01` in a PWM mode with WGM03 set is reserved for OC0B; only OC0A toggles (Tables 12-3 and 12-4, DS p. 82) | OC0B toggles at each match, as OC0A does. It may differ from a real part | Programs that set `COM0B1:0 = 01` in a PWM mode with WGM03 set |
