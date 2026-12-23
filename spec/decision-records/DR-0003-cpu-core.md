# DR-0003: Write our own CPU core

- **Status**: RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
- **Date**: 2026-12-23
- **Rows**: D1, D2

## Decision

Write the core here, from the data sheet and the published instruction set
manual. Do not use an existing open core.

## Evidence

We looked for a core that implements this reduced instruction set (16 registers,
one-word `LDS` and `STS`) under a licence we can use. The search covered GitHub
on 2026-12-23, by repository name and description. We did not read any core's
source code.

| Core | Licence GitHub reports | Why not |
|---|---|---|
| [nanamake/avr_cpu](https://github.com/nanamake/avr_cpu) | MIT | implements the larger ATmega instruction set |
| [vladimiroltean/attiny20](https://github.com/vladimiroltean/attiny20) | none | named for a reduced-core part, but no licence |
| [freecores/avr8](https://github.com/freecores/avr8), [freecores/navre](https://github.com/freecores/navre), [jeras/rp8](https://github.com/jeras/rp8) | none reported | not usable without a licence |

Licence text inside source files was not checked. A core may exist that this
search missed.

## Readings of the data sheet

- **Instruction count.** The headline says 54 (DS p. 1). The summary on
  pp. 159–160 lists more mnemonics, many of them aliases. The summary is the
  bound, not the number.
- **Loads.** `LD` takes 1 cycle plain and 2 with post-increment or
  pre-decrement. Reading program memory adds one cycle (DS pp. 115, 160). For
  post-increment the summary lists only 2, so 3 from program memory is our
  reading.
- **SRAM access.** DS p. 25 says two cycles; the summary gives one for `LDS`. We
  follow the summary.
- **Calls and returns.** 3 cycles for `RCALL` and `ICALL`, 4 for `RET` and
  `RETI`, as for any part with a program counter this short.
- **Skips.** 1 cycle, or 2 when the skip is taken. There are no two-word
  instructions.

## Consequences

Issue #5 can start once this is ratified. The one-cycle read of `gf180-sram`
matches the extra cycle for loads from program memory.
