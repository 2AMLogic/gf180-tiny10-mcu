#!/usr/bin/env python3
"""Draw the whole-chip floorplan, with and without the OTP.

    python3 layout/floorplan.py                     both variants: check them, print the
                                                     areas, write layout/floorplan/*.{svg,json}
                                                     (and .png when Pillow is installed)
    python3 layout/floorplan.py --check             the same, writing nothing (scripts/check.sh)
    python3 layout/floorplan.py --measure --siblings DIR
                                                     read every pinned LEF and GDS again from
                                                     DIR/<sibling>, a checkout of each sibling
                                                     repository, and compare it with the record
                                                     below. Needs git; GDS outlines also need klt.

Standard library only, apart from the two needs named above. The exit status is not 0 if
two outlines overlap, one falls outside the die, or a drawn area differs from the figure in
DR-0005 without a reason recorded here.

Outlines come from the sibling files at the commits recorded below; a block that has no
layout yet is a placeholder drawn with the area DR-0005 allows it. The figures in DR-0005
are the ones on main, plus the OTP rows of pull request #27 where it says so.
"""

import argparse
import dataclasses
import hashlib
import json
import math
import re
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import toolchain_pin  # noqa: E402

OUT = HERE / "floorplan"
VARIANTS = ("no-otp", "otp")

# Spacing, in micrometres. None of these is a PDK rule: each is our estimate for this
# floorplan, and the PDK rules that bound them from below are quoted in README.md.
EDGE = 30.0    # die edge to any block but the pads
CH = 30.0      # routing channel between two blocks
HV_GAP = 100.0 # empty, well-free, between the 3.3 V die and the OTP blocks
HV_CH = 60.0   # the channel that carries the programming voltage from the pump to the array


class OutlineError(Exception):
    pass


@dataclasses.dataclass(frozen=True)
class Outline:
    name: str
    label: str
    kind: str            # lef, gds, pad or placeholder
    width: float         # as drawn in the file, x then y
    height: float
    dr0005: float        # mm2, the figure in DR-0005
    repo: str = None     # sibling repository under github.com/2AMLogic
    path: str = None
    commit: str = None
    sha256: str = None
    cell: str = None     # LEF macro, or the GDS cell whose bounding box is the outline
    bbox: tuple = None   # that cell's bounding box in its own frame (GDS only)
    area_mm2: float = None   # placeholder: the area DR-0005 allows
    pins: str = ""       # where the pins are as drawn, and where this chip wants them
    placed: bool = True  # False: measured for reference only


def _lef(name, label, width, height, dr0005, repo, path, commit, sha256, cell, pins):
    return Outline(name, label, "lef", width, height, dr0005, repo, path, commit, sha256, cell, None, None, pins)


def _gds(name, label, bbox, dr0005, repo, path, commit, sha256, cell, pins, placed=True):
    left, bottom, right, top = bbox
    return Outline(name, label, "gds", right - left, top - bottom, dr0005, repo, path, commit,
                   sha256, cell, bbox, None, pins, placed)


def _pad(name, label, cell, pins):
    gds = _gds(name, label, (0.0, 0.0, 75.0, 350.0), 75.0 * 350.0 / 1e6, "gf180-io-ring",
               "layout/gf180_io_ring.gds", "179331021e81dae036028bfbb7b07fff08a055b3",
               "2a489f66af9318f50e40ed391aebc6b7da2b66d1ebe5fbc39a0c27e76d735904", cell, pins)
    return dataclasses.replace(gds, kind="pad")


def _placeholder(name, label, area_mm2, dr0005, pins):
    return Outline(name, label, "placeholder", 0.0, 0.0, dr0005, None, None, None, None, None, None,
                   area_mm2, pins)


_SRAM = "gf180-sram", "views/sram_256x32.lef", "dbb89b0477770e63eca0e235b73f08e3003eeca1"
_OSC = "gf180-rcosc", "layout/cells/rcosc_top.gds", "cd2cbf66608ad8c20fdb448cbee05098bbb440ae"
_ADC = "gf180-sar-adc", "layout/adc-top/adc_block.gds", "7a03c75e8bce3952aa057e756a40f12f5ac3b6f0"
_CMP = "gf180-comparator", "layout/comparator.gds", "bfcd2ce2c658bad514c4267cf86b67f51d5f8969"
_POR = "gf180-temp-por", "layout/cells/temp_por_top.gds", "d9b5905ae1cbe4e2a9e816418ac5f0b0cbced30d"
_PUMP = "gf180-charge-pump", "layout/hv/charge_pump_hv_macro.lef", "581d6ea9f355a268dacbd9512e71e932113ad9b3"
_AF = "gf180-antifuse", "layout/antifuse_macro/antifuse_macro.lef", "b9652551981a2de4d1c9aee6f0faefd1ddd348e1"

PAD_PINS = ("bond opening at the south end; A, IE, OE, PD, PU and Y at the north end, on Metal2")

