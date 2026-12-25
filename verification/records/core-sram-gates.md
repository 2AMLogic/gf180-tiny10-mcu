# The programs on the routed core_sram netlist

Recorded 2026-12-25 (issue #78). **All 196 checks of the run on `rtl/` were repeated on the
routed netlist: 193 passed, 3 are the open differences that depend on O10, none failed.**
This holds with R16 to R31 set by instructions before each program. With the registers left
as they power up, the run fails: see "Unknown values" below. Some assertions inside three
kinds of check cannot be made at the ports and are listed below. Zero delay: nothing here is
a timing result. Results here are not edited: a later record replaces this one and says why.

| Item | Value |
|---|---|
| Command | `make -C verification gates` (`python3 run_compat.py --gates layout/out/route/core_sram.v`) |
| Netlist | [`layout/out/route/core_sram.v`](../../layout/out/route/core_sram.v), sha256 `14b220dd5df4ccd7ef74e64f9ca59ab3a793cdaaadd7a76d326f000d6767776e` |
| Netlist's RTL | `c4bb1ac`, per the [layout record](core-sram-layout.md) |
| Cell models | `gf180mcu_fd_sc_mcu9t5v0`, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`, `gf180mcuD` |
| | `gf180mcu_fd_sc_mcu9t5v0.v` sha256 `7dc2d6578c3580b0716c6a883a1b33c6cc7172f29c74ac1b148b0b20f981fe16` |
| | `primitives.v` sha256 `fc47cb4d4e50feb06847eba4bb1d67bec09a648fe2ab7aeab30248cb75d3609c` |
| Compared with | `scripts/check.sh compat-core` on `rtl/` as of `baea609` (the last commit to change `rtl/`), with the programs of this record's commit: 196 checks, 193 passed, 3 open |
| Tools | Icarus Verilog 13.0, cocotb 2.0.1, avr-gcc 7.3.0 |

**The netlist is older than the RTL it is compared with.** Its core has no `nvm_addr`,
`nvm_rdata`, `stall`, `sleep` or `wdr`. No program here failed for that.

## Results

| Check | Repeated on gates | Result |
|---|---|---|
| 192 instruction cases, 4 chunks: results, SREG, next address, cycles | all 192 | 189 pass, 3 open (O10) |
| `blink` | yes | pass |
| `constants` | yes, without two assertions | pass |
| `interrupts`: 6 services | yes, without two assertions | pass |
| `pwm`: writes and the waveform on PB0 | yes | pass |

No check is left out. The open results, reported apart as on `rtl/`: `ld_x_post_flash`,
`ld_y_post_flash` and `ld_z_post_flash` take 3 cycles where the DS summary gives 2.

### Assertions not made on gates

| Check | Not asserted | Reason | Judged instead on |
|---|---|---|---|
| `st_x_sram`, `st_x_post_sram`, `st_x_pre_sram`, the same three for Y and for Z, `sts_sram` | the store into RAM by the instruction under test, seen as it happens | the RAM is inside the netlist | the byte read back to an I/O address, after its complement was stored there before the instruction |
| `constants` | the bytes loaded through 0x4000 | the program store's output stays inside the netlist | the bytes written to `ECHO` |
| `constants` | the bytes stored in the SRAM copy | the RAM is inside the netlist | the bytes read from the copy and written to `ECHO` |
| `interrupts` | SREG in the handler (I clear) | the program does not put SREG on a port | nothing |
| `interrupts` | R16 to R31, SREG and the stack pointer after the return | they are inside the netlist and the program does not put them on a port | nothing |

## Unknown values

The netlist leaves reset and fetches: with nothing set, each program starts and runs. Its
register file has no reset, and **an `LDI` into an unknown register does not give a fully
known register**. `LDI R16, 0xF0` on the netlist as it powers up leaves R16 as `111100x0`.
So unknown bits reach SREG, the I/O bus and then `trace_valid`, and the run fails
(`GATES_REGISTERS_UNKNOWN=1 make -C verification gates`, exit 1).

For that instruction this is the pessimism of four-state simulation and not a dependence on
the old value: in a diagnostic run, outside the command, R16, R17 and R25 were forced to
0x00 and then to 0xFF, and the result of the `LDI` was 0xF0 both times. The pre-route netlist
`core_sram_synth.v` shows the same unknown bits, so the clock tree is not the cause. This
was not shown for every instruction, and two values are not every value. A logic equivalence
check of the netlist against its RTL would settle it, and has not been run.

The run therefore first has the core execute `IN Rd, SPL` (known from reset, and not through
the ALU) and then `LDI` for R16 to R31, and resets it again. These are the bytes the run on
`rtl/` deposits in the registers. No internal net is forced or deposited, and the RAM starts
unknown.

## Negative control

`make -C verification gates-control` swaps the first 2-input NAND of the ALU
(`\u_core/u_alu/_323_`) for a 2-input NOR. The run exits 1, with wrong SREG and register
values in `instructions-00` and a later chunk that does not reach its stop loop.

## The same run before routing

`core_sram_synth.v` (sha256 `621155d777d5ffc370b500605596605e20bebd7ae415c89b93acba671490a7c8`)
gives the same 196 checks: 193 passed, 3 open.
