# Mapped cell area of `sysctrl`, and the sum against the digital allowance

Recorded 2026-12-25 (issue #77). This is the first mapping to gates of clock control, reset,
sleep, protected writes, the watchdog and the supply monitor logic (#33). **It follows
[`core-area-2.md`](core-area-2.md) and [`core-area-3.md`](core-area-3.md), which stay as they
were written.** It replaces two things in them: that clock control, reset, sleep and the
watchdog are not built, and the figure of the port logic.

**`sysctrl` maps to 23,993 µm² (0.024 mm²) of standard cells, with 133 flip-flops, no
inferred latch and no combinational loop.**

| Item | Value |
|---|---|
| RTL | `rtl/` at `1bc0731f76e8ce9d817b1a1cd710ab7db0785867` on `main`: the [eight files](#the-files) of `sysctrl` |
| Top module | `sysctrl`, `TIMEOUT_WDT` 8192 and `WAKE_CLOCKS` 21, the defaults |
| Request | [`flow/request-synth-sysctrl.json`](../../flow/request-synth-sysctrl.json) |
| Cell library | `gf180mcu_fd_sc_mcu9t5v0`, open_pdks `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7` |
| Corner | `ss_125C_3v00` |
| Clock target | 125 ns |
| `klt` | `0.10.11.dev996+gb83f9a0a2bd5`, the commit [`layout/toolchain.json`](../../layout/toolchain.json) pins |
| Yosys | 0.67+post |
| Report | [`sysctrl-area.json`](sysctrl-area.json) |

| Cell area | Cells | Flip-flops | Latches inferred | Combinational loops | Nets with two drivers |
|---|---|---|---|---|---|
| **23,993 µm²** | 723 | 133 | 0 | 0 | 0 |

**The clock target only steers the mapping. It is not a timing result.** The block has
several clocks: the oscillator, the watchdog clock, CLKI, the selected clock, the system
clock and gated copies of it.

## Area by module

Each module was mapped within its own boundary.

| Module | Cell area | Cells | Flip-flops |
|---|---|---|---|
| `watchdog` | 7,273 µm² | 189 | 47 |
| `clock_gen`, without its gates | 5,837 µm² | 171 | 27 |
| `reset_ctrl` | 5,326 µm² | 151 | 33 |
| `sleep_ctrl` | 2,376 µm² | 84 | 12 |
| `vlm` | 1,044 µm² | 37 | 5 |
| `clk_gate`, six instances | 813 µm² | 24 | 6 |
| `ccp` | 762 µm² | 30 | 3 |
| `sysctrl` itself | 562 µm² | 37 | 0 |
| **Total** | **23,993 µm²** | **723** | **133** |

The 723 cells include 26 tie-low cells and one tie-high cell.

## Flip-flops by kind, and the RTL that asks for each

Read from the mapped netlist: the cell of each flip-flop, the net on its clock pin and the
net on its set or clear pin. The names are those of the registers in `rtl/`.

| Cell | Edge, asynchronous pin | Count | Registers |
|---|---|---|---|
| `dffq_1` | rising, none | 27 | `clock_gen`: `clkms` 2, `clkps` 4, `prr` 2. `sleep_ctrl`: `se`, `sm` 3, `sleeping_r`, `mode_r` 2, `held` 3, `stall`. `ccp`: `left` 3. `vlm`: `vlmie`, `vlmf`, `level` 3 |
| `dffrnq_1` | rising, clear | 87 | `clock_gen`: `div3` 2, `div2`, `psc` 9. `reset_ctrl`: `state` 3 of 4, `rst_n`, `warm` 5, `extrf`, `wdrf_r`, `done_s` 2, `tcnt` 14, `tdone`. `watchdog`: all 47 |
| `dffsnq_1` | rising, set | 6 | `reset_ctrl`: `porf`, `state` 1 of 4, `hold_r`, `hold_s` 2. `sleep_ctrl`: `wake` |
| `dffnq_1` | falling, none | 6 | `en_latched` of each of the six `clk_gate` |
| `dffnrnq_1` | falling, clear | 4 | `clock_gen`: `en_clki`, `en_wdt`, `tap[3:2]` |
| `dffnsnq_1` | falling, set | 3 | `clock_gen`: `en_osc`, `tap[1:0]` |

Every kind is what the RTL writes:

- **No asynchronous pin (`dffq`, `dffnq`).** The registers of `clock_gen`, `sleep_ctrl`,
  `ccp` and `vlm` reset on `rst_n` inside `always @(posedge clk)`, so the reset is in their
  data logic. `clk_gate.v` takes its enable at `negedge clk` and has no reset.
- **Clear or set from `por_n`.** `negedge por_n` in `clock_gen.v`, `reset_ctrl.v` and
  `watchdog.v`. The reset value picks the cell: `en_osc` resets to 1 and `tap` to 3, so
  those three are set and the other bits are cleared. `porf` and `hold_r` reset to 1.
- **Clear or set from `hold_r`.** `posedge hold_r` in `reset_ctrl.v`: `tcnt`, `tdone` and
  `done_s` are cleared and `hold_s` is set. The netlist inverts `hold_r` to the active-low
  pin, through a buffer for some of the loads.
- **Set from logic.** `wake` has `posedge wake_set`, and `wake_set` is
  `sleeping_r && |(irq & allowed)` in `sleep_ctrl.v`. In the netlist the set pin is driven
  by combinational gates, as written.
- **`state` of `reset_ctrl`** has two bits in the RTL. Yosys recoded it as one-hot, so it is
  four flip-flops, and the one for `ASSERTED`, the reset state, is the set one.

No latch and no loop is in the report, so no issue was filed for one.

## Negative control

The latch check was shown to fail. In a scratch copy of the sources, the line
`assign io_stopped = io_stopped_i;` of `sysctrl.v` was replaced by an output of
`always @* if (wdton) held_bad = io_stopped_i;`, an incomplete combinational assignment. The
same request, on the same `klt`, then **ended with status 3**, with `latches: 1`,
`unexpected_latches: 1` and `has_critical: true`. The response still said `status: ok`, and
its area did not change, so the exit status and `structural` are what to read. The scratch
copy was not committed.

## The sum against the allowance

[DR-0005](../../spec/decision-records/DR-0005-supply-area-sources.md) allows 0.250 mm² for
all digital logic, the data memory and the registers, and counts the program SRAM apart.

| Part | Cell area | RTL commit of the figure | Where |
|---|---|---|---|
| `core` | 99,780 µm² | `e1efbe0` | [`core-area-3.md`](core-area-3.md) |
| `sram_port` | 3,469 µm² | `e1efbe0` | [`core-area-3.md`](core-area-3.md) |
| `port_b` | 6,983 µm² | `1bc0731` | [`sysctrl-area-port-b.json`](sysctrl-area-port-b.json), this record |
| `timer` | 38,619 µm² | `607e337` | [`core-area-2.md`](core-area-2.md) |
| `sysctrl` | 23,993 µm² | `1bc0731` | this record |
| **Sum** | **172,844 µm² (0.173 mm²)** | | |

**That leaves 77,156 µm² (0.077 mm²) of the 0.250 mm².**

The figures are from three commits, but each still holds at `1bc0731`: `--check … --rerun`
there printed `status: match` for the reports of `core`, `sram_port` and `timer`.

**The port logic had moved.** The check against
[`core-area-2-port-b.json`](core-area-2-port-b.json) printed `status: drifted`: `rtl/port_b.v`
changed after `607e337`. It now maps to 6,983 µm² and 209 cells, up from 6,667 µm² and 197,
with 39 flip-flops, 0 latches and 0 loops as before. One of its flip-flops is now a `dffsnq`
where there were only `dffq`, `dffrnq` and `dffnq`. This record did not trace the port logic's
flip-flops to its RTL.

## How to repeat it

With the pinned `klt`, `yosys` and an installed gf180mcu PDK:

```
klt synthesize flow/request-synth-sysctrl.json --check verification/records/sysctrl-area.json --rerun
klt synthesize flow/request-synth-port-b.json --check verification/records/sysctrl-area-port-b.json --rerun
```

Both printed `status: match` when this was recorded.

## The files

`sha256sum` at `1bc0731`:

```
390436962974975dd7c1fd81ab581af572397b81fa592efa1aa4c43c7142428f  rtl/sysctrl.v
d9bd2f1cb196007050d2762a69ac0ab16c229c84b5fcc8a7fb8d1f4796d92406  rtl/clock_gen.v
80f6eabd019354bb8778739c8ed2ed4c331ef20857b8046c060dd8f638505141  rtl/clk_gate.v
72fcf5daf7ebee6dbce7e435030fb1fc5e7c68b0e3e817c15a976d9c36b7d830  rtl/reset_ctrl.v
7cb7c9cf87df7d59de9f1e85f9a0effbe4bf2af349348a7a05c623db297fe4b1  rtl/ccp.v
dcbf98f0b0193100a4b38aef21155c04f3a7ec0da1234b5869c26e64ef5c1f3e  rtl/sleep_ctrl.v
b87c5173282b89104e4efc5cbd37b2589b0c1d4b1809f3532aa508cbe8ba485f  rtl/watchdog.v
eb8535bfbac91ec4fa9c3676d33545b33b7c211701551e69d09dcf4f22dc188e  rtl/vlm.v
b199a16d7b55a57f41442deaaa515f7cbb91113108897c69dfab9af708aedb77  rtl/port_b.v
```

## What the numbers do not cover

- **No area figure.** The programming port of #32 (`tpi.v`, `tpi_phy.v`, `nvm_regs.v`) is in
  `rtl/` and has none. [`program-timing.md`](program-timing.md) maps it inside a larger top,
  for timing only.
- **Not on `main`.** The control logic of the ADC and the comparator (#34) was in open PR #65.
- **No module ties the peripherals to the core**, and what such a top needs is in no figure.
- **The numbers do not add up to a design.** Each was mapped alone. Mapped together, each may
  move, as the core moved when two unused files were named
  ([`core-area-2.md`](core-area-2.md#what-naming-an-unused-file-does)).
- **Timing and clocks.** There is no constraint or static timing for `sysctrl`. The clock
  select and the prescaler tap are built in `rtl/` as logic on clock nets, and the mapping
  turns them into ordinary gates and multiplexers. That they make no glitch is not shown by
  this mapping, and neither is anything about the asynchronous set of `wake`.
- **Layout.** There is no clock tree, wiring, filler or free space between cells.
- **The order of declarations.** `sysctrl` has one mapping, as written.
