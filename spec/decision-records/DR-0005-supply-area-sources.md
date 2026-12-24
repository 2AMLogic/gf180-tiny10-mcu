# DR-0005: Supply, area and sources

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: the 3.0 to 3.6 V supply (row C1).
  - **Not ratified**: the area limit (A14; open row O5), the floorplan, package
    fit (O8) and the 5 V stretch.
  - **Revised for #23, proposed**: the OTP rows of the area table and the package
    fit (O8). The area limit of decision 2 is not changed.
- **Date**: 2026-12-23
- **Rows**: C1, A14

## Decision

1. The supply is 3.0 to 3.6 V. 5 V ± 10 % is a stretch goal.
2. The die is at most 2.0 mm², including six pads and no closed pad ring.

## Supply

The range is the one `gf180-rcosc` is specified for: 3.0 to 3.6 V. It is the
narrowest of the blocks we plan to use. The SRAM, ADC, comparator and reset
siblings are characterised from 2.97 to 3.63 V.

The standard cells do not set the limit. In the pinned PDK, both the 7-track and
the 9-track library have timing views for three supplies: 1.62 to 1.98 V, 3.00
to 3.60 V and 4.50 to 5.50 V.

This range excludes:

- boards that run at 5 V, and standard 5 V programmers;
- batteries that fall below 3.0 V, such as coin cells and pairs of AA cells;
- programs that watch for a 4.5 V or 3.7 V supply level;
- programs that need the original's 12 MHz grade, which it has only from 4.5 V
  (DS p. 126).

**What would have to change to widen it:**

- *To 2.97 to 3.63 V:* an oscillator budget over that range. Timing would then
  need cell views at 2.97 and 3.63 V, or a stated derating.
- *Lower:* all of that further down, and new reset thresholds. Today reset can
  stay asserted up to 2.73 V.
- *To 5 V (stretch):* the SRAM, oscillator, ADC, comparator and most of the reset
  block are built from 3.3 V transistors. Each would need a new design in 5 V
  devices, or a 3.3 V regulator on the chip. The cells have 5 V timing views, and
  the pads are designed for a 5 V supply beside a 3.3 V core.

## Area

First floorplan. All areas in mm².

| Part | Area | Basis |
|---|---|---|
| Program SRAM | 0.414 | sibling LEF, 676.5 × 611.6 µm |
| Digital logic, data memory, registers | 0.250 | allowance; estimates give 0.19 (7-track cells), 0.24 (9-track) and 0.36 (scaled from `gf180-riscv-soc`) |
| Main oscillator | 0.116 | sibling layout, 1042.6 × 111.3 µm |
| ADC | 0.117 | sibling record |
| Reset cells without temperature sensor | 0.350 | upper end of the sibling's [own estimate](https://github.com/2AMLogic/gf180-temp-por/issues/834), 0.33 to 0.35; no such layout exists. The three bare cells add up to 0.223 |
| Second supply threshold | 0.074 | allowance: one more comparator like the first |
| Comparator | 0.021 | sibling record |
| Watchdog oscillator | 0.030 | allowance |
| ADC input switches and V_CM | 0.030 | allowance |
| **Blocks** | **1.402** | |
| At 80 % utilization | 1.753 | |
| Six pads, 75 × 350 µm | 0.158 | sibling pad size |
| **Die** | **1.91** | |

- With the higher digital estimate the die is 2.05 mm², just outside the bound.
- With the whole `gf180-temp-por` it is 2.19 mm², outside. The bound depends on
  a reset-only version (O5).
- Four ring corners would add 0.504 mm² and also break it. The pads therefore
  sit without a closed ring, which `gf180-io-ring` does not yet support (O6).
- Routing around the 1.04 mm long oscillator is not modelled.

### With the OTP planned in (O9)

[DR-0004](DR-0004-program-storage.md) plans a 1 KB antifuse array and an on-chip
pump into the part. The siblings' layouts as they stand, scaled by bit count
(*est.*):

| Part | Area | Basis |
|---|---|---|
| Antifuse array, 8,192 bits | 1.362 | `array_32x32`, compact, 0.170 mm² for 1,024 bits: 166 µm² per bit |
| The same with six check bits per word, 11,264 bits | 1.872 | same basis |
| Pump on 10 V devices | 0.860 | routed macro with its five pads, 831 × 1034 µm; its 0.815 mm² device rectangle is 53 % open |
| **Die, array and pump** | **4.13** | the die without OTP plus the two outlines |
| **Die, with check bits** | **4.64** | |
| Die with both blocks cut to their device rectangles, no check bits | 3.93 | the array's, 148 µm² per bit; the pump's, 0.815 mm² |
| Die with only the functional polygons of both, no check bits | 3.39 | array 1.096, pump 0.380 mm²; a floor, not a layout |