OUTLINES = {
    "sram": _lef("sram", "Program SRAM 256 x 32", 676.53, 611.625, 0.414, *_SRAM,
                 "310bbe855e7a0e55b5f7e93e7094b0dd34b208f64abbfdc3133934118e71ec70", "sram_256x32",
                 "LEF: 107 signal pins on the south edge (Metal2); VDD and VSS along the north edge (Metal3)."
                 " As wanted: the digital block sits below it"),
    "osc": _gds("osc", "Main oscillator", (0.0, -0.65, 1042.633, 110.69), 0.116, *_OSC,
                "2452839b6f43156ce0eb8aa51869243dbdee07578a85af9047ff71260d44ba26", "rcosc_top",
                "GDS labels: vdd, vss, t0 to t7 and clk on the north edge, supply at the west end."
                " Placed turned 180 degrees: pins face the chip, supply at the east end"),
    "adc": _gds("adc", "ADC", (-9.46, -14.22, 662.245, 160.58), 0.117, *_ADC,
                "b70635c8b3a7ced119222048716f297c289857d8435559f9bee5148d5c5fbf79", "ADC_BLOCK",
                "GDS labels: sel_in, vref, vcm, vdd and vss 265 to 275 um from the west edge;"
                " dout, doutb, cmpclk and ibias 489 to 563 um; all in the lower 60 um."
                " Placed as drawn"),
    "cmp": _gds("cmp", "Comparator", (-0.25, -12.33, 325.85, 75.87), 0.021, *_CMP,
                "d668ccb543c4ec6482ee78fb00805a7472955944fce07022c505e78eeec6b8ed", "COMPARATOR",
                "GDS labels: vinp, vinn and ibias on the west edge; dout, doutb and clk 282 to 321 um"
                " from the west edge. Placed turned 180 degrees: inputs east, toward the analog supply;"
                " outputs west, toward the digital block"),
    "pad_pb0": _pad("pad_pb0", "Pad", "gpio", PAD_PINS),
    "pad_gnd": _pad("pad_gnd", "Pad", "dvss_pad", "bond opening at the south end; VSS rail on both vertical edges"),
    "pad_pb1": _pad("pad_pb1", "Pad", "gpio", PAD_PINS),
    "pad_pb2": _pad("pad_pb2", "Pad", "gpio", PAD_PINS),
    "pad_vdd": _pad("pad_vdd", "Pad", "dvdd_pad", "bond opening at the south end; VDD rail on both vertical edges"),
    "pad_pb3": _pad("pad_pb3", "Pad", "gpio", PAD_PINS),
    "dig": _placeholder("dig", "Digital logic", 0.250, 0.250,
                        "No layout. Aim: ports on the south edge, the SRAM bus on the north edge,"
                        " analog control on the east edge"),
    "por": _placeholder("por", "Reset", 0.350, 0.350,
                        "No layout of a reset-only block. Aim: RESETn on the west edge, facing the"
                        " digital block; VDD, VSS and IBIAS on the east edge, facing the analog supply."
                        " The sibling's temp_por_top has RESETn on its east edge and its supplies on its west"),
    "vth2": _placeholder("vth2", "Supply threshold 2", 0.074, 0.074,
                         "No design. Aim: supply on the south edge, the trip output on the north"),
    "wdt": _placeholder("wdt", "Watchdog oscillator", 0.030, 0.030,
                        "No design. Aim: supply on the south edge, the clock on the north"),
    "vcm": _placeholder("vcm", "ADC switches and V_CM", 0.030, 0.030,
                        "No design. Aim: pad inputs on the west and south, vinp, vinn, vcm and vref on the north"),
    "array": _placeholder("array", "Antifuse array 8,192 bits", 1.362, 1.362,
                          "No layout of this size. Aim: VPP on the north edge, east part, facing the pump;"
                          " logic on the south edge, facing the digital block. The 1,024-cell test vehicle"
                          " has VPP and its other high-voltage pins on the east edge and its logic on the south"),
    "pump": _lef("pump", "Charge pump, 10 V", 831.31, 1034.25, 0.860, *_PUMP,
                 "feb5b289e34038246619d40adfa0942ff89bf0f3fcf8e576c55a28d5d97e0632", "charge_pump_hv_macro",
                 "LEF: vdd, vss, en, vout and pgood on the north edge, Metal5, 20 x 20 um at 40 um pitch,"
                 " in the west 200 um. Placed turned 180 degrees: vout faces the array"),
    "temp_por_top": _gds("temp_por_top", "Reset with temperature sensor", (-44.25, -394.25, 910.25, 208.25),
                         0.5751, *_POR, "fec5706fc156dca75c7e2f661519eb0d0192b0d868458f9c1be02433d101e7c9",
                         "temp_por_top", "Reference only: DR-0005 counts a reset-only block instead", placed=False),
    "antifuse_macro": dataclasses.replace(
        _lef("antifuse_macro", "Antifuse test vehicle, 1,024 cells", 896.0, 1274.0, 0.0, *_AF,
             "a30d5069e43b9ad73465c8fc12e84a6abf2958ab05f8f818ef1b200c1d31d3ef", "antifuse_macro",
             "Reference only: DR-0005 scales array_32x32 instead"), placed=False),
}

# Drawn areas that differ from DR-0005's figure, and why.
DR0005_DIFFERENCES = {
    "cmp": "DR-0005 quotes the sibling's placement envelope, 325.68 x 63.24 um (0.0206 mm2)."
           " The GDS also draws pin stubs 12 um below and 13 um above it.",
}

