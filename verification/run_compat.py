#!/usr/bin/env python3
"""Run the compatibility programs on the reference and compare.

    python3 run_compat.py [--no-build] [--only NAME]...

Builds every program (make programs: avr-gcc -mmcu=attiny10), runs each on
the reference instruction-set simulator at the commit pinned in
scripts/setup-env.sh, and compares what the reference shows with what the
data sheet says. The exit status is 0 only when nothing failed.

    instructions   generated from programs/instructions/cases.py: every row of
                   the data sheet's instruction set summary, checked for
                   result, flags and cycle count. A difference the table lists
                   in KNOWN_DIFFERENCES is reported as KNOWN; one it does not
                   list fails the run, as does a listed one that no longer
                   reproduces.
    blink          an unmodified binary with the default start-up code. It
                   must run from the reset vector to exit and write the
                   expected byte sequence to DDRB and PORTB.
    constants      reads a const table through the data-space mapping of the
                   program memory at 0x4000; every byte loaded must equal the
                   byte at that flash address of the built program.
    interrupts     built only, reported NOT MODELLED: the reference simulates
                   neither interrupts nor I/O. Never a pass.
    pwm            built only, NOT MODELLED: the reference simulates no timer.

How the reference is observed (avrtest-tiny at the pinned commit, measured
on it): its instruction log prints, for each executed instruction, its
address and every value it reads and writes; its summary prints the
instruction count and a cycle total equal to the cycles executed plus the
cost of the next, unexecuted instruction. So the cost of the instruction at
trace position i is cycles(-m i) - cycles(-m i-1), which assumes nothing
about any other instruction. A run without an instruction limit can spin
forever on a runaway program, so every run carries one.
"""

import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from shutil import which

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
BUILD = HERE / "build"
REFERENCE = Path(os.environ.get("COMPAT_REFERENCE", ROOT / "build" / "avrtest"))
AVR_NM = os.environ.get("AVR_NM", "avr-nm")
AVR_OBJCOPY = os.environ.get("AVR_OBJCOPY", "avr-objcopy")
FLASH_BYTES = 1024
NORMAL_EXIT = "infinite loop detected (normal exit)"
RUN_LIMIT = 200000
BLINK_DDRB, BLINK_PORTB = 0x01, 0x02
BLINK_WRITES = [(BLINK_DDRB, 0x01)] + [(BLINK_PORTB, 0x01), (BLINK_PORTB, 0x00)] * 3
CONSTANTS_BYTES = 8
FLASH_MAPPING = 0x4000
SRAM_BASE = 0x40
RAM_TAG = 0x800000
SUMMARY_KEY = re.compile(
    r"^(exit status|reason|exit address|total cycles|total instr\.):"
)
TRACE_LINE = re.compile(r"^([0-9a-f]{4,}): (\S.*)$")
EFFECT = re.compile(r"\((R\d+|[0-9a-f]{2,4}|###|SREG|SPL|SPH)\)(<-|->)([^ ]+)")
DATA_ADDRESS = re.compile(r"^[0-9a-f]{2,4}$")
PROGRAMS = ("instructions", "blink", "constants", "interrupts", "pwm")
NOT_MODELLED = {
    "interrupts": "the reference simulates neither interrupts nor I/O",
    "pwm": "the reference simulates no timer",
}


class CompatError(Exception):
    pass


def hx(value):
    return "nothing" if value is None else f"0x{value:02X}"


def shown(aspect, value):
    return str(value) if aspect == "cycles" else hx(value)


def run_tool(argv, what):
    proc = subprocess.run(argv, capture_output=True, text=True, check=False)
    if proc.returncode:
        tail = proc.stdout[-2000:] + proc.stderr[-2000:]
        raise CompatError(f"{what} failed ({proc.returncode}):\n{tail}")
    return proc.stdout


def need(tool):
    if not which(tool):
        raise CompatError(f"{tool} is not on PATH: see scripts/setup-env.sh --check")


