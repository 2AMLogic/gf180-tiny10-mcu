# Work Plan

Backlog snapshot from current GitHub label state, maintained by the Guide role.

The body below is a snapshot of GitHub label state as of the last merged docs-maintenance PR — it may lag live labels until the next one merges. The `_Generated:` stamp at the top of the generated region dates the snapshot; `git log -1 -- WORK_PLAN.md` finds the merge that wrote it.

<!-- Maintained automatically by the Guide triage agent. Manual edits are fine but may be overwritten. -->

<!-- guide:plan-body:start -->
_Generated: 2026-12-24T04:34:55Z (snapshot; compare against live labels)_
## Operator Attention: Merge-Risk-Hold Pileup

Judge-approved PRs under a hold (`loom:blocked` or `loom:operator`) — a human merge decision, or the prerequisite shown, is missing.

_None._

## Very Important

`loom:very-important` (one counts per workspace); every stage takes these first.

_None._

## Important

`loom:important`; taken before unlabelled work.

- **#24**: Close core timing at 15 MHz: the built core misses by 1.8 ns
- **#29**: First layout: core and program SRAM through DRC and LVS *(held)*
- **#32**: Build the programming port and settle the SRAM clock handover

## Ready

Human-approved issues (`loom:issue`) ready for implementation — excluding held (`loom:blocked`/`loom:operator`/`loom:frozen`), `loom:building`, and issues with an open linked PR (native admission `OPEN_PR`; listed under Issues with Open PRs).

- **#32**: Build the programming port and settle the SRAM clock handover
- **#33**: Build clock control, reset, sleep and the watchdog logic

## Issues with Open PRs (Not Dispatchable)

`loom:issue` issues an open linked PR already holds — native admission would refuse them (`OPEN_PR`); listed with the PR and its stage, not counted above.

_None._

## In Progress

Issues currently being built (`loom:building`).

- **#23**: Plan the OTP into the part: antifuse program memory with an on-chip charge pump
- **#24**: Close core timing at 15 MHz: the built core misses by 1.8 ns
- **#30**: Draw the whole-chip floorplan, with and without the OTP
- **#31**: Build the 16-bit timer
- **#34**: Build the ADC and comparator control logic
- **#41**: Record and test the PCMSK clear direction: clearing a mask bit on a high pin sets PCIF0
- **#43**: A successor area record: rtl/ now has eight files and includes the port logic
- **#45**: Layout: one net of core_sram still violates the antenna rule after repair
- **#47**: Pin the waited <= 2 invariant that control.v's clock comparisons rest on

## PRs Awaiting Review

PRs waiting on Judge (`loom:review-requested`).

- **#37**: feat: draw the whole-chip floorplan, with and without the OTP
- **#38**: perf: shorten the core's late timing paths toward 15 MHz
- **#48**: fix(layout): route the core layout antenna-clean, gate on the count
- **#49**: feat: add the 16-bit timer with its compare outputs and input capture

## Approved (Awaiting Merge)

PRs that passed review (`loom:pr`); unmarked PRs are queued for Champion auto-merge, PRs marked `*(held …)*` are not (the hold decides).

_None._

## Proposed

Issues carrying `loom:curated`.

- **#23**: Plan the OTP into the part: antifuse program memory with an on-chip charge pump *(curated)*
- **#24**: Close core timing at 15 MHz: the built core misses by 1.8 ns *(curated)*
- **#29**: First layout: core and program SRAM through DRC and LVS *(curated)* *(held)*
- **#30**: Draw the whole-chip floorplan, with and without the OTP *(curated)*
- **#31**: Build the 16-bit timer *(curated)*
- **#32**: Build the programming port and settle the SRAM clock handover *(curated)*
- **#33**: Build clock control, reset, sleep and the watchdog logic *(curated)*
- **#34**: Build the ADC and comparator control logic *(curated)*
- **#41**: Record and test the PCMSK clear direction: clearing a mask bit on a high pin sets PCIF0 *(curated)*
- **#43**: A successor area record: rtl/ now has eight files and includes the port logic *(curated)*
- **#45**: Layout: one net of core_sram still violates the antenna rule after repair *(curated)*
- **#47**: Pin the waited <= 2 invariant that control.v's clock comparisons rest on *(curated)*

## Proposed (Architect / Hermit)

_None._

## Epics

_None._

## Backlog Balance

| Bucket | Count |
|------|-------|
| Operator merge-risk holds | 0 |
| Very important | 0 |
| Important | 3 |
| Ready (`loom:issue`, net of holds/building/open-linked-PRs) | 2 |
| In Progress (`loom:building`) | 9 |
| Held, no other bucket | 2 |
| PRs awaiting review | 4 |
| Approved PRs awaiting merge | 0 |
| Curated | 12 |
| Architect / Hermit proposals | 0 |
| Active epics | 0 |
<!-- guide:plan-body:end -->