AREA_MATCH = 0.0005   # mm2: DR-0005 rounds its figures to three decimals
AREA_BOUND = 2.0      # mm2, row A14: not ratified (O5) and not changed here
# What DR-0005 estimates for the die: 1.91 mm2 from the area table at 80 % utilisation; with the OTP
# 4.13 mm2, pull request #27 at 619c919 (the die without OTP plus the two outlines).
DR0005_DIE = {"no-otp": 1.91, "otp": 4.13}
# DR-0005's other estimates of the digital block, mm2: 7-track cells, 9-track cells, scaled from
# gf180-riscv-soc. The floorplan is drawn at the 0.250 mm2 allowance; report() redraws it at these.
DIGITAL_ESTIMATES = (0.19, 0.24, 0.36)
# The spacings between the rows of the column that sets the height (pads, reset, ADC,
# oscillator, die edge) are estimates too. report() redraws the die with each at these, um.
COLUMN_GAPS = (20.0, 40.0)
# A seal ring is not drawn and EDGE reserves no room for one. Its width here is our estimate,
# not a PDK figure; report() adds it on all four sides.
SEAL_RING = 30.0
# With the OTP the east die margin must carry two strap pairs, which need more than 50 um,
# not EDGE (README.md, power routing plan). The least extra die width that takes, um.
OTP_CORRIDOR_SHORTFALL = 20.0
# The routed core beside its SRAM (#29), die outline in um:
# verification/records/core-sram-layout-antenna.md. report() draws it in place of the digital
# allowance and the SRAM.
ROUTED_CORE_SRAM = (740.0, 860.0)
# Supply straps. Sheet resistance and DC current limit of Metal5 from gf180mcuD's 9-track
# technology LEF at open_pdks f6eeac7; the width is the plan's (README.md, est.).
STRAP_WIDTH = 10.0
METAL5_OHM_SQ = 0.060
METAL5_MA_PER_UM = 1.5
# Input current of the pump at zero load, mA, nominal and worst corner: gf180-charge-pump
# spec/hv-variant.md section 5 at 581d6ea, measured with its earlier output divider.
PUMP_INPUT_MA = (15.8, 24.0)


# ---- reading the pinned files -----------------------------------------------------------

def lef_size(text, macro):
    """The SIZE of one MACRO in LEF text, as (width, height) in micrometres."""
    match = re.search(r"MACRO\s+" + re.escape(macro) + r"\b(.*?)END\s+" + re.escape(macro) + r"\b", text, re.DOTALL)
    if not match:
        raise OutlineError(f"macro {macro} is not in the LEF")
    size = re.search(r"\bSIZE\s+([\d.]+)\s+BY\s+([\d.]+)", match.group(1))
    if not size:
        raise OutlineError(f"macro {macro} has no SIZE")
    return float(size.group(1)), float(size.group(2))


def gds_bbox(report, cell):
    """The bounding box of one cell from `klt cells --format json`, as (left, bottom, right, top)."""
    for entry in report.get("cells", []):
        if entry.get("name") == cell:
            box = entry["bbox_um"]
            return box["left"], box["bottom"], box["right"], box["top"]
    raise OutlineError(f"cell {cell} is not in the GDS")


def bbox_size(bbox):
    left, bottom, right, top = bbox
    return right - left, top - bottom


@dataclasses.dataclass(frozen=True)
class Measured:
    width: float
    height: float
    bbox: tuple
    sha256: str


def git_reader(siblings):
    def read(repo, commit, path):
        result = subprocess.run(["git", "-C", str(Path(siblings) / repo), "show", f"{commit}:{path}"],
                                capture_output=True, check=True)
        return result.stdout
    return read


def klt_cells(path):
    result = subprocess.run(["klt", "cells", "--format", "json", str(path)], capture_output=True, check=True)
    return json.loads(result.stdout)


def measure(outline, reader, cells):
    """Read one pinned file again and measure its outline. `reader(repo, commit, path)` returns the
    file's bytes; `cells(path)` returns `klt cells`'s report for a GDS. Both are injected."""
    if outline.kind == "placeholder":
        raise OutlineError(f"{outline.name} is a placeholder")
    data = reader(outline.repo, outline.commit, outline.path)
    digest = hashlib.sha256(data).hexdigest()
    if outline.kind == "gds" or outline.kind == "pad":
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / Path(outline.path).name
            path.write_bytes(data)
            bbox = gds_bbox(cells(path), outline.cell)
        width, height = bbox_size(bbox)
    else:
        width, height = lef_size(data.decode(), outline.cell)
        bbox = None
    return Measured(width, height, bbox, digest)


def verify(outlines, reader, cells):
    """Read the pinned files again. Returns one line per outline, `ok` or `FAIL`."""
    lines = []
    for outline in outlines:
        try:
            got = measure(outline, reader, cells)
        except (OutlineError, subprocess.CalledProcessError) as error:
            lines.append(f"FAIL {outline.name}: {error}")
            continue
        problems = []
        if got.sha256 != outline.sha256:
            problems.append(f"sha256 {got.sha256} is not the recorded {outline.sha256}")
        if not (math.isclose(outline.width, got.width, rel_tol=0, abs_tol=0.005)
                and math.isclose(outline.height, got.height, rel_tol=0, abs_tol=0.005)):
            problems.append(f"{outline.width} x {outline.height} um is not the measured"
                            f" {got.width} x {got.height} um")
        if outline.bbox is not None and any(abs(a - b) > 0.0005 for a, b in zip(outline.bbox, got.bbox)):
            problems.append(f"bounding box {outline.bbox} is not the measured {got.bbox}")
        state = "FAIL" if problems else "ok  "
        lines.append(f"{state} {outline.name}: {got.width:.3f} x {got.height:.3f} um,"
                     f" {source(outline)}" + (f"; {'; '.join(problems)}" if problems else ", sha256 matches"))
    return lines


