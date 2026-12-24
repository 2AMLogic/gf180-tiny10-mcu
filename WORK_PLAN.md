# Work Plan

Backlog snapshot from current GitHub label state, maintained by the Guide role.

The body below is a snapshot of GitHub label state as of the last merged docs-maintenance PR — it may lag live labels until the next one merges. The `_Generated:` stamp at the top of the generated region dates the snapshot; `git log -1 -- WORK_PLAN.md` finds the merge that wrote it.

<!-- Maintained automatically by the Guide triage agent. Manual edits are fine but may be overwritten. -->

<!-- guide:plan-body:start -->
_Generated: 2026-12-24T15:15:33Z (snapshot; compare against live labels)_
## Operator Attention: Merge-Risk-Hold Pileup

Judge-approved PRs under a hold (`loom:blocked` or `loom:operator`) — a human merge decision, or the prerequisite shown, is missing.

- **#27**: docs: plan the OTP in and report its area and package shortfall *(held: champion ratification hold)*
- **#37**: feat: draw the whole-chip floorplan, with and without the OTP *(held: champion ratification hold)*
- **#38**: perf: shorten the core's late timing paths toward 15 MHz *(held: champion ratification hold)*

## Very Important

`loom:very-important` (one counts per workspace); every stage takes these first.

_None._

## Important

`loom:important`; taken before unlabelled work.

- **#24**: Close core timing at 15 MHz: the built core misses by 1.8 ns
- **#29**: First layout: core and program SRAM through DRC and LVS *(held)*
- **#32**: Build the programming port and settle the SRAM clock handover
- **#59**: Re-run the core_sram layout with carry_add.v: flow/par.py cannot synthesize the core *(held)*

## Ready

Human-approved issues (`loom:issue`) ready for implementation — excluding held (`loom:blocked`/`loom:operator`/`loom:frozen`), `loom:building`, and issues with an open linked PR (native admission `OPEN_PR`; listed under Issues with Open PRs).

_None._

## Issues with Open PRs (Not Dispatchable)

`loom:issue` issues an open linked PR already holds — native admission would refuse them (`OPEN_PR`); listed with the PR and its stage, not counted above.

_None._

## In Progress

Issues currently being built (`loom:building`).

- **#23**: Plan the OTP into the part: antifuse program memory with an on-chip charge pump
- **#24**: Close core timing at 15 MHz: the built core misses by 1.8 ns
- **#30**: Draw the whole-chip floorplan, with and without the OTP
- **#32**: Build the programming port and settle the SRAM clock handover
- **#34**: Build the ADC and comparator control logic

## PRs Awaiting Review

PRs waiting on Judge (`loom:review-requested`).

_None._

## Approved (Awaiting Merge)

PRs that passed review (`loom:pr`); unmarked PRs are queued for Champion auto-merge, PRs marked `*(held …)*` are not (the hold decides).

- **#27**: docs: plan the OTP in and report its area and package shortfall — closes #23 *(held: champion ratification hold)*
- **#37**: feat: draw the whole-chip floorplan, with and without the OTP — closes #30 *(held: champion ratification hold)*
- **#38**: perf: shorten the core's late timing paths toward 15 MHz *(held: champion ratification hold)*

## Proposed

Issues carrying `loom:curated`.

- **#23**: Plan the OTP into the part: antifuse program memory with an on-chip charge pump *(curated)*
- **#24**: Close core timing at 15 MHz: the built core misses by 1.8 ns *(curated)*
- **#29**: First layout: core and program SRAM through DRC and LVS *(curated)* *(held)*
- **#30**: Draw the whole-chip floorplan, with and without the OTP *(curated)*
- **#32**: Build the programming port and settle the SRAM clock handover *(curated)*
- **#34**: Build the ADC and comparator control logic *(curated)*
- **#50**: Floorplan PNGs: the scale bar's µ renders as a missing-glyph box *(curated)* *(held)*
- **#59**: Re-run the core_sram layout with carry_add.v: flow/par.py cannot synthesize the core *(curated)* *(held)*
- **#69**: port_b: compare the DIDR0-gated level in the asynchronous pin-change wake *(curated)* *(held)*

## Proposed (Architect / Hermit)

- **#70**: Remove the superseded stand-in timing scripts from spec/timing-estimate (run.sh, datapath.v) *(hermit)* *(held)*

## Epics

_None._

## Backlog Balance

| Bucket | Count |
|------|-------|
| Operator merge-risk holds | 3 |
| Very important | 0 |
| Important | 4 |
| Ready (`loom:issue`, net of holds/building/open-linked-PRs) | 0 |
| In Progress (`loom:building`) | 5 |
| Held, no other bucket | 2 |
| PRs awaiting review | 0 |
| Approved PRs awaiting merge | 3 |
| Curated | 9 |
| Architect / Hermit proposals | 1 |
| Active epics | 0 |
<!-- guide:plan-body:end -->
