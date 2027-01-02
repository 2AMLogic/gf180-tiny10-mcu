#!/usr/bin/env python3
"""Pre-layout static timing of the programming logic and the memory handover (DR-0007).

    layout/fetch-sram-views.sh
    python3 flow/sta_program.py                  # synthesize, time, print, write build/
    python3 flow/sta_program.py --check verification/records/program-timing.json
                                                 # replay at 488fa251 (see flow/README.md)

It maps program_top.v with `klt synthesize` (request-synth-program.json) and times that
netlist with OpenSTA inside `openroad`, at the five corner pairs of DR-0001 and with both
extreme shapes of TPICLK (200 ns high and 300 ns low, and the reverse). It runs openroad
itself, not `klt sta`, which cannot give a clock a shape other than equal halves
(2AMLogic/klayout-tools#11012).

The figures are pre-layout: no wire load, ideal clock nets, no fanout buffers on the nets
that synthesis leaves unbuffered, no pad. This run uses DR-0005's pinned SRAM views.
See verification/records/program-timing-bounds.md for the comparison with gf180-sram#1006,
including the clock widths and input polarities that remain unshown.

The exit status is not 0 if a tool fails, if a path crosses between the two clocks that
the CROSSINGS table does not explain, if a query that must find a path finds none, or if a
--check differs. A missed timing path is a result, not a failure of the script.
"""

import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

FLOW = Path(__file__).resolve().parent
ROOT = FLOW.parent
REQUEST = FLOW / "request-synth-program.json"
BUILD = FLOW / "build"
RUN = BUILD / "program-top"
STA_DIR = BUILD / "program-sta"
CELLS = "gf180mcu_fd_sc_mcu9t5v0"

# The five corner pairs of DR-0001: cell library corner, SRAM view
CORNERS = {
    "ss_n40C_3v00": "ss_n40C_2v97",
    "ss_125C_3v00": "ss_125C_2v97",
    "tt_025C_3v30": "tt_025C_3v30",
    "ff_n40C_3v60": "ff_n40C_3v63",
    "ff_125C_3v60": "ff_125C_3v63",
}
CLK_NS = 66.7                  # the 15 MHz the logic must close at (row T1)
TPICLK_NS = 500.0              # row D10: 2 MHz
SHAPES = {"high200": 200.0, "high300": 300.0}   # TPICLK's high time; 200 ns is the least of either
PIN_SETUP, PIN_HOLD, PIN_REPLY = 50.0, 100.0, 200.0   # DS Table 17-9 and DR-0007 constraint 2
PIN_LOAD_PF = 0.2              # assumed: no pad cell is chosen
UNCERTAINTY = 0.5

# Every path between the two clocks has to match one of these, by (from, to) and the end
# point's register or pin name. They are the timing exceptions: set_clock_groups cuts
# them, and the reason each may be cut is written here.
CROSSINGS = [
    ("clk", "tpiclk", r"u_switch/ld_meta/D",
     "synchroniser of the handover: the first flop takes the other gate's level and has a "
     "whole period to resolve (constraint 4)"),
    ("clk", "tpiclk", r"u_switch/u_ld_gate/u_latch/RN",
     "forced close of TPICLK's gate by the system clock's count: asynchronous on purpose; "
     "its release is not timed (constraint 4)"),
    ("clk", "tpiclk", r"program_memory/.*",
     "the core's signals to the memory: the memory takes them on the system clock only. "
     "The port and the gates are exclusive in time (ld_open selects), so no TPICLK edge "
     "samples them"),
    ("clk", "tpiclk", r"u_tpi/tx_byte/D",
     "memory read data: the port takes it two TPICLK edges after its own read, when the "
     "memory's clock is TPICLK. A read the core launched is not taken"),
    ("clk", "tpiclk", r"pb_(out|oe)\[0\]",
     "port B's own value on PB0: the session selects the port's value instead, and the "
     "reply is timed from the port's flops"),
    ("tpiclk", "clk", r"u_switch/(sys_meta/(D|RN)|sys_arm/RN)",
     "synchroniser and clear of the handover (constraints 4 and 6)"),
    ("tpiclk", "clk", r"u_switch/u_sys_gate/u_latch/(RN|D)",
     "`turn` and the forced close reach the system clock's gate directly: not "
     "synchronised, and a latch left undecided is possible (constraint 4). Not a safe "
     "path by timing: a stated risk of the design"),
    ("tpiclk", "clk", r"u_switch/quiet/(D|RN)",
     "`session` falls on TPICLK when nvmen or busy held it last: it clears `quiet` "
     "(constraint 6). Recovery and removal are not timed: the clocks have no fixed phase"),
    ("tpiclk", "clk", r"program_memory/.*",
     "the port's signals to the memory: taken on TPICLK only; ld_open and `session` "
     "cut them from the core's cycles"),
    ("tpiclk", "clk", r"u_port_b/.*/(RN|D|SETN)",
     "`session`, `run_n` and the port's state at port B: `run_n` is released by quiet[2] "
     "on the system clock (constraint 5); pin_wake is an asynchronous set by design"),
    ("tpiclk", "clk", r"u_core/.*/D",
     "read data of the memory and of nvm_regs, `loaded` and `session` in run_n: the core "
     "is held while a session is on and released four system clocks after it "
     "(constraints 5 and 7)"),
]