# ---- placing the outlines ---------------------------------------------------------------

@dataclasses.dataclass(frozen=True)
class Placed:
    outline: Outline
    x: float
    y: float
    orient: str = "R0"
    width: float = None
    height: float = None
    pin: str = None

    def __post_init__(self):
        if self.width is None:
            rotated = self.orient in ("R90", "R270")
            object.__setattr__(self, "width", self.outline.height if rotated else self.outline.width)
            object.__setattr__(self, "height", self.outline.width if rotated else self.outline.height)

    def rect(self):
        return self.x, self.y, self.x + self.width, self.y + self.height

    def area_mm2(self):
        return self.width * self.height / 1e6

    def text(self):
        if self.outline.kind == "placeholder":
            return f"{self.outline.label} (placeholder)"
        return self.outline.label


@dataclasses.dataclass(frozen=True)
class Plan:
    variant: str
    die: tuple
    placed: dict

    def die_area_mm2(self):
        return (self.die[2] - self.die[0]) * (self.die[3] - self.die[1]) / 1e6

    def rects(self):
        return [(name, placed.rect()) for name, placed in self.placed.items()]


def _square(value):
    return round(value, 2)


def _block(outline, x, y, width=None, height=None, **more):
    if outline.kind == "placeholder":
        width = _square(width)
        height = _square(height)
    return Placed(outline, x, y, width=width, height=height, **more)


def overlaps(a, b):
    """True when the two rectangles share area. Touching edges are allowed."""
    return min(a[2], b[2]) > max(a[0], b[0]) and min(a[3], b[3]) > max(a[1], b[1])


def check(rects, die):
    """Every pair of outlines disjoint, every outline inside the die. Returns the failures."""
    failures = []
    for index, (name_a, a) in enumerate(rects):
        for name_b, b in rects[index + 1:]:
            if overlaps(a, b):
                failures.append(f"{name_a} overlaps {name_b}")
        if a[0] < die[0] or a[1] < die[1] or a[2] > die[2] or a[3] > die[3]:
            failures.append(f"{name_a} falls outside the die")
    return failures


def build(variant, digital_mm2=None, column_gap=None, routed=None):
    """Place one variant. `digital_mm2` replaces the digital block's allowance. `column_gap`
    replaces the three channels and the north die margin of the column that sets the height;
    every width stays as drawn. `routed` draws the routed core and SRAM outline in place of
    the digital block and the SRAM: "column" widens the die to keep the reset column's width,
    "die" keeps the die's width and narrows that column."""
    gap = CH if column_gap is None else column_gap
    north = EDGE if column_gap is None else column_gap
    o = OUTLINES
    if digital_mm2 is not None:
        o = dict(o, dig=dataclasses.replace(o["dig"], area_mm2=digital_mm2))
    placed = {}

    def put(name, *args, **more):
        placed[name] = _block(o[name], *args, **more)

    # The die is as wide as the oscillator, unless the comparator does not fit east of the ADC.
    sram_w = o["sram"].width
    width = max(o["osc"].width + 2 * EDGE,
                o["adc"].width + o["cmp"].width + 2 * EDGE + CH)
    if routed == "column":
        width += ROUTED_CORE_SRAM[0] - sram_w
    inner = width - 2 * EDGE
    pad_h = o["pad_vdd"].height

    # Pads: one open row on the south edge, pin 1 to pin 6 from west to east (A13).
    for index, (name, pin) in enumerate((("pad_pb0", "1 PB0"), ("pad_gnd", "2 GND"), ("pad_pb1", "3 PB1"),
                                         ("pad_pb2", "4 PB2"), ("pad_vdd", "5 supply"), ("pad_pb3", "6 PB3/RESET"))):
        put(name, EDGE + index * o[name].width, 0.0, pin=pin)
    row_w = 6 * o["pad_vdd"].width

    # Digital block under the SRAM, as wide as it, so that all 107 SRAM pins face it.
    dig_x, dig_y = EDGE, pad_h + gap
    if routed is None:
        stack_w, stack_top = sram_w, "sram"
        put("dig", dig_x, dig_y, sram_w, o["dig"].area_mm2 * 1e6 / sram_w)
        sram_y = dig_y + placed["dig"].height + CH
        put("sram", dig_x, sram_y)
    else:
        stack_w, stack_top = ROUTED_CORE_SRAM[0], "core_sram"
        block = _placeholder("core_sram", "Routed core and SRAM", stack_w * ROUTED_CORE_SRAM[1] / 1e6,
                             o["dig"].dr0005 + o["sram"].dr0005, "")
        placed["core_sram"] = _block(block, dig_x, dig_y, *ROUTED_CORE_SRAM)

    # Reset fills the column east of both, up to the ADC.
    por_x = dig_x + stack_w + CH
    por_w = inner - stack_w - CH
    put("por", por_x, dig_y, por_w, o["por"].area_mm2 * 1e6 / por_w)

    # ADC above the SRAM, comparator east of it.
    adc_y = max(placed[stack_top].rect()[3], placed["por"].rect()[3]) + gap
    put("adc", EDGE, adc_y)
    pocket_x = EDGE + o["adc"].width + CH
    put("cmp", pocket_x, adc_y, orient="R180")
    if pocket_x + o["cmp"].width > width - EDGE:
        raise OutlineError("the comparator does not fit east of the ADC")

    # Oscillator along the north edge.
    osc_y = max(placed["adc"].rect()[3], placed["cmp"].rect()[3]) + gap
    put("osc", width - EDGE - o["osc"].width, osc_y, orient="R180")
    top = placed["osc"].rect()[3] + north

    if variant == "otp":
        # Above the rest, clear of it: the array first, then the pump, its output facing the array.
        array_y = placed["osc"].rect()[3] + HV_GAP
        put("array", EDGE, array_y, inner, o["array"].area_mm2 * 1e6 / inner)
        pump_y = placed["array"].rect()[3] + HV_CH
        put("pump", width - EDGE - o["pump"].width, pump_y, orient="R180")
        top = placed["pump"].rect()[3] + north

    # East of the pads, between the analog supply's corridor and the digital block: three small
    # analog blocks. Their inputs come from the pads and none of them touches a digital block.
    band_x = EDGE + row_w + CH
    band_w = width - EDGE - band_x
    vth2_y = EDGE + EDGE
    put("vth2", band_x, vth2_y, band_w, o["vth2"].area_mm2 * 1e6 / band_w)
    small_y = placed["vth2"].rect()[3] + CH
    small_w = o["wdt"].area_mm2 * 1e6 / (pad_h - small_y)
    put("wdt", band_x, small_y, small_w, pad_h - small_y)
    put("vcm", band_x + placed["wdt"].width + CH, small_y, small_w, pad_h - small_y)
    if placed["vcm"].rect()[2] > width - EDGE:
        raise OutlineError("the watchdog oscillator and the V_CM block do not fit east of the pads")

    return Plan(variant, (0.0, 0.0, width, top), placed)


