#!/usr/bin/env python3
"""Tests of how flow/sta_program.py measures a data path delay. They need no PDK."""

import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "flow"))

import sta_program  # noqa: E402


class Names:
    """Stands in for Design: the pins keep their names."""

    @staticmethod
    def readable(pin):
        return pin


def delay(startpoint, clock_path, source_path):
    check = {"startpoint": startpoint, "endpoint": source_path[-1][0],
             "source_path": [{"pin": p, "arrival": a * 1e-9} for p, a in source_path]}
    if clock_path:
        check["source_clock_path"] = [{"pin": p, "arrival": a * 1e-9} for p, a in clock_path]
    return sta_program.one_path(json.dumps({"checks": [check]}), Names, "test", "raw", True)["delay_ns"]


class OnePathDelay(unittest.TestCase):
    def test_flip_flop_includes_clock_to_q(self):
        self.assertEqual(delay("u_switch/_153_/Q",
                               [("tpiclk", 300.0), ("u_switch/_153_/CLKN", 300.0)],
                               [("u_switch/_153_/Q", 301.972), ("u_switch/u_ld_gate/u_latch/D", 302.620)]), 2.62)

    def test_latch_starts_at_its_output(self):
        self.assertEqual(delay("u_switch/u_ld_gate/u_latch/Q",
                               [("tpiclk", 300.0), ("u_switch/u_ld_gate/u_latch/E", 300.245)],
                               [("u_switch/u_ld_gate/u_latch/Q", 304.896), ("program_memory/A[1]", 310.750)]), 5.854)

    def test_input_port_starts_at_the_port(self):
        self.assertEqual(delay("rst_pin_n", None, [("rst_pin_n", 0.0), ("program_memory/CEN", 48.9)]), 48.9)


if __name__ == "__main__":
    unittest.main()