class Reference:
    def __init__(self, directory):
        self.tiny = directory / "avrtest-tiny"
        self.log = directory / "avrtest-tiny_log"
        for path in (self.tiny, self.log):
            if not os.access(path, os.X_OK):
                raise CompatError(
                    f"{path} is missing or not executable: run scripts/fetch-reference.sh"
                )

    def run(self, elf, limit, trace=False):
        out = run_tool(
            [
                str(self.log if trace else self.tiny),
                "-s",
                str(FLASH_BYTES),
                "-m",
                str(limit),
                str(elf),
            ],
            f"the reference on {elf.name}",
        )
        summary, trace_lines = {}, []
        for line in out.splitlines():
            key = SUMMARY_KEY.match(line.lstrip())
            if key:
                summary[key.group(1)] = line.split(":", 1)[1].strip()
            elif trace and TRACE_LINE.match(line):
                trace_lines.append(line)
        if "total instr." not in summary:
            raise CompatError(
                f"the reference printed no summary for {elf.name}:\n{out[-2000:]}"
            )
        if (
            summary.get("exit status") == "EXIT"
            and summary.get("reason") == NORMAL_EXIT
        ):
            status = 0
        elif summary.get("exit status") == "TIMEOUT":
            status = 10
        else:
            status = 12
        return {
            "status": status,
            "reason": summary.get("reason"),
            "instr": int(summary["total instr."]),
            "cycles": int(summary["total cycles"]),
            "trace": trace_lines,
        }

    def cost(self, elf, position):
        if position < 1:
            raise CompatError(f"nothing runs before trace position {position}")
        return self.run(elf, position)["cycles"] - self.run(elf, position - 1)["cycles"]


def trace_addresses(trace):
    return [int(TRACE_LINE.match(line).group(1), 16) for line in trace]


def effects(line):
    return EFFECT.findall(TRACE_LINE.match(line).group(2))


class Replay:
    """Data memory and registers of a run, rebuilt from its trace in execution order."""

    def __init__(self, trace):
        self.lines = trace
        self.addresses = trace_addresses(trace)
        self.position = 0
        self.mem = {}
        self.written = {}
        self.regs = {}

    def advance(self, position):
        """Apply every instruction up to and including trace position `position`."""
        if position < self.position - 1:
            raise CompatError("the trace is replayed forward only")
        while self.position <= position:
            for who, direction, value in effects(self.lines[self.position]):
                if direction == "<-" and who.startswith("R"):
                    self.regs[int(who[1:])] = int(value, 16)
                elif direction == "<-" and DATA_ADDRESS.match(who):
                    self.mem[int(who, 16)] = int(value, 16)
                    self.written[int(who, 16)] = self.position
            self.position += 1

    def stored(self, address, begin):
        """The byte at `address`, or None if nothing wrote it from position `begin` on."""
        return self.mem[address] if self.written.get(address, -1) >= begin else None


def symbols(elf):
    out = {}
    for line in run_tool([AVR_NM, str(elf)], AVR_NM).splitlines():
        hit = re.match(r"^([0-9a-f]{8}) (\S) (\S+)$", line)
        if hit and hit.group(2) != "U":
            out[hit.group(3)] = int(hit.group(1), 16)
    return out


def flash_image(elf):
    proc = subprocess.run(
        [AVR_OBJCOPY, "-O", "binary", str(elf), "/dev/stdout"],
        capture_output=True,
        check=False,
    )
    if proc.returncode:
        raise CompatError(
            "{} failed on {}:\n{}".format(
                AVR_OBJCOPY, elf, proc.stderr.decode(errors="replace").strip()
            )
        )
    return proc.stdout


def build():
    proc = subprocess.run(
        ["make", "-s", "-C", str(HERE), "programs", f"PYTHON_BIN={sys.executable}"],
        capture_output=True,
        text=True,
        check=False,
    )
    sys.stdout.write(proc.stdout)
    if proc.returncode:
        raise CompatError(f"building the programs failed:\n{proc.stderr}")


def chunk_names():
    return run_tool(
        [sys.executable, str(HERE / "programs" / "instructions" / "gen.py"), "--list"],
        "gen.py --list",
    ).split()