# ---- reporting ----------------------------------------------------------------------------

@dataclasses.dataclass(frozen=True)
class Row:
    outline: Outline
    drawn: float
    dr0005: float
    difference: str


def area_table(plan):
    rows = []
    for placed in plan.placed.values():
        outline = placed.outline
        if outline.kind == "pad":
            continue
        drawn, figure = placed.area_mm2(), outline.dr0005
        difference = "" if math.isclose(drawn, figure, rel_tol=0, abs_tol=AREA_MATCH) else "differs"
        rows.append(Row(outline, drawn, figure, difference))
    pads = sum(p.area_mm2() for p in plan.placed.values() if p.outline.kind == "pad")
    six = dataclasses.replace(OUTLINES["pad_vdd"], name="pads", label="Six pads",
                              dr0005=6 * OUTLINES["pad_vdd"].dr0005)
    rows.append(Row(six, pads, six.dr0005,
                    "" if math.isclose(pads, six.dr0005, rel_tol=0, abs_tol=AREA_MATCH) else "differs"))
    return rows


def unexplained(rows):
    return [row.outline.name for row in rows if row.difference and row.outline.name not in DR0005_DIFFERENCES]


def area_with_ring(plan):
    """The die area in mm2 with SEAL_RING added outside the drawn die on all four sides."""
    return (plan.die[2] + 2 * SEAL_RING) * (plan.die[3] + 2 * SEAL_RING) / 1e6


def area_with_side_margins(variant, gap):
    """The die area in mm2 with the height column's spacings and the east and west die margins
    all at `gap`. Outer dimensions only: the other channels, and so the reset column, are held."""
    plan = build(variant, column_gap=gap)
    return (plan.die[2] + 2 * (gap - EDGE)) * plan.die[3] / 1e6


def block_fill(plan):
    """Blocks over the die less the pads: the basis of DR-0005's 80 % utilisation."""
    pads = sum(p.area_mm2() for p in plan.placed.values() if p.outline.kind == "pad")
    blocks = sum(p.area_mm2() for p in plan.placed.values() if p.outline.kind != "pad")
    return blocks / (plan.die_area_mm2() - pads)


def strap_pair_ohm(plan, block):
    """Resistance of a supply and ground strap pair from pins 5 and 2 along the south edge and
    up the east margin to `block` (the oscillator's middle, or the pump's supply pins on its
    south edge). Straight Metal5 only: no vias, taps or pad-cell metal."""
    corridor_x = plan.die[2] - EDGE / 2
    south_y = EDGE * 1.5
    far = plan.placed[block]
    end_y = far.y if block == "pump" else far.y + far.height / 2
    length = 0.0
    for name in ("pad_vdd", "pad_gnd"):
        pad = plan.placed[name]
        length += corridor_x - (pad.x + pad.width / 2) + end_y - south_y
    return length / STRAP_WIDTH * METAL5_OHM_SQ


