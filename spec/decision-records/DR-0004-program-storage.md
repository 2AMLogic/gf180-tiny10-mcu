# DR-0004: Program loading, configuration bytes and OTP

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: decisions 1 to 4 (rows D10 to D12), except the parts below.
  - **Not ratified**: a load while the system clock runs (open row O14), the signature's value (O12), the fixed calibration
    code (O1), and decision 5, the OTP (stretch; O9).
- **Date**: 2026-12-23
- **Rows**: D10 to D12; the OTP stretch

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
5. **OTP stays a stretch goal.** If it is built, it grows from `gf180-antifuse`.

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
| Today | 256 bits, 0.962 mm² | 1,024 bits, 0.172 mm² |
| At 8,192 bits | 30.8 mm² | 1.38 mm² |
| Programming voltage | 5.0 V, external | 9.5 to 9.7 V working figure, not measured on silicon |

The eFuse array alone would be about fifteen times our area limit.

**Where the voltage would come from.** There is no spare pin. An I/O pad's
clamps block 9.5 V, and raising the supply pin would overstress the 3.3 V logic.
That leaves a charge pump on chip. `gf180-charge-pump` reaches 8.53 to 8.68 V at
10 µA, which is too low, and it takes 0.84 mm². With the array that is 2.2 mm²
(*est.*), more than doubling the die.

**What would close it:** a measured breakdown voltage for the antifuse cell, an
on-chip source that reaches it, and an 8,192-bit macro that passes DRC. The
current macro has open DRC findings.

## Consequences

Every board needs something to load the program at power-up. That limits the
first version to development, teaching and boards with a host processor.
