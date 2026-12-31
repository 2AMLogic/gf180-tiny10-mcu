# Work Log

Chronological record of completed work in this repository, maintained by the Guide role.

Entries are grouped by date, newest first. Each entry references the merged PR or closed issue.

<!-- Maintained automatically by the Guide triage agent. Manual edits are fine but may be overwritten. -->

## Archives

## Entries

### 2026-12-30

- **PR #103**: fix: require the routed SPEF before publishing layout files
- **PR #102**: docs: mark spec/timing-estimate/run.sh as superseded
- **PR #104**: Remove unused register snapshots and repeated address parsing from instruction trace replay
- **Issue #90** (closed): Validate only the routed artifacts that layout collect publishes
- **Issue #70** (closed): Remove the superseded stand-in timing scripts from spec/timing-estimate (run.sh, datapath.v)
- **Issue #96** (closed): Remove unused register snapshots and repeated address parsing from instruction trace replay

### 2026-12-29

- **PR #38**: perf: shorten the core's late timing paths toward 15 MHz
- **Issue #24** (closed): Close core timing at 15 MHz: the built core misses by 1.8 ns

### 2026-12-28

- **PR #99**: refactor(verification): take the gate benches' one-bit output map from one include
- **PR #97**: fix(layout): connect every input of the core, and restore the gate run on the routed netlist (#94)
- **PR #95**: test(verification): cover pin wake, protected clock writes and watchdog reset in C
- **Issue #98** (closed): Share the scalar output map between the two gate compatibility benches
- **Issue #94** (closed): Restore the gate compatibility run on the current routed core_sram netlist
- **Issue #76** (closed): Add compiled C programs for sleep, the watchdog and the protected clock write to the conformance set

### 2026-12-26

- **PR #92**: feat(layout): the first layout clean on the stock deck, at the klt pin with the fill fix
- **Issue #29** (closed): First layout: core and program SRAM through DRC and LVS
- **PR #89**: chore(verification): drop the unused watchdog bit constants
- **PR #88**: fix(layout): write the PNG scale bar as "um", which its font can draw (#50)
- **Issue #86** (closed): Remove unused watchdog bit constants from the sleep and watchdog benches
- **Issue #50** (closed): Floorplan PNGs: the scale bar's µ renders as a missing-glyph box

### 2026-12-25

- **PR #85**: Run the conformance programs on the routed core_sram netlist
- **PR #83**: test(tpi): remove the never-called expect_error_then_break helper
- **PR #81**: docs(verification): map sysctrl to gates: area, flip-flop kinds, latches and loops
- **Issue #78** (closed): Run the conformance programs on the routed core_sram netlist
- **Issue #82** (closed): Remove the never-called expect_error_then_break helper from the programming-port tests
- **Issue #77** (closed): Map sysctrl to gates: its area, flip-flop kinds, latches and loops are in no record
- **PR #80**: feat(flow): pre-layout static timing of the programming port and handover (part of #32)
- **PR #68**: feat(rtl): NVM bytes for a program and a proposed clock-handover record (part of #32)
- **PR #37**: feat: draw the whole-chip floorplan, with and without the OTP
- **Issue #30** (closed): Draw the whole-chip floorplan, with and without the OTP

### 2026-12-24

- **PR #75**: chore(verification): drop the never-used Edges class from the sysctrl bench
- **PR #73**: chore(verification): drop an unused helper and an unused import from the sleep benches
- **Issue #74** (closed): Remove the never-used Edges class and its two imports from sysctrl_bench.py
- **Issue #72** (closed): Remove an unused helper and an unused import from the two test_sleep.py benches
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