def report(plan):
    pads = sum(p.area_mm2() for p in plan.placed.values() if p.outline.kind == "pad")
    lines = [f"# Floorplan, variant {plan.variant}",
             f"die {plan.die[2]:.2f} x {plan.die[3]:.2f} um, {plan.die_area_mm2():.3f} mm2"]
    failures = check(plan.rects(), plan.die)
    lines.append(f"{'ok  ' if not failures else 'FAIL'} outlines: {len(plan.placed)} placed,"
                 f" {len(failures)} overlaps or escapes")
    lines += failures
    rows = area_table(plan)
    lines.append(f"{'':4}{'block':<24}{'outline um':>18}{'drawn mm2':>12}{'DR-0005 mm2':>14}  source")
    for row in rows:
        placed = plan.placed.get(row.outline.name)
        size = f"{placed.width:.2f} x {placed.height:.2f}" if placed else "6 x 75 x 350"
        lines.append(f"{'':4}{row.outline.label:<24}{size:>18}{row.drawn:>12.4f}{row.dr0005:>14.4f}"
                     f"  {source(row.outline)}")
    for name in sorted(unexplained(rows)):
        lines.append(f"FAIL {name}: drawn area differs from DR-0005 and no reason is recorded")
    for name, reason in DR0005_DIFFERENCES.items():
        if any(row.outline.name == name for row in rows):
            lines.append(f"note {name}: {reason}")
    blocks = sum(row.drawn for row in rows if row.outline.kind != "pad")
    lines.append(f"{'':4}blocks {blocks:.3f} mm2; with the pads {blocks + pads:.3f} mm2;"
                 f" utilisation {(blocks + pads) / plan.die_area_mm2():.1%} counting the pads,"
                 f" {block_fill(plan):.1%} without them (DR-0005's basis)")
    estimate = DR0005_DIE[plan.variant]
    lines.append(f"note die {plan.die_area_mm2():.3f} mm2 beside the estimate {estimate} mm2 in DR-0005;"
                 f" {plan.die_area_mm2() - estimate:+.3f} mm2")
    for area in DIGITAL_ESTIMATES:
        lines.append(f"note with the digital block at {area} mm2 the die is"
                     f" {build(plan.variant, digital_mm2=area).die_area_mm2():.3f} mm2")
    for gap in COLUMN_GAPS:
        lines.append(f"note with {gap:.0f} um channels and north margin in the height column the die is"
                     f" {build(plan.variant, column_gap=gap).die_area_mm2():.3f} mm2,"
                     f" {area_with_side_margins(plan.variant, gap):.3f} mm2 with the side margins too")
    for hold, what in (("column", "the reset column's width held"), ("die", "the die's width held")):
        routed = build(plan.variant, routed=hold)
        failures = check(routed.rects(), routed.die)
        lines += [f"FAIL routed core and SRAM: {failure}" for failure in failures]
        lines.append(f"note with the routed core and SRAM ({ROUTED_CORE_SRAM[0]:.0f} x {ROUTED_CORE_SRAM[1]:.0f} um)"
                     f" and {what} the die is {routed.die_area_mm2():.3f} mm2")
    ohm = strap_pair_ohm(plan, "osc")
    lines.append(f"note analog strap pair to the oscillator: {ohm:.0f} ohm, {ohm:.0f} mV per mA;"
                 f" one {STRAP_WIDTH:.0f} um Metal5 strap carries {STRAP_WIDTH * METAL5_MA_PER_UM:.0f} mA DC")
    if plan.variant == "otp":
        ohm = strap_pair_ohm(plan, "pump")
        low, high = PUMP_INPUT_MA
        lines.append(f"note pump pair: {ohm:.0f} ohm; at the pump's {low} to {high} mA input current that drops"
                     f" {ohm * low / 1000:.2f} to {ohm * high / 1000:.2f} V: the planned straps do not serve it")
        wider = plan.die_area_mm2() + OTP_CORRIDOR_SHORTFALL * plan.die[3] / 1e6
        lines.append(f"note the two strap pairs need at least {OTP_CORRIDOR_SHORTFALL:.0f} um more die width:"
                     f" {wider:.3f} mm2")
    lines.append(f"note with a {SEAL_RING:.0f} um seal ring outside the drawn die it is"
                 f" {area_with_ring(plan):.3f} mm2")
    room = AREA_BOUND - plan.die_area_mm2()
    where = "inside" if room >= 0 else "outside"
    if room >= 0:
        lines.append(f"note that margin is {room * 1e6 / plan.die[3]:.1f} um of die width or"
                     f" {room * 1e6 / plan.die[2]:.1f} um of die height")
    lines.append(f"note as drawn, die {plan.die_area_mm2():.3f} mm2 is {where} the {AREA_BOUND} mm2 of row A14,"
                 f" an open row (O5), by {abs(room):.3f} mm2")
    return lines


def source(outline):
    if outline.kind == "placeholder":
        return "placeholder, area allowed by DR-0005"
    if outline.kind == "pad":
        first = OUTLINES["pad_vdd"]
        return f"{first.repo} {first.path} at {first.commit[:7]} (GDS cells gpio, dvss_pad, dvdd_pad)"
    kind = "LEF" if outline.kind == "lef" else "GDS"
    return f"{outline.repo} {outline.path} at {outline.commit[:7]} ({kind})"


