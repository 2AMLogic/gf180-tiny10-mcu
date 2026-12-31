#!/usr/bin/env python3
"""Toolchain-free checks on the first layout: the committed requests and reports, with no klt.

    python3 layout/check_layout.py

Checks what can be checked without the PDK or klt, so CI can run it: the pin and
the SRAM lock are complete, the place-and-route request is the one the record
describes, and every committed report under layout/out/ says what
verification/records/core-sram-layout-carry-add.md records, names the pinned klt, and was
made from the published GDS, netlist, DEF and SPEF by content hash, that the
route has no routing violation, unrouted net or antenna violation, that every
routed net read or exposed as an output has a driver, that the stock deck reports
no DRC violation with no rule left out and no waiver, and that the
synthesis request names the sources the committed synthesis read.
"""

import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "layout" / "out"
fails = []
notes = []


def check(cond, msg):
    if not cond:
        fails.append(msg)


def load(path):
    return json.loads((ROOT / path).read_text())


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def pinned(record):
    return None if record.get("klt_version", "").endswith("+g" + PIN[:12]) else "was not made by the pinned klt"


PIN = load("layout/toolchain.json")["klt_last_verified_commit"]
CORNERS = ["ss_125C_3v00", "ss_n40C_3v00", "tt_025C_3v30", "ff_n40C_3v60", "ff_125C_3v60"]


def toolchain():
    pin = load("layout/toolchain.json")
    check(re.fullmatch(r"[0-9a-f]{40}", PIN), "klt_last_verified_commit is not a full sha")
    check(pin["klt_install"].endswith("@" + PIN), "klt_install does not name klt_last_verified_commit")
    check(not any("FILL" in str(value) for value in pin.values()), "layout/toolchain.json still has a placeholder")
    runners = "".join((ROOT / path).read_text() for path in ("flow/par.py", "layout/checks.py", "layout/floorplan.py"))
    called = set(re.findall(r'\["klt", "([a-z-]+)"', runners)) | set(re.findall(r'klt\(\[?"([a-z-]+)"', runners))
    check(called <= set(pin["klt_required_commands"]),
          "klt_required_commands lacks a command a runner calls: " + ", ".join(sorted(called - set(pin["klt_required_commands"]))))


def requests():
    lock = load("layout/macro-views.lock.json")
    check(re.fullmatch(r"[0-9a-f]{40}", lock["commit"]), "the gf180-sram pin is not a full sha")
    dest = {entry["dest"]: entry["sha256"] for entry in lock["files"]}
    check(all(re.fullmatch(r"[0-9a-f]{64}", digest) for digest in dest.values()), "a view in the lock has no sha256")
    par = load("flow/request-par.json")
    macros = par.get("macros", [])
    check(len(macros) == 1 and macros[0]["instance"] == "program_memory", "the request places one macro, program_memory")
    if macros:
        macro = macros[0]
        check(macro["lef"] == "../build/sram/sram_256x32.lef" and macro["gds"] == "../build/sram/sram_256x32.gds",
              "the macro does not use the locked LEF and GDS")
        check(macro.get("halo", 0) > 0 and macro.get("keepout", 0) > 0, "the macro has no halo and keep-out")
        check(set(macro.get("lib", {})) == set(CORNERS), "the macro's timing views are not keyed for the five corner pairs")
    check(par["pdk"]["cell_library"] == "gf180mcu_fd_sc_mcu9t5v0" and par["pdk"]["corner"] == CORNERS[0],
          "the cell library or the repair corner changed")
    check(par["pdk"].get("sweep_corners") == CORNERS, "the sweep is not the five corner pairs of DR-0001")
    power = par.get("power", {})
    check("preset" in power or "straps" in power, "no power block: no tap cells, grid or fillers would be placed")
    check("split_cuts" not in json.dumps(power), "split_cuts draws DRC-dirty vias on this deck")
    check(par["constraints"]["clock_period_ns"] == 66.7, "the clock period is not 66.7 ns")
    check(par["portable_paths"] is True and par["seed"] == 1, "the route is not made committable and reproducible")
    sta = load("layout/request-sta.json")
    check(sta["pdk"]["corners"] == CORNERS and set(sta["macros"][0]["lib"]) == set(CORNERS),
          "request-sta.json is not the five corner pairs")
    check(sta["constraints"]["clock_period_ns"] == 66.7 and sta["constraints"]["propagated_clock"] is True,
          "request-sta.json does not time the routed tree at 66.7 ns")
    check(not [port for port in sta["constraints"]["output_delays"] if port.startswith("trace_")],
          "request-sta.json times a trace output, which the record says is not timed")