class Report:
    def __init__(self):
        self.checks = 0
        self.passed = 0
        self.known = 0
        self.not_modelled = 0
        self.failures = []
        self.verbose = False

    def fail(self, program, name, text):
        self.failures.append(f"{program} {name}: {text}")
        print(f"FAIL   {program} {name}: {text}")

    def ok(self, text):
        print("PASS   " + text)


def judge(case, differences):
    """Sort a case's differences into known and new ones; return (lines, failed)."""
    listed = case["known"]
    lines, failed = [], False
    for aspect, expected, observed in differences:
        entry = listed.get(aspect)
        if entry is not None and observed == entry["reference"]:
            lines.append(
                f"KNOWN {case['chunk']} {case['name']}: {aspect} is {shown(aspect, observed)}, "
                f"the data sheet says {shown(aspect, expected)} (p.{case['page']}): {entry['why']}"
            )
        else:
            failed = True
            lines.append(
                f"FAIL   {case['chunk']} {case['name']}: {aspect} is {shown(aspect, observed)}, "
                f"the data sheet says {shown(aspect, expected)} (p.{case['page']})"
            )
    for aspect, entry in listed.items():
        if not any(aspect == d[0] for d in differences):
            failed = True
            lines.append(
                "FAIL   {} {}: the listed difference in {} did not reproduce (the reference agrees with the data sheet)".format(
                    case["chunk"], case["name"], aspect
                )
            )
    return lines, failed


def check_case(case, addresses, names, replay, reference):
    test, verify = names["t_" + case["name"]], names["v_" + case["name"]]
    positions = [p for p, a in enumerate(addresses) if a == test]
    if len(positions) != 1:
        raise CompatError(f"{case['test']} ran {len(positions)} times")
    position = positions[0]
    start = names["c_" + case["name"]]
    if position < 1 or not start <= addresses[position - 1] < test:
        raise CompatError(
            "{}: the instruction before it is not this case's setup".format(
                case["test"]
            )
        )
    if case["next"] and addresses[position + 1] != names[case["next"]]:
        raise CompatError(
            "{}: control went to 0x{:04X}, not to {} at 0x{:04X}".format(
                case["test"], addresses[position + 1], case["next"], names[case["next"]]
            )
        )
    saved = [p for p in range(position + 1, len(addresses)) if addresses[p] == verify]
    if not saved or any(
        not test < a < verify for a in addresses[position + 1 : saved[0]]
    ):
        raise CompatError(
            "{}: its results were not saved after it".format(case["test"])
        )
    first = saved[0]
    if addresses[first : first + case["n_save"]] != [
        verify + 2 * k for k in range(case["n_save"])
    ]:
        raise CompatError(
            f"{case['test']}: the {case['n_save']} save instructions are not contiguous"
        )
    differences = []
    # Many cases expect the same byte at the same address, so a byte counts only
    # if this case wrote it: the instruction under test itself, or, for a
    # control-flow case (SBIC and SBIS write nothing), the case's own setup.
    begin = addresses.index(start) if case["next"] else position
    replay.advance(position)
    for address, value in ((int(a), v) for a, v in case["mem"].items()):
        observed = replay.stored(address, begin)
        if observed != value:
            differences.append((f"data {hx(address)}", value, observed))
    replay.advance(first + case["n_save"] - 1)
    observed = replay.stored(0x40, first)
    if observed != case["sreg"]:
        differences.append(("SREG", case["sreg"], observed))
    for slot, value in ((int(a), v) for a, v in case["regs"].items()):
        observed = replay.stored(slot, first)
        if observed != value:
            differences.append((f"the register saved at {hx(slot)}", value, observed))
    cycles = reference.cost(BUILD / (case["chunk"] + ".elf"), position)
    if cycles != case["cycles"]:
        differences.append(("cycles", case["cycles"], cycles))
    return differences, cycles


