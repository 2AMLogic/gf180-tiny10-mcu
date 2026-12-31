#!/usr/bin/env python3
"""Check the routed layout and publish it, each step through the pinned klt.

    python3 layout/checks.py collect    the route of flow/par.py into layout/out/
    python3 layout/checks.py sta        timing of the routed layout at the five corner pairs of DR-0001
    python3 layout/checks.py drc        the stock gf180mcu deck on the published GDS
    python3 layout/checks.py lvs        the published GDS against the netlist of its own route
    python3 layout/checks.py erc        the supplies of the published GDS
    python3 layout/checks.py render     the image the README shows
    python3 layout/checks.py all        collect, then every check in that order

Every step ends with status 1 unless klt ran and its report says what
verification/records/core-sram-layout-carry-add.md records: a completed clean route with
a power grid; timing read at every corner; no DRC violation; LVS `match` for
the signals and for the power connectivity; one island per supply and no
missing tie in the supply ERC. It needs the pinned klt (layout/toolchain_pin.py)
and an installed gf180mcuD PDK, so CI runs layout/check_layout.py on the
committed reports instead. The reports go to layout/out/.
"""

import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import toolchain_pin  # noqa: E402

HERE = ROOT / "layout"
OUT = HERE / "out"
PDK_VARIANT = "gf180mcuD"
REPORTS = {"sta": "sta/core_sram.sta.report.json", "drc": "drc/core_sram.drc.report.json",
           "lvs": "lvs/core_sram.lvs.report.json", "erc": "erc/core_sram.erc-supply.report.json"}


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def klt(args, report, expect=(0,)):
    report.parent.mkdir(parents=True, exist_ok=True)
    with report.open("w") as out:
        code = subprocess.run(["klt", *args, "--format", "json"], stdout=out, check=False).returncode
    if code not in expect:
        print(f"FAIL   klt {args[0]} ended with status {code}; {report.relative_to(ROOT)} has the error" if report.stat().st_size
              else f"FAIL   klt {args[0]} ended with status {code}")
        return code, {}
    return code, json.loads(report.read_text())


def collect():
    """Copy the route of flow/par.py to where the requests and the record name it."""
    response = ROOT / "flow" / "build" / "par.json"
    if not response.is_file():
        print("FAIL   flow/build/par.json is missing: run python3 flow/par.py first")
        return 1
    par = json.loads(response.read_text())
    if par.get("status") != "ok" or par.get("stage_reached") != "route":
        print("FAIL   flow/build/par.json is not a completed route")
        return 1
    paths = {name: par[name] for name in ("gds_path", "verilog_path", "def_path", "spef_path", "unrouted_def_path") if par.get(name)}
    sources = {}
    for name, where in paths.items():
        path = where.get("path") if isinstance(where, dict) else where
        if not path or not (ROOT / path).is_file():
            print(f"FAIL   the route response names no file for {name}: {where}")
            return 1
        sources[name] = ROOT / path
    spef_sta = par.get("spef_sta")
    spef = spef_sta.get("spef_path") if isinstance(spef_sta, dict) else None
    path = spef.get("path") if isinstance(spef, dict) else None
    if not isinstance(path, str) or not (ROOT / path).is_file():
        print(f"FAIL   the route response names no file for spef_sta.spef_path: {spef}")
        return 1
    sources["spef"] = ROOT / path
    sources["synth_netlist"] = ROOT / "flow" / json.loads((ROOT / "flow" / "request-par.json").read_text())["netlist"]
    (OUT / "route").mkdir(parents=True, exist_ok=True)
    gds = OUT / "core_sram.gds"
    shutil.copyfile(sources["gds_path"], gds)
    (OUT / "core_sram.gds.sha256").write_text(f"{sha256(gds)}  core_sram.gds\n")
    for name, dest in (("verilog_path", "core_sram.v"), ("def_path", "core_sram.def"), ("spef", "core_sram.spef"),
                       ("synth_netlist", "core_sram_synth.v")):
        shutil.copyfile(sources[name], OUT / "route" / dest)
    shutil.copyfile(response, OUT / "place_and_route.response.json")
    shutil.copyfile(ROOT / "flow" / "build" / "core-sram.json", OUT / "synthesize.response.json")
    # One digest per synthesized source, by the name the request gives it; check_layout.py reads it.
    named = json.loads((ROOT / "flow" / "request-synth-par.json").read_text())["sources"]
    (OUT / "synthesize.sources.sha256").write_text("".join(f"{sha256(ROOT / 'flow' / name)}  {name}\n" for name in named))
    print(f"{'published':<30} {gds.relative_to(ROOT)}, {gds.stat().st_size:,} bytes, sha256 {sha256(gds)[:16]}")
    return pin_order(OUT / "lvs" / "sram_256x32.pinorder.spice")