PIN_EXCEPTION = (
    "flip-flops on rising edges of TPICLK to PB0: not a reply bit, which leaves the port's flops at a falling "
    "edge (DS p. 107). What a rising edge changes at the pin is the port taking or releasing it "
    "(`session`, port B's registers), which no figure of the pin times. Their delay is "
    "c2.drive_from_rising")


def sh(command, **kw):
    return subprocess.run(command, check=False, capture_output=True, text=True, **kw)


def fail(message):
    print(f"FAIL   {message}")
    sys.exit(1)


def pdk_root():
    root = os.environ.get("PDK_ROOT")
    base = Path(root) if root else Path.home() / ".ciel"
    return (base / "gf180mcuD").resolve()


def synthesize():
    shutil.rmtree(RUN, ignore_errors=True)  # klt refuses a directory with old output
    BUILD.mkdir(exist_ok=True)
    done = sh(["klt", "synthesize", str(REQUEST), "--format", "json"])
    if done.returncode != 0:
        fail(f"klt synthesize ended with status {done.returncode}: {done.stderr[-2000:]}")
    return json.loads(done.stdout)


# ---- the netlist: find each flip-flop by the RTL name of its output ----

def registers(netlist):
    """{'u_tpi/busy': [(instance path, cell)]}, one entry per bit, under the vector's name."""
    text = netlist.read_text()
    modules = {m.group(1).strip(): m.group(2) for m in
               re.finditer(r"^module (\\\S+ |[\w$]+)\s*\((.*?)^endmodule", text, re.M | re.S)}
    found = {}

    def walk(module, path):
        body = modules[module]
        for kind, inst, conns in re.findall(
                r"^  (\\\S+ |[\w$]+) +(\S+) \(\n(.*?)\);", body, re.M | re.S):
            kind = kind.strip()
            if kind in modules:
                walk(kind, f"{path}{inst}/")
            elif "__dff" in kind:     # the two latches keep their instance name
                q = re.search(r"\.Q\((.*?)\)", conns)
                if not q:
                    continue
                name = re.sub(r"\[\d+\]", "", q.group(1).strip().lstrip("\\")).strip()
                found.setdefault(path + name, []).append((path + inst, kind.split("__")[1]))

    walk("program_top", "")
    return found