def check_instructions(reference, report):
    for chunk in chunk_names():
        elf = BUILD / (chunk + ".elf")
        manifest = json.loads((BUILD / (chunk + ".json")).read_text())
        names = symbols(elf)
        if names.get("flash_k") != manifest["flash_const_addr"] - FLASH_MAPPING:
            raise CompatError(
                "{}: flash_k is at 0x{:X}, the table puts it at 0x{:X}".format(
                    chunk,
                    names.get("flash_k", -1),
                    manifest["flash_const_addr"] - FLASH_MAPPING,
                )
            )
        if names.get("done") != manifest["code_bytes"] - 2:
            raise CompatError(
                "{}: the code ends at 0x{:X}, not at 0x{:X}: an instruction is not one word".format(
                    chunk, names.get("done", -1), manifest["code_bytes"] - 2
                )
            )
        if len(flash_image(elf)) != manifest["flash_const_addr"] - FLASH_MAPPING + len(
            manifest["flash_const"]
        ):
            raise CompatError(
                f"{chunk}: the program image is not 1 KiB with its constants at the end"
            )
        run = reference.run(elf, manifest["executed"] + 8, trace=True)
        if run["status"] != 0:
            raise CompatError(
                f"{chunk}: the reference stopped with status {run['status']} "
                f"({run['reason']}) after {run['instr']} instructions"
            )
        if trace_addresses(run["trace"])[-1:] != [names["done"]]:
            raise CompatError(
                "{}: the run did not end on the stop loop at 0x{:04X}".format(
                    chunk, names["done"]
                )
            )
        del run["trace"][-1]
        if run["instr"] != len(run["trace"]) or run["instr"] != manifest["executed"]:
            raise CompatError(
                f"{chunk}: {run['instr']} instructions ran, the table says "
                f"{manifest['executed']}"
            )
        addresses = trace_addresses(run["trace"])
        replay = Replay(run["trace"])
        for case in manifest["cases"]:
            case["chunk"] = chunk
            report.checks += 1
            differences, cycles = check_case(case, addresses, names, replay, reference)
            lines, failed = judge(case, differences)
            for line in lines:
                print(line)
            if failed:
                report.failures.extend(x for x in lines if x.startswith("FAIL"))
            elif differences:
                report.known += 1
            else:
                report.passed += 1
                if report.verbose:
                    plural = "" if cycles == 1 else "s"
                    report.ok(
                        f"{chunk} {case['name']}: {case['mnemonic']}, {cycles} cycle"
                        f"{plural}, SREG {hx(case['sreg'])}"
                    )
        listed = sum(1 for c in manifest["cases"] if c["known"])
        report.ok(
            f"{chunk}: {len(manifest['cases'])} cases "
            f"({len(manifest['cases']) - listed} agree with the data sheet, "
            f"{listed} known difference{'' if listed == 1 else 's'})"
        )


def io_writes(trace, watched):
    writes = []
    for line in trace:
        for who, direction, value in effects(line):
            if (
                direction == "<-"
                and DATA_ADDRESS.match(who)
                and int(who, 16) in watched
            ):
                writes.append((int(who, 16), int(value, 16)))
    return writes


def check_blink(reference, report):
    report.checks += 1
    run = reference.run(BUILD / "blink.elf", RUN_LIMIT, trace=True)
    if run["status"] != 0:
        report.fail(
            "blink",
            "run",
            f"the reference stopped with status {run['status']} "
            f"({run['reason']}) after {run['instr']} instructions",
        )
        return
    writes = io_writes(run["trace"], (BLINK_DDRB, BLINK_PORTB))
    shown = " ".join(f"{hx(a)}<-{hx(v)}" for a, v in writes)
    if writes != BLINK_WRITES:
        report.fail(
            "blink",
            "io",
            "DDRB and PORTB saw {}, expected {}".format(
                shown, " ".join(f"{hx(a)}<-{hx(v)}" for a, v in BLINK_WRITES)
            ),
        )
        return
    report.passed += 1
    report.ok(
        f"blink: normal exit after {run['instr']} instructions; "
        f"DDRB and PORTB saw {shown}"
    )