def sources():
    """Tie the synthesis request to the committed synthesis, and say where the tree has moved on.

    klt records one hash over the sources: the sha256 of their sorted sha256 digests. The manifest
    holds those digests by name, so the request, the manifest and the response must agree. rtl/ may
    grow or change after a layout was made: that is a NOTE, not a failure.
    """
    manifest = {}
    for line in (OUT / "synthesize.sources.sha256").read_text().splitlines():
        digest, name = line.split()
        manifest[name] = digest
    check(load("flow/request-synth-par.json")["sources"] == list(manifest),
          "request-synth-par.json does not name the sources of the committed synthesis: run the flow again")
    combined = hashlib.sha256("".join(sorted(manifest.values())).encode()).hexdigest()
    check(load("layout/out/synthesize.response.json")["provenance"]["input"]["content_hash"] == "sha256:" + combined,
          "synthesize.sources.sha256 is not what the committed synthesis read")
    for name, digest in manifest.items():
        path = ROOT / "flow" / name
        if not path.is_file() or sha256(path) != digest:
            notes.append(f"{path.resolve().relative_to(ROOT)} has changed since the layout was made")
    for path in sorted((ROOT / "rtl").glob("*.v")):
        if "../rtl/" + path.name not in manifest:
            notes.append(f"rtl/{path.name} is not in the layout")


NAME = r"\\\S+|[a-zA-Z_][\w$]*"
SELECT = r"\[\s*(-?\d+)\s*(?::\s*(-?\d+)\s*)?\]"
CONSTANT = r"-?(?:\d[\d_]*'[sS]?[bBoOdDhH][0-9a-fA-FxXzZ?_]+|'[01xXzZ]|\d[\d_]*)"
NET = re.compile(rf"{CONSTANT}|({NAME})(?:\s*{SELECT})?")
DECLARATION = re.compile(rf"^\s*(input|output|wire)\s+(?:{SELECT}\s*)?([^;]+);", re.M)
INSTANCE = re.compile(rf"^\s*(\w+)\s+(?:{NAME})\s*\(([^;]*)\)\s*;", re.M)
CONNECTION = re.compile(r"\.(\w+)\s*\(((?:\\\S+|[^()\\])*)\)")
ASSIGN = re.compile(r"^\s*assign\s+([^=]+)=([^;]+);", re.M)


def bits(name, first, last):
    low, high = sorted((int(first), int(last or first)))
    # A space terminates the escaped name before the select. Without it,
    # \name[0] is a single escaped scalar identifier.
    stem = name + " " if name.startswith("\\") else name
    return [f"{stem}[{bit}]" for bit in range(low, high + 1)]


def nets(expression, vectors):
    """Expand the flat netlist's references and concatenations, skipping literals."""
    for name, first, last in NET.findall(expression):
        if name:
            yield from bits(name, first, last) if first else vectors.get(name, (name,))


DRIVES = {"Z", "ZN", "Q", "CO"}  # how the gf180mcu cells, and the SRAM, name an output pin
ADDER = re.compile(r"gf180mcu_fd_sc_mcu9t5v0__add[fh]_(?:\d+|func)")


