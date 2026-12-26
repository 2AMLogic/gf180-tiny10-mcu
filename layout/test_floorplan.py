"""Tests of the floorplan script.

    python3 -m unittest discover -s layout -p 'test_*.py'

They need neither the sibling checkouts nor `klt`: the readers those need are
injected, so these tests run in CI.
"""

import dataclasses
import hashlib
import sys
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))
import floorplan as fp

BASE = "no-otp"
OTP = "otp"


class OutlineTests(unittest.TestCase):
    def test_lef_size_reads_the_named_macro(self):
        lef = "MACRO a\n  SIZE 10.0 BY 20.5 ;\nEND a\nMACRO b\n  SIZE 676.5300 BY 611.6250 ;\nEND b\n"
        self.assertEqual(fp.lef_size(lef, "b"), (676.53, 611.625))

    def test_lef_size_rejects_an_unknown_macro(self):
        with self.assertRaises(fp.OutlineError):
            fp.lef_size("MACRO a\n  SIZE 1 BY 2 ;\nEND a\n", "zzz")

    def test_gds_bbox_reads_the_named_cell(self):
        report = {
            "dbu_um": 0.001,
            "cells": [
                {"name": "leaf", "is_top": False, "bbox_um": {"left": 0, "bottom": 0, "right": 5, "top": 5}},
                {"name": "TOP", "is_top": True,
                 "bbox_um": {"left": -9.46, "bottom": -14.22, "right": 662.245, "top": 160.58}},
            ],
        }
        self.assertEqual(fp.gds_bbox(report, "TOP"), (-9.46, -14.22, 662.245, 160.58))
        width, height = fp.bbox_size(fp.gds_bbox(report, "TOP"))
        self.assertAlmostEqual(width, 671.705, places=6)
        self.assertAlmostEqual(height, 174.8, places=6)

    def test_gds_bbox_rejects_an_unknown_cell(self):
        with self.assertRaises(fp.OutlineError):
            fp.gds_bbox({"dbu_um": 0.001, "cells": []}, "TOP")

    def test_every_pinned_outline_records_its_source(self):
        for outline in fp.OUTLINES.values():
            if outline.kind == "placeholder":
                self.assertIsNone(outline.repo)
                continue
            self.assertEqual(len(outline.commit), 40, outline.name)
            self.assertEqual(len(outline.sha256), 64, outline.name)
            self.assertTrue(outline.repo.startswith("gf180-"), outline.name)
            self.assertTrue(outline.path and outline.cell, outline.name)

    def test_measure_reads_a_lef_through_the_injected_reader(self):
        text = b"MACRO sram_256x32\n  SIZE 10 BY 20 ;\nEND sram_256x32\n"
        outline = dataclasses.replace(
            fp.OUTLINES["sram"], commit="c" * 40, sha256=hashlib.sha256(text).hexdigest()
        )
        measured = fp.measure(outline, lambda repo, commit, path: text, None)
        self.assertEqual((measured.width, measured.height), (10.0, 20.0))
        self.assertEqual(measured.sha256, outline.sha256)

    def test_measure_reads_a_gds_through_the_injected_cells_report(self):
        gds = b"\x00\x06\x00\x02"
        report = {"dbu_um": 0.001, "cells": [
            {"name": "COMPARATOR", "is_top": True,
             "bbox_um": {"left": -0.25, "bottom": -12.33, "right": 325.85, "top": 75.87}}
        ]}
        outline = dataclasses.replace(
            fp.OUTLINES["cmp"], commit="d" * 40, sha256=hashlib.sha256(gds).hexdigest()
        )
        run = []
        measured = fp.measure(
            outline, lambda repo, commit, path: gds, lambda path: run.append(path) or report
        )
        self.assertEqual((measured.width, measured.height), (326.1, 88.2))
        self.assertEqual(measured.bbox, (-0.25, -12.33, 325.85, 75.87))
        self.assertEqual(len(run), 1)

    def test_verify_reports_a_stale_record(self):
        text = b"MACRO sram_256x32\n  SIZE 10 BY 20 ;\nEND sram_256x32\n"
        good = dataclasses.replace(
            fp.OUTLINES["sram"], width=10.0, height=20.0, commit="c" * 40,
            sha256=hashlib.sha256(text).hexdigest(),
        )
        def reader(repo, commit, path):
            return text

        def failures(outline):
            return [line for line in fp.verify([outline], reader, None) if line.startswith("FAIL")]

        self.assertEqual(failures(good), [])
        (issue,) = failures(dataclasses.replace(good, width=10.5))
        self.assertIn("10.5 x 20.0 um is not the measured 10.0 x 20.0 um", issue)
        self.assertEqual(len(failures(dataclasses.replace(good, sha256="0" * 64))), 1)


