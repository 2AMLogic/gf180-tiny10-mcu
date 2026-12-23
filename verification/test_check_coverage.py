"""Negative controls for check_coverage.py. They need only Python.

    make -C verification controls

Each one plants an error in the committed inventory and expects it to be reported.
"""

import copy
import json
import unittest

from check_coverage import INVENTORY, faults, split

GOOD = json.loads(INVENTORY.read_text())
RAN = [split(t) for row in GOOD["rows"] for path in row["paths"] for t in path.get("tests", ())]


def row(inventory, name):
    return next(row for row in inventory["rows"] if row["row"] == name)


def tests(inventory, name):
    return row(inventory, name)["paths"][0]["tests"]


# How the report starts, and the error that causes it
PLANTED = (
    ("ADD, always: no test checks the clocks, flags, result", lambda i: tests(i, "ADD").clear()),
    ("LDS, always: no test checks the flags, result", lambda i: tests(i, "LDS").pop(0)),
    ("ADD, always: test_alu.test_gone is not", lambda i: tests(i, "ADD").append("test_alu.test_gone")),
    ("ADD, always: test_alu.test_vectors[mnemonic=AD] is not",
     lambda i: tests(i, "ADD").append("test_alu.test_vectors[mnemonic=AD]")),
    ("WDR (p.160) is in the summary but", lambda i: i["rows"].pop()),
    ("MUL (p.159) is in the inventory but", lambda i: row(i, "ADD").update(row="MUL")),
    ("ADD (p.160) is in the inventory but", lambda i: row(i, "ADD").update(page=160)),
    ("a row is listed twice", lambda i: i["rows"].append(i["rows"][0])),
    ("the rows are not in the order", lambda i: i["rows"].reverse()),
    ("BREQ: alias_of is BRBC, isa.py says BRBS", lambda i: row(i, "BREQ").update(alias_of="BRBC")),
    ("BREQ: the paths take [1] clocks", lambda i: row(i, "BREQ")["paths"].pop()),
    ("LD Rd, X+: the paths take [2] clocks", lambda i: row(i, "LD Rd, X+")["paths"].pop()),
    ("RET: the documents dispute its clocks", lambda i: row(i, "RET").pop("reading")),
    ("RET: rtl/README.md#gone does not exist",
     lambda i: row(i, "RET").update(reading="rtl/README.md#gone")),
    ("CPSE, skips a two-word instruction: a path that",
     lambda i: row(i, "CPSE")["paths"][2].update(cannot="")),
)  # fmt: skip


class Inventory(unittest.TestCase):
    def test_as_committed(self):
        self.assertEqual(list(faults(GOOD, RAN)), [])

    def test_planted_errors(self):
        for expected, plant in PLANTED:
            inventory = copy.deepcopy(GOOD)
            plant(inventory)
            with self.subTest(expected):
                found = list(faults(inventory, RAN))
                self.assertTrue(any(fault.startswith(expected) for fault in found), found)


if __name__ == "__main__":
    unittest.main()
