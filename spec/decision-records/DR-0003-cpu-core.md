# DR-0003: Write our own CPU core

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: writing our own core, the instruction list, and every cycle
    count on which the documents agree (rows D1, D2).
  - **Not ratified**: the disputed counts and `BREAK` (open row O10).
- **Date**: 2026-12-23
- **Rows**: D1, D2, D6

## Decision

Write the core here, from the data sheet and the published instruction set
manual. Where they disagree, build to the data sheet. Do not use an existing open core.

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

## Instruction set and cycle counts

The bound is the data sheet's summary table (DS pp. 159–160): 112 rows and 96
mnemonics, many of them aliases. The headline count on DS p. 1 does not match
that table, so we do not use it.

**Two Microchip documents disagree.** "ISM" is the AVR instruction set manual,
DS40002198B (02/2021). It has a column for this reduced core. We compared all
112 rows with the ISM summary (pp. 18–23), and each row that differs with the
instruction's own page. The ISM's cycle counts agree with each other.

| Instruction | DS | ISM | ISM pages |
|---|---|---|---|
| `LDS` | 1 | 2 | 20, 95 |
| `PUSH` | 2 | 1 | 22, 110 |
| `POP` | 2 | 3 | 22, 109 |
| `RET`, `RETI` | 4 or 5 | 6 | 19, 112, 113 |
| `LD` with post-increment, from program memory | 2 on p. 160; p. 115 implies 3 | 2 or 3 | 20, 21, 88, 90, 92 |
| `BREAK` | listed, 1 | 1, but p. 154 says the ATtiny10 lacks it | 23, 36, 154 |

**Decision: build to the data sheet**, because it is the document for this
specific part. Neither document proves what real parts do, and we have measured
nothing. The counts in the table above therefore stay open (O10). We build:

- `LDS` 1, `PUSH` 2, `POP` 2.
- `RET` and `RETI` 4. DS p. 21 also gives 4 for a return from interrupt. A short
  program counter does not settle this: the ISM gives 6 for this core and has no
  longer form.
- `LD` with post-increment: 2 from SRAM or I/O, where the documents agree, and 3
  from program memory. The extra cycle comes from DS p. 115.
- `BREAK` as a one-cycle instruction with no effect, since this part has no
  on-chip debugger.

The core sets each open count in one place, so that it is easy to change. The
tests report the open counts as a separate list.

**Rows that look different but do not conflict here:**

- `RCALL` and `ICALL` are 3 or 4 in the DS and 3 in the ISM (pp. 19, 81, 111).
  We build 3, which both allow.
- The five skip instructions are 1, 2 or 3 in the DS and 1 or 2 in the ISM
  (pp. 19, 20). The third figure is for skipping a two-word instruction
  (ISM p. 69), and this core has none.

**Conflicts inside the data sheet:**

- DS p. 25 says an SRAM access takes two cycles. The summary gives one for `LDS`,
  `STS` and plain `LD`, and we follow it. The ISM agrees for `STS` and plain
  `LD`, but not for `LDS`.
- DS p. 21 says the jump at an interrupt vector takes three cycles. Both
  summaries give 2 for `RJMP`, and we use 2.

## Consequences

Issue #5 can start once this is ratified. The one-cycle read of `gf180-sram`
matches the extra cycle for loads from program memory.