def undriven(text):
    """Return floating loads and nets driven by multiple cell outputs in a routed netlist."""
    text = re.sub(r"\\\S+|/\*.*?\*/|//[^\n]*",
                  lambda match: match[0] if match[0].startswith("\\") else " ", text, flags=re.S)
    body = text[text.index(")"):text.index("endmodule")]  # after the port list
    vectors = {}
    driven, loads = set(), set()
    for kind, first, last, names in DECLARATION.findall(body):
        for name in re.findall(NAME, names):
            declared = bits(name, first, last) if first else (name,)
            if first:
                vectors[name] = declared
            if kind == "input":
                driven.update(declared)
            elif kind == "output":
                loads.update(declared)

    cell_drivers = Counter()
    for cell, pins in INSTANCE.findall(body):
        outputs = DRIVES | {"S"} if ADDER.fullmatch(cell) else DRIVES
        for pin, expression in CONNECTION.findall(pins):
            connected = nets(expression, vectors)
            if pin in outputs:
                # Count each pin connection, including those on identical cell types.
                cell_drivers.update(connected)
            else:
                loads.update(connected)

    for lhs, rhs in ASSIGN.findall(body):
        driven.update(nets(lhs, vectors))
        loads.update(nets(rhs, vectors))
    floating = sorted(loads - driven - cell_drivers.keys())
    multiple = sorted(net for net, count in cell_drivers.items() if count > 1)
    return floating, multiple


def netlist():
    """An open cell input or top-level output is unknown on gates (#94)."""
    floating, two_driven = undriven((OUT / "route" / "core_sram.v").read_text())
    check(not floating, f"nets of the routed netlist read or output without a driver: {', '.join(floating)}")
    check(not two_driven, f"nets of the routed netlist with more than one output pin on them: {', '.join(two_driven)}")


