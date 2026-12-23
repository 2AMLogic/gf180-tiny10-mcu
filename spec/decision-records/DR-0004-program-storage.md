# DR-0004: Program loading, configuration bytes and OTP

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: decisions 1 to 4 (rows D10 to D12).
  - **Not ratified**: decision 5, the OTP (stretch; open row O9).
- **Date**: 2026-12-23
- **Rows**: D10 to D12; the OTP stretch

## Decision

1. **Program.** Loaded into SRAM over the documented programming pins after each
   power-up. SRAM starts with random contents, so the CPU stays in reset until a
   programming session has written program memory and ended.
2. **Configuration and calibration bytes.** Registers at the documented
   addresses, written in the same session and cleared by power-on reset. The
   calibration byte is copied to OSCCAL at every reset, as documented
   (DS p. 28). Without one, a fixed mid-range code is used.
3. **Lock bits.** Read as unlocked; writes are ignored.
4. **Signature.** Fixed in logic as `00 54 10`, not `1E 90 03`.
5. **OTP stays a stretch goal.** If it is built, it grows from `gf180-antifuse`.

## Evidence

**Signature.** `1E 90 03` identifies Microchip's part (DS p. 118). This part is
not that one. Standard programming software would also accept it and apply the
5 V that the documented procedure needs (DS p. 105), which this part does not
tolerate. The proposed bytes are not a registered manufacturer code.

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
