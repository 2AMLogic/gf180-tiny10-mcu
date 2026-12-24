# Conformance set for row D3

Row D3 is met when every item below passes: a program built with an unmodified
`avr-gcc -mmcu=attiny10`, run on our core in simulation, gives the stated result.

Items may be added at any time. **Removing an item, or making it check less,
needs a decision record.** An item that cannot run yet has not passed.

| # | Must cover | Result to check | Program today |
|---|---|---|---|
| S1 | Every row of the instruction set summary (DS pp. 159–160), on registers R16 to R31 | Result, all flags, cycle count | `instructions` |
| S2 | A C program with the compiler's default start-up code, from the reset vector to `exit` | Port writes, in order | `blink` |
| S3 | A constant table in program memory, read through data address 0x4000 | Every byte | `constants` |
| S4 | An external interrupt in C: vector, handler and return | Handler runs, main program resumes, registers and flags intact | `interrupts` |
| S5 | The timer in 8-bit fast PWM, driving an output pin | Period and duty cycle in clocks | `pwm` |

The programs are in [`verification/programs/`](../verification/programs/). They
may be renamed or rewritten if they still cover the item. The compiler version
is pinned in [`scripts/setup-env.sh`](../scripts/setup-env.sh).

**Open results.** `BREAK` and the cycle counts listed in O10 are not settled.
They are checked against what we build and reported apart from S1's result.

**Where this stands** (2026-12-24). The programs run on the core in `rtl/`
as well as on the reference simulator. `scripts/check.sh compat-core` passes 193
of its 196 checks
([`verification/`](../verification/README.md#the-programs-on-the-core)); the other
three are open differences, `LD` with post-increment from program memory (O10). S1
to S4 give the stated results on the core, with the open counts apart; for S2 the
port writes land in DDRB and PORTB of the port logic, which drives PB0 with them.
S4 passes with the request coming from the INT0 logic: the testbench puts falling
edges on PB2. S5 passes with the timer in `rtl/timer.v`: its output OC0A reaches
PB0 through the port logic, and the pin shows a period of 256 clocks, 129 high and
127 low. Every item of the set passes on the core, so D3 is met as the set stands.
