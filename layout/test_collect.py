"""Regression tests for publishing a completed route."""

import io
import json
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import checks  # noqa: E402


class CollectTests(unittest.TestCase):
    def test_missing_routed_spef_fails_before_publication(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            build = root / "flow" / "build"
            build.mkdir(parents=True)
            out = root / "layout" / "out"
            par = {"status": "ok", "stage_reached": "route"}
            for ext, key in (("gds", "gds_path"), ("v", "verilog_path"), ("def", "def_path")):
                source = build / f"core.{ext}"
                source.touch()
                par[key] = {"path": str(source.relative_to(root))}
            (root / "flow" / "request-par.json").write_text('{"netlist": "build/synth.v"}')

            for fields in ({}, {"spef_sta": None}, {"spef_sta": {"spef_path": {"path": "missing.spef"}}}):
                with self.subTest(fields=fields):
                    (build / "par.json").write_text(json.dumps({**par, **fields}))
                    message = io.StringIO()
                    with patch.multiple(checks, ROOT=root, OUT=out), redirect_stdout(message):
                        self.assertEqual(checks.collect(), 1)
                    self.assertIn("spef_sta.spef_path", message.getvalue())
                    self.assertFalse(out.exists())


if __name__ == "__main__":
    unittest.main()
