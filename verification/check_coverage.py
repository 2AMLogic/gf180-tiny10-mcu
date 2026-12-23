#!/usr/bin/env python3
"""Check instruction-coverage.json against the instruction summary and the tests that ran.

    python3 check_coverage.py sim_build/core/results.xml

The inventory has an entry for each of the 112 rows of the data sheet's instruction set
summary (DS40002060A, pp. 159-160). README.md describes its fields. This fails if

    - the rows, their pages or their order are not those of SUMMARY in cases.py
    - an alias does not name the encoding that isa.py gives it
    - a path has no test, or its tests together do not check the result, the flags and
      the clocks
    - a named test is not in results.xml, or did not pass there
    - the clocks of the paths are not those that the compiled cases show on the core
    - a row whose clock count the two Microchip documents dispute cites no reading, or
      cites a heading that does not exist
"""

import json
import re
import sys
import xml.etree.ElementTree as ElementTree
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE / "programs" / "instructions"), str(HERE / "tests" / "core")]

from cases import CASES, OPEN_DIFFERENCES, SUMMARY
from isa import ALIASES, BRANCHES

INVENTORY = HERE / "instruction-coverage.json"
CHECKS = {"result", "flags", "clocks"}

# The instruction set manual (DS40002198B, pp. 19-23) gives other clocks than the data sheet.
DISPUTED = {
    "RCALL", "ICALL", "RET", "RETI", "CPSE", "SBRC", "SBRS", "SBIC", "SBIS", "LDS",
    "LD Rd, X+", "LD Rd, Y+", "LD Rd, Z+", "PUSH", "POP",
}  # fmt: skip


def tests_that_passed(results):
    """Test names with their parameters, such as ("test_flow.test_skip", {"mnemonic=CPSE"})."""
    passed = []
    for case in ElementTree.parse(results).getroot().iter("testcase"):
        if case.find("failure") is None and case.find("error") is None:
            if case.find("skipped") is None:
                name, *parameters = case.get("name").split("/")
                passed.append((f"{case.get('classname')}.{name}", set(parameters)))
    return passed


def split(test):
    """ "test_flow.test_skip[mnemonic=CPSE]" as ("test_flow.test_skip", {"mnemonic=CPSE"})."""
    name, _, parameters = test.rstrip("]").partition("[")
    return name, set(filter(None, parameters.split(", ")))


def core_clocks(row):
    """The clock counts that the compiled cases of this row show on the core."""
    return {
        OPEN_DIFFERENCES.get(case.name, {}).get("cycles", {}).get("core", case.cycles)
        for case in CASES
        if case.mnemonic == row
    }


def reading_exists(reading):
    path, _, anchor = reading.partition("#")
    if not (HERE.parent / path).is_file():
        return False
    headings = re.findall(r"^#+ (.+)$", (HERE.parent / path).read_text(), re.MULTILINE)
    return anchor in {re.sub(r"[^\w -]", "", h).lower().replace(" ", "-") for h in headings}


def path_faults(path, checks, passed):
    if "cannot" in path:
        if not path["cannot"] or not path.get("when") or path.get("tests"):
            yield "a path that the core cannot take needs a name and a reason, and no tests"
        return
    covered = set()
    for test in path.get("tests", ()):
        name, parameters = split(test)
        if not any(name == ran and parameters <= given for ran, given in passed):
            yield f"{test} is not among the tests that passed"
        covered |= set(checks.get(name, ()))
    if missing := CHECKS - covered:
        yield f"no test checks the {', '.join(sorted(missing))}"


def faults(inventory, passed):
    rows = inventory["rows"]
    listed, summary = [(r["page"], r["row"]) for r in rows], list(SUMMARY)
    for page, row in summary:
        if (page, row) not in listed:
            yield f"{row} (p.{page}) is in the summary but not in the inventory"
    for page, row in listed:
        if (page, row) not in summary:
            yield f"{row} (p.{page}) is in the inventory but not in the summary"
    if sorted(listed) == sorted(summary) and listed != summary:
        yield "the rows are not in the order of the summary"
    if len(set(listed)) != len(listed):
        yield "a row is listed twice"
    for row in rows:
        name = row["row"]
        encoding, *_ = {**ALIASES, **BRANCHES}.get(name, (None,))
        if row.get("alias_of") != encoding:
            yield f"{name}: alias_of is {row.get('alias_of')}, isa.py says {encoding}"
        for path in row["paths"]:
            for fault in path_faults(path, inventory["tests"], passed):
                yield f"{name}, {path.get('when', 'always')}: {fault}"
        clocks = {path["clocks"] for path in row["paths"] if "cannot" not in path}
        if clocks != core_clocks(name):
            yield (
                f"{name}: the paths take {sorted(clocks)} clocks, the compiled cases "
                f"{sorted(core_clocks(name))}"
            )
        if name in DISPUTED and "reading" not in row:
            yield f"{name}: the documents dispute its clocks, and it cites no reading"
        if "reading" in row and not reading_exists(row["reading"]):
            yield f"{name}: {row['reading']} does not exist"


def main():
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    inventory = json.loads(INVENTORY.read_text())
    found = list(faults(inventory, tests_that_passed(sys.argv[1])))
    for fault in found:
        print(f"FAIL   {fault}")
    rows = inventory["rows"]
    paths = [path for row in rows for path in row["paths"]]
    print(
        f"coverage: {len(rows)} rows, {sum('alias_of' in row for row in rows)} of them aliases; "
        f"{sum('cannot' not in path for path in paths)} timing paths tested, "
        f"{sum('cannot' in path for path in paths)} that this core cannot take; {len(found)} failed"
    )
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
