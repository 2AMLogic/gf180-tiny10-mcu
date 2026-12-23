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
| `core` | `NOP` takes one clock |

The fetch and core tests check each clock by number. None of them waits for a
value to appear, so a result that is one clock early or late fails.

## Program images

`models/prog_sram.v` is a behavioral 1 KB store with the pins of the `gf180-sram`
macro. `load()` in `tests/lib/prog_image.py` fills it from a list of 512
instructions. The physical SRAM, the programming pins and the OTP are not
modeled.