class Design:
    def __init__(self, regs, run_n):
        self.run_n = run_n
        self.regs = regs
        self.names = {inst: name for name, bits in regs.items() for inst, _ in bits}

    def pins(self, names, pin):
        """Tcl for a pin of every bit of the named registers. pin: CLK, D, ASYNC."""
        out = []
        for name in names.split():
            if name not in self.regs:
                fail(f"no flip-flop drives {name} in the netlist")
            for inst, cell in self.regs[name]:
                out += [f"{inst}/{p}" for p in pins_of(cell, pin)]
        if not out:
            fail(f"no {pin} pin on {names}")
        return "[get_pins {" + " ".join(out) + "}]"

    def module(self, prefix, pin):
        """Tcl for a pin of every flip-flop under a module instance."""
        names = [n for n, bits in self.regs.items() if n.startswith(prefix)
                 and any(pins_of(c, pin) for _, c in bits)]
        return self.pins(" ".join(sorted(names)), pin)

    def edge(self, negative, pin="CLK"):
        """The CLK or D pins of every TPICLK flip-flop of one edge."""
        names = []
        for name, bits in sorted(self.regs.items()):
            on_tpiclk = name.startswith("u_tpi/") or name in (
                "u_switch/turn", "u_switch/late", "u_switch/ld_meta", "u_switch/ld_arm")
            if on_tpiclk:
                names += [f"{inst}/{'D' if pin == 'D' else pins_of(cell, 'CLK')[0]}"
                          for inst, cell in bits if cell.startswith("dffn") == negative]
        if not names:
            fail("no TPICLK flip-flop of one edge")
        return "[get_pins {" + " ".join(names) + "}]"

    def readable(self, pin):
        """instance/PIN as register/PIN, so a report does not move with cell numbers."""
        inst, _, leaf = pin.rpartition("/")
        return f"{self.names[inst]}/{leaf}" if inst in self.names else pin


def run_n_driver(netlist):
    """The output pin that drives run_n: a hierarchical pin is no start for -through."""
    body = re.search(r"^module sram_port\b(.*?)^endmodule", netlist.read_text(), re.M | re.S).group(1)
    found = re.findall(r"^  gf180\S+ (\S+) \((?:(?!\);).)*?\.(Z|ZN)\(run_n\)", body, re.M | re.S)
    if len(found) != 1:
        fail("run_n has no single driving cell in the netlist")
    return f"u_switch/{found[0][0]}/{found[0][1]}"


def pins_of(cell, pin):
    negative = cell.startswith("dffn")   # dffnq, dffnrnq, dffnsnq: clocked at the falling edge
    if pin == "CLK":
        return ["CLKN" if negative else "CLK"]
    if pin == "D":
        return ["D"]
    out = []                              # the asynchronous controls: dff[n][r][s]...q
    tail = cell.split("_")[0][3:].lstrip("n")
    if "rn" in tail:
        out.append("RN")
    if "sn" in tail:
        out.append("SETN")
    return out


# ---- the questions ----