class GeometryTests(unittest.TestCase):
    def test_touching_edges_do_not_overlap(self):
        self.assertFalse(fp.overlaps((0, 0, 10, 10), (10, 0, 20, 10)))
        self.assertFalse(fp.overlaps((0, 0, 10, 10), (0, 10, 10, 20)))
        self.assertTrue(fp.overlaps((0, 0, 10, 10), (9.999, 0, 20, 10)))
        self.assertTrue(fp.overlaps((0, 0, 10, 10), (1, 1, 2, 2)))

    def test_check_reports_an_overlap_and_an_escape(self):
        die = (0, 0, 100, 100)
        self.assertEqual(fp.check([("a", (0, 0, 60, 60)), ("b", (60, 0, 100, 60))], die), [])
        self.assertEqual(fp.check([("a", (0, 0, 60, 60)), ("b", (59, 0, 100, 60))], die),
                         ["a overlaps b"])
        self.assertEqual(fp.check([("a", (0, 0, 60, 60)), ("b", (50, 90, 150, 100))], die),
                         ["b falls outside the die"])


class FloorplanTests(unittest.TestCase):
    def test_both_variants_pass_their_checks(self):
        self.assertEqual(sorted(fp.VARIANTS), [BASE, OTP])
        for name in fp.VARIANTS:
            plan = fp.build(name)
            self.assertEqual(fp.check(plan.rects(), plan.die), [], name)
            self.assertGreater(plan.die_area_mm2(), 1.0, name)

    def test_the_die_at_the_other_digital_estimates(self):
        for variant, low, high in (("no-otp", 1.982, 2.128), ("otp", 4.739, 4.885)):
            # Below the allowance the reset column sets the height, so the die does not shrink.
            for area, expected in zip((0.19, 0.36), (low, high)):
                plan = fp.build(variant, digital_mm2=area)
                self.assertEqual(fp.check(plan.rects(), plan.die), [])
                self.assertAlmostEqual(plan.placed["dig"].area_mm2(), area, places=4)
                self.assertAlmostEqual(plan.die_area_mm2(), expected, places=3)

    def test_the_die_with_other_spacings_in_the_height_column(self):
        for variant, low, high in (("no-otp", 1.938, 2.026), ("otp", 4.695, 4.783)):
            for gap, expected in zip(fp.COLUMN_GAPS, (low, high)):
                plan = fp.build(variant, column_gap=gap)
                self.assertEqual(fp.check(plan.rects(), plan.die), [])
                self.assertEqual(plan.die[2], fp.build(variant).die[2])
                self.assertAlmostEqual(plan.die_area_mm2(), expected, places=3)

    def test_the_die_with_the_side_margins_moved_too(self):
        for variant, low, high in (("no-otp", 1.903, 2.063), ("otp", 4.610, 4.870)):
            for gap, expected in zip(fp.COLUMN_GAPS, (low, high)):
                self.assertAlmostEqual(fp.area_with_side_margins(variant, gap), expected, places=3)

    def test_the_wider_corridor_the_otp_needs_is_reported(self):
        self.assertIn("4.825 mm2", "\n".join(fp.report(fp.build(OTP))))
        self.assertNotIn("strap pairs", "\n".join(fp.report(fp.build(BASE))))

    def test_block_fill_is_on_dr0005s_basis(self):
        self.assertAlmostEqual(fp.block_fill(fp.build(BASE)), 0.773, places=3)

    def test_the_die_with_the_routed_core_and_sram(self):
        base_width = fp.build(BASE).die[2]
        for variant, column, die in (("no-otp", 2.096, 2.249), ("otp", 4.925, 5.006)):
            for hold, expected in (("column", column), ("die", die)):
                plan = fp.build(variant, routed=hold)
                self.assertEqual(fp.check(plan.rects(), plan.die), [])
                self.assertNotIn("sram", plan.placed)
                block = plan.placed["core_sram"]
                self.assertEqual((block.width, block.height), fp.ROUTED_CORE_SRAM)
                self.assertAlmostEqual(plan.die_area_mm2(), expected, places=3)
            self.assertEqual(fp.build(variant, routed="die").die[2], base_width)
            self.assertEqual(fp.build(variant, routed="column").placed["por"].width,
                             fp.build(variant).placed["por"].width)

    def test_the_strap_pair_resistances(self):
        plan = fp.build(OTP)
        self.assertAlmostEqual(fp.strap_pair_ohm(plan, "osc"), 30.0, places=1)
        self.assertAlmostEqual(fp.strap_pair_ohm(plan, "pump"), 48.3, places=1)
        report = "\n".join(fp.report(plan))
        self.assertIn("15 mA DC", report)
        self.assertNotIn("pump pair", "\n".join(fp.report(fp.build(BASE))))

    def test_the_die_with_a_seal_ring_outside_it(self):
        self.assertAlmostEqual(fp.area_with_ring(fp.build(BASE)), 2.160, places=3)
        self.assertAlmostEqual(fp.area_with_ring(fp.build(OTP)), 5.067, places=3)

    def test_the_otp_variant_is_the_base_plus_two_blocks(self):
        base, otp = fp.build(BASE), fp.build(OTP)
        self.assertTrue(set(base.placed) <= set(otp.placed))
        self.assertEqual(set(otp.placed) - set(base.placed), {"array", "pump"})
        self.assertEqual(otp.die[0], base.die[0])
        self.assertGreater(otp.die[3], base.die[3])

    def test_pads_follow_a13_along_the_south_edge(self):
        pads = [p for p in fp.build(BASE).placed.values() if p.outline.kind == "pad"]
        self.assertEqual([p.pin for p in pads],
                         ["1 PB0", "2 GND", "3 PB1", "4 PB2", "5 supply", "6 PB3/RESET"])
        for index, pad in enumerate(pads):
            self.assertEqual(pad.rect()[1], 0.0)
            self.assertEqual(pad.rect()[0], pads[0].rect()[0] + 75 * index)
        self.assertEqual([p.outline.cell for p in pads],
                         ["gpio", "dvss_pad", "gpio", "gpio", "dvdd_pad", "gpio"])

    def test_drawn_areas_match_dr0005_apart_from_the_recorded_difference(self):
        for plan in (fp.build(BASE), fp.build(OTP)):
            for row in fp.area_table(plan):
                if row.difference:
                    self.assertIn(row.outline.name, fp.DR0005_DIFFERENCES, row.outline.name)
        self.assertEqual(set(fp.DR0005_DIFFERENCES), {"cmp"})

    def test_placeholders_carry_exactly_their_allowance(self):
        for plan in (fp.build(BASE), fp.build(OTP)):
            for placed in plan.placed.values():
                if placed.outline.kind == "placeholder":
                    self.assertAlmostEqual(placed.area_mm2(), placed.outline.area_mm2, places=3)

    def test_the_adjacencies_the_floorplan_relies_on(self):
        plan = fp.build(BASE)
        sram, dig, osc, adc = (plan.placed[n] for n in ("sram", "dig", "osc", "adc"))
        # The SRAM's signals leave its south edge in the LEF, so the digital block sits below it.
        self.assertEqual((sram.orient, dig.orient), ("R0", "R0"))
        self.assertEqual(sram.rect()[0], dig.rect()[0])
        self.assertEqual(sram.rect()[1], dig.rect()[3] + fp.CH)
        # The oscillator's pins are on its north edge as drawn, so it is turned to face the chip.
        self.assertEqual(osc.orient, "R180")
        self.assertEqual(osc.rect()[3] + fp.EDGE, plan.die[3])
        self.assertEqual(adc.orient, "R0")
        self.assertLessEqual(sram.rect()[3] + fp.CH, adc.rect()[1])
        # The comparator's inputs are on its west edge as drawn; here they come from the east.
        self.assertEqual(plan.placed["cmp"].orient, "R180")
        # Nothing digital lies beside the small analog blocks east of the pads.
        for name in ("vth2", "wdt", "vcm"):
            rect = plan.placed[name].rect()
            self.assertLessEqual(rect[3], 350.0)
            self.assertGreaterEqual(rect[0], 480.0)

    def test_in_the_otp_variant_the_pump_output_faces_the_array(self):
        plan = fp.build(OTP)
        array, pump, osc = (plan.placed[n] for n in ("array", "pump", "osc"))
        self.assertEqual((array.orient, pump.orient), ("R0", "R180"))
        self.assertEqual(pump.rect()[1], array.rect()[3] + fp.HV_CH)
        self.assertGreaterEqual(array.rect()[1] - osc.rect()[3], fp.HV_GAP)

    def test_svg_labels_every_block_and_marks_placeholders(self):
        plan = fp.build(OTP)
        svg = fp.render_svg(plan)
        self.assertTrue(svg.startswith("<svg"))
        for placed in plan.placed.values():
            if placed.outline.kind == "pad":
                self.assertIn(placed.pin, svg)
            else:
                for word in placed.outline.label.split():
                    self.assertIn(word, svg, placed.outline.name)
            if placed.outline.kind == "placeholder":
                self.assertIn("(placeholder)", placed.text())
        self.assertIn("µm", svg)
        self.assertIn(">VPP<", svg)

    def test_the_png_draws_ascii_only_its_font_has_no_micro_sign(self):
        try:
            from PIL import Image, ImageDraw, ImageFont
            ImageFont.load_default(size=16)
        except (ImportError, TypeError) as exc:
            self.skipTest(f"PNG labels require Pillow with a sized default font ({exc})")

        written = []
        text = ImageDraw.ImageDraw.text

        def spy(pen, xy, line, *args, **kwargs):
            written.append(line)
            return text(pen, xy, line, *args, **kwargs)

        with mock.patch.object(ImageDraw.ImageDraw, "text", spy), \
                mock.patch.object(Image.Image, "save"):
            fp.render_png(fp.build(OTP))
        self.assertIn("100 um", written)
        self.assertEqual([line for line in written if not line.isascii()], [])


if __name__ == "__main__":
    unittest.main()
