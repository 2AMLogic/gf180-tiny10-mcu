#!/usr/bin/env python3
"""Map the CPU core onto standard cells and print its area.

    python3 flow/core_area.py

Runs `klt synthesize` on request-synth.json, next to this file, and leaves its report in
build/core.json and its other output in build/core/. The exit status is not 0 if klt fails
or finds a latch, a combinational loop or a net with two drivers, or if the request does
not name exactly the files of rtl/ that the top module uses. Those are the files that the
compiled programs run on. A file of rtl/ that nothing under the top uses is not named: it
adds no cell to the total, and it is printed as a NOTE. It is measured by its own request.
"""

import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

FLOW = Path(__file__).resolve().parent
REQUEST = FLOW / "request-synth.json"
REPORT = FLOW / "build" / "core.json"
MEMORIES = {"data_ram": "data RAM, 32 x 8", "regfile": "registers R16 to R31, 16 x 8"}


def declared_name(module):
    """The name in the Verilog source of a module in the statistics of Yosys.

    One built with parameters is `$paramod\\name\\P=value`, or `$paramod$hash\\name`
    when that is long. The names here have had their leading backslash removed.
    """
    return module.split("\\")[1] if module.startswith("$paramod") else module


def unused_sources(rtl, sources, modules):
    """The names of the files in `sources` that declare none of `modules`, and in `rtl`
    each file that does declare one."""
    names = {declared_name(module) for module in modules}
    declared = {path: re.findall(r"^\s*module\s+(\w+)", path.read_text(), re.MULTILINE) for path in rtl}
    used = {path for path, found in declared.items() if names & set(found)}
    return sorted(path.name for path in sources - used)


def main():
    request = json.loads(REQUEST.read_text())
    rtl = set((FLOW.parent / "rtl").glob("*.v"))
    sources = {(FLOW / source).resolve() for source in request["sources"]}
    if not sources <= rtl:
        print("FAIL   request-synth.json names a file outside rtl/, or one that is missing")
        return 1
    run_dir = FLOW / request["outputs"]["dir"]
    shutil.rmtree(run_dir, ignore_errors=True)  # klt refuses a directory with old output
    REPORT.parent.mkdir(exist_ok=True)
    command = ["klt", "synthesize", str(REQUEST), "--format", "json"]
    with REPORT.open("w") as out:
        code = subprocess.run(command, stdout=out, check=False).returncode
    if code not in (0, 3):  # 3 is a mapped netlist with a structural fault
        print(f"FAIL   klt synthesize ended with status {code}")
        return 1
    report = json.loads(REPORT.read_text())
    structural = report["structural"]
    top = report["hdl_toplevel"]
    stats = json.loads((run_dir / f"{top}_stats.json").read_text())["modules"]
    # The report has one total. The area of each module is only in the statistics of Yosys.
    areas = {name.lstrip("\\"): module["area"] for name, module in stats.items()}
    # Yosys drops a module that nothing under the top uses before it writes the statistics,
    # so the statistics say which files of rtl/ the top uses: each declares one module.
    unused = unused_sources(rtl, sources, areas)
    if unused:
        print(f"FAIL   request-synth.json names {', '.join(unused)}, which nothing under {top} uses")
        return 1
    for path in sorted(rtl - sources):
        print(f"NOTE   rtl/{path.name} is not under {top}: it is not in the total")
    built = {m["module"]: m["status"] for m in report["memory_mapping"]["modules"]}
    rest = report["area_um2"] - sum(areas[name] for name in MEMORIES)
    provenance = report["provenance"]
    for label, value in (
        ("top module", top),
        ("library, corner", provenance["deck"]["name"]),
        ("clock target", f"{request['constraints']['clock_period_ns']} ns"),
        ("klt, Yosys", f"{provenance['klt_version']}, {report['engine_version']}"),
        ("latches", structural["latches"]),
        ("loops", structural["comb_loops"]),
        ("nets with two drivers", structural["multi_driven"]),
        ("cells", report["instance_count"]),
        ("black boxes", ", ".join(report["blackbox_modules"]) or "none"),
        ("cell area", f"{report['area_um2']:.0f} um2"),
        *((text, f"{areas[m]:.0f} um2, {built[m]}") for m, text in MEMORIES.items()),
        ("everything else", f"{rest:.0f} um2"),
    ):
        print(f"{label:<30} {value}")
    if code or structural["has_critical"] or structural["latches"]:
        print("FAIL   the netlist has a latch, a loop or a net with two drivers")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
