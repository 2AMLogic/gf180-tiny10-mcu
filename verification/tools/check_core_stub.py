#!/usr/bin/env python3
"""Run the core bench and report what it proves, which today is: no core yet.

    python3 tools/check_core_stub.py RESULTS.xml -- make -f cocotb.mk ...

rtl/ has no core, so tests/core/test_core_stub.py holds one test that fails
with the message "no core yet". This wrapper runs the bench command it is
given and exits 0 only when exactly that happened: the simulator ran, the
one test ran and failed with that message. It then prints "no core yet",
which is not a pass: nothing about a core was verified, only that cocotb and
Icarus run a testbench. Any other outcome exits 1: the test passing, a
compile error, a missing cocotb or simulator, a different failure, or a
results file that was not written by this run.
"""

import os
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET

TEST = "no_core_yet"
MESSAGE = "no core yet"


def main():
    args = sys.argv[1:]
    if len(args) < 3 or args[1] != "--":
        print("usage: check_core_stub.py RESULTS.xml -- COMMAND...", file=sys.stderr)
        return 2
    results, command = args[0], args[2:]
    try:
        import cocotb
    except ImportError:
        print(
            f"cocotb is not importable by {sys.executable}: see scripts/setup-env.sh --check-cocotb",
            file=sys.stderr,
        )
        return 1
    if not shutil.which("iverilog"):
        print(
            "iverilog is not on PATH: see scripts/setup-env.sh --check-cocotb",
            file=sys.stderr,
        )
        return 1
    if os.path.exists(results):
        os.remove(results)
    proc = subprocess.run(command, check=False)
    sys.stdout.flush()
    if not os.path.isfile(results):
        print(
            f"cocotb: no results file at {results}, so the bench did not run",
            file=sys.stderr,
        )
        return 1
    cases = list(ET.parse(results).getroot().iter("testcase"))

    def reason(failure):
        return failure.get("error_msg", failure.get("message"))

    expected = [
        c
        for c in cases
        for f in c.findall("failure")
        if c.get("name") == TEST and reason(f) == MESSAGE
    ]
    if len(cases) != 1 or len(expected) != 1:
        print(
            f"cocotb: the stub bench did not fail the one expected way "
            f"(exit {proc.returncode}):",
            file=sys.stderr,
        )
        for c in cases:
            state = "failed" if c.findall("failure") else "passed"
            print("  {}: {}".format(c.get("name"), state), file=sys.stderr)
        return 1
    print(
        "cocotb: {} (rtl/ has no core; the bench ran under {} and Icarus, nothing about a core was verified; not a pass)".format(
            MESSAGE, "cocotb " + cocotb.__version__
        )
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
