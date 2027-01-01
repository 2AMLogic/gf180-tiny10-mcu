#!/usr/bin/env python3
"""Check the routed layout and publish it, each step through the pinned klt.

    python3 layout/checks.py collect    the route of flow/par.py into layout/out/
    python3 layout/checks.py sta        timing of the routed layout at the five corner pairs of DR-0001
    python3 layout/checks.py drc        the stock gf180mcu deck on the published GDS
    python3 layout/checks.py lvs        the published GDS against the netlist of its own route
    python3 layout/checks.py erc        the supplies of the published GDS
    python3 layout/checks.py render     the image the README shows
    python3 layout/checks.py all        collect for Git, then every check in that order

Stored replays fetch the selected GDS before any check writes to layout/out/.
The checks need the pinned klt and an installed gf180mcuD PDK. CI runs
layout/check_layout.py on the committed reports.
"""

import json
import shutil
import subprocess
import sys
import tempfile
from contextlib import contextmanager
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import toolchain_pin
from gds import GDS, json_object, read_json, selected, sha256

HERE = ROOT / "layout"
OUT = HERE / "out"
PDK_VARIANT = "gf180mcuD"
REPORTS = {"sta": "sta/core_sram.sta.report.json", "drc": "drc/core_sram.drc.report.json",
           "lvs": "lvs/core_sram.lvs.report.json", "erc": "erc/core_sram.erc-supply.report.json"}


@contextmanager
def staged_output(path):
    """Replace the published file only after the caller finishes writing and checking it."""
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
        staged = Path(tmp) / (path.name + ".tmp")
        yield staged
        staged.replace(path)


def klt(args, report=None, expect=(0,)):
    run = subprocess.run(["klt", *args, "--format", "json"], cwd=ROOT, stdout=subprocess.PIPE, check=False)
    if run.returncode not in expect:
        print(f"FAIL   klt {args[0]} ended with status {run.returncode}")
        if run.stdout:
            sys.stderr.buffer.write(run.stdout)
        return run.returncode, {}
    data = json_object(run.stdout)
    if report is not None:
        with staged_output(report) as staged:
            staged.write_bytes(run.stdout)
    return run.returncode, data


def collect(source):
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
    if source.manifest:
        source.check_bytes(sources["gds_path"])
    else:
        # The route can change during collection. Publish exactly the copy we hashed.
        with staged_output(GDS) as staged:
            shutil.copyfile(sources["gds_path"], staged)
            source.check_bytes(staged)
        with staged_output(OUT / "core_sram.gds.sha256") as staged:
            staged.write_text(f"{source.digest}  {GDS.name}\n")
    (OUT / "route").mkdir(parents=True, exist_ok=True)
    for name, dest in (("verilog_path", "core_sram.v"), ("def_path", "core_sram.def"), ("spef", "core_sram.spef"),
                       ("synth_netlist", "core_sram_synth.v")):
        shutil.copyfile(sources[name], OUT / "route" / dest)
    shutil.copyfile(response, OUT / "place_and_route.response.json")
    shutil.copyfile(ROOT / "flow" / "build" / "core-sram.json", OUT / "synthesize.response.json")
    # One digest per synthesized source, by the name the request gives it; check_layout.py reads it.
    named = json.loads((ROOT / "flow" / "request-synth-par.json").read_text())["sources"]
    (OUT / "synthesize.sources.sha256").write_text("".join(f"{sha256(ROOT / 'flow' / name)}  {name}\n" for name in named))
    print(f"{'published':<30} {(source.manifest or GDS).relative_to(ROOT)}, sha256 {source.digest}")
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
    request = read_json(HERE / "request-sta.json")
    for macro in request["macros"]:
        for view in (macro["lef"], *macro["lib"].values()):
            if not (HERE / view).is_file():
                raise FileNotFoundError(f"missing {view} for STA, run layout/fetch-sram-views.sh")
    code, report = klt(["sta", "layout/request-sta.json", "--pdk", PDK_VARIANT])
    if code or report.get("status") != "ok":
        return 1
    if [corner["corner"] for corner in report["corners"]] != request["pdk"]["corners"]:
        raise ValueError("STA did not report the requested corners")
    for corner in report["corners"]:
        if corner.get("timing_status") != "constrained":
            raise ValueError(f"STA reported no timing for {corner['corner']}")
        print(f"corner {corner['corner']:<14} setup {corner['worst_slack_ns']:7.2f} ns, hold {corner['worst_hold_slack_ns']:6.2f} ns, "
              f"{corner.get('setup_violation_count', 0):4d} setup and {corner.get('hold_violation_count', 0):4d} hold violations")
    # klt sta has no portable_paths: it names the SRAM views under this checkout's absolute path.
    views = str(ROOT / "build" / "sram")
    with staged_output(OUT / REPORTS["sta"]) as staged:
        staged.write_text(json.dumps(report).replace(views + "/", "build/sram/"))
    return 0