def queries(d):
    """(id, path_delay, report_checks arguments, when) - `when` is 'cut' for a query made
    after the clocks are declared asynchronous and 'raw' for one made before."""
    q = []

    def add(ident, args, delay="max", when="cut", need=True):
        q.append((ident, delay, args, when, need))

    def both(ident, args, **kw):
        add(ident + ".max", args, "max", **kw)
        add(ident + ".min", args, "min", **kw)

    buses = {"A": 8, "WEN": 32, "D": 32}
    bus = {n: [f"program_memory/{n}[{i}]" for i in range(w)] for n, w in buses.items()}
    sram_in = "[get_pins {program_memory/CEN program_memory/GWEN " + " ".join(sum(bus.values(), [])) + "}]"
    ctl = "u_tpi/nvmen u_tpi/busy u_tpi/erase_tail"
    pins = "[get_ports {pb_out[0] pb_oe[0]}]"

    # constraint 2: the pin
    both("c2.pin_to_port", "-from [get_ports tpidata_in] -to [get_clocks tpiclk]")
    add("c2.reply", f"-from {d.pins('u_tpi/u_phy/data_oe u_tpi/u_phy/data_out', 'CLK')} -to {pins}")
    add("c2.drive_from_rising", f"-from {d.edge(False)} -to {pins} -unconstrained", when="raw")

    # constraint 8 and the half-cycle paths of the gates
    add("c8.tx_to_pin_flops",
        f"-from {d.pins('u_tpi/u_phy/tx_state u_tpi/u_phy/tx_shift', 'CLK')} "
        f"-to {d.pins('u_tpi/u_phy/data_out u_tpi/u_phy/data_oe u_tpi/u_phy/prev_bit', 'D')}")
    add("c8.data_oe_back",
        f"-from {d.pins('u_tpi/u_phy/data_oe', 'CLK')} "
        f"-to {d.pins('u_tpi/u_phy/collision u_tpi/u_phy/tx_state u_tpi/u_phy/tx_bit', 'D')}")
    both("c8.every_rise_to_fall", f"-from {d.edge(False)} -to {d.edge(True, "D")}")
    both("c8.every_fall_to_rise", f"-from {d.edge(True)} -to {d.edge(False, "D")}")
    add("c8.ld_arm_to_latch",
        f"-from {d.pins('u_switch/ld_arm', 'CLK')} -to [get_pins u_switch/u_ld_gate/u_latch/D]")
    add("c8.sys_arm_to_latch",
        f"-from {d.pins('u_switch/sys_arm', 'CLK')} -to [get_pins u_switch/u_sys_gate/u_latch/D]")
    both("c8.ld_latch_to_memory",
         f"-through [get_pins u_switch/u_ld_gate/u_latch/Q] -to {sram_in} -rise_to [get_clocks tpiclk]")

    # constraint 3 and the memory's inputs
    # (the pin does not reach the address, data or masks: the latch alone selects those)
    for name in ("CEN", "GWEN"):
        add(f"c3.reset_pin_to_{name}",
            f"-from [get_ports rst_pin_n] -to [get_pins program_memory/{name}] -unconstrained", when="raw")
    both("c3.session_end_to_memory", f"-from {d.pins(ctl, 'CLK')} -to [get_pins {{program_memory/CEN program_memory/GWEN}}] -rise_to [get_clocks tpiclk]")
    both("c3.port_to_memory", f"-from {d.module('u_tpi/', 'CLK')} -to {sram_in} -rise_to [get_clocks tpiclk]")

    # constraint 4: what drives the gates' clear, and what leaves the latches
    for gate, sources in (("sys", "u_switch/late"), ("ld", "u_switch/quiet")):
        rn = f"[get_pins u_switch/u_{gate}_gate/u_latch/RN]"
        add(f"c4.{gate}_force_from_flop", f"-from {d.pins(sources, 'CLK')} -to {rn}", when="raw")
        add(f"c4.{gate}_force_from_por", f"-from [get_ports por_n] -to {rn} -unconstrained", when="raw")

    # constraint 5: run_n
    through = f"-through [get_pins {d.run_n}]"
    quiet2 = f"-from {d.pins('u_switch/quiet', 'CLK')} {through}"
    add("c5.quiet_recovery", f"{quiet2} -to {d.module('u_port_b/', 'ASYNC')}")
    add("c5.quiet_removal", f"{quiet2} -to {d.module('u_port_b/', 'ASYNC')}", "min")
    both("c5.quiet_to_sync_reset", f"{quiet2} -to [get_clocks clk]")
    add("c5.session_pin", f"-from [get_ports rst_pin_n] {through} -unconstrained", when="raw")
    add("c5.session_flops", f"-from {d.pins(ctl, 'CLK')} {through} -to [get_clocks clk]", when="raw")
    add("c5.ld_loaded", f"-from {d.pins('u_tpi/loaded', 'CLK')} {through} -to [get_clocks clk]", when="raw")
    add("c5.por", f"-from [get_ports por_n] {through} -unconstrained", when="raw")

    # constraint 6: the asynchronous clears
    add("c6.session_pin_to_quiet", f"-from [get_ports rst_pin_n] -to {d.pins('u_switch/quiet', 'ASYNC')} -unconstrained", when="raw")
    add("c6.session_flops_to_quiet", f"-from {d.pins(ctl, 'CLK')} -to {d.pins('u_switch/quiet', 'ASYNC')}", when="raw")
    add("c6.turn_to_sys_flops", f"-from {d.pins('u_switch/turn', 'CLK')} -to {d.pins('u_switch/sys_meta u_switch/sys_arm', 'ASYNC')}", when="raw")
    both("c6.session_to_turn_late", f"-from {d.pins(ctl, 'CLK')} -to {d.pins('u_switch/turn u_switch/late', 'ASYNC')}")
    both("c6.turn_to_ld_flops", f"-from {d.pins('u_switch/turn', 'CLK')} -to {d.pins('u_switch/ld_meta u_switch/ld_arm', 'ASYNC')}")
    both("c6.session_to_port", f"-from {d.pins(ctl, 'CLK')} -to {d.module('u_tpi/', 'ASYNC')}", need=False)
    add("c6.session_pin_to_port", f"-from [get_ports rst_pin_n] -to {d.module('u_tpi/', 'ASYNC')} -unconstrained", when="raw")
    add("c6.por_to_handover", f"-from [get_ports por_n] -to {d.module('u_switch/', 'ASYNC')} -unconstrained", when="raw")

    # constraint 7: the quasi-static bytes
    add("c7.bytes_to_core", f"-from {d.module('u_tpi/u_regs/', 'CLK')} -to [get_clocks clk]", when="raw")

    # everything in each clock, so that nothing is hidden by the choice of paths above
    for clock in ("clk", "tpiclk"):
        # several paths, so that the worst one that does not end in a latch can be picked:
        # a latch that borrows time reads as slack 0
        both(f"all.{clock}", f"-path_group {clock} -group_path_count 20")
    both("all.asynchronous", "-path_group asynchronous")
    return q


