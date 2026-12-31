# verification

The compatibility harness and the cocotb testbenches. Compatibility is
measured, not claimed: a program is built with `avr-gcc -mmcu=attiny10`, run
on an independent reference and on the core in `rtl/`, and what each of them shows
is compared with what the data sheet says. Recorded results are append-only evidence.

## Running it

```
pnpm check:ci                    everything below, through scripts/check.sh
scripts/check.sh compat          build the programs, run them on the reference, compare
scripts/check.sh compat-core     run the same programs on rtl/ with cocotb and Icarus Verilog, compare
scripts/check.sh cocotb          the cocotb tests of rtl/ on Icarus Verilog, and their coverage
scripts/check.sh lint            shellcheck, a byte-compile of the Python, and spec/calc.py, the arithmetic
                                  behind spec/target-spec.md (fails when a bound stops covering its estimate)
```

`scripts/check.sh` installs nothing. It first checks every tool against the
pins in `scripts/setup-env.sh` (`--check`, or the part that a group needs:
`--check-compat`, `--check-core`, `--check-cocotb`) and fails on a missing tool or a wrong version;
nothing is skipped. To set up a machine:

- AVR toolchain: on Ubuntu 24.04, `apt-get install` the packages named by
  `PIN_AVR_APT` in `scripts/setup-env.sh`. Elsewhere, install the same three
  versions by hand (avr-gcc 7.3.0, binutils 2.26.20160125, avr-libc 2.0.0).
- Reference: `scripts/fetch-reference.sh` clones and builds it under
  `build/avrtest/` at the pinned commit. `COMPAT_REFERENCE` points at another
  directory holding the same build.
- Icarus Verilog 13.0 and cocotb 2.0.1: Icarus from its release source (the
  pinned tarball, as in `.github/workflows/verification.yml`); cocotb in a
  venv at `.venv`, which `scripts/check.sh` picks up. cocotb 2.0.1 does not
  install on Python 3.14:

  ```
  eval "$(scripts/setup-env.sh --pins)"
  uv venv --python 3.12 .venv
  uv pip install "cocotb==$PIN_COCOTB"
  ```

`make -C verification` runs the same programs and tests without checking the
pins. Activate the venv first (`. .venv/bin/activate`).

CI runs the same `scripts/check.sh` groups on every pull request and on
every push to `main`, after installing exactly the pinned tools.

## Programs and what a pass means

| Program | Source | On the reference | On the core | A pass means |
|---|---|---|---|---|
| `instructions` | `programs/instructions/cases.py`, emitted as four chunks by `gen.py` | run with the instruction log | run | every row of the data sheet's instruction set summary gives the expected result, SREG byte and cycle count |
| `blink` | `programs/blink.c` | run with the instruction log | run | the unmodified binary, linked with the default start-up code, runs from the reset vector to `exit`, and DDRB and PORTB receive `01 01 00 01 00 01 00` in that order |
| `constants` | `programs/constants.c` | run with the instruction log | run | eight bytes loaded through data address `0x4000` equal the eight bytes at those flash addresses of the built program, land in SRAM, and are written from there to the bench's test register `ECHO` |
| `interrupts` | `programs/interrupts.c` | not run. Reported NOT MODELLED, never a pass: the reference simulates neither interrupts nor I/O | run, with falling edges on PB2 from the testbench | the INT0 logic makes each edge a request; the handler writes PORTB and returns, and the main loop goes on |
| `pwm` | `programs/pwm.c` | not run. NOT MODELLED: the reference simulates no timer | run. The testbench records PB0 for five periods after the program has ended | the writes to DDRB and the four timer registers, and on PB0 a period of 256 clocks with 129 high and 127 low |
| `sleep_int0` | `programs/sleep_int0.c` | NOT MODELLED | drive PB2 low in power-down and release it at the INT0 acknowledge | the CPU clock stays stopped until PB2 goes low, the handler and main write their markers in order, and the CPU goes back to sleep |
| `sleep_pcint` | `programs/sleep_pcint.c` | NOT MODELLED | change PB0 in power-down | the stopped CPU wakes on the pin change, serves vector 2, resumes main and sleeps again |
| `clock_prescaler` | `programs/clock_prescaler.c` | NOT MODELLED | measure successive rising edges of `clk_sys` | a late CLKPSR write leaves the divide-by-8 setting and its period intact. A write inside the CCP window selects divide-by-1 and the period falls by a factor of eight |
| `watchdog_reset` | `programs/watchdog_reset.c` | NOT MODELLED | run the same image across a watchdog reset | the first instruction after each reset is at PC 0. The program reads PORF on power-up and WDRF after the watchdog reset, then writes a different marker |