def gds_request(command, gds, *options):
    toolchain_pin.check([command])
    request = HERE / f"request-{command}.json"
    report = OUT / REPORTS[command]
    if gds == GDS:
        return klt([command, str(request.relative_to(ROOT)), *options], report)
    # Keep the request beside the original so the DEF, netlist and pin order still resolve.
    data = json.loads(request.read_text())
    layout = data["layout"] if command == "lvs" else data
    layout["file"] = str(gds.relative_to(HERE))
    with tempfile.NamedTemporaryFile(mode="w", dir=HERE, suffix=".json") as copy:
        json.dump(data, copy)
        copy.flush()
        return klt([command, str(Path(copy.name).relative_to(ROOT)), *options], report)


def drc(gds):
    code, report = gds_request("drc", gds)
    if code:
        return 1
    print(f"{'DRC':<30} {report.get('status')}, {report.get('violation_count')} violations")
    return 0 if report.get("status") == "clean" else 1


def lvs(gds):
    code, report = gds_request("lvs", gds, "--progress")
    if code:
        return 1
    power = report.get("power_connectivity") or {}
    print(f"{'LVS':<30} {report.get('status')}, {report.get('error_count')} errors; power connectivity {power.get('status')}")
    return 0 if report.get("status") == "match" and power.get("status") == "match" else 1


def erc(gds):
    toolchain_pin.check(["erc"])
    code, report = klt(["erc", str(gds.relative_to(ROOT)), "layout/erc-supply-spec.json", "--deck", "gf180mcu",
                        "--findings-only", "--compact"], OUT / REPORTS["erc"], expect=(0, 4))  # 4: antenna not asked for
    if code not in (0, 4):
        return 1
    print(f"{'ERC':<30} {report.get('erc_status')}, {report.get('erc_finding_count')} findings")
    return 0 if report.get("erc_status") == "clean" else 1


def render(gds):
    toolchain_pin.check(["render"])
    code, report = klt(["render", str(gds.relative_to(ROOT)), "--top", "core_sram", "--preset", "showcase",
                        "--pdk", "gf180mcu", "--no-labels", "--fit", "geometry", "--oversampling", "2",
                        "--width", "900", "--height", "1100", "--overview-only", "-o", "layout/out/render"], OUT / "render" / "render.json")
    if code:
        return 1
    print(f"{'image':<30} {report.get('overview')}")
    return 0


GDS_STEPS = {"drc": drc, "lvs": lvs, "erc": erc, "render": render}


def main():
    steps = sys.argv[1:] or ["all"]
    source = selected() if set(steps) != {"sta"} else None
    if steps == ["all"]:
        steps = ["sta", *GDS_STEPS]
        if not source.manifest:
            steps.insert(0, "collect")
    if any(step not in GDS_STEPS and step not in ("collect", "sta") for step in steps):
        sys.exit("usage: layout/checks.py collect|sta|drc|lvs|erc|render|all")
    # Fetch before any step can open a report, even in a combined replay.
    gds = GDS
    if GDS_STEPS.keys() & set(steps) and source.manifest:
        gds = source.fetch()
    failed = False
    for step in steps:
        if step == "collect":
            result = collect(source)
        elif step == "sta":
            result = sta()
        else:
            source.check_bytes(gds)
            result = GDS_STEPS[step](gds)
        if result:
            failed = True
            if step == "collect":
                break
    print("checks: FAIL" if failed else "checks: ok")
    return 1 if failed else 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, KeyError, TypeError, subprocess.CalledProcessError) as error:
        sys.exit(f"checks: FAIL: {error}")
