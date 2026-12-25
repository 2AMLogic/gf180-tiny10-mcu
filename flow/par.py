#!/usr/bin/env python3
"""Place and route the core beside the program SRAM: the first layout (issue #29).

    python3 flow/par.py

Runs the pinned klt (layout/toolchain_pin.py) on the two requests next to this
file. request-synth-par.json maps flow/core_sram.v, the core of rtl/ beside the
program SRAM, with the SRAM as a hard macro. request-par.json places and routes
it, with the gf180-sram views at the commit pinned in layout/macro-views.lock.json
as a hard macro with its halo, on a power grid. The exit status is not 0 if klt
fails, the synthesis request names a file outside rtl/ and core_sram.v or a
missing one, the netlist has a latch, a combinational loop or a net with two
drivers, the flow stops before detailed routing, a routing violation, a
legalization violation or an antenna violation remains, or no power grid was
built. A file of rtl/ that the request does not name is not in the layout: that
is printed as a NOTE. It needs klt, yosys, openroad and an installed gf180mcuD
PDK. CI has no PDK, so CI does not run it. The output goes to flow/build/, which
Git ignores; layout/checks.py copies the GDS from there into layout/out/.
"""

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "layout"))
import toolchain_pin  # noqa: E402

FLOW = ROOT / "flow"
BUILD = FLOW / "build"
PDK_VARIANT = "gf180mcuD"
THREADS = os.environ.get("PAR_THREADS", "2")  # a shared host: keep it small


def klt(command, request, report):
    with report.open("w") as out:
        code = subprocess.run(["klt", command, str(request), "--format", "json"], stdout=out, check=False).returncode
    return code, json.loads(report.read_text())


def main():
    toolchain_pin.check(["synthesize", "place-and-route"])
    if not shutil.which("openroad") or not shutil.which("yosys"):
        print("FAIL   openroad or yosys is not on PATH")
        return 1
    synth_request = FLOW / "request-synth-par.json"
    request = json.loads(synth_request.read_text())
    named = {(FLOW / source).resolve() for source in request["sources"]}
    rtl = set((ROOT / "rtl").glob("*.v"))
    if not named <= rtl | {FLOW / "core_sram.v"} or not all(path.is_file() for path in named):
        print("FAIL   request-synth-par.json names a file outside rtl/ and core_sram.v, or one that is missing")
        return 1
    for path in sorted(rtl - named):
        print(f"NOTE   rtl/{path.name} is not in the layout")
    subprocess.run([str(ROOT / "layout" / "fetch-sram-views.sh")], check=True)
    BUILD.mkdir(exist_ok=True)

    shutil.rmtree(FLOW / request["outputs"]["dir"], ignore_errors=True)  # klt refuses a directory with old output
    code, synth = klt("synthesize", synth_request, BUILD / "core-sram.json")
    if code not in (0, 3):  # 3 is a mapped netlist with a structural fault
        print(f"FAIL   klt synthesize ended with status {code}")
        return _error(synth)
    structural = synth["structural"]
    print(f"{'top module':<30} {synth['hdl_toplevel']}")
    print(f"{'cells':<30} {synth['instance_count']}, black boxes: {', '.join(synth['blackbox_modules']) or 'none'}")
    print(f"{'cell area':<30} {synth['area_um2']:.0f} um2")
    print(f"{'latches, loops, two drivers':<30} {structural['latches']}, {structural['comb_loops']}, {structural['multi_driven']}")
    if code or structural["has_critical"] or structural["latches"]:
        print("FAIL   the netlist has a latch, a loop or a net with two drivers")
        return 1

    par_request = FLOW / "request-par.json"
    request = json.loads(par_request.read_text())
    netlist = (FLOW / request["netlist"]).resolve()
    used = set(re.findall(r"gf180mcu_fd_sc_\w+__[a-z0-9_]+", netlist.read_text()))
    excluded = set(request["library"]["dont_use"])
    if used & excluded:
        print("FAIL   the request excludes cells the netlist uses: " + ", ".join(sorted(used & excluded)))
        return 1
    shutil.rmtree(FLOW / ".klt", ignore_errors=True)
    report = BUILD / "par.json"
    with report.open("w") as out:
        code = subprocess.run(
            ["klt", "place-and-route", str(par_request), "--pdk", PDK_VARIANT, "--threads", THREADS, "--format", "json"],
            stdout=out, check=False).returncode
    par = json.loads(report.read_text())
    if code or par.get("status") != "ok" or par.get("stage_reached") != "route":
        print(f"FAIL   klt place-and-route ended with status {code}, stage {par.get('stage_reached')}")
        return _error(par)
    illegal = {stage["name"]: stage["remaining_violation_count"] for stage in par["stages"] if stage.get("remaining_violation_count")}
    for label, value in (
        ("die, core", f"{par['die_area_um2'] / 1e6:.4f}, {par['core_area_um2'] / 1e6:.4f} mm2"),
        ("routing violations", par["route_drc_violation_count"]),
        (" legalization violations", illegal or "none"),
        ("power grid", f"pdn {par['power']['pdn']}, tapcell {par['power']['tapcell_master']}"),
        ("antenna violations", par["antenna_violation_count"]),
        ("worst setup, hold slack", f"{par['worst_setup_slack_ns']:.2f}, {par['worst_hold_slack_ns']:.2f} ns"),
        ("GDS", par["gds_path"]["path"] or par["gds_path"]["scope"]),
    ):
        print(f"{label:<30} {value}")
    for corner in par["corners"]:
        print(f"corner {corner['name']:<24} setup {corner['setup_slack_ns']:7.2f} ns, hold {corner['hold_slack_ns']:6.2f} ns")
    unrouted = par["congestion"]["completeness"]["unrouted_net_count"] if par.get("congestion") else None
    failed = (par["route_drc_violation_count"] or par["antenna_violation_count"] or unrouted is None or unrouted
              or illegal or not par["power"]["pdn"])
    if failed:
        print("FAIL   the route is not clean or has no power grid")
        return 1
    return 0


def _error(report):
    error = report.get("error")
    if error:
        print("       " + error.get("message", str(error))[:600])
    return 1


if __name__ == "__main__":
    sys.exit(main())