def evidence():
    gds = OUT / "core_sram.gds"
    if not gds.is_file():
        fails.append("layout/out/core_sram.gds is missing")
        return
    digest = sha256(gds)
    check((OUT / "core_sram.gds.sha256").read_text().split() == [digest, gds.name], "core_sram.gds.sha256 does not match the GDS")
    route = {name: sha256(OUT / "route" / name) for name in ("core_sram_synth.v", "core_sram.v", "core_sram.def", "core_sram.spef")}
    par = load("layout/out/place_and_route.response.json")
    # Every JSON file under out/ is held to the pin, except render.json: klt render records no klt_version.
    for path in sorted(OUT.rglob("*.json")):
        if path != OUT / "render" / "render.json":
            problem = pinned(json.loads(path.read_text()).get("provenance", {}))
            check(not problem, f"{path.relative_to(ROOT)} {problem}")
    check(par["status"] == "ok" and par["stage_reached"] == "route" and par["hdl_toplevel"] == "core_sram",
          "the place-and-route response is not a completed route of core_sram")
    check(par["power"]["pdn"] is True and par["power"]["tapcell_master"], "the place-and-route response built no power grid")
    check(par["route_drc_violation_count"] == 0 and par["congestion"]["completeness"]["unrouted_net_count"] == 0,
          "the route has routing violations or an unrouted net")
    check(par["antenna_violation_count"] == 0,
          f"the route is not antenna-clean: {par['antenna_violation_count']} net(s) still violate the rule after repair")
    check(not [stage for stage in par["stages"] if stage.get("remaining_violation_count")],
          "a stage ended with illegal cells")
    check(par["provenance"]["input"]["content_hash"] == "sha256:" + route["core_sram_synth.v"],
          "the route was not made from the committed synthesized netlist")

    drc = load("layout/out/drc/core_sram.drc.report.json")
    record = ROOT / "verification/records/core-sram-layout-carry-add.md"
    recorded = re.search(r"\| DRC violations, stock deck \| (\d+) \|", record.read_text())
    check(recorded is not None, f"{record.name} does not state the DRC violation count")
    check(drc["status"] == "clean" and drc["violation_count"] == 0,
          f"the DRC is {drc['status']} with {drc['violation_count']} violations")
    check(recorded and drc["violation_count"] == int(recorded[1]),
          f"the record and the DRC report disagree: {drc['violation_count']} violations in the report")
    # The whole stock deck, nothing left out and nothing waived: `rule_selection` is
    # written only for a `--rules` run, `waived` only for a `--waivers` one. The two
    # implant rules the first layouts failed must still be among those checked.
    check(drc["provenance"]["deck"]["name"] == "gf180mcu" and "rule_selection" not in drc
          and "waived" not in drc and "waivers" not in drc["provenance"]
          and {"nplus.space.1", "pplus.space.1"} <= set(drc["coverage"]["rules_checked"]),
          "the DRC was not the whole stock gf180mcu deck, with no waiver")

    lvs = load("layout/out/lvs/core_sram.lvs.report.json")
    check(lvs["status"] == "match" and lvs["error_count"] == 0, f"LVS is {lvs['status']} with {lvs['error_count']} errors")
    power = lvs["power_connectivity"]
    check(power["status"] == "match" and power["finding_count"] == 0, f"power connectivity is {power['status']}")
    check("reference_conversion" in lvs, "LVS did not compare against the as-built gate-level netlist")
    check(sorted(lvs["abstract_cells"]) == ["gf180mcu_fd_sc_mcu9t5v0__*", "sram_256x32"], "LVS does not abstract the SRAM as a black box")

    erc = load("layout/out/erc/core_sram.erc-supply.report.json")
    check(erc["erc_status"] == "clean" and erc["erc_finding_count"] == 0,
          f"the supply ERC is {erc['erc_status']} with {erc['erc_finding_count']} findings")
    nets = {net["name"]: net for net in erc["nets"]}
    check(all(nets.get(net, {}).get("matched_islands") == 1 == nets[net].get("expected_islands") for net in ("VDD", "VSS")),
          "a supply is not one island")
    checked = " ".join(erc["erc_coverage"]["checked"])
    check('erc.missing_tie:["nwell_tie"]' in checked and 'erc.missing_tie:["substrate_tie"]' in checked,
          "the ERC did not check both ties")

    sta = load("layout/out/sta/core_sram.sta.report.json")
    check(sta["status"] == "ok" and sta["clock_mode"] == "propagated", "the timing report is not of the routed clock tree")
    check([corner["corner"] for corner in sta["corners"]] == CORNERS, "the timing report is not the five corner pairs")
    check(all(corner["timing_status"] == "constrained" for corner in sta["corners"]), "a corner of the timing report is unconstrained")

    def names(recorded, path, what):
        check(recorded == "sha256:" + (digest if path.endswith("gds") else route[Path(path).name]),
              f"{what} was not made from the committed {path}")

    names(drc["provenance"]["input"]["content_hash"], "core_sram.gds", "the DRC report")
    names(erc["provenance"]["input"]["content_hash"], "core_sram.gds", "the supply ERC")
    names("sha256:" + lvs["environment"]["layout_sha256"], "core_sram.gds", "LVS")
    names("sha256:" + lvs["environment"]["reference_sha256"], "route/core_sram.v", "LVS")
    names(sta["provenance"]["input"]["content_hash"], "route/core_sram.def", "the timing report")
    names(sta["spef_content_hash"], "route/core_sram.spef", "the timing report")


def main():
    toolchain()
    requests()
    sources()
    netlist()
    evidence()
    for note in notes:
        print("check_layout: NOTE:", note)
    if fails:
        print("check_layout: FAIL")
        for fail in fails:
            print("  -", fail)
        return 1
    print("check_layout: ok (pinned klt and SRAM views, one hard macro on a power grid, clean route, clean on the stock deck; "
          "the reports match the published files and the record)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
