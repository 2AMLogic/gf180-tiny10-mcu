"""flow/core_area.py tells which sources of its request the top module uses."""

import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "flow"))
from core_area import unused_sources  # noqa: E402


class UnusedSources(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.files = set()
        for name in ("core", "carry_add", "alu"):
            path = Path(temporary.name) / f"{name}.v"
            path.write_text(f"module {name} #(parameter W = 8) ();\nendmodule\n")
            self.files.add(path)

    def test_module_built_with_parameters_is_used(self):
        # The names as Yosys writes them, without the leading backslash.
        for specialized in (
            "$paramod\\carry_add\\WIDTH=s32'00000000000000000000000000001001",
            "$paramod$0123456789abcdef\\carry_add",
        ):
            with self.subTest(specialized):
                modules = ["core", "alu", specialized]
                self.assertEqual(unused_sources(self.files, self.files, modules), [])

    def test_source_nothing_uses_is_reported(self):
        modules = ["core", "$paramod\\carry_add\\WIDTH=8"]
        self.assertEqual(unused_sources(self.files, self.files, modules), ["alu.v"])


if __name__ == "__main__":
    unittest.main()