def pin_order(target):
    """Keep the SRAM's pin order for LVS: the top .subckt of its netlist, with the file's hash."""
    lock = json.loads((HERE / "macro-views.lock.json").read_text())
    entry = next(f for f in lock["files"] if f["dest"] == "sram_256x32.pinorder.spice")
    source = ROOT / "build" / "sram" / entry["dest"]
    if sha256(source) != entry["sha256"]:
        print(f"FAIL   {source.relative_to(ROOT)} is not the locked file")
        return 1
    lines = source.read_text().splitlines()
    start = next(i for i, line in enumerate(lines) if line.startswith(".subckt sram_256x32 "))
    end = start + 1
    while end < len(lines) and lines[end].startswith("+"):
        end += 1
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text("\n".join([
        "** Pin order of sram_256x32 for klt lvs (reference.pin_order_files): the top .subckt of",
        f"** 2AMLogic/gf180-sram {entry['upstream']} at {lock['commit']},",
        f"** whose sha256 is {entry['sha256']}. Only the .subckt statement is kept; klt reads no other line.",
        *lines[start:end]]) + "\n")
    return 0


def sta():
    toolchain_pin.check(["sta"])
    code, report = klt(["sta", "layout/request-sta.json", "--pdk", PDK_VARIANT], OUT / REPORTS["sta"])
    if code or report.get("status") != "ok":
        return 1
    # klt sta has no portable_paths: it names the SRAM views under this checkout's absolute path.
    views = str(ROOT / "build" / "sram")
    text = json.dumps(report).replace(views + "/", "build/sram/")
    (OUT / REPORTS["sta"]).write_text(text)
    report = json.loads(text)
    failed = 0
    for corner in report["corners"]:
        if corner.get("timing_status") != "constrained":
            failed = 1
        print(f"corner {corner['corner']:<14} setup {corner['worst_slack_ns']:7.2f} ns, hold {corner['worst_hold_slack_ns']:6.2f} ns, "
              f"{corner.get('setup_violation_count', 0):4d} setup and {corner.get('hold_violation_count', 0):4d} hold violations")
    if failed:
        print("FAIL   a corner reports no timing")
    return failed


def drc():
    toolchain_pin.check(["drc"])
    code, report = klt(["drc", "layout/request-drc.json"], OUT / REPORTS["drc"])
    if code:
        return 1
    print(f"{'DRC':<30} {report.get('status')}, {report.get('violation_count')} violations")
    return 0 if report.get("status") == "clean" else 1


def lvs():
    toolchain_pin.check(["lvs"])
    code, report = klt(["lvs", "layout/request-lvs.json", "--progress"], OUT / REPORTS["lvs"])
    if code:
        return 1
    power = report.get("power_connectivity") or {}
    print(f"{'LVS':<30} {report.get('status')}, {report.get('error_count')} errors; power connectivity {power.get('status')}")
    return 0 if report.get("status") == "match" and power.get("status") == "match" else 1


def erc():
    toolchain_pin.check(["erc"])
    code, report = klt(["erc", "layout/out/core_sram.gds", "layout/erc-supply-spec.json", "--deck", "gf180mcu",
                        "--findings-only", "--compact"], OUT / REPORTS["erc"], expect=(0, 4))  # 4: antenna not asked for
    if code not in (0, 4):
        return 1
    print(f"{'ERC':<30} {report.get('erc_status')}, {report.get('erc_finding_count')} findings")
    return 0 if report.get("erc_status") == "clean" else 1


def render():
    toolchain_pin.check(["render"])
    code, report = klt(["render", "layout/out/core_sram.gds", "--top", "core_sram", "--preset", "showcase",
                        "--pdk", "gf180mcu", "--no-labels", "--fit", "geometry", "--oversampling", "2",
                        "--width", "900", "--height", "1100", "--overview-only", "-o", "layout/out/render"], OUT / "render" / "render.json")
    if code:
        return 1
    print(f"{'image':<30} {report.get('overview')}")
    return 0


STEPS = {"collect": collect, "sta": sta, "drc": drc, "lvs": lvs, "erc": erc, "render": render}

if __name__ == "__main__":
    steps = sys.argv[1:] or ["all"]
    if steps == ["all"]:
        steps = list(STEPS)
    if any(step not in STEPS for step in steps):
        sys.exit("usage: layout/checks.py collect|sta|drc|lvs|erc|render|all")
    failed = False
    for step in steps:
        if STEPS[step]():
            failed = True
            if step == "collect":
                break
    print("checks: FAIL" if failed else "checks: ok")
    sys.exit(1 if failed else 0)
