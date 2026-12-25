"""Pre-layout static timing of the ADC's clock gate and of the sequencer behind it (DR-0008).

    python3 flow/sta_adc.py                                   # synthesize, time, print
    python3 flow/sta_adc.py --out verification/records/NAME.json

It maps adc_top.v (adc_ctrl.v and sar_ctrl.v) with `klt synthesize`
(request-synth-adc.json) and times the netlist with OpenSTA inside `openroad` at the five
corners of DR-0001. The clock is propagated, so the delay of the gate is in the clock of
the sequencer's flip-flops: an ideal clock would leave it out, and with it the hold
condition from clkI/O to sar_clk.

It also times the comparator's half of the cycle: how long after the falling edge cmp_clk
rises (cmp_clk_rise, the largest delay through the latched enable), and the path from the
decision (dout) to the sequencer's flip-flops. The second is taken with dout changing at the
falling edge, so what is left for the comparator itself is its slack less cmp_clk_rise
(comparator_time). No load is on cmp_clk.

The figures are pre-layout: no wire load, no clock tree, no fanout buffers. The exit status
is not 0 if a tool fails or a query finds no path. A missed timing path is a result.
"""

import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

from sta_program import CELLS, CORNERS, pdk_root

FLOW = Path(__file__).resolve().parent
ROOT = FLOW.parent
REQUEST = FLOW / "request-synth-adc.json"
RUN = FLOW / "build" / "adc_top"
CLK_NS = 66.7                  # the 15 MHz the logic must close at (row T1)
UNCERTAINTY = 0.5

SAR_D = "[get_pins u_sar/*/D]"
SAR_CLK = "[get_pins u_sar/*/CLK]"
ADC_CLK = "[get_pins u_adc/*/CLK]"
QUERIES = {
    # into the sequencer's flip-flops (launched on clk, captured on sar_clk)
    "clk_to_sar": f"-from {ADC_CLK} -to {SAR_D}",
    # inside the sequencer (sar_clk to sar_clk)
    "sar_to_sar": f"-from {SAR_CLK} -to {SAR_D}",
    # the result back into adc_ctrl.v (launched on sar_clk, captured on clk)
    "sar_to_clk": f"-from {SAR_CLK} -to [get_pins u_adc/*/D]",
    # the gate's flip-flop, at the falling edge
    "into_gate": "-to [get_pins u_adc/u_sar_gate/*/D]",
    # the latched enable at the AND gate itself
    "gate_check": "-path_group {{gated clock}}",
    # the comparator's decision into the sequencer, dout taken to change at the falling edge
    "dout_to_sar": f"-from [get_ports dout] -to {SAR_D}",
}
# from the falling edge through the latched enable to the comparator's strobe
CMP_RISE = ("-through [get_pins u_adc/u_sar_gate/*/Q] -rise_to [get_ports cmpclk] "
            "-unconstrained -path_delay max")


def fail(message):
    print(f"FAIL   {message}")
    sys.exit(1)


def run(command, **kw):
    done = subprocess.run(command, check=False, capture_output=True, text=True, **kw)
    if done.returncode != 0:
        fail(f"{command[0]} ended with status {done.returncode}: {(done.stderr or done.stdout)[-2000:]}")
    return done.stdout


def time_corner(corner):
    pdk = pdk_root() / "libs.ref" / CELLS
    lines = [
        f"read_lef {pdk}/techlef/{CELLS}__nom.tlef",
        f"read_lef {pdk}/lef/{CELLS}.lef",
        f"read_liberty {pdk}/lib/{CELLS}__{corner}.lib",
        f"read_verilog {RUN}/adc_top_synth.v",
        "link_design adc_top",
        f"create_clock -name clk -period {CLK_NS} [get_ports clk]",
        "set_propagated_clock [all_clocks]",
        f"set_clock_uncertainty {UNCERTAINTY} [all_clocks]",
        "set_input_delay 0 -clock clk -clock_fall [get_ports dout]",
    ]
    for name, args in QUERIES.items():
        for delay in ("max", "min"):
            lines += [f'puts "@@ {name}.{delay}"',
                      f"report_checks {args} -path_delay {delay} -format full_clock_expanded -digits 3"]
    lines += ['puts "@@ cmp_clk_rise.max"', f"report_checks {CMP_RISE} -digits 3"]
    tcl = RUN / f"sta-{corner}.tcl"
    tcl.write_text("\n".join(lines) + "\n")
    out = run(["openroad", "-no_splash", "-exit", str(tcl)])
    (RUN / f"sta-{corner}.log").write_text(out)
    if re.search(r"^(Error\b.*|.*\[WARNING STA-.*(not found|unknown))", out, re.M):
        fail(f"a query named nothing, see {RUN}/sta-{corner}.log")
    found = {}
    parts = re.split(r"^@@ (\S+)\n", out, flags=re.M)
    for ident, text in zip(parts[1::2], parts[2::2]):
        if ident == "cmp_clk_rise.max":
            # no constraint, so no slack: the arrival counts from the start of the cycle
            arrivals = [float(a) for a in re.findall(r"([\d.]+)\s+data arrival time", text)]
            if not arrivals:
                fail(f"no path for {ident} at {corner}")
            found["cmp_clk_rise"] = round(max(arrivals) - CLK_NS / 2, 3)
            continue
        # one report per path group: take the least slack of them
        slacks = [float(s) for s in re.findall(r"(-?[\d.]+)\s+slack \(", text)]
        if not slacks:
            fail(f"no path for {ident} at {corner}")
        found[ident] = min(slacks)
        if ident == "clk_to_sar.min":
            # the gate's delay in the sar_clk of the worst hold path
            delay = re.search(r"([\d.]+)\s+\^ u_adc/u_sar_gate/\S+/Z ", text)
            if not delay:
                fail(f"the gate is not in the capture clock of {ident} at {corner}")
            found["sar_clk_insertion"] = float(delay.group(1))
    found["comparator_time"] = round(found["dout_to_sar.max"] - found["cmp_clk_rise"], 3)
    return found


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", type=Path, help="write the report and the timed netlist beside it")
    args = parser.parse_args()
    shutil.rmtree(RUN, ignore_errors=True)  # klt refuses a directory with old output
    run(["klt", "synthesize", str(REQUEST), "--format", "json"])
    netlist = RUN / "adc_top_synth.v"
    sources = ["flow/adc_top.v", "rtl/adc_ctrl.v", "rtl/clk_gate.v", "rtl/sar_ctrl.v"]
    report = {
        "clock_period_ns": CLK_NS,
        "clock_uncertainty_ns": UNCERTAINTY,
        "propagated_clock": True,
        "klt": run(["klt", "--version"]).strip(),
        "openroad": run(["openroad", "-version"]).strip(),
        "pdk": str(pdk_root().parent.name),
        "netlist_sha256": hashlib.sha256(netlist.read_bytes()).hexdigest(),
        "sources_sha256": {s: hashlib.sha256((ROOT / s).read_bytes()).hexdigest() for s in sources},
        "slack_ns": {corner: time_corner(corner) for corner in CORNERS},
    }
    text = json.dumps(report, indent=2) + "\n"
    print(text)
    if args.out:
        args.out.write_text(text)
        shutil.copyfile(netlist, args.out.with_suffix(".v"))


if __name__ == "__main__":
    main()
