# DR-0004: Program loading, configuration bytes and OTP

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: decisions 1 to 4 (rows D10 to D12), except the parts below.
  - **Not ratified**: a load while the system clock runs (open row O14), the signature's value (O12), the fixed calibration
    code (O1), and decision 5, the OTP plan (O9).
  - **Revised for #23, proposed**: decision 5 and its evidence. The OTP is planned in. Decisions 1 to 4
    and their evidence are not changed by the revision.
- **Date**: 2026-12-23
- **Rows**: D10 to D12; the OTP plan under D11 (O9)

## Decision

1. **Program.** Loaded into SRAM over the documented programming pins after each
   power-up. SRAM starts with random contents, so the CPU stays in reset until a
   programming session has written program memory and ended.
   The programming logic runs on the programmer's clock. It does not sample that
   clock with the system clock, so no ratio between the two is required. With the
   system clock stopped, the clock may be at any rate up to 2 MHz. A load while
   the system clock runs is open (O14).
2. **Configuration and calibration bytes.** Registers at the documented
   addresses, written in the same session and cleared by power-on reset. The
   calibration byte is copied to OSCCAL at every reset, as documented
   (DS p. 28). Without one, a fixed code is used; its value waits for the
   oscillator (O1).
3. **Lock bits.** Read as unlocked; writes are ignored.
4. **Signature.** Three bytes fixed in logic and readable at the documented
   address. They differ from Microchip's `1E 90 03`. The value is not chosen yet.
5. **OTP: planned in (proposed, O9).** A 1 KB antifuse array from `gf180-antifuse`
   holds the whole program, and a pump from `gf180-charge-pump` on the die
   supplies its programming voltage. No pin sees that voltage. At start-up the
   array is copied into SRAM, and the CPU runs from SRAM as in decision 1. A
   blank or failed array leaves the part as decisions 1 to 4 describe, so the
   first chip does not wait for this. The exception is an array whose two
   valid-flag cells both break down unasked (see Error correction). It also needs the array sibling to
   change its ratified decision that the supply stays off the die. Three things
   are proposed with it, and each waits for a result that does not exist yet: six check bits per word,
   pulses of up to 100 s per bit at the pump's voltage, and an area that fits a
   package. As laid out today the array and the pump make a die of 4.6 mm² with
   the check bits (*est.*), over the area bound (A14) and as large as the whole
   SOT-23-6 body
   ([DR-0005](DR-0005-supply-area-sources.md)).

## Evidence

**Programming clock.** The data sheet's 2 MHz limit (p. 129) is stated with its
5 V programming conditions, so it says nothing about this part at 3.3 V. We keep
2 MHz as our own requirement, not yet shown. Oversampling with the system clock
would not meet it: after reset an uncalibrated part runs at about 4.0 MHz divided
by 8, or 0.5 MHz (*est.*; T4 is open), and a session is needed at every power-up.
Running the logic on the programming clock removes that dependence. The cost is
a second clock domain, and a switch of the SRAM clock while the CPU is in reset.
The switch is not designed, and nothing checks the crossing, so only a load with
the system clock stopped is claimed (O14). A 500 ns period is far longer than the
logic paths in the [timing estimate](../timing-estimate/), but the programming
port is not in that estimate.

**Signature.** `1E 90 03` identifies Microchip's part (DS p. 118). This part is
not that one. Standard programming software would also accept it and apply the
5 V that the documented procedure needs (DS p. 105), which this part does not
tolerate.

**Choosing the value (open, O12).** The first byte is the manufacturer's code
(DS p. 118). It must not be `00` or `FF`, which is what a missing part can read
as. It must not be `7F`, which JEDEC's JEP106 list uses to continue to the next
bank. JEP106 codes have odd parity, and every such byte from `01` to `FE` in the
first bank belongs to a company. We have no JEP106 code. Options:

| Option | For | Against |
|---|---|---|
| `A5 54 10` | `A5` has even parity, so it is no company's JEP106 code | a tool that ignores the parity bit reads `A5` as `25`, listed for Tristar |
| `5A 54 10` | same parity argument | a tool that ignores parity reads the code listed for Winbond, a maker of memory chips |
| `1E` with unused device bytes | existing tools know the maker | claims to be a Microchip part; not recommended |
| A code from JEDEC | the only one that is really ours | needs an application by the company |