def tcl(corner, high, d):
    pdk = pdk_root() / "libs.ref" / CELLS
    sram = ROOT / "build" / "sram"
    lines = [
        f"read_lef {pdk}/techlef/{CELLS}__nom.tlef",
        f"read_lef {pdk}/lef/{CELLS}.lef",
        f"read_lef {sram}/sram_256x32.lef",
        f"read_liberty {pdk}/lib/{CELLS}__{corner}.lib",
        f"read_liberty {sram}/lib/sram_256x32__{CORNERS[corner]}.lib",
        f"read_verilog {RUN}/program_top_synth.v",
        "link_design program_top",
        f"create_clock -name clk -period {CLK_NS} [get_ports clk]",
        f"create_clock -name tpiclk -period {TPICLK_NS} -waveform {{0 {high}}} [get_ports tpiclk]",
        "set_propagated_clock [all_clocks]",
        f"set_clock_uncertainty {UNCERTAINTY} [all_clocks]",
        # the pin changes after a rising edge and is stable PIN_SETUP before the next
        f"set_input_delay -clock tpiclk -max {TPICLK_NS - PIN_SETUP} [get_ports tpidata_in]",
        f"set_input_delay -clock tpiclk -min {PIN_HOLD} [get_ports tpidata_in]",
        # a reply launched at a falling edge is valid PIN_REPLY later
        f"set_output_delay -clock tpiclk -clock_fall -max {TPICLK_NS - PIN_REPLY} [get_ports {{pb_out[0] pb_oe[0]}}]",
        f"set_load {PIN_LOAD_PF} [get_ports {{pb_out[0] pb_oe[0]}}]",
        # the latches' own D to Q, for the time at which a gate's enable has settled
        'puts "@@ dq.sys"',
        "report_dcalc -max -from [get_pins u_switch/u_sys_gate/u_latch/D] -to [get_pins u_switch/u_sys_gate/u_latch/Q]",
        'puts "@@ dq.ld"',
        "report_dcalc -max -from [get_pins u_switch/u_ld_gate/u_latch/D] -to [get_pins u_switch/u_ld_gate/u_latch/Q]",
    ]
    for a, b in (("clk", "tpiclk"), ("tpiclk", "clk")):
        lines += [f'puts "@@ cross.{a}.{b}"',
                  f"report_checks -from [get_clocks {a}] -to [get_clocks {b}] -path_delay max "
                  "-endpoint_path_count 1 -group_path_count 100000 -format end"]
    asked = queries(d)
    for phase in ("raw", "cut"):
        if phase == "cut":
            lines.append("set_clock_groups -asynchronous -group {clk} -group {tpiclk}")
            # the second exception: PIN_EXCEPTION
            # (from the flops' clock pins: -rise_from the clock also drops pulse width checks)
            lines.append(f"set_false_path -from {d.edge(False)} -to [get_ports {{pb_out[0] pb_oe[0]}}]")
        for ident, delay, args, when, _ in asked:
            if when == phase:
                lines += [f'puts "@@ {ident}"',
                          f"report_checks {args} -path_delay {delay} -sort_by_slack -format json"]
    for name, args in (("pulse", "-min_pulse_width -format end -max_count 100000"),
                       ("violators", "-violators -max_delay -min_delay -recovery -removal -format end -max_count 100000"),
                       ("electrical", "-violators -max_slew -max_capacitance")):
        lines += [f'puts "@@ {name}"', f"report_check_types {args}"]
    lines += ['puts "@@ end"']
    return "\n".join(lines) + "\n", asked


