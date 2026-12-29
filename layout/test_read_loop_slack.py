"""Check DR-0001's library comparison against the recorded slow-hot read loops."""
import re
import unittest
from pathlib import Path

SPEC = Path(__file__).resolve().parents[1] / "spec"


def slow_hot_read_loop_slack(log):
    _, report = log.read_text().split("\nLOOP ss_125C_3v00 io_addr ")
    report = report.partition("\nLOOP ")[0]
    slack, = re.findall(r"^ *(-?\d+\.\d+) +slack \((?:MET|VIOLATED)\)$", report, re.M)
    return float(slack)


class ReadLoopSlack(unittest.TestCase):
    def test_library_comparison_matches_flow_logs(self):
        record = (SPEC / "decision-records/DR-0001-clocks.md").read_text()
        table, = (block for block in record.split("\n\n") if "9-track read-loop slack (ns)" in block)
        header, _, *rows = table.splitlines()
        self.assertLess(header.index("7-track"), header.index("9-track"))

        runs = []
        for row in rows:
            run, seven, nine = (cell.strip() for cell in row.strip().strip("|").split("|"))
            runs.append(int(run))
            for tracks, cell in ((7, seven), (9, nine)):
                with self.subTest(run=run, tracks=tracks):
                    log = SPEC / "timing-estimate" / f"run-{run}" / f"mcu{tracks}t5v0.log"
                    self.assertEqual(float(cell.replace("−", "-")), slow_hot_read_loop_slack(log))
        self.assertTrue({7, 8, 9}.issubset(runs), f"incomplete run history: {runs}")