`A5 54 10` is our suggestion. The last two bytes are free choices. We checked two
public lists on 2026-12-23: the device signatures in
[avrdude](https://github.com/avrdudes/avrdude/blob/cd9a696bde5cefac6a64f1e8f47edfd5ec6506ea/src/avrdude.conf.in),
where no part starts with `A5` or `5A`, and the JEP106 table in
[OpenOCD](https://github.com/openocd-org/openocd/blob/6cd330fa2511e527387f65adea4225a0137b209d/src/helper/jep106.inc).
Other tools may use other lists. None of these values is registered to us.

**OTP choice** (macro areas scaled by bit count, *est.*):

| | `gf180-efuse-otp` | `gf180-antifuse` |
|---|---|---|
| Today | 256 bits, 0.962 mm² | 1,024 bits, 0.170 mm² |
| At 8,192 bits | 30.8 mm² | 1.36 mm² |
| Programming voltage | 5.0 V, external | 9.50 to 9.70 V working figure of a short-pulse demo; not measured on silicon |

The eFuse array alone would be about fifteen times our area limit. Until #23 this
record also rejected the antifuse array, because the pump's 8.53 to 8.68 V is
below its working figure. That figure was sized for short pulses. The operator then
asked for the array and the pump to be planned in, at the full program size, and
the argument is made again below.

**OTP plan (revised for #23).** Nothing here is measured. Figures marked *model*
come from the antifuse [oxide model](https://github.com/2AMLogic/gf180-antifuse/blob/e7a8b4d24e084cdb6b8bff4fa92c750d17cb80a3/docs/breakdown-oxide-model.md),
whose constants are assumed. Figures marked *est.* are our arithmetic on the
siblings' layouts and simulations. The commits read are in
[DR-0005](DR-0005-supply-area-sources.md); [`calc.py`](../calc.py) has every figure.

*Storage off the die is not planned either.* The sibling microcontroller
[`sky130-tiny-mcu`](https://github.com/2AMLogic/sky130-tiny-mcu) plans to boot
from an external SPI flash. This part has four I/O pins (A13), one of them shared
with RESET. A SPI flash takes four signals, which is all of them, and a two-wire
memory takes two, which is half. The memory would stay wired to those pins on
every board, and the part would still not hold its own program.

*Why the pump is on the die.* The direction in #23 is an on-chip pump, no external
programming voltage and no programming voltage at a pin. **An external
programming voltage is therefore out of scope here, and we have not weighed it.**
That includes a high-voltage-tolerant pad on PB3/RESET, where the targeted part
takes 12 V (K4), wired to the array macro's `VPP` pin. The choice costs the
pump's area, 0.86 mm² with its five pads (*est.*): 31 % of the 2.73 mm² that the
array with check bits and the pump add. Without the pump that die would be
3.78 mm², still over A14, before counting anything such a pad and its switching
would take. It is also why we ask the array sibling to reopen its off-die ruling
(below).

*Cell.* The thin-oxide NMOS cell is the one the pump can reach, and the one the
Run 3 contract is written for. The thick-oxide cell needs about twice the
voltage (*model*), beyond a pump on 10 V devices. The thin PMOS cell has the same
oxide, but its well junction may break down before the oxide does, which the
sibling has not settled.

*The working figure was sized for short pulses.* The 9.50 to 9.70 V is the Run 3
nine-bit demo's contract
([antifuse #639](https://github.com/2AMLogic/gf180-antifuse/issues/639)). Its
[sizing note](https://github.com/2AMLogic/gf180-antifuse/blob/cf2ff73df7f6a928520c9c4dea6c024d7ac77fec/spec/run3-pump-requirement.md)
takes the foundry's typical breakdown voltage, 9.0 V, as the figure for a 1 µs
pulse, and sets the voltage so that such a cell breaks down within one 50 ns
cycle. The foundry states no pulse width or ramp for that 9.0 V. The sequencer's
range of 50 ns to 12.75 µs is what the demo can do, not where the figure comes
from. The oxide model cannot place the 9.0 V in time with its assumed field (its
section 5.1); only its variant B does, by assuming a 1 V per second ramp.
Breakdown voltage falls as the pulse lengthens, and a program memory can afford
much longer pulses. The model gives this for a 1 µm² cell. Each cell is the
median and the 99.99 % point, in volts:

| Pulse | Nominal | `E0` + 2 | Variant B | 10.2 nm film |
|---|---|---|---|---|
| 1 µs | 8.00, 8.09 | 9.60, 9.69 | 10.35, 10.44 | 10.20, 10.32 |
| 1 ms | 7.20, 7.29 | 8.80, 8.89 | 9.55, 9.64 | 9.18, 9.30 |
| 10 ms | 6.93, 7.03 | 8.53, 8.63 | 9.28, 9.38 | 8.84, 8.96 |
| 100 ms | 6.67, 6.76 | 8.27, 8.36 | 9.02, 9.11 | 8.50, 8.62 |
| 1 s | 6.40, 6.49 | 8.00, 8.09 | 8.75, 8.84 | 8.16, 8.28 |
| 10 s | 6.13, 6.23 | 7.73, 7.83 | 8.48, 8.58 | 7.82, 7.94 |

All *model*. The first three columns are the model's readings of `E0`, the median
breakdown field, at its 8 nm oxide: its assumed value, the top of its assumed
range, and variant B, which anchors it on the foundry's typical breakdown
voltage. The fourth is the nominal `E0` at the thick end of the model's oxide
range. Its section 3 takes an electrical thickness of 6.39 to 10.2 nm from the
foundry's capacitance limits, which moves the 1 µs voltage from 6.39 to 10.2 V,
about as much as the `E0` range does. That thickness includes inversion and
depletion effects, so it overstates the physical film, but we have no better
bound. The thin end is easy to program and matters for unselected cells.

The nominal column is kept to show the model's spread, but the plan does not rest
on it. Its `E0` does not reproduce the foundry's typical breakdown voltage at any
laboratory ramp rate (model section 5.1, which leaves open that the foundry
defines that figure another way), and with `gamma` 3 it also fails the rated
voltage screen below (section 5.3). So its 1 µs pulses are not an end of the
expected range.
Variant B is anchored on the foundry's typical voltage, so thickness moves it little near
the anchor. Among the `E0` readings at 8 nm, variant B is the
pessimistic one for programming: its median cell needs 7 s to break down at
8.53 V, which is 15 hours for 8,192 bits (*model*). The 99.99 % points in this
table use the model's intrinsic spread. Its bound for defective cells (Weibull
shape 1.5 instead of 3.2) puts that point 0.1 V higher, and puts the 0.1 %
point 0.5 V *below* the median, which matters for unselected cells. **Every
pulse and array time below uses the defect bound.** The target is 99.99 % of
cells, and it is the defective ones that set that tail. It makes each time 2.5
times longer than the intrinsic spread would. It treats the whole population as
defect-limited, so it is the pessimistic end of the two. The model has no
temperature term.

*How much the assumed slope and cell size matter.* The table takes `gamma`, the
field acceleration, as 3 decades per MV/cm, the model's assumed value in a range
of 2 to 4. The model's own screen against the foundry's rated voltage (its
section 5.3, criterion assumed, run with the nominal `E0`) needs at least 3.27
for this cell. The time for 99.99 % of cells, with variant B anchored again at
each `gamma`:

| Cell voltage and case | `gamma` 3 | 3.27 | 4 |
|---|---|---|---|
| 8.09 V, nominal | under 10 µs | under 10 µs | under 10 µs |
| 8.09 V, `E0` + 2 | 2.6 s | 8.3 s | 200 s |
| 8.09 V, variant B | 28 min | 52 min | 4.8 h |
| 8.49 V, `E0` + 2 | 82 ms | 0.19 s | 2.0 s |
| 8.49 V, variant B | 53 s | 72 s | 170 s |
| 9.5 V, variant B | 8.7 ms | 5.4 ms | 1.5 ms |

All *model*, at 8 nm. At 10.2 nm the same figures for the nominal `E0` are:

| Cell voltage and case | `gamma` 3 | 3.27 | 4 |
|---|---|---|---|
| 8.09 V, 10.2 nm | 9.0 s | 33 s | 1100 s |
| 8.49 V, 10.2 nm | 0.60 s | 1.7 s | 29 s |
| 9.5 V, 10.2 nm | 0.64 ms | 0.98 ms | 3.1 ms |

*Model*. All of these are the thin cell, not the thick-oxide one. A 10.2 nm film
together with the `E0` + 2 reading is far worse: 104 days
or more per bit at 8.09 V, and at 9.5 V from 11 minutes to 87 hours. The plan has
no answer to that case. The 1 µm² cell is a placeholder too. The sibling's decided minimum
thin-oxide capacitor is 1.0 × 0.28 µm
([design notes](https://github.com/2AMLogic/gf180-antifuse/blob/e7a8b4d24e084cdb6b8bff4fa92c750d17cb80a3/design/README.md)).
A cell that size raises the median by 0.10 V with the defect bound and makes
every time above 2.3 times longer (*model*; 0.05 V and 1.5 times with the
intrinsic spread).

*The anchor of variant B has its own unknown.* The foundry states no ramp for
its 9.0 V, and the model assumes 1 V per second within two decades either way
(its section 5.2). Every variant B time scales inversely with that rate. At
8.09 V, over `gamma` 3 to 4, it is 28 minutes to 4.8 hours at 1 V per second,
47 hours to 20 days per bit at 0.01 V per second, and 17 to 170 s at 100 V per
second (*model*). At 9.5 V and 0.01 V per second it is at most 0.87 s per bit
under the E-model and 1.1 s under the 1/E law below (*model*).

*Two more things the model does not fix.* First, an offset voltage `V_off`,
assumed 0 within ±1 V (model sections 2 and 6), shifts every breakdown voltage by
the same amount. Variant B's anchor takes it up, so variant B does not move.
Second, the model's lifetime law (the E-model) is used alone above. Its section 6
brackets it with a 1/E law, which agrees at the matching point and needs longer
pulses below that field. We match as the model does, at 1 µs, except variant B,
which we match at its anchor. Time for 99.99 % of cells at 8 nm, for `gamma`
3, 3.27 and 4:

| Cell voltage and case | E-model, `V_off` 0 | E-model, `V_off` +1 V | 1/E law, `V_off` 0 |
|---|---|---|---|
| 8.09 V, `E0` + 2 | 2.6, 8.3, 200 s | 4.0 h, 28 h, 230 days | 29 s, 120 s, 85 min |
| 8.09 V, variant B | 28 min, 52 min, 4.8 h | the same | 68 min, 2.3 h, 16 h |
| 9.5 V, `E0` + 2 | under 20 µs | 75 ms, 0.18 s, 1.8 s | under 20 µs |
| 9.5 V, variant B | 8.7, 5.4, 1.5 ms | the same | 11, 6.9, 2.1 ms |

All *model*. At `V_off` -1 V programming gets easy (2 ms or less in the `E0` + 2
case) and disturb gets worse. The two effects are not combined with each other or
with the 10.2 nm film.

*What the pump delivers.* Two kinds of result exist. The nominal schematic with
its output shunt removed settles at 8.53 to 8.68 V at 10 µA. The routed macro with
its shunt holds 8.09 to 8.75 V at 250 µA over nine corners with routed
capacitance and ideal conductors, and at 3.30 V and 25 °C it settles at 8.49 to
8.67 V at 10 µA. No corner sweep at 10 µA is recorded. The output with real wire
resistance is not verified, and the longest simulation lasts 24 µs. We take 8.09
V, the lowest figure recorded, as the lowest voltage a cell can see. **8.09 V is
a figure from a 24 µs simulation**, the lowest output over its 10 to 20 µs hold
window. It is not shown to hold for a pulse of up to 100 s or a session of hours:
the pump's heating, its supply current and the forward body-junction current over
such times are not simulated. Every time below that is worked at 8.09 V, or at
the 7.82 and 7.21 V load points from the same kind of run, carries this limit. It
holds only up to a 250 µA load. The array's total off-state leakage on the pump is not
bounded anywhere, so the load of 11,264 cells is not known; 250 µA shared by all
of them is 22 nA a cell. That is for leakage alone: the current the selected
cell draws as it breaks down and afterwards comes out of the same 250 µA, is not
bounded either, and leaves less for leakage. At 0.5 mA the lowest hold falls to 7.82 V, which makes
the pulse 10 to 22 times longer for `gamma` 3 to 4 (*model*), and at 1.0 mA it
falls to 7.21 V. Before a
cell breaks down, the drop through the selector and the current limiter is their
leakage current times their resistance, and that leakage is not recorded at
8.5 V. Each 0.1 V of drop multiplies the pulse time by 2.4 to 3.2, for `gamma`
3 to 4 (*model*).

*Pulse time over the pump's load range.* The load is not bounded, so the lowest
recorded hold at each of the pump's three load points is taken as the cell
voltage. Time for 99.99 % of 1 µm² cells at 8 nm, `V_off` 0, E-model, for
`gamma` 3, 3.27 and 4:

| Load, cell voltage | `E0` + 2 | Variant B (1 V per second) |
|---|---|---|
| 250 µA, 8.09 V | 2.6, 8.3, 200 s | 28 min, 52 min, 4.8 h |
| 0.5 mA, 7.82 V | 27 s, 110 s, 74 min | 4.8 h, 11 h, 4.5 days |
| 1.0 mA, 7.21 V | 86 min, 9.2 h, 58 days | 39 days, 140 days, 14 years |

All *model*.

*Pulse plan (proposed).*

- The pump stays at its set point. The pulse width is what the programming
  sequence sets, and the sibling's sequencer already has a pulse-width register.
- The target is 99.99 % of cells programmed, for the reason under error
  correction. With the cell at 8.09 V (a 24 µs figure, above) that takes 2.6 to 200 s in the `E0` + 2
  case and 28 minutes to 4.8 hours in variant B at 1 V per second, over `gamma`
  3 to 4 (*model*). A heavier pump load, a slower variant B ramp, a 10.2 nm film
  (9.0 to 1100 s with the nominal `E0`), a positive `V_off` or the 1/E law each
  make it longer (*model*).
- The first, production pulse is at most 1 s. The programmer reads each word back,
  raw (below), and repeats the pulse, ten times longer, on bits that have not
  taken, at most twice. So we propose to design the pulse generator for up to
  100 s. A part that then has a word with two or more wrong bits is rejected. The
  production width is chosen from the Run 3 breakdown data, without a redesign.
- What the 100 s reach covers in the `E0` + 2 case at 8 nm, with `V_off` 0 (a
  negative `V_off` only helps) (*model*):

  | Pump load | E-model | 1/E law |
  |---|---|---|
  | up to 250 µA | `gamma` up to 3.27; not 4 | `gamma` 3 only |
  | 0.5 mA | `gamma` 3 only | nothing |
  | 1.0 mA | nothing | nothing |

  At `V_off` +1 V it covers nothing. At 250 µA it also covers the nominal `E0`
  on a 10.2 nm film up to `gamma` 3.27. Variant B is covered only if its ramp
  is near the fast end: at 100 V per second and 250 µA, up to `gamma` 3.27
  under the E-model, and not at all at 1 V per second or slower. A 0.28 µm
  wide cell does not change which of these E-model cases are covered.
- Reach is not a usable programming time. With every bit pulsed, an 11,264-bit
  array takes 8.1 h at 2.6 s per bit, 26 h at 8.3 s and 26 days at 200 s
  (*est.*). The 10.2 nm case is 28 h at 9.0 s and 140 days at 1100 s. No bound
  on the programming time per part is committed. It is set with the Run 3 data.
- The plan at the pump's present voltage is void if those data show variant B at
  1 V per second or slower, a slope that puts the `E0` + 2 case near its
  `gamma` 4 figure, or that case with an offset near +1 V. It is also void if
  the array loads the pump to 1.0 mA, and at 0.5 mA it holds only near `gamma`
  3. The other lever is the set point. At 9.5 V variant B at 8 nm and 1 V per
  second needs at most 11 ms per bit and 130 s per array under either law, and
  at 0.01 V per second at most 1.1 s per bit and 3.4 h per array. `E0` + 2 with
  `V_off` +1 V needs at most 1.8 s per bit, and the nominal `E0` at 10.2 nm at
  most 3.1 ms per bit (*model*). It does not rescue a 10.2 nm film with the
  `E0` + 2 reading. Whether the pump can hold 9.5 V within its device limits,
  and at what load, is unknown, so the pump request asks for both cases.
- The plan is void at any pump voltage if retention is not shown: unprogrammed
  cells staying unbroken and programmed cells staying readable, over the part's
  life, at the bias they see in service. That includes the thin-film case: at
  6.39 nm and 3.63 V unprogrammed cells miss the model's 10 year screen
  (above).
- Programming happens once in a part's life. The pump runs for one session.

*Error correction (proposed): six check bits per word.* The array would hold 512
words of 22 bits, 11,264 bits, in a single-error-correcting, double-error-detecting
code. The chip forms the check bits when the programmer writes a word, and
corrects during the copy into SRAM, so a program never sees them. An all-zero
word is a valid code word, so the code cannot tell a blank array from a
programmed one. Two flag cells, outside the 11,264 bits, do that (proposed).
Both are blown after the image is written and verified, and the array counts as
holding a program only if both read blown.

The flag is not covered by the check bits, so it is replicated. A cell that
breaks down unasked, as made or by disturb, does not set it alone. A flag cell
that fails to program leaves the flag unset, and the part waits for the pin
loader. At 1 bad bit in 1,000, one flag cell would be blown unasked in 0.1 % of
parts and two in 1 part in a million (*est.*: independent cells). Cells on a
shared line are not independent under disturb, so the two should share neither
line. The failure that remains: if both break down unasked, the part copies
whatever the array holds and runs it instead of waiting for a load. On a blank
array that is all zeros, which is `NOP`. No area is counted for the two cells,
and the array request does not ask for them yet.

*The programming check reads raw bits (proposed).* It reads all 22 cells of each
word, data and check bits, as sensed and before correction. A corrected read
would hide a bit that did not take, so it would get no second pulse and its word
would ship with its correction already used. The chip must offer this read to
the programmer beside the corrected copy into SRAM. Neither it nor its path over
the pins is designed.

A part passes if no word has more than one wrong bit after the last pulse, in
either direction. So a word can still ship with its one correction used, but the
programmer sees it and can count it. With 1 bad bit in 10,000, a part holds 1.1
such words on average, and one later bad bit, anywhere in the array, has a 0.21 %
chance of landing in one of them, which the code cannot then correct (*est.*:
bad bits independent). The uncorrectable figures below are for as-programmed
bits and do not include later failures. The stricter rule, rejecting any wrong
raw bit, would ship no used word but would reject 68 % of parts at that rate and
11 % at 1 bad bit in 100,000, against 0.12 % and about 0.001 % (*est.*). We do not
propose it.

| | Bits | Array area | What it covers |
|---|---|---|---|
| No check bits | 8,192 | 1.36 mm² | nothing |
| Two cells per bit | 16,384 | 2.72 mm² | one kind of bad bit only |
| Six check bits per word | 11,264 | 1.87 mm² | any one bad bit in a word, in either direction; two are detected |

Areas *est.* The reasons:

- An antifuse bit can fail in both directions. It does not break down when
  programmed, or it breaks down when it should not. Two cells per bit cover one
  direction only, however they are combined. The code corrects either.
- In 8,192 bits one bad bit is likely. With 1 bad bit in 10,000, 56 % of parts
  hold a bad bit and 0.12 % hold a word the code cannot correct (*est.*: bad bits
  independent and equally likely in both directions). Without the code, 1 bad bit
  in 100,000 would still fail 8 % of parts, and no measurement we can afford
  shows a rate that low.
- The code costs 37.5 % more array. Two cells per bit cost 100 % more and cover
  less.
- Programs read the same 1,024 bytes, so the conformance set is not touched.

*Array area.* Two layouts exist. The compact 32 × 32 array is 0.170 mm² for
1,024 cells with their selectors, 166 µm² per bit. We scale it by bit count:
1.36 mm² (*est.*). The `antifuse_macro` on Run 3 is 1.14 mm² for the same cells,
1,115 µm² per bit, but 0.97 mm² of it is a fixed outline holding test splits,
straps and a controller. It is not a per-bit figure. Scaling by bit count assumes
the cells dominate. The selectors grow more slowly than the cells; routing, the
fill needed to pass DRC and the sense amplifiers grow faster, and none of that is
laid out. Packed to the array's device rectangle, 148 µm² per bit, it would be
1.21 mm² (*est.*).

Neither figure is the per-bit area of the planned cell. `array_32x32` is a mixed
test array: 352 thin NMOS cells, 352 thick-oxide cells with 10 V access devices
and guard enclosures, and 320 thin PMOS cells. The plan builds thin NMOS cells
only. No such array is laid out, so its area per bit is unknown. It could be
smaller, and we assume no number for that. The array has open DRC findings: 259 native markers on the reference
platform, 244 of them in the cells' own devices, and 16,849 from the curated deck.

*Pump area and stress.* The routed pump on 10 V devices is 831 × 1034 µm, 0.860 mm²
with its five pads. Its device rectangle is 0.815 mm², of which 53 % is open,
which leaves 0.380 mm² of functional polygons. Its MIM capacitors alone are
0.231 mm². It discloses a forward body-junction failure at all nine corners, worst
1.003 V against a 0.30 V limit. Nobody has fixed it or shown it harmless for the
seconds to hours of a programming session.

*What does not fit.* Array and pump come to 2.22 mm² as laid out, or 2.73 mm²
with check bits. Without check bits their device rectangles come to 2.02 mm², and
the functional polygons inside those rectangles to 1.48 mm², which no layout
reaches. Both are
routed macros that hold their own open area, so their outlines add to the die
as they are. The die goes from 1.9 mm² to 4.1 mm², or 4.6 mm² with check bits
(*est.*), against the 2.0 mm² bound. A die that filled the whole SOT-23-6 body
would leave 2.73 mm² for the two blocks. With check bits they need all of it,
with nothing left for leads and mould. [DR-0005](DR-0005-supply-area-sources.md) has the arithmetic
and the questions for an assembler. A larger package is the operator's decision.

*Run 3.* The shuttle die was released on 2026-12-15, and the broker ships parts in
Q2 2027. It carries the 1,024-cell `antifuse_macro`. Its pump is
`charge_pump_5v_compact_macro`, which is the 5 V pump turned on its side: the
macro's netlist has no 10 V device, and `PUMP_OUT` is a bare pad of its own. So
Run 3 gives breakdown data and says nothing about the pump for this use. The Run 3
results that would confirm or change the plan:

- **Ramp breakdown voltage of the thin NMOS cell**, on 16 pad-accessible
  instances, in four groups of four that share a bit line in pairs. The model
  predicts a median between 5.4 and 11.4 V. The sibling's bench plan records the
  rate and uses one rate, not yet chosen, for every cell. We asked for two or
  more ([antifuse #937](https://github.com/2AMLogic/gf180-antifuse/issues/937));
  the sibling decided on 2026-12-24 to keep one, because four instances per
  group cannot show a rate effect
  ([bench plan, section 15](https://github.com/2AMLogic/gf180-antifuse/blob/325ec3a5f2a6cd44627af1e4812e5523b8a09085/spec/run3-bench-plan.md)).
  So Run 3 gives one voltage at one effective time, and placing that time needs
  an assumed `gamma`. It does replace the foundry's unstated ramp with a known
  one. A high voltage may come from a high `E0`, a thicker film or a positive
  `V_off`.
- **The spread within one cell type.** Four instances give a range, not a
  slope. The plan already takes the defect bound, 0.68 V from 0.1 % to 99.9 %.
  A range near the intrinsic 0.32 V would be a reason to shorten the pulse, by
  up to 2.5 times; four cells cannot show the defect tail.
- **Time to breakdown inside one pulse**, if the breakdown detector
  ([antifuse #783](https://github.com/2AMLogic/gf180-antifuse/issues/783)) is
  built. Run 3 has one ramp rate, so a breakdown time at a second voltage,
  set against the ramp result, is what would check the 0.2 to 0.27 V per decade
  (`gamma` 4 to 3, at 8 nm) the plan rests on.
- **Programming yield and read margin** on the 1,024-cell array, at its five pulse
  conditions per cell type. Its sequencer cannot make a pulse longer than 3.3 ms.
  It shows whether 1 bad bit in 10,000 is anywhere near.
- **Programmed resistance**, which sets the sense current and the limiter.
- **What Run 3 will not show:** pulses longer than 3.3 ms, disturb of unselected
  cells under long pulses, breakdown at different temperatures, and the 10 V
  pump. The proposed soak at half and a third of the programming voltage is not
  on the die.

*Unselected cells under long pulses.* A cell that shares a line with the one being
programmed has the programming voltage on one terminal of its access device,
which is off, for the whole pulse. Its capacitor plate floats, and leakage through
the off device charges it. It takes this from every pulse given to every
neighbour on that line, not from one. With 127 neighbours (a 64 × 128 array; the
11,264-bit geometry is not chosen), all of them programmed, that is 127 s of
half-select at 1 s per bit, 2.8 h at 80 s, and 3.9 h if each needs the whole
1, 10 and 100 s ladder. Even 1 ms pulses add up to 0.13 s. Whether a bit that
should stay clear breaks down in that time is not known. The simulation at
8.5 V and 85 °C, and a soak measurement on a later die, should cover 3.9 h of
cumulative exposure, with any plate charge carried from pulse to pulse. The
code corrects single cases. To show what it can absorb: if 1 bit in 1,000 were
disturbed over a whole session, 11 % of parts would have a word it cannot
correct (*est.*; that rate is an example, not derived from the exposure). With a
6.39 nm oxide an intact cell breaks down at 4.7 V in 127 s and 4.2 V in 3.9 h
(median, nominal `E0`, `V_off` 0, *model*), so the simulation must take the thin
end too.

*Retention.* The purpose of the array is to keep the program (D11, K1), and no
retention is shown: neither that an unprogrammed cell stays unbroken nor that a
programmed one stays readable over the part's life. The sibling's model has a
screen for the first: 3.63 V DC for 10 years, with 0.01 % failing over 1e7 µm² of
oxide (its section 5.3, nominal `E0`, `V_off` 0, *model*). On an 8 nm film it
needs `gamma` 3.27 or more. On a 6.39 nm film, the thin end used for disturb, it
is missed at every `gamma` from 2 to 4: the life is 0.18 s to 2.5 years with the
shape held at 3.2, and 0.025 s to 4 months with the shape scaled to the film, as
the model does. Taken over our 11,264 cells alone, at 1 µm² each, the life is
longer but, with the scaled shape, still under 5 years. So a thin film breaks
storage, not only programming. The bias the cells see in service, and for how
long, is not designed. 3.63 V is the model's rated limit, not a chosen read
voltage. The array request asks for read margin and retention of both kinds of
cell; no result exists.

*Temperature.* The model has no temperature term, and breakdown comes sooner when
hot. Programming at one temperature, on the programmer's bench, would take that
out of the plan. The range is open.

*The start-up copy.* The copy writes 256 words into SRAM through the same path
the pin loader uses, before the CPU leaves reset, so it needs no second SRAM port
and does not touch O14. With both flag cells blown and correctable words the copy runs and
the CPU starts from SRAM. Without them the part waits for a load over the pins, as
today. If power fails during programming the array is partly written and the flag
is not set, unless both of its cells broke down unasked, so the part still loads over the pins and the programmer can run again.

**The array sibling has ruled the other way on the supply.** Its ratified
[program-voltage decision](https://github.com/2AMLogic/gf180-antifuse/blob/e7a8b4d24e084cdb6b8bff4fa92c750d17cb80a3/spec/program-voltage-decision.md)
puts generation off the die, with no on-chip pump. It is provisional and written
for that characterization die, and it names what would reopen it, chiefly a
measured breakdown voltage and set points that converge. No silicon result exists
to meet either. Decision 5 needs that record reopened, or a separate record
there for a product macro that allows an on-die supply.

**What would close it (revised):** that supply decision in `gf180-antifuse`; a
bounded total leakage and pump load for the array; the Run 3 breakdown results above;
read margin and retention for programmed and unprogrammed cells, the thin-film
case included, at a stated service bias; an
11,264-bit array that passes DRC with fill and has a measured area; a pump that
meets the OTP load with every device within its limits; an assembler's die limit
for SOT-23-6, or the operator's choice of a package; then the EE review, the
market review and the operator. The array is requested in
[antifuse #922](https://github.com/2AMLogic/gf180-antifuse/issues/922) and the
pump's load case in [charge-pump #366](https://github.com/2AMLogic/gf180-charge-pump/issues/366),
each with the interface it must meet. Neither is accepted by its repository yet.

## Consequences

Every board needs something to load the program at power-up. That limits the
first version to development, teaching and boards with a host processor. The OTP
plan would lift that, and until it is built the limit stands. It also stands for
any part whose array is blank or failed. As sized, the plan puts the die at about
2.3 times the area bound and at the size of the whole SOT-23-6 body, so it does
not fit that package as sized. By the operator's direction on
[#23](https://github.com/2AMLogic/gf180-tiny10-mcu/issues/23), package fit stays
open, area is reported and the 2.0 mm² bound does not change
([DR-0005](DR-0005-supply-area-sources.md)).

**A mask ROM is not an alternative here.** Its contents are fixed when the die is
made, so each new program would need a new mask set. The part is meant to take a
program chosen after fabrication, as an ATtiny10 does.