def write_json(plan, path):
    blocks = []
    for name, placed in plan.placed.items():
        blocks.append({"name": name, "label": placed.outline.label, "kind": placed.outline.kind,
                       "orient": placed.orient, "rect_um": list(placed.rect()),
                       "area_mm2": round(placed.area_mm2(), 6), "pin": placed.pin,
                       "source": None if placed.outline.kind == "placeholder" else {
                           "repo": placed.outline.repo, "path": placed.outline.path,
                           "commit": placed.outline.commit, "sha256": placed.outline.sha256,
                           "cell": placed.outline.cell}})
    document = {"variant": plan.variant, "units": "um", "die_um": list(plan.die),
                "die_area_mm2": round(plan.die_area_mm2(), 6), "spacing_um": {"EDGE": EDGE, "CH": CH,
                                                                                 "HV_GAP": HV_GAP, "HV_CH": HV_CH},
                "blocks": blocks}
    path.write_text(json.dumps(document, indent=1) + "\n")


# ---- drawing ----------------------------------------------------------------------------

GROUPS = {  # fill colours
    "pad": "#f4d9b0", "digital": "#b8d0e8", "analog": "#cfe8c8", "otp": "#f0c0c0", "free": "#ffffff",
}
GROUP = {"pad": "pad", "digital": "digital", "otp": "otp"}


def group_of(outline):
    return GROUP.get(outline.kind, "otp" if outline.name in ("array", "pump")
                     else "digital" if outline.name in ("sram", "dig") else "analog")


PUMP_VOUT_X = 147.6   # centre of the pump's vout port as drawn, from its west edge (LEF)


def label_lines(placed):
    """What is written in a block: a pad's pin, a block's name, and a placeholder's marking.
    Long names are broken so that every line fits the block."""
    if placed.outline.kind == "pad":
        return [placed.pin]
    words = placed.outline.label.split(" ")
    lines = [placed.outline.label]
    if len(words) > 1 and len(placed.outline.label) > 12:   # two lines of about equal length
        cuts = [[" ".join(words[:cut]), " ".join(words[cut:])] for cut in range(1, len(words))]
        lines = min(cuts, key=lambda pair: max(map(len, pair)))
    return lines + (["(placeholder)"] if placed.outline.kind == "placeholder" else [])


def render_svg(plan):
    """One picture: outlines to scale, placeholders dashed, every block labelled. Units are um."""
    _, _, width, height = plan.die
    margin = 90
    font = 34
    parts = [(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{-margin} {-margin} {width + 2 * margin}'
              f' {height + 2 * margin}" font-family="Helvetica, Arial, sans-serif" font-size="{font}">'),
             f'<title>Floorplan of gf180-tiny10-mcu, variant {plan.variant}</title>',
             (f'<rect x="{-margin}" y="{-margin}" width="{width + 2 * margin}" height="{height + 2 * margin}"'
              f' fill="{GROUPS["free"]}"/>'),
             # Die coordinates have y upwards, so everything but the text is drawn in a flipped group.
             f'<g transform="translate(0 {height}) scale(1 -1)">',
             f'<rect x="0" y="0" width="{width}" height="{height}" fill="none" stroke="#000" stroke-width="6"/>']
    for placed in plan.placed.values():
        x0, y0, x1, y1 = placed.rect()
        dash = ' stroke-dasharray="18 12"' if placed.outline.kind == "placeholder" else ""
        parts.append(f'<rect x="{x0:.2f}" y="{y0:.2f}" width="{placed.width:.2f}" height="{placed.height:.2f}"'
                     f' fill="{GROUPS[group_of(placed.outline)]}" stroke="#222" stroke-width="3"{dash}/>')
    if plan.variant == "otp":
        pump, array = plan.placed["pump"], plan.placed["array"]
        x = pump.x + pump.outline.width - PUMP_VOUT_X
        parts.append(f'<line x1="{x:.1f}" y1="{array.rect()[3]:.1f}" x2="{x:.1f}" y2="{pump.rect()[1]:.1f}"'
                     f' stroke="#c00" stroke-width="10"/>')
    parts.append('<line x1="0" y1="-50" x2="100" y2="-50" stroke="#000" stroke-width="6"/></g>')
    parts.append(f'<text x="50" y="{height + 50 + font * 0.9:.1f}" text-anchor="middle">100 µm</text>')
    for placed in plan.placed.values():
        x0, y0, x1, y1 = placed.rect()
        lines = label_lines(placed)
        cx, cy = (x0 + x1) / 2, height - (y0 + y1) / 2
        size = min(font, (x1 - x0) / (0.62 * max(map(len, lines))), (y1 - y0) / (2.2 * len(lines)))
        if placed.outline.kind == "pad":   # a pad is tall and narrow: its pin is written upright
            size = min(font, (y1 - y0) / (0.62 * max(map(len, lines))), (x1 - x0) / 1.6)
            parts.append(f'<text transform="translate({cx:.1f} {cy:.1f}) rotate(-90)" text-anchor="middle"'
                         f' font-size="{size:.1f}">{lines[0]}</text>')
            continue
        first = cy - size * 1.15 * (len(lines) - 1) / 2
        parts.append("".join(f'<text x="{cx:.1f}" y="{first + index * size * 1.15 + size * 0.35:.1f}"'
                             f' text-anchor="middle" font-size="{size:.1f}">{line}</text>'
                             for index, line in enumerate(lines)))
    if plan.variant == "otp":
        pump, array = plan.placed["pump"], plan.placed["array"]
        x = pump.x + pump.outline.width - PUMP_VOUT_X
        parts.append(f'<text x="{x + 30:.1f}" y="{height - (array.rect()[3] + pump.rect()[1]) / 2 + 10:.1f}"'
                     f' fill="#c00" font-size="26">VPP</text>')
    parts.append("</svg>")
    return "\n".join(parts)