- The array and the pump are routed macros that already hold their own open area
  (the array 9.4 % of its device rectangle and 19.5 % of the whole macro outline
  added here, the pump 53 % of its device rectangle), so the placement factor of 0.8 is
  not applied to them again.
  No routing or keep-out between them and the rest of the die is counted.
- Over the bound by 2.1 mm² without check bits and 2.6 mm² with them.
- The array's per-bit figure is that of a mixed test array, not of the thin NMOS
  cell the plan uses (DR-0004).
- Not counted: the check-bit logic, the sense amplifiers beyond those in the
  array macro, the high-voltage switches between pump and array, and the fill the
  array needs to pass DRC.
- The `antifuse_macro` on Run 3 (896 × 1274 µm, 1.14 mm²) is not a basis. 0.97 mm²
  of it is a fixed outline for a test vehicle.
- The 2.0 mm² bound stays. It changes through this record or not at all.
- A die that filled the whole SOT-23-6 body would leave 2.73 mm² for the two
  blocks. They need 2.22 mm², or 2.73 mm² with check bits.

### Package fit (O8)

The data sheet's package drawing (DS p. 161; JEDEC MO-178, variation AB) gives a
body 2.90 mm by 1.60 mm, toleranced to 3.00 by 1.75 mm, with six leads on a
0.95 mm pitch. It notes that the die faces down after trim and form. The nominal
body footprint is 4.64 mm². No die can be larger than that, and a real one leaves
room for the leads, the die attach and the mould.

We found no public statement of the largest die an assembler puts in SOT-23-6. On
2026-12-23 the two shuttle brokers we read offered bare die, chip-on-board or QFN
and no SOT-23-6: [wafer.space](https://wafer.space/) and
[ChipFoundry](https://chipfoundry.io/). So O8 stays open. These facts do not
depend on the answer:

- The die without OTP, 1.9 mm² (*est.*), is 41 % of the body footprint. Whether it
  fits is unknown.
- The die with OTP and check bits, 4.6 mm² (*est.*), is the size of the whole
  nominal body. It leaves no room for leads or mould, so it does not fit.
- Without check bits the die is 4.1 mm², 89 % of the footprint, which leaves
  0.5 mm² for every clearance. No rule in hand says that is enough.
- Each 1.0 mm² of the body that an assembler keeps clear costs the OTP 1.0 mm².

**What to ask an assembler**, for SOT-23-6 and for a larger package if the
operator wants one:

1. The largest die, in each dimension and in area, for a wire-bonded part and for
   a flipped die.
2. The pad rules: pitch, pad size, keep-out from the die edge, and whether pads
   may lie under the die.
3. The die thickness, and whether six pads in the ATtiny10 order (A13) may sit
   without a closed ring (O6).
4. The minimum order and the price per part at that die size.

## Sources

DS is Microchip DS40002060A. Sibling repositories, all under
`github.com/2AMLogic`, were read at these commits. The antifuse, charge-pump and
Run 3 commits were read again for #23; the others are unchanged:

| Repository | Commit |
|---|---|
| gf180-rcosc | `cd2cbf66608ad8c20fdb448cbee05098bbb440ae` |
| gf180-sram | `dbb89b0477770e63eca0e235b73f08e3003eeca1` |
| gf180-sar-adc | `7a03c75e8bce3952aa057e756a40f12f5ac3b6f0` |
| gf180-comparator | `bfcd2ce2c658bad514c4267cf86b67f51d5f8969` |
| gf180-temp-por | `d9b5905ae1cbe4e2a9e816418ac5f0b0cbced30d` |
| gf180-io-ring | `179331021e81dae036028bfbb7b07fff08a055b3` |
| gf180-efuse-otp | `a8a20fbb1d771760669c7cca3ea32adddbc5cd5f` |
| gf180-antifuse | `e7a8b4d24e084cdb6b8bff4fa92c750d17cb80a3` (was `b9652551981a2de4d1c9aee6f0faefd1ddd348e1`); the Run 3 bench plan's ramp-rate decision at `325ec3a5f2a6cd44627af1e4812e5523b8a09085` |
| gf180-charge-pump | `581d6ea9f355a268dacbd9512e71e932113ad9b3` (was `1a0d6087ef4a334893b9c7605f6dab86d19a4148`) |
| gf180-ws-run3 | `1bdfa572e215694726884569aab39ba5130793ea` (release `A.5`) |
| gf180-riscv-soc | `adf5eed5f50526a1cc32e42be418412edff06b34` |