def run_corner(corner, shape, high, d):
    script, asked = tcl(corner, high, d)
    STA_DIR.mkdir(parents=True, exist_ok=True)
    path = STA_DIR / f"{corner}.{shape}.tcl"
    path.write_text(script)
    done = sh(["openroad", "-no_init", "-exit", "-threads", "1", str(path)])
    path.with_suffix(".log").write_text(done.stdout + done.stderr)
    if done.returncode != 0 or "@@ end" not in done.stdout or re.search(r"^Error", done.stdout, re.M):
        fail(f"openroad failed, see {path.with_suffix('.log')}")
    parts = re.split(r"^@@ (\S+)\n", done.stdout, flags=re.M)
    blocks = dict(zip(parts[1::2], parts[2::2]))
    return blocks, asked


def number(x):
    return None if x is None else round(x, 3)


def one_path(block, d, ident, when, need):
    start = block.find('{"checks"')
    checks = json.JSONDecoder().raw_decode(block[start:])[0]["checks"] if start >= 0 else []
    if not checks:
        if need:
            fail(f"{ident} found no path: the query no longer matches the netlist")
        return None
    worst = checks[0]
    if ident.startswith("all."):
        worst = next((c for c in checks if not c["endpoint"].endswith("/u_latch/D")), None)
        if worst is None:
            fail(f"{ident}: every path asked for ends in a latch")
    # the data path alone: from the flip-flop's clock pin, the input port or the latch output.
    # A flip-flop's startpoint is its Q as well, so only the latch is told by its name.
    clock_path = worst.get("source_clock_path") or []
    launch = clock_path[-1] if clock_path and not worst["startpoint"].endswith("/u_latch/Q") else worst["source_path"][0]
    out = {"from": d.readable(worst["startpoint"]), "to": d.readable(worst["endpoint"]),
           "delay_ns": number((worst["source_path"][-1]["arrival"] - launch["arrival"]) * 1e9)}
    # a slack between clocks with no fixed phase means nothing
    if when == "cut" and "slack" in worst:
        out["slack_ns"] = number(worst["slack"] * 1e9)
    return out


def crossings(blocks, d):
    seen = {}
    for a, b in (("clk", "tpiclk"), ("tpiclk", "clk")):
        for line in blocks[f"cross.{a}.{b}"].splitlines():
            m = re.match(r"(\S+) \(.*(?:MET|VIOLATED)\)", line)
            if not m:
                continue
            end = d.readable(m.group(1))
            for i, (x, y, pattern, _) in enumerate(CROSSINGS):
                if (a, b) == (x, y) and re.fullmatch(pattern, end):
                    seen.setdefault(i, set()).add(end)
                    break
            else:
                fail(f"a path from {a} to {b} ends at {end}, which CROSSINGS does not explain")
    return seen