def check_constants(reference, report):
    report.checks += 1
    elf = BUILD / "constants.elf"
    names = symbols(elf)
    table, copy = names.get("table"), names.get("copy")
    if copy is not None and copy & RAM_TAG:
        copy -= RAM_TAG
    if table is None or not FLASH_MAPPING <= table < FLASH_MAPPING + FLASH_BYTES:
        report.fail(
            "constants",
            "table",
            f"the table is linked at {hx(table)}, not in the 0x4000 mapping",
        )
        return
    if copy is None or not SRAM_BASE <= copy <= SRAM_BASE + 32 - CONSTANTS_BYTES:
        report.fail(
            "constants",
            "copy",
            f"the copy buffer is at {hx(copy)}, not in SRAM (0x40-0x5F)",
        )
        return
    image = flash_image(elf)[
        table - FLASH_MAPPING : table - FLASH_MAPPING + CONSTANTS_BYTES
    ]
    run = reference.run(elf, RUN_LIMIT, trace=True)
    if run["status"] != 0:
        report.fail(
            "constants",
            "run",
            f"the reference stopped with status {run['status']} "
            f"({run['reason']}) after {run['instr']} instructions",
        )
        return
    loaded, stored = {}, {}
    for line in run["trace"]:
        for who, direction, value in effects(line):
            if not DATA_ADDRESS.match(who):
                continue
            address, byte = int(who, 16), int(value, 16)
            if direction == "->" and table <= address < table + CONSTANTS_BYTES:
                loaded[address - table] = byte
            elif direction == "<-" and copy <= address < copy + CONSTANTS_BYTES:
                stored[address - copy] = byte
    expected = dict(enumerate(image))
    shown = " ".join(hx(expected[k]) for k in range(CONSTANTS_BYTES))
    if loaded != expected:
        report.fail(
            "constants",
            "loads",
            "the loads through 0x4000 gave {}, the flash image holds {}".format(
                " ".join(hx(loaded.get(k)) for k in range(CONSTANTS_BYTES)), shown
            ),
        )
        return
    if stored != expected:
        report.fail(
            "constants",
            "copy",
            "the copy in SRAM holds {}, the flash image holds {}".format(
                " ".join(hx(stored.get(k)) for k in range(CONSTANTS_BYTES)), shown
            ),
        )
        return
    report.passed += 1
    report.ok(
        f"constants: {CONSTANTS_BYTES} bytes loaded from {hx(table)} up equal the flash "
        f"image ({shown}) and were copied to SRAM"
    )


def check_built(report, name):
    report.checks += 1
    if not (BUILD / (name + ".elf")).is_file():
        report.fail(name, "build", f"build/{name}.elf is missing")
        return
    report.not_modelled += 1
    print(
        f"NOT MODELLED   {name}: built with avr-gcc -mmcu=attiny10; {NOT_MODELLED[name]} (not a pass)"
    )


def main():
    ap = argparse.ArgumentParser(
        description="run the compatibility programs on the reference"
    )
    ap.add_argument(
        "--no-build", action="store_true", help="use the programs already in build/"
    )
    ap.add_argument(
        "--only",
        action="append",
        choices=PROGRAMS,
        default=[],
        help="run just this program (repeatable)",
    )
    ap.add_argument(
        "-v",
        "--verbose",
        action="store_true",
        help="print every agreeing instruction case",
    )
    args = ap.parse_args()
    report = Report()
    report.verbose = args.verbose
    wanted = args.only or list(PROGRAMS)
    try:
        need(AVR_NM)
        need(AVR_OBJCOPY)
        reference = Reference(REFERENCE)
        if not args.no_build:
            build()
        if "instructions" in wanted:
            check_instructions(reference, report)
        if "blink" in wanted:
            check_blink(reference, report)
        if "constants" in wanted:
            check_constants(reference, report)
        for name in ("interrupts", "pwm"):
            if name in wanted:
                check_built(report, name)
    except CompatError as exc:
        report.failures.append(str(exc))
        print(f"FAIL   {exc}", file=sys.stderr)
    print(
        f"compat: {report.checks} checks: {report.passed} passed, {report.known} known "
        f"differences, {report.not_modelled} not modelled, {len(report.failures)} failed"
    )
    return 1 if report.failures else 0


if __name__ == "__main__":
    sys.exit(main())
