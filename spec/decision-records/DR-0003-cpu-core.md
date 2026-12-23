# DR-0003: Write our own CPU core

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: writing our own core, the instruction list, flip-flops for the
    registers and data memory, and every cycle count on which the documents
    agree (rows D1, D2, D5).
  - **Not ratified**: the disputed counts and `BREAK` (open row O10).
- **Date**: 2026-12-23
- **Rows**: D1, D2, D5, D6

## Decision

Write the core here, from the data sheet and the published instruction set
manual. Where they disagree, build to the data sheet. Do not use an existing open core.

Build the 16 registers and the 32 bytes of data memory from flip-flops, 384 in
all. Only the program uses the SRAM macro.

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
tests report the open counts as a separate list. The harness in
[`verification/`](../../verification/README.md) uses the same counts, with one exception: it expects
2 for a post-increment load from program memory, where we build 3. That count is
open, so its result does not count either way.

**Where the reference simulator differs.** The pinned
[reference](../../verification/README.md) also charges 2 cycles for `SBI` and
`CBI`, and 1 for a post-increment load from SRAM or I/O. The data sheet gives 1
and 2 (p. 160), and the manual does not differ from it on either. These counts
stay ratified. The simulator is an independent model, not a Microchip document
about this part, and we have no record of what its two figures rest on. It could
still be right. A measurement on a real part, or public evidence for its figures,
would reopen these counts by a new decision record.

**Rows that look different but do not conflict here:**

- `RCALL` and `ICALL` are 3 or 4 in the DS and 3 in the ISM (pp. 19, 81, 111).
  We build 3, which both allow.
- The five skip instructions are 1, 2 or 3 in the DS and 1 or 2 in the ISM
  (pp. 19, 20). The third figure is for skipping a two-word instruction
  (ISM p. 69), and this core has none.

**Conflicts inside the data sheet:**

- DS p. 25 says an SRAM access takes two cycles. The summary gives one for `LDS`,
  `STS` and plain `LD`, and we follow it. The ISM agrees for `STS` and plain
  `LD`, but not for `LDS`. One cycle can be built here: flip-flops can be read in
  the clock that computes the address, and written at its end. A clocked memory
  macro could not do that. Page 25 describes how the original's memory works
  inside. A program sees only the cycle count.
- DS p. 21 says the jump at an interrupt vector takes three cycles. Both
  summaries give 2 for `RJMP`, and we use 2.

## Consequences

Issue #5 can start once this is ratified. The core in
[`rtl/README.md`](../../rtl/README.md) fetches from `gf180-sram`, which returns
data one clock after the address. A byte read from program memory therefore costs
one extra clock every time, as DS p. 115 says. That gives 2 for a plain `LD` and
3 with pre-decrement (DS p. 160), and 3 with post-increment (open, above).
