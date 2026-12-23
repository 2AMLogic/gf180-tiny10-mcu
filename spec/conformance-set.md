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

**Where this stands.** Nothing has passed yet: the core executes only `NOP`.
Today S1 to S3 run on an independent simulator, which tests the programs and not
our chip. S4 and S5 are built but not run.
