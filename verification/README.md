# verification

cocotb testbenches. Recorded results are append-only evidence.

## Running the tests

They need Icarus Verilog (13.0 tested) and cocotb 2.0.1, which does not install
on Python 3.14. From the repository root:

```
uv venv --python 3.12 .venv
uv pip install cocotb==2.0.1
. .venv/bin/activate
make -C verification
```

The command fails if any test fails or cocotb is missing. Name a target to run
one group:

| Target | What it checks |
|---|---|
| `prog_sram` | The program store model follows the `gf180-sram` port rules |
| `fetch` | Reset, every instruction address in order, every program byte, and the one-clock delay when a byte read and a fetch collide |
| `core` | Each of the 28 register, ALU and status-bit encodings, and `NOP`: result, all of SREG, the other registers, and one clock each. No other word is reported as executed. |

The fetch and core tests check each clock by number. None of them waits for a
value to appear, so a result that is one clock early or late fails.

## Instruction tests

These files are in `tests/core/`:

- `isa.py` lists every mnemonic with its encoding and page numbers. It also says
  which mnemonics are other names for the same encoding.
- `test_alu.py` has the vectors, worked out by hand. It also runs random programs
  and compares them with `model.py`, which derives the flags in a different way
  from the RTL.
- `core_bench.py` runs a program and checks R16 to R31 and SREG after every
  instruction. It reads them inside the simulator, because the core cannot yet
  store them anywhere.

## Program images

`models/prog_sram.v` is a behavioral 1 KB store with the pins of the `gf180-sram`
macro. `load()` in `tests/lib/prog_image.py` fills it from a list of 512
instructions. The physical SRAM, the programming pins and the OTP are not
modeled.