def library_pulses(corner):
    """The worst minimum pulse widths the library states for latrnq_1, ns."""
    text = (pdk_root() / "libs.ref" / CELLS / "lib" / f"{CELLS}__{corner}.lib").read_text()
    start = text.index(f"cell({CELLS}__latrnq_1)")
    cell = text[start:text.index(f"cell({CELLS}__latrnq_2)")]
    return {"E_high": float(re.search(r"min_pulse_width_high : ([\d.]+)", cell).group(1)),
            "RN_low": float(re.search(r"min_pulse_width_low : ([\d.]+)", cell).group(1))}


def measure(corner, shape, high, d):
    blocks, asked = run_corner(corner, shape, high, d)
    result = {"paths": {}}
    for ident, _, _, when, need in asked:
        result["paths"][ident] = one_path(blocks[ident], d, ident, when, need)

    pulses = {}
    for line in blocks["pulse"].splitlines():
        m = re.match(r"(\S+) \((high|low)\)\s+([\d.]+)\s+([\d.]+)\s+(-?[\d.]+)", line)
        if m:
            # a pin that both clocks reach has a row for each: keep the narrowest
            key, row = (m.group(1), m.group(2)), (float(m.group(3)), float(m.group(4)))
            if key not in pulses or row[1] - row[0] < pulses[key][1] - pulses[key][0]:
                pulses[key] = row
    lib = library_pulses(corner)
    result["pulse"] = {}
    for gate in ("sys", "ld"):
        required, actual = pulses[(f"u_switch/u_{gate}_gate/u_latch/E", "high")]
        result["pulse"][f"{gate}_latch_E_high"] = {
            "actual_ns": actual, "tool_required_ns": required, "library_worst_ns": lib["E_high"],
            "slack_ns": number(actual - lib["E_high"])}
        if any(pin.endswith(f"u_{gate}_gate/u_latch/RN") for pin, _ in pulses):
            fail("the tool now checks a pulse on RN: report it")
    result["RN_low_library_ns"] = lib["RN_low"]
    for level in ("high", "low"):
        required, actual = pulses[("program_memory/CLK", level)]
        result["pulse"][f"memory_CLK_{level}"] = {"actual_ns": actual, "view_required_ns": required}

    # a gate's enable has to have settled when its clock rises again
    result["enable_settled"] = {}
    for gate, ident, low in (("sys", "c8.sys_arm_to_latch", CLK_NS / 2),
                             ("ld", "c8.ld_arm_to_latch", TPICLK_NS - high)):
        dq = max(float(x) for x in re.findall(r"^Delay = ([\d.]+)", blocks[f"dq.{gate}"], re.M))
        total = result["paths"][ident]["delay_ns"] + dq
        result["enable_settled"][gate] = {
            "low_time_ns": number(low), "settled_after_ns": number(total),
            "slack_ns": number(low - UNCERTAINTY - total)}

    # every end point that misses, and by how much at worst: nothing is left to the choice above
    missed, check = {}, "?"
    for line in blocks["violators"].splitlines():
        header = re.match(r"(max|min)_delay/(setup|hold)", line)
        if header:
            check = header.group(2)
        m = re.match(r"(\S+) .*\s(-\d+\.\d+) \(VIOLATED\)", line)
        if m:
            key = f"{check} {d.readable(m.group(1))}"
            missed[key] = min(float(m.group(2)), missed.get(key, 0.0))
    result["missed"] = dict(sorted(missed.items()))
    result["electrical"] = sorted({d.readable(m) for m in
                                   re.findall(r"^(\S+/\S+)\s+[\d.]+\s+[\d.]+\s+-[\d.]+", blocks["electrical"], re.M)})
    ends = crossings(blocks, d)
    result["crossings"] = {CROSSINGS[i][2] + f" ({CROSSINGS[i][0]} to {CROSSINGS[i][1]})": len(v)
                           for i, v in sorted(ends.items())}
    return result


