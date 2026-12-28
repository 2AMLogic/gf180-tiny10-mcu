# The programs on the routed core_sram netlist, with every input of the core connected

Recorded 2026-12-28 (issue #94). **The default gate run on the published
`layout/out/route/core_sram.v` passes again: 196 checks, 193 passed, 3 are the open differences
that depend on O10, none failed, none incomplete.** This holds with R16 to R31 set by
instructions before each program, as in the record of #78; with the registers left as they
power up, the run still fails. Some assertions inside three kinds of check cannot be made at
the ports and are listed below. Zero delay: nothing here is a timing result.

**This record replaces [`core-sram-gates.md`](core-sram-gates.md) as the description of the
published netlist. That one stays as it was written.** The netlist changed, and so did the
layout: [`core-sram-layout-tied.md`](core-sram-layout-tied.md) has the physical results.

| Item | Value |
|---|---|
| Command | `make -C verification gates` (`python3 run_compat.py --gates layout/out/route/core_sram.v`), `NETLIST` unset |
| Netlist | [`layout/out/route/core_sram.v`](../../layout/out/route/core_sram.v), sha256 `9baaf73284adfc1e4b39f753e65b2232c731dda1abc163e564173e4e153a6b8f` |
| Netlist's wrapper | `flow/core_sram.v` of this record's commit, sha256 `7ade73d391a3aa92ca3b9d1eec93a8ac76af8092ce026dc9a54943f3e441e211`, on `rtl/` at `baea609` (the last commit to change `rtl/`) |
| Source revision | `4ac619a`, the head of `main` when the defect was verified, plus this record's change; the netlist was made from it |
| Cell models | `gf180mcu_fd_sc_mcu9t5v0`, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`, `gf180mcuD` |
| | `gf180mcu_fd_sc_mcu9t5v0.v` sha256 `7dc2d6578c3580b0716c6a883a1b33c6cc7172f29c74ac1b148b0b20f981fe16` |
| | `primitives.v` sha256 `fc47cb4d4e50feb06847eba4bb1d67bec09a648fe2ab7aeab30248cb75d3609c` |
| Compared with | the same programs as `scripts/check.sh compat-core` on `rtl/`, which CI runs on this change (`rtl/` last changed in `baea609`, the programs in `3d19ca1`; neither is touched here): 196 checks, as the record of #78 has it |
| Tools | Icarus Verilog 13.0, cocotb 2.0.1, avr-gcc 7.3.0, binutils 2.26.20160125, avr-libc 2.0.0 |

**Unlike the netlist of #78, this one has all of the core's ports**: `nvm_addr`, `nvm_rdata`,
`stall`, `sleep` and `wdr`, which that record had to do without; the wrapper connects all of
them.

## What was wrong

At `4ac619a` the same command on the netlist of #92 (sha256
`10ddf2a5ba0f2750996f4576a8b549a92cd21b8e369a6ad84834d54fb35a9717`) failed after 0 checks: every
program but `interrupts` ended with `while the registers were being set: trace_valid is X` and
`clock 0 after reset: io_wmask is XXXXXXXX`, and `interrupts` stopped on the conversion of an
unknown value. The wrapper `flow/core_sram.v` left two inputs of the `core` instance
unconnected, `stall` and `nvm_rdata[7:0]`, and in the netlist those nine nets are read by
cells and driven by nothing: `\u_core/stall` by six cells, each bit of `\u_core/nvm_rdata` by
one. No tool reports it: `klt synthesize` says `status: ok` with no structural fault, the
route is clean, LVS matches
([klayout-tools#11674](https://github.com/2AMLogic/klayout-tools/issues/11674)).

The cause was isolated on that netlist, by tying nets in copies of it. These runs are
diagnostics outside the committed commands, not results: the committed commands never touch
the netlist, and the fix is in the wrapper, not in the netlist.

| Copy of the netlist of #92 | Result |
|---|---|
| as published | fails after 0 checks: `trace_valid is X` |
| `\u_core/stall` tied to 0 | **196 checks: 193 passed, 3 open** |
| `\u_core/nvm_rdata` tied to 0xFF, `stall` open | fails after 0 checks: `trace_valid is X` |
| `\u_core/nvm_rdata` tied to 0x00, `stall` open | the same |
| `\u_core/stall` tied to 1, the core held for ever | fails: `the program that sets the registers did not end` |

So `stall` is the cause, and `nvm_rdata` is not: with `stall` tied and `nvm_rdata` left open,
all 196 checks come out as on `rtl/`, so the unknown bytes do not reach the ports of these
programs. None of them shows a read of 0x3F00 to 0x3FC3, which is what selects `nvm_rdata` in
the fetch. It is still an input that nothing drives, and a program that reads those addresses
would see it, so the wrapper ties both.

## Results

| Check | Repeated on gates | Result |
|---|---|---|
| 192 instruction cases, 4 chunks: results, SREG, next address, cycles | all 192 | 189 pass, 3 open (O10) |
| `blink` | yes | pass |
| `constants` | yes, without two assertions | pass |
| `interrupts`: 6 services | yes, without two assertions | pass |
| `pwm`: writes and the waveform on PB0 | yes | pass |

No check is left out. The open results, reported apart as on `rtl/`: `ld_x_post_flash`,
`ld_y_post_flash` and `ld_z_post_flash` take 3 cycles where the DS summary gives 2. The S1 to S5
programs are the same five, so these are the S1 to S5 results. No record holds an unknown port
or stored byte.

### Assertions not made on gates

As in the record of #78, and for the same reasons:

| Check | Not asserted | Reason | Judged instead on |
|---|---|---|---|
| `st_x_sram`, `st_x_post_sram`, `st_x_pre_sram`, the same three for Y and for Z, `sts_sram` | the store into RAM by the instruction under test, seen as it happens | the RAM is inside the netlist | the byte read back to an I/O address, after its complement was stored there before the instruction |
| `constants` | the bytes loaded through 0x4000 | the program store's output stays inside the netlist | the bytes written to `ECHO` |
| `constants` | the bytes stored in the SRAM copy | the RAM is inside the netlist | the bytes read from the copy and written to `ECHO` |
| `interrupts` | SREG in the handler (I clear) | the program does not put SREG on a port | nothing |
| `interrupts` | R16 to R31, SREG and the stack pointer after the return | they are inside the netlist and the program does not put them on a port | nothing |

## Unknown values

Unchanged from the record of #78, and shown again on this netlist: with the registers left as
they power up, `GATES_REGISTERS_UNKNOWN=1 make -C verification gates` exits 1. `blink` ends at
clock 38 after reset with `trace_valid is X`, `constants` at clock 55, and `instructions-00`
stores unknown bytes at 0x20 and 0x21. The run therefore still has the core execute `IN Rd,
SPL` and then `LDI` for R16 to R31 before each program, and resets it again. No internal net is
forced or deposited, the RAM starts unknown, and the unknown-value checks of the testbench are
those of #78.

## Negative control

`make -C verification gates-control` swaps `\u_core/u_alu/_369_`, a 2-input NAND of the ALU, for
a 2-input NOR. The run exits 1 on what the programs did, and `gate_control.py` ends with 0:
`swap_plain` gives SREG 0xB4 where the data sheet says 0xAA and 0x54 where it says 0x5A, and
saves 0xE5 at 0x21 where it expects 0x21; a later chunk does not reach its stop loop at 0x03BE.

## The same run before routing

`core_sram_synth.v` (sha256
`4ad86464ae1602c11cb5f9a853487a9c4313eaf3c19b8fc918cdc582fbf32636`) gives the same 196 checks:
193 passed, 3 open.

## What keeps it from coming back

- `flow/core_sram.v` connects every port of the core: the two inputs to constants, the three
  outputs it does not use left empty on purpose (`.nvm_addr()`, `.sleep()`, `.wdr()`).
- `layout/check_layout.py`, which `scripts/check.sh lint` runs in CI, fails on a routed netlist
  with a net that cells read and nothing drives. On the netlist of #92 it names the nine nets
  above; on this one it finds none and no net with two output pins.
- The gate run itself remains the functional check of the published netlist, and its
  unknown-value detection is unchanged. It is not in CI, which has no PDK.

Each of the three runs above took 10 to 16 s on this host.
