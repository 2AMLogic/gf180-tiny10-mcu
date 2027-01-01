"""Regression tests for publishing a completed route."""

import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


class CollectTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        layout = self.root / "layout"
        layout.mkdir()
        for name in ("checks.py", "gds.py", "toolchain_pin.py", "toolchain.json"):
            shutil.copyfile(Path(__file__).with_name(name), layout / name)
        self.digest = hashlib.sha256(b"old").hexdigest()
        (layout / "gds-source").write_text(f"git {self.digest}\n")
        self.out = layout / "out"
        build = self.root / "flow" / "build"
        build.mkdir(parents=True)
        self.response = build / "par.json"
        self.par = {"status": "ok", "stage_reached": "route"}
        for ext, key in (("gds", "gds_path"), ("v", "verilog_path"), ("def", "def_path")):
            source = build / f"core.{ext}"
            source.touch()
            self.par[key] = {"path": str(source.relative_to(self.root))}
        (self.root / "flow" / "request-par.json").write_text('{"netlist": "build/synth.v"}')

    def run_checks(self, *steps, script="layout/checks.py"):
        return subprocess.run(
            [sys.executable, script, *steps], cwd=self.root,
            env={**os.environ, "PATH": str(self.root) + os.pathsep + os.defpath},
            capture_output=True, text=True, check=False,
        )

    def test_missing_routed_spef_fails_before_publication(self):
        for fields in ({}, {"spef_sta": None}, {"spef_sta": {"spef_path": {"path": "missing.spef"}}}):
            with self.subTest(fields=fields):
                self.response.write_text(json.dumps({**self.par, **fields}))
                run = self.run_checks("collect")
                self.assertEqual(run.returncode, 1, run.stderr)
                self.assertIn("spef_sta.spef_path", run.stdout)
                self.assertFalse(self.out.exists())

    def check_rejected_gds(self, data, script="layout/checks.py"):
        self.par["spef_sta"] = {"spef_path": {"path": "flow/build/core.spef"}}
        self.response.write_text(json.dumps(self.par))
        (self.response.parent / "core.spef").touch()
        (self.response.parent / "core.gds").write_bytes(data)
        self.out.mkdir()
        gds = self.out / "core_sram.gds"
        sidecar = self.out / "core_sram.gds.sha256"
        gds.write_bytes(b"old")
        sidecar.write_text(f"{self.digest}  core_sram.gds\n")
        run = self.run_checks("collect", script=script)
        self.assertEqual(run.returncode, 1)
        self.assertIn("selected GDS sha256", run.stderr)
        self.assertEqual(gds.read_bytes(), b"old")
        self.assertEqual(sidecar.read_text(), f"{self.digest}  core_sram.gds\n")
        self.assertFalse((self.out / "route").exists())

    def test_collection_cannot_replace_the_gds_and_sidecar_with_a_different_route(self):
        self.check_rejected_gds(b"odd")

    def test_route_replaced_as_copy_starts_cannot_overwrite_published_bytes(self):
        # Replace the input just as copyfile opens it, without depending on thread timing.
        script = self.root / "replace.py"
        script.write_text("""
import runpy
import sys
from pathlib import Path

def replace(event, args):
    if event == "shutil.copyfile" and Path(args[0]).name == "core.gds":
        Path("other.gds").replace(args[0])

sys.addaudithook(replace)
runpy.run_path("layout/checks.py", run_name="__main__")
""")
        (self.root / "other.gds").write_bytes(b"odd")
        self.check_rejected_gds(b"old", script)
        self.assertEqual((self.response.parent / "core.gds").read_bytes(), b"odd")

    def test_failed_collect_stops_downstream_checks(self):
        self.par["spef_sta"] = {"spef_path": {"path": "missing.spef"}}
        self.response.write_text(json.dumps(self.par))
        report = self.out / "sta" / "core_sram.sta.report.json"
        report.parent.mkdir(parents=True)
        previous_report = b'{"status": "ok", "route": "previous"}\n'

        # Pass the pin check so an accidental STA run really opens its report.
        pin = json.loads((self.root / "layout" / "toolchain.json").read_text())
        version = {"git_commit": pin["klt_last_verified_commit"],
                   "commands": [{"name": name} for name in pin["klt_required_commands"]]}
        (self.root / "version.json").write_text(json.dumps(version))
        klt = self.root / "klt"
        klt.write_text('#!/bin/sh\necho "$1" >> klt-calls\n[ "$1" = version ] && cat version.json\n')
        klt.chmod(0o755)

        calls = self.root / "klt-calls"
        for steps in (("all",), ("collect", "sta")):
            with self.subTest(steps=steps):
                calls.write_text("")
                report.write_bytes(previous_report)
                run = self.run_checks(*steps)
                self.assertEqual(run.returncode, 1, run.stderr)
                self.assertIn("spef_sta.spef_path", run.stdout)
                self.assertIn("checks: FAIL", run.stdout)
                self.assertEqual(report.read_bytes(), previous_report)
                self.assertEqual(calls.read_text(), "")


if __name__ == "__main__":
    unittest.main()
