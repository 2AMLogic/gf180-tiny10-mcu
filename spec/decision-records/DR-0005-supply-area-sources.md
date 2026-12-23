# DR-0005: Supply, area and sources

- **Status**: PARTIALLY RATIFIED on merge of pull request #11, after the operator ratifies it. Until then: proposed.
  - **RATIFIED**: the 3.0 to 3.6 V supply (row C1).
  - **Not ratified**: the area limit (A14; open row O5), the floorplan, package
    fit (O8) and the 5 V stretch.
- **Date**: 2026-12-23
- **Rows**: C1, A14

## Decision

1. The supply is 3.0 to 3.6 V. 5 V ± 10 % is a stretch goal.
2. The die is at most 2.0 mm², including six pads and no closed pad ring.

## Supply

The SRAM, oscillator, ADC and reset siblings are all characterised around 3.3 V.
Most cover ± 10 %, but the oscillator's budget covers only 3.0 to 3.6 V. The
PDK's slow and fast standard cell libraries are also at 3.00 and 3.60 V, so
logic timing cannot be checked outside that range.
Two pieces already look towards 5 V: the pads and the standard cells. The others
would need new design. This excludes:

- boards that run at 5 V, and standard 5 V programmers;
- batteries that fall below 3.0 V, such as coin cells and pairs of AA cells;
- programs that watch for a 4.5 V or 3.7 V supply level;
- clocks above 8 MHz.

## Area

First floorplan. All areas in mm².

| Part | Area | Basis |
|---|---|---|
| Program SRAM | 0.414 | sibling LEF, 676.5 × 611.6 µm |
| Digital logic, data memory, registers | 0.250 | allowance; two estimates give 0.19 and 0.36 |
| Main oscillator | 0.116 | sibling layout, 1042.6 × 111.3 µm |
| ADC | 0.117 | sibling record |
| Reset cells without temperature sensor | 0.223 | sum of three sibling cells; no such layout exists |
| Second supply threshold | 0.074 | allowance: one more comparator like the first |
| Comparator | 0.021 | sibling record |
| Watchdog oscillator | 0.030 | allowance |
| ADC input switches and V_CM | 0.030 | allowance |
| **Blocks** | **1.275** | |
| At 80 % utilization | 1.594 | |
| Six pads, 75 × 350 µm | 0.158 | sibling pad size |
| **Die** | **1.75** | |

- With the higher digital estimate the die is 1.89 mm², still inside the bound.
- With the whole `gf180-temp-por` it is 2.19 mm², outside. The bound depends on
  a reset-only version (O5).
- Four ring corners would add 0.504 mm² and also break it. The pads therefore
  sit without a closed ring, which `gf180-io-ring` does not yet support (O6).
- Routing around the 1.04 mm long oscillator is not modelled.

## Sources

DS is Microchip DS40002060A. Sibling repositories, all under
`github.com/2AMLogic`, were read at these commits:

| Repository | Commit |
|---|---|
| gf180-rcosc | `cd2cbf66608ad8c20fdb448cbee05098bbb440ae` |
| gf180-sram | `dbb89b0477770e63eca0e235b73f08e3003eeca1` |
| gf180-sar-adc | `7a03c75e8bce3952aa057e756a40f12f5ac3b6f0` |
| gf180-comparator | `bfcd2ce2c658bad514c4267cf86b67f51d5f8969` |
| gf180-temp-por | `d9b5905ae1cbe4e2a9e816418ac5f0b0cbced30d` |
| gf180-io-ring | `179331021e81dae036028bfbb7b07fff08a055b3` |
| gf180-efuse-otp | `a8a20fbb1d771760669c7cca3ea32adddbc5cd5f` |
| gf180-antifuse | `b9652551981a2de4d1c9aee6f0faefd1ddd348e1` |
| gf180-charge-pump | `1a0d6087ef4a334893b9c7605f6dab86d19a4148` |
| gf180-riscv-soc | `adf5eed5f50526a1cc32e42be418412edff06b34` |