def summary(report):
    """Worst over corners and shapes of every path."""
    out = {}
    for key, run in report["runs"].items():
        for ident, path in run["paths"].items():
            if not path:
                out.setdefault(ident, None)
                continue
            field = "slack_ns" if "slack_ns" in path else "delay_ns"
            old = out.get(ident)
            worse = old is None or (path[field] < old[field] if field == "slack_ns" else path[field] > old[field])
            if worse:
                out[ident] = {**path, "at": key}
    return out


def versions():
    sta = sh(["openroad", "-version"]).stdout.strip()
    lock = json.loads((ROOT / "layout" / "macro-views.lock.json").read_text())
    files = sorted({*(FLOW / s for s in json.loads(REQUEST.read_text())["sources"]), REQUEST, Path(__file__)})
    return {
        "klt": sh(["klt", "--version"]).stdout.strip(),
        "openroad": sta,
        "yosys": sh(["yosys", "-V"]).stdout.strip(),
        "pdk": pdk_root().parent.name,
        "gf180_sram": lock["commit"],
        "sources_sha256": {str(f.resolve().relative_to(ROOT)): hashlib.sha256(f.read_bytes()).hexdigest()
                           for f in files},
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", type=Path, help="compare the run with this recorded report")
    options = parser.parse_args()
    if not (ROOT / "build" / "sram" / "lib").is_dir():
        fail("no SRAM views: run layout/fetch-sram-views.sh")
    synthesis = synthesize()
    if synthesis["structural"].get("inferred_latches", 0):
        fail("synthesis inferred a latch")
    netlist = RUN / "program_top_synth.v"
    d = Design(registers(netlist), run_n_driver(netlist))
    report = {
        "constraints": {"clk_ns": CLK_NS, "tpiclk_ns": TPICLK_NS, "tpiclk_high_ns": SHAPES,
                        "pin_setup_ns": PIN_SETUP, "pin_hold_ns": PIN_HOLD, "reply_valid_ns": PIN_REPLY,
                        "pin_load_pf": PIN_LOAD_PF, "uncertainty_ns": UNCERTAINTY},
        "versions": versions(),
        "cells": synthesis["instance_count"],
        "exceptions": [{"from": a, "to": b, "endpoints": p, "reason": r} for a, b, p, r in CROSSINGS]
        + [{"from": "tpiclk rising", "to": "PB0", "endpoints": "pb_out[0], pb_oe[0]", "reason": PIN_EXCEPTION}],
        "runs": {},
    }
    for corner in CORNERS:
        for shape, high in SHAPES.items():
            report["runs"][f"{corner}/{shape}"] = measure(corner, shape, high, d)
            print(f"timed  {corner} {shape}", flush=True)
    report["worst"] = summary(report)

    out = BUILD / "program-sta.json"
    out.write_text(json.dumps(report, indent=1) + "\n")
    print(f"\n{'path':32} {'slack':>9} {'delay':>9}  corner / shape")
    for ident, path in report["worst"].items():
        if path is None:
            print(f"{ident:32} {'-':>9} {'-':>9}  no path")
            continue
        slack = f"{path['slack_ns']:9.3f}" if "slack_ns" in path else f"{'-':>9}"
        print(f"{ident:32} {slack} {path['delay_ns']:9.3f}  {path['at']}")
    worst_of = lambda group: {k: min((run[group][k] for run in report["runs"].values()),
                                     key=lambda v: v["slack_ns"])
                              for k in next(iter(report["runs"].values()))[group] if "memory" not in k}
    for group in ("pulse", "enable_settled"):
        for name, v in worst_of(group).items():
            print(f"{group + '.' + name:32} {v['slack_ns']:9.3f}")
    misses = sorted({key for run in report["runs"].values() for key in run["missed"]})
    print(f"end points that miss at any corner: {len(misses)}")
    print(f"report {out.relative_to(ROOT)}")

    if options.check:
        recorded = json.loads(options.check.read_text())
        differ = [k for k in ("constraints", "cells", "exceptions", "runs") if recorded[k] != report[k]]
        if differ:
            print(f"status: drifted in {', '.join(differ)}")
            return 3
        print("status: match")
    return 0


if __name__ == "__main__":
    sys.exit(main())
