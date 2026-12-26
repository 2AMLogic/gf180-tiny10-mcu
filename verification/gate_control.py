#!/usr/bin/env python3
"""Negative control of the run on a gate netlist: with one cell of the ALU swapped for
another function, the run has to fail.

    python3 gate_control.py NETLIST [--instance NAME]

Writes build/gates-control.v, a copy of the netlist in which one 2-input NAND of the ALU
(or the one called NAME) is a 2-input NOR, and runs run_compat.py --gates on it. The exit
status is 0 only if that run fails on what the programs did. A copy that cannot be built,
or a run that stops for another reason, is not a passed control.
"""

import argparse
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
NAND, NOR = "gf180mcu_fd_sc_mcu9t5v0__nand2_1", "gf180mcu_fd_sc_mcu9t5v0__nor2_1"


def swap(netlist, instance=None):
    """The netlist with one NAND made a NOR, and the name of that instance."""
    name = re.escape(instance) if instance else r"\\u_core/u_alu/\S+"
    found = re.search(rf"\b{NAND}(\s+({name})\s*\()", netlist)
    if not found:
        raise SystemExit(f"gate_control: no {NAND} instance {instance or 'in u_core/u_alu'}")
    return netlist[: found.start()] + NOR + netlist[found.start(1) :], found.group(2)


def main():
    ap = argparse.ArgumentParser(description="negative control of run_compat.py --gates")
    ap.add_argument("netlist", type=Path)
    ap.add_argument("--instance", help="the NAND to swap (default: the first one in the ALU)")
    args = ap.parse_args()
    changed, instance = swap(args.netlist.read_text(), args.instance)
    copy = HERE / "build" / "gates-control.v"
    copy.parent.mkdir(exist_ok=True)
    copy.write_text(changed)
    run = subprocess.run(
        [sys.executable, str(HERE / "run_compat.py"), "--gates", str(copy)],
        capture_output=True,
        text=True,
        check=False,
    )
    output = run.stdout + run.stderr
    failures = [line for line in output.splitlines() if line.startswith("FAIL")]
    # A failed build also gives exit status 1, so require a failure that the netlist caused.
    caused = [x for x in failures if "FINDING" in x or "data sheet says" in x or "stopped with" in x]
    print(f"gate_control: {instance}: NAND made NOR; run_compat.py exit {run.returncode}")
    print("\n".join(failures[:10]) or output[-2000:])
    if run.returncode == 1 and caused:
        print("gate_control: PASS, the run failed on the changed netlist")
        return 0
    print("gate_control: FAIL, the changed netlist was not caught")
    return 1


if __name__ == "__main__":
    sys.exit(main())