`verification/run_compat.py` builds with `make programs` (`avr-gcc -mmcu=
attiny10 -Os -Wall -Wextra`), runs each program and exits non-zero on any
mismatch. A deliberate wrong expected value fails it; so does a missing
compiler or a missing reference. `run_compat.py --core` does the same on the core:
see [The programs on the core](#the-programs-on-the-core).

`make -C verification controls` runs the negative controls of the store check
(`test_run_compat.py`): a store that does not happen, or that goes to another
address, must fail even when an earlier case left the expected byte there. It also runs
those of the coverage check (`test_check_coverage.py`). They need only Python, and
`compat` runs them first.

The programs are our own work and include no vendor header. `programs/regs.h`
gives the I/O register addresses from the data sheet's Register Summary
(DS40002060A, p.157). `interrupts.c` binds its handler to vector 1 (INT0,
Table 10-1, p.45) through the `__vector_1` symbol, which the start-up code
declares weak, so no vendor interrupt header is needed either.

## The reference

`avrtest-tiny` and `avrtest-tiny_log`, the Reduced AVR TINY core simulators of
[AVRtest](https://github.com/sprintersb/atest), at the commit pinned as
`PIN_ATEST_COMMIT` in `scripts/setup-env.sh`. It is an instruction-set
simulator only: its own documentation says it does not simulate timers, I/O
ports or interrupts.

It is licensed **GPL-2.0-or-later** (the `COPYING` file of its tree), which
`scripts/fetch-reference.sh` checks before building and records in
`build/avrtest/LICENSE` beside the commit; `PIN_ATEST_LICENSE` carries the
same string next to the pin. It runs as a separate program. Nothing of it is
copied into this repository: the fetch goes to the git-ignored `build/`.

How it is observed, measured on the pinned commit:

- The instruction log (`avrtest-tiny_log`) prints, for each executed
  instruction, its address and every value it reads and writes, as
  `(R16)<-5f`, `(48)<-5a` or `(SPL)->005d`. The harness rebuilds data memory
  from those lines, in execution order. It does not keep register values, but a
  register write whose value is not hexadecimal is still an error; the
  instruction cases check registers through the bytes their programs save. The
  log shows the stopping self-jump as one line more than the instruction count
  counts.
- Many cases store the same byte at the same address, so a stored byte counts
  only if the instruction under test wrote it. `SBIC` and `SBIS` write nothing:
  their cases check that the byte the setup wrote is still there.
- The summary prints `total instr.`, which is exact, and `total cycles`,
  which equals the cycles executed **plus the cost of the next, unexecuted
  instruction**: a stop on the self-jump adds two, a stop at the `-m` limit
  adds the cost of whatever would have run next.
- So the cost of the instruction at trace position *i* is
  `cycles(-m i) - cycles(-m i-1)`: two runs per case, assuming nothing about
  any other instruction in the program.
- Without `-q` an illegal opcode still exits 0, so the exit status is not
  used; the `reason` line is. Every run carries an instruction limit, because
  a run without one can spin forever on a runaway program.

## Where the expected values come from

From the data sheet, [ATtiny4/5/9/10 Data Sheet DS40002060A](https://ww1.microchip.com/downloads/en/DeviceDoc/ATtiny4-5-9-10-Data-Sheet-DS40002060A.pdf).
Every case names the page of the row it exercises: the instruction set
summary on p.159-160, the SREG bit order on p.157. The expected results and
SREG bytes are literals in `cases.py`, worked out from each row's operation
and flags columns. Nothing is derived from the reference.

Where a row gives a range, the reading is recorded in the case's note and in
the `cases.py` docstring:

| Rows | Reading |
|---|---|
| `BRBS`, `BRBC`, the `BRxx` aliases: 1/2 | 1 not taken, 2 taken |
| `CPSE`, `SBRC`, `SBRS`, `SBIC`, `SBIS`: 1/2/3 | 1 no skip, 2 skipping a one-word instruction. 3 (a two-word instruction) cannot arise: every instruction of this core is one word, which the harness checks on each built chunk |
| `RCALL`, `ICALL`: 3/4; `RET`, `RETI`: 4/5 | the lower number, for a program counter pushed as two bytes (p.21 pops two on a return) |
| `LD Rd, X`, `Y`, `Z`: 1/2; `LD Rd, -X`, `-Y`, `-Z`: 2/3 | 1 and 2 for the data space (I/O and SRAM); 2 and 3 for the mapped program memory at `0x4000` and up (p.24). LDS reaches only 0x0040-0x00BF and is a flat 1, and the stores, which cannot reach the read-only mapping, show no range |
| `LD Rd, X+`, `Y+`, `Z+`: 2 | flat 2 |

Two further readings belong here for the spec review (#1):

- `BRGE` and `BRLT` are described as tests of `N ⊕ V` but encoded as tests of
  the S bit, and the reference reads S. The cases load an SREG in which
  S agrees with `N ⊕ V`, as every flag-updating instruction leaves it.
- The data sheet says a `PUSH` lowers the stack pointer by one (p.19) but not
  whether the byte lands at the old or the new value. `push_r16` checks only
  the stack pointer; `pop_r18` checks the round trip.

## Known differences from the reference

Measured at the pinned commit. `KNOWN_DIFFERENCES` in `cases.py` lists each
one; the harness accepts exactly those reference values, fails on a
difference that is not listed, and fails on a listed one that no longer
reproduces.

| Instruction | Reference | Data sheet | Cases |
|---|---|---|---|
| `SBI`, `CBI` | 2 cycles | 1 (p.160) | 4 |
| `RET`, `RETI` | 6 cycles | 4/5, read as 4 (p.159) | 2 |
| `LD Rd, X+`, `Y+`, `Z+` from I/O or SRAM | 1 cycle | 2 (p.160) | 6 |

Results and flags agree with the data sheet for every case, and so does every
other cycle count, including loads from the `0x4000` mapping (2, and 3 with
pre-decrement), which the reference distinguishes from data-space loads.

The simulator is not the authority: the core must follow the data sheet
column, and #1 settles the readings above.

## The programs on the core

`scripts/check.sh compat-core` runs the binaries of `compat` on `rtl/`, and compares them
with the same expected values, through the same checks. The instruction chunks run from
reset on `tests/core/tb_core.v`, with a test register at every address of the peripheral
bus. The S2–S5 programs run on `tests/ports/tb_mcu.v`, where `rtl/port_b.v` and `rtl/timer.v`
answer their own addresses and a test register sits at every other. Registers, RAM and the test registers
start with arbitrary bytes, so a program that relies on them fails. The port registers
start at their reset values, because that is what the part does.

`tests/core_programs/test_programs.py` records what the core does, and judges nothing.
`run_compat.py` compares the records:

- **A result** counts when the program has stored it. A stored byte is read back from the
  memory at the address where the core raised its write strobe: RAM, a test register, or
  a register of the port logic or of the timer.
- **The clocks of an instruction** are those from the end of the one before it to its own
  end.
- **An interrupt** has to go to its vector and then to the handler. Entry and return take 4
  clocks each. I is clear in the handler, and the program goes on where it was, with the
  same R16 to R31, SREG and stack pointer. The testbench puts six falling edges on PB2,
  the INT0 logic makes each one a request, and a pass needs every one of them served.
- **The waveform of `pwm`** is read on PB0. The program starts the timer in 8-bit fast
  PWM with no prescaling and `OCR0A = 0x80`, and ends in a loop. The testbench then clocks
  the core on and reads the pin at each falling edge for five periods. `OC0A` reaches the
  pin through the port logic, so the override is in the path. A pass needs a period of 256
  clocks and 129 clocks high in at least three whole periods (DS pp. 72-74); the first run
  is what is left of the low time before the first BOTTOM.

`tests/sysctrl_programs/test_sysctrl_programs.py` runs S6–S9 on `tests/sleep/tb_sleep.v`,
which adds `rtl/sysctrl.v`. It counts every rising edge at the core's clock port through each sleep, records the
external drive and the level at the pin separately,
the interrupt acknowledge and writes to `ECHO` by the handler and main. For the prescaler
it records both attempted writes on the bus, their readbacks from C and the times of the
system clock edges. For the watchdog it records reset assertion, each boot's first PC,
the flags read from RSTFLR and the branch markers. The watchdog runs while the CPU is
awake. The checks make no timing claim for reset or wake and leave O2, O5 and O11 open.

### Open differences

| Instruction | The programs expect | The core takes | Cases |
|---|---|---|---|
| `LD Rd, X+`, `Y+`, `Z+` from the `0x4000` mapping | 2 (p.160) | 3 (p.115 adds a clock) | 3 |

Neither count is ratified: issue #1 settles it, and `rtl/README.md` has the core's
reading. `OPEN_DIFFERENCES` in `cases.py` lists the three cases. They are reported as OPEN
and are not passes. A difference that is not listed fails the run, and so does a listed
one that no longer shows.

### What still needs a peripheral

| Program | What the run shows | What is missing |
|---|---|---|
| `blink` | the writes to DDRB and PORTB, which the port logic keeps; PB0 follows them | this run reads the registers and not the level on PB0; `tests/ports` checks that |
| `interrupts` | the writes to DDRB, EICRA, EIMSK and PORTB, and six interrupts, each asked for by a falling edge on PB2 | nothing for S4. S6 and S7 cover pin wake on the system-control bench |
| `pwm` | the writes to DDRB and the four timer registers, and on PB0 the waveform of OC0A | nothing for S5. The system-control bench covers clock gating in sleep and power reduction. The comparator capture source is tracked by #34 |

`test_core_compat.py` has the negative controls. It plants errors in the expected values
and in the records of the last run: a wrong flag or clock count in each of the 192
instruction cases, a wrong register or stored byte wherever a case expects one, a
fault in each step of the other programs, and a waveform of `pwm` whose high time or
period is one clock off, that does not move, or that is missing. The S6–S9 controls
also plant a CPU clock before pin wake, remove evidence of interrupt service, change
the measured prescaler period or readback, and remove evidence of the watchdog restart.
Two more are planted in the simulation of each pin wake: the pin moves before the
external drive does, and one pulse reaches the core clock between two samples.
`compat-core` runs them all after the comparison.

## The programs on a gate netlist

```
make -C verification gates [NETLIST=path]          the programs on the netlist
make -C verification gates-control [NETLIST=path]  and the same with one cell swapped: it must fail
```

`NETLIST` is a Verilog netlist of `core_sram` ([`flow/core_sram.v`](../flow/core_sram.v)), with
one port per output bit. The default is `layout/out/route/core_sram.v`. The command behind the
first target is `python3 run_compat.py --gates NETLIST`. It needs the tools of `compat-core`
and the Verilog cell models of the gf180mcuD PDK, which it looks for under `$PDK_ROOT`
(`~/.ciel` if unset); without them it says so and exits 1. CI has no PDK, so neither target is
part of `scripts/check.sh`.

The S1–S5 programs run with the PDK's cell models and zero delay, and
`run_compat.py` judges them with the same checks and expected values as on `rtl/`.
The gate bench has no `sysctrl`. The gate run builds S6–S9 and reports them as incomplete.

- `tests/gates/tb_gates.v` joins the netlist's one-bit ports to the signals of `tb_core.v`, and
  puts `models/prog_sram.v` in place of the SRAM macro. `tb_gates_mcu.v` adds the port logic and
  the timer of `rtl/`, which are not in the netlist. Both take the 41 one-bit output connections
  (I/O address, write mask, write data, interrupt acknowledgments and trace PC) from one include,
  `tests/gates/core_sram_ports.vh`, so that interface is written once; the Makefile gives both
  gate targets that directory to search and the file as a compile dependency. The IRQ input is
  wired at each bench, which differs between them.
- Only the ports are observed: the I/O bus, `irq_ack` and the trace. For that the programs put
  what they have to show on the bus, on every run. An instruction case saves SREG and its
  registers to I/O addresses from 0x20 up. A case that expects a byte in RAM writes the
  complement there first and reads the byte back after. `constants` writes each byte of its
  copy to `ECHO` (0x30). What a netlist run cannot assert is printed at its end.
- Nothing forces or deposits a value inside the netlist. Its registers and RAM start unknown.
  Before each program the core runs a few instructions that set R16 to R31 to the bytes that
  the run on `rtl/` starts with, and is then reset again. The RAM is left unknown.

**Why the registers are set.** Without that, unknown values reach the ports and the run fails.
`GATES_REGISTERS_UNKNOWN=1 make -C verification gates` shows it. In this netlist some bits of
an `LDI` result are unknown while the old value of the register is, so a program cannot make
its own registers known. The records below have the measurement behind this.

**A run fails at once with unknown values at the ports when the netlist has a net that cells
read and nothing drives.** That is what an input the top leaves unconnected becomes: synthesis,
place and route and LVS pass it, and `trace_valid` is X from the first clock (#94). The top
[`flow/core_sram.v`](../flow/core_sram.v) connects every port of the core, and
`layout/check_layout.py` fails on a routed netlist with such a net.

The [current layout record](records/core-sram-layout-carry-add.md#gate-simulation)
gives the results for the published netlist. Earlier runs are recorded for
[the first gate test](records/core-sram-gates.md) and
[the wrapper with every core input connected](records/core-sram-gates-restored.md).

## The port logic

`make -C verification ports` runs `tests/ports/test_ports.py` on `tests/ports/tb_ports.v`:
`rtl/port_b.v` on its own, with its bus driven as the core drives it. A whole byte is
what `OUT` writes, one bit of ones is `SBI` and one bit of zeros is `CBI`.
`models/pin_model.v` stands in for the pads: a pin carries the value the port drives
while its output enable is high, otherwise what the outside drives, otherwise the
pull-up, otherwise 0.

The tests follow DS40002060A. Per pin: the direction, the output value, the input, the
pull-up on its own, the toggle by a write to `PINB`, and break-before-make with and
without `BBMB`. Per interrupt mode: what sets the flag, what lets the request through,
and clearing a flag by the acknowledge and by a write. Also the delay of the synchroniser
at four places in the clock, pulses longer and shorter than a clock, the program example
of p. 55, reset with the clock stopped, and the bits and addresses that do not exist.
`rtl/README.md` has the behaviour and the readings.

The S2–S5 programs use this pin model on `tests/ports/tb_mcu.v`, and S6–S9 use it on
`tests/sleep/tb_sleep.v`.

## The cocotb tests

`make -C verification cocotb` runs every test of `rtl/`, and fails if any test
fails or cocotb is missing. Name a target to run one group:

| Target | What it checks |
|---|---|
| `prog_sram` | The program store model follows the `gf180-sram` port rules |
| `carry_add` | The adder with parallel carries sums like `+` at 8, 9 and 16 bits, and gives the carry into each bit: every sum at 8 bits |
| `ret_clocks_4`, `_5`, `_6` | RET with that many clocks, set by overriding `RET_CLOCKS`: it takes that long, and resumes at the same address with the same stack pointer |
| `fetch` | Reset, every instruction address in order, every program byte, the one-clock delay when a byte read and a fetch collide, holding an instruction, and a jump to every address |
| `core` | Each of the 71 encodings of the data sheet's instruction summary: result, next address, all of SREG, the stack pointer, the other registers, RAM, the peripheral bus, and the clocks. No other word is reported as executed. Also interrupts: entry, return, priority, and the instruction boundary at which a request is served. |
| `coverage` | Every row of the instruction summary has tests that passed in `core`: see [Instruction coverage](#instruction-coverage) |

The fetch and core tests check each clock by number. None of them waits for a
value to appear, so a result that is one clock early or late fails.

A `compat` pass is about the reference, not about `rtl/`. `compat-core` runs the same
programs on `rtl/`.

### Instruction tests

These files are in `tests/core/`:

- `isa.py` lists every mnemonic with its encoding and page numbers. It also says
  which mnemonics are other names for the same encoding.
- `test_alu.py` has the vectors, worked out by hand. It also runs random programs
  and compares them with `model.py`, which derives the flags in a different way
  from the RTL.
- `test_data.py` has the loads, stores, stack transfers and I/O: every part of the
  data space, its first and last bytes, and random programs that mix them with the
  ALU instructions.
- `test_flow.py` has the jumps, branches, skips, calls and returns, with addresses
  worked out by hand. It also has random programs of all 71 encodings that jump
  around the whole memory.
- `test_interrupts.py` raises requests in chosen clocks: in every clock of
  instructions of every length, together with `SEI`, `CLI` and `RETI`, and in all 1023
  combinations of the ten vectors. It also runs the random programs with random
  requests.
- `test_open_clocks.py` has the six clock counts on which the data sheet and the
  manual disagree, apart from the rest. The built counts are in `isa.py`.
- `core_bench.py` runs a program, which is a list of instructions in the order in
  which they should run. After every instruction it checks R16 to R31, SREG, the stack
  pointer, all of RAM and every I/O register, so a store to the wrong address fails. In
  every clock it checks the strobes of the peripheral bus and the interrupt
  acknowledge. It reads the state inside the simulator.
- `random_steps.py` makes the random programs.
- `tb_core.v` puts a test register at every address of the peripheral bus. The one
  at 0x14 holds flags that are cleared by writing 1. A register returns an unknown
  value if the core does not raise the read strobe.

### Instruction coverage

`instruction-coverage.json` has an entry for each of the 112 rows of the data sheet's
instruction summary (pp. 159-160). The data sheet counts 54 instructions, but its summary does not
add up to that number, so we use the rows: 71 encodings and 41 other names for them.

| Field | Meaning |
|---|---|
| `row`, `page` | the row, spelled as in `SUMMARY` in `cases.py`, and its page |
| `alias_of` | for another name, the instruction whose encoding it is |
| `reading` | where we say which clock count we use, if the two Microchip documents disagree |
| `paths` | each way the row can take its time: `when`, the `clocks`, and the `tests` that check it |
| `cannot` | in place of `tests`: why this core cannot take that path |
| `tests` (at the top) | what each test checks after every instruction. `result` is the registers, memory, stack pointer and next address, `flags` is all of SREG, and `clocks` is the count |

A test is named as cocotb reports it, with its parameters in brackets. cocotb gives a
number for some of them: `way` is 0 for a plain pointer, 1 for post-increment and 2 for
pre-decrement.

`check_coverage.py` compares the file with `SUMMARY`, with the aliases in `isa.py`, with the
clocks of the compiled cases, and with the results of the last `core` run. It fails if a row
is missing, if its tests leave the result, the flags or the clocks of a path unchecked, or if
a named test did not run and pass.

### Program images

`models/prog_sram.v` is a behavioral 1 KB store with the pins of the `gf180-sram`
macro. `load()` in `tests/lib/prog_image.py` fills it from a list of 512
instructions. The physical SRAM, the programming pins and the OTP are not
modeled.

## Layout

```
Makefile              build rules and targets
cocotb.mk             shared cocotb/Icarus rules
run_compat.py         builds, runs on the reference or on the core, compares, exits
test_run_compat.py    negative controls of the store check
test_core_compat.py   negative controls of the run on the core
instruction-coverage.json, check_coverage.py, test_check_coverage.py
                      the tests of each instruction, their check, and its controls
records/              recorded results
programs/             compatibility programs, regs.h, instructions/cases.py and gen.py
tests/                the cocotb tests, one directory per target; lib/ is shared.
                      core_programs/ and sysctrl_programs/ run the programs for --core
models/               prog_sram.v, the program store
gate_control.py       negative control of the run on a gate netlist
build/, sim_build/    generated, git-ignored
```

## The memory clock handover

`make -C verification switch` runs `tests/switch/test_switch.py` on `rtl/sram_port.v`
itself. It drives both clocks and the session, and watches the pins of the memory
([DR-0007](../spec/decision-records/DR-0007-programming-port.md), Evidence).

## The timer

`make -C verification timer` runs `tests/timer/test_timer.py` on `rtl/timer.v` itself,
with its bus driven as the core drives it. A read that the core makes has `io_read`
high for one clock; only then does a read of a low byte copy the high byte into the
temporary register.

The tests follow DS40002060A chapter 12. The counter: every clock select, the prescaler
reset and its hold, and both edges of the external clock at two places in the clock.
One test per waveform mode of Table 12-5 on its counter and its compare outputs, the
period and the high time of each family over whole periods, the extremes of OCR0x, the
toggle row, the masking with a fixed TOP, where the OCR0x buffer is taken, and the
flags at TOP and BOTTOM. The compare outputs in the non-PWM modes, force compare, the
override, and the block after a write to the counter. The 16-bit access and the shared
temporary byte. Input capture on both edges, with the timer stopped and running, and the
noise canceler on pulses of one to four clocks. Each interrupt, its enable, its two
clears, and a set in the clock of a clear. `rtl/README.md` has the behaviour and the
readings.

## Clock control, reset, sleep and the watchdog

`make -C verification sysctrl` tests `rtl/sysctrl.v` alone, on `tests/sysctrl/tb_sysctrl.v`:
the bench is the bus, the requests and the pins. `make -C verification sleep` puts the core
on it, with the port logic and the timer, on `tests/sleep/tb_sleep.v`, wired as a chip top
wires them. The clocks are round ones with the ratios of the part; the reset time-out is
the documented 8192 watchdog clocks, so the tests of the reset count it.

| File | What it checks | A pass means |
|---|---|---|
| `sysctrl/test_clock.py` | the divide by 6, the select and the prescaler, inside and outside the CCP window | the rate is the documented one, and no switch makes a pulse shorter than half a period of the fastest source |
| `sysctrl/test_ccp.py` | what CCP reads, which bytes open the window, and for how long | a protected write is taken in the four clocks after the signature and not after; the core sees no request in them |
| `sysctrl/test_reset.py` | power-on, the pin, a pin reset with the clock stopped, `RSTDISBL`, the monitor at level 1, the flags | `rst_n` rises 8192 watchdog clocks and 21 system clocks after the last source lets go; `RSTFLR` holds the source |
| `sysctrl/test_watchdog.py` | the change sequence, the three modes, `WDTON`, `WDR`, at three phases of the watchdog clock | each mode does what DS p. 41 says at its time-out |
| `sysctrl/test_vlm.py` | `VLMCSR`, the flag, its interrupt, level 1 as a reset | the flag follows the selected level; writing 0 clears it for a clock |
| `sysctrl/test_sleep.py` | each mode against each wake source and sources that must not wake it, the clocks it stops, `PRR` | Table 8-1 and Table 8-2 hold, and the core is held four clocks after a wake |
| `sleep/test_sleep.py` | `SLEEP` and `WDR` in programs: the wake, the entry, the level of INT0 and a pin change from power-down, CCP writes from a program | from the wake to the handler's first instruction are nine clocks of the core; a level gone too early wakes without an interrupt |

Wake by the watchdog or by the monitor from standby and power-down, and stopping the
oscillator, are open rows (D9; O2, O5, O11). Tests that use those sources show the logic
and are not results for the rows. `WDTCSR`'s reset value, `WDIE` being cleared by the
vector only in interrupt-and-reset mode, and `VLMF` being writable are readings of ours
(`rtl/README.md`): a test pins each one, and a better public document changes it.
