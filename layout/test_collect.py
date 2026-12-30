"""Regression tests for publishing a completed route."""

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
        for name in ("checks.py", "toolchain_pin.py", "toolchain.json"):
            shutil.copyfile(Path(__file__).with_name(name), layout / name)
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

    def run_checks(self, *steps):
        return subprocess.run(
            [sys.executable, "layout/checks.py", *steps], cwd=self.root,
            env={**os.environ, "PATH": str(self.root) + os.pathsep + os.defpath},
            capture_output=True, text=True,
        )

    def test_missing_routed_spef_fails_before_publication(self):
        for fields in ({}, {"spef_sta": None}, {"spef_sta": {"spef_path": {"path": "missing.spef"}}}):
            with self.subTest(fields=fields):
                self.response.write_text(json.dumps({**self.par, **fields}))
                run = self.run_checks("collect")
                self.assertEqual(run.returncode, 1, run.stderr)
                self.assertIn("spef_sta.spef_path", run.stdout)
                self.assertFalse(self.out.exists())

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
