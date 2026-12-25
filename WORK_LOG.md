# Work Log

Chronological record of completed work in this repository, maintained by the Guide role.

Entries are grouped by date, newest first. Each entry references the merged PR or closed issue.

<!-- Maintained automatically by the Guide triage agent. Manual edits are fine but may be overwritten. -->

## Archives

## Entries

### 2026-12-24

- **PR #63**: docs: record five timer readings as known differences K24 to K28
- **PR #67**: feat(sysctrl): clock control, reset, sleep, the watchdog and the supply monitor
- **Issue #55** (closed): Record the timer's data-sheet readings that a user would notice in the known-differences table
- **Issue #33** (closed): Build clock control, reset, sleep and the watchdog logic
- **PR #64**: refactor: share one peripheral-bus driver between the benches
- **Issue #58** (closed): Share one peripheral-bus driver between the port and timer benches
- **PR #61**: docs(flow): successor area record; request names what core uses
- **PR #56**: test: fail the bench when a call, return or entry outruns its clocks
- **Issue #43** (closed): A successor area record: rtl/ now has eight files and includes the port logic
- **Issue #47** (closed): Pin the waited <= 2 invariant that control.v's clock comparisons rest on
- **PR #49**: feat: add the 16-bit timer with its compare outputs and input capture
- **PR #52**: fix: find a pin change before PCMSK so a mask write sets no flag
- **Issue #31** (closed): Build the 16-bit timer
- **Issue #54** (closed): flow/par.py stops at its request check since rtl/port_b.v landed
- **Issue #41** (closed): Record and test the PCMSK clear direction: clearing a mask bit on a high pin sets PCIF0
- **PR #48**: fix(layout): route the core layout antenna-clean, gate on the count
- **Issue #45** (closed): Layout: one net of core_sram still violates the antenna rule after repair
- **PR #39**: feat(layout): first layout of the core beside the program SRAM
- **PR #40**: feat: add port B logic with the INT0 and pin change interrupts
- **Issue #28** (closed): Build the port logic and pin interrupts
- **Issue #42** (closed): Record the pin model's convention that an undriven pin with no pull-up reads 0

### 2026-12-23

- **PR #26**: chore: run spec/calc.py from the lint group
- **Issue #16** (closed): Run spec/calc.py in CI: the spec's arithmetic gate is not wired into any check
- **PR #11**: docs: propose the target spec and decision records
- **PR #22**: fix: fail the interrupts check unless every raised request is served
- **PR #20**: feat: run compatibility programs on the core and record area
- **PR #19**: feat: add jumps, skips, calls, returns and interrupts to the core
- **Issue #1** (closed): Ratify the target spec
- **Issue #21** (closed): run_compat.py --core passes interrupts on one served request instead of all six
- **Issue #5** (closed): Write the CPU core in Verilog
- **Issue #10** (closed): Run the compatibility programs on the completed core and measure mapped area
- **Issue #9** (closed): Implement control flow, interrupt entry and return on the reduced core
- **PR #17**: feat: add loads, stores, the stack, I/O and data RAM to the core
- **PR #15**: feat: add the registers, ALU and status-bit instructions to the core
- **PR #13**: feat: add the compatibility harness on a reference simulator
- **PR #12**: feat: add reset, instruction fetch and program byte reads
- **Issue #8** (closed): Implement data transfers across SRAM, mapped program bytes and I/O
- **Issue #7** (closed): Implement register and ALU instructions with flag and timing tests
- **Issue #2** (closed): Set up the compatibility test harness
- **Issue #6** (closed): Bring up reset and instruction fetch from synchronous program SRAM