def render_png(plan, pixels=900):
    """The same picture as a PNG, for pull requests. Needs Pillow (not used in CI)."""
    import PIL.Image
    import PIL.ImageDraw
    import PIL.ImageFont

    _, _, width, height = plan.die
    margin = 90
    scale = pixels / (width + 2 * margin)
    image = PIL.Image.new("RGB", (pixels, round((height + 2 * margin) * scale)), GROUPS["free"])
    draw = PIL.ImageDraw.Draw(image)

    def box(rect):   # die coordinates, y upwards, to pixels
        x0, y0, x1, y1 = rect
        return ((margin + x0) * scale, (margin + height - y1) * scale,
                (margin + x1) * scale, (margin + height - y0) * scale)

    def dashed(rect, dash=14 * scale):
        x0, y0, x1, y1 = rect
        for x in range(int(x0), int(x1), int(dash * 2)):
            draw.line([(x, y0), (min(x + dash, x1), y0)], fill="#222222", width=1)
            draw.line([(x, y1), (min(x + dash, x1), y1)], fill="#222222", width=1)
        for y in range(int(y0), int(y1), int(dash * 2)):
            draw.line([(x0, y), (x0, min(y + dash, y1))], fill="#222222", width=1)
            draw.line([(x1, y), (x1, min(y + dash, y1))], fill="#222222", width=1)

    def write(lines, rect, size, turned=False):
        font = PIL.ImageFont.load_default(size=size)
        widths = [draw.textbbox((0, 0), line, font=font)[2] for line in lines]
        step = size * 1.2
        column = PIL.Image.new("RGBA", (max(widths) + 4, round(step * len(lines)) + 4), (0, 0, 0, 0))
        pen = PIL.ImageDraw.Draw(column)
        for index, line in enumerate(lines):
            pen.text(((column.width - widths[index]) / 2, index * step), line, fill="#000000", font=font)
        if turned:
            column = column.rotate(90, expand=True)
        x0, y0, x1, y1 = box(rect)
        image.paste(column, (round((x0 + x1 - column.width) / 2), round((y0 + y1 - column.height) / 2)), column)

    draw.rectangle(box(plan.die), outline="#000000", width=3)
    for placed in plan.placed.values():
        rect = box(placed.rect())
        draw.rectangle(rect, fill=GROUPS[group_of(placed.outline)], outline=None)
        if placed.outline.kind == "placeholder":
            dashed(rect)
        else:
            draw.rectangle(rect, outline="#222222", width=1)
    if plan.variant == "otp":
        pump, array = plan.placed["pump"], plan.placed["array"]
        x = pump.x + pump.outline.width - PUMP_VOUT_X
        draw.line([((margin + x) * scale, box(array.rect())[1]), ((margin + x) * scale, box(pump.rect())[3])],
                  fill="#cc0000", width=3)
    for placed in plan.placed.values():
        x0, y0, x1, y1 = placed.rect()
        lines = label_lines(placed)
        across, along = (x1 - x0, y1 - y0) if placed.outline.kind != "pad" else (y1 - y0, x1 - x0)
        size = min(34, across * scale / (0.6 * max(map(len, lines))), along * scale / (2.2 * len(lines)))
        write(lines, placed.rect(), max(7, round(size)), turned=placed.outline.kind == "pad")
    draw.line([(margin * scale, (margin + height) * scale + 8 * scale),
               ((margin + 100) * scale, (margin + height) * scale + 8 * scale)], fill="#000000", width=2)
    write(["100 um"], (0, -48, 100, -8), 16)
    image.save(plan_variant_path(plan.variant, "png"))


def plan_variant_path(variant, suffix):
    return OUT / f"{variant}.{suffix}"


# ---- main ---------------------------------------------------------------------------------

def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true", help="write nothing")
    parser.add_argument("--measure", action="store_true", help="read the pinned files again and compare")
    parser.add_argument("--siblings", type=Path, default=Path.home() / "GitHub",
                        help="directory holding a checkout of each sibling (default: ~/GitHub)")
    args = parser.parse_args(argv)
    failed = False
    if args.measure:
        toolchain_pin.check(needed=["cells"])
        lines = verify([o for o in OUTLINES.values() if o.kind != "placeholder"], git_reader(args.siblings),
                       klt_cells)
        print("\n".join(lines))
        failed |= any(line.startswith("FAIL") for line in lines)
    plans = [build(variant) for variant in VARIANTS]
    for plan in plans:
        lines = report(plan)
        print("\n".join(lines))
        failed |= any(line.startswith("FAIL") for line in lines)
    if not args.check:
        OUT.mkdir(exist_ok=True)
        for plan in plans:
            plan_variant_path(plan.variant, "svg").write_text(render_svg(plan) + "\n")
            write_json(plan, plan_variant_path(plan.variant, "json"))
        try:
            import PIL.Image  # noqa: F401
        except ImportError:
            print("note PNG not written: Pillow is not installed")
        else:
            for plan in plans:
                render_png(plan)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
