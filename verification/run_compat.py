#!/usr/bin/env python3
"""Run the compatibility programs on the reference or on the core, and compare.

    python3 run_compat.py [--core] [--no-build] [--only NAME]...

Builds every program (make programs: avr-gcc -mmcu=attiny10), runs each on
the reference instruction-set simulator at the commit pinned in
scripts/setup-env.sh, and compares what the reference shows with what the
data sheet says. With --core it runs the same programs on the RTL in rtl/
instead (make core_programs: cocotb and Icarus Verilog), and compares them in
the same way. The exit status is 0 only when nothing failed.

    instructions   generated from programs/instructions/cases.py: every row of
                   the data sheet's instruction set summary, checked for
                   result, flags and cycle count. A difference the table lists
                   in KNOWN_DIFFERENCES is reported as KNOWN; one it does not
                   list fails the run, as does a listed one that no longer
                   reproduces. For the core the table is OPEN_DIFFERENCES, and
                   such a difference is reported as OPEN.
    blink          an unmodified binary with the default start-up code. It
                   must run from the reset vector to exit and write the
                   expected byte sequence to DDRB and PORTB.
    constants      reads a const table through the data-space mapping of the
                   program memory at 0x4000; every byte loaded must equal the
                   byte at that flash address of the built program.
    interrupts     on the reference, built only and reported NOT MODELLED: it
                   simulates neither interrupts nor I/O. Never a pass. On the
                   core, the testbench puts falling edges on PB2, and the INT0
                   logic of rtl/ makes each one a request.
    pwm            on the reference, built only, NOT MODELLED: it simulates no
                   timer. On the core, the program leaves the timer running in
                   8-bit fast PWM on OC0A, which is PB0: the pin has to show a
                   period of 256 clocks, 129 high and 127 low.

How the reference is observed (avrtest-tiny at the pinned commit, measured
on it): its instruction log prints, for each executed instruction, its
address and every value it reads and writes; its summary prints the
instruction count and a cycle total equal to the cycles executed plus the
cost of the next, unexecuted instruction. So the cost of the instruction at
trace position i is cycles(-m i) - cycles(-m i-1), which assumes nothing
about any other instruction. A run without an instruction limit can spin
forever on a runaway program, so every run carries one.

How the core is observed: tests/core_programs/test_programs.py.
"""

import argparse
import json
import os
import re
import subprocess
import sys
from itertools import groupby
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
# I/O registers, as in programs/regs.h
DDRB, PORTB, EIMSK, EICRA = 0x01, 0x02, 0x13, 0x15
OCR0AL, OCR0AH, TCCR0B, TCCR0A = 0x26, 0x27, 0x2D, 0x2E
TIMER_REGISTERS = range(0x22, 0x30)  # ICR0L to GTCCR (DS p. 157)
IO_REGISTERS = range(0x00, 0x3D)
BLINK_WRITES = [(DDRB, 0x01)] + [(PORTB, 0x01), (PORTB, 0x00)] * 3
INT0_WRITES = [(DDRB, 0x01), (EICRA, 0x02), (EIMSK, 0x01)]
PWM_WRITES = [(DDRB, 0x01), (TCCR0A, 0x81), (OCR0AH, 0x00), (OCR0AL, 0x80), (TCCR0B, 0x09)]
# pwm.c: 8-bit fast PWM with no prescaling, so TOP is 0xFF, and OCR0A = 0x80. A period is
# TOP + 1 clocks. Non-inverted, OC0A is set at BOTTOM and cleared at the match: high for
# OCR0A + 1 clocks (DS pp. 72-74).
PWM_PERIOD, PWM_HIGH = 256, 129
PWM_LOW = PWM_PERIOD - PWM_HIGH
PWM_PERIODS = 3  # that the record of the pin has to show in full
INT0_VECTOR = 1  # p.45
ENTRY_CYCLES = 4  # p.21
RJMP_CYCLES = 2  # p.159, the jump at the vector
RETI_CYCLES = 4  # p.21
# Clocks before each falling edge that the testbench puts on PB2 for INT0. The main loop
# takes 3, so these are out of step with it.
INT0_GAPS = range(60, 66)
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
    name = "reference"
    differences = "known"  # the key of its listed differences in a case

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


class Core:
    """rtl/ on Icarus Verilog, through the records of tests/core_programs/test_programs.py."""

    name = "core"
    differences = "open"

    def __init__(self):
        self.records = {}

    def simulate(self):
        """Run every program in build/ and leave a record of each.

        The instruction chunks run on tests/core/tb_core.v and the C programs on
        tests/ports/tb_mcu.v, which has the port logic and the timer; see the Makefile.
        """
        for old in BUILD.glob("*.core.json"):
            old.unlink()
        run_tool(
            ["make", "-C", str(HERE), "core_programs", "mcu_programs"],
            "running the programs on the core",
        )

    def record(self, elf):
        if elf not in self.records:
            path = elf.with_suffix(".core.json")
            if not path.is_file():
                raise CompatError(f"{path.name} is missing: {elf.name} did not run on the core")
            self.records[elf] = json.loads(path.read_text())
        return self.records[elf]

    def run(self, elf, limit=None, trace=True):
        """As Reference.run(). The records have a limit of their own."""
        record = self.record(elf)
        stopped = record["stopped"]
        return {
            "status": 0 if stopped else 10,
            "reason": NORMAL_EXIT if stopped else "no jump to itself",
            "instr": len(record["trace"]) - stopped,
            "trace": list(record["trace"]),
        }

    def cost(self, elf, position):
        return self.record(elf)["clocks"][position]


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
        self.listed = 0
        self.incomplete = 0
        self.failures = []
        self.verbose = False

    def fail(self, program, name, text):
        self.failures.append(f"{program} {name}: {text}")
        print(f"FAIL   {program} {name}: {text}")

    def ok(self, text):
        print("PASS   " + text)


def judge(case, differences, simulator=Reference):
    """Sort a case's differences into listed and new ones; return (lines, failed)."""
    listed = case[simulator.differences]
    tag = simulator.differences.upper()
    lines, failed = [], False
    for aspect, expected, observed in differences:
        entry = listed.get(aspect)
        if entry is not None and observed == entry[simulator.name]:
            lines.append(
                f"{tag:<6} {case['chunk']} {case['name']}: {aspect} is {shown(aspect, observed)}, "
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
                f"FAIL   {case['chunk']} {case['name']}: the listed difference in {aspect} "
                f"did not reproduce (the {simulator.name} agrees with the data sheet)"
            )
    return lines, failed


def check_case(case, addresses, names, replay, simulator):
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
    cycles = simulator.cost(BUILD / (case["chunk"] + ".elf"), position)
    if cycles != case["cycles"]:
        differences.append(("cycles", case["cycles"], cycles))
    return differences, cycles


def read_manifest(chunk):
    return json.loads((BUILD / (chunk + ".json")).read_text())


def check_instructions(simulator, report):
    for chunk in chunk_names():
        elf = BUILD / (chunk + ".elf")
        manifest = read_manifest(chunk)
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
        run = simulator.run(elf, manifest["executed"] + 8, trace=True)
        if run["status"] != 0:
            raise CompatError(
                f"{chunk}: the {simulator.name} stopped with status {run['status']} "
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
        before = (report.passed, report.listed, len(report.failures))
        for case in manifest["cases"]:
            case["chunk"] = chunk
            report.checks += 1
            differences, cycles = check_case(case, addresses, names, replay, simulator)
            lines, failed = judge(case, differences, simulator)
            for line in lines:
                print(line)
            if failed:
                report.failures.extend(x for x in lines if x.startswith("FAIL"))
            elif differences:
                report.listed += 1
            else:
                report.passed += 1
                if report.verbose:
                    plural = "" if cycles == 1 else "s"
                    report.ok(
                        f"{chunk} {case['name']}: {case['mnemonic']}, {cycles} cycle"
                        f"{plural}, SREG {hx(case['sreg'])}"
                    )
        passed, listed, failures = (
            now - then
            for now, then in zip(
                (report.passed, report.listed, len(report.failures)), before, strict=True
            )
        )
        if not failures:
            report.ok(
                f"{chunk}: {len(manifest['cases'])} cases "
                f"({passed} agree with the data sheet, {listed} {simulator.differences} "
                f"difference{'' if listed == 1 else 's'})"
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


def listing(writes):
    return " ".join(f"{hx(address)}<-{hx(value)}" for address, value in writes)


def check_blink(simulator, report):
    report.checks += 1
    run = simulator.run(BUILD / "blink.elf", RUN_LIMIT, trace=True)
    if run["status"] != 0:
        report.fail(
            "blink",
            "run",
            f"the {simulator.name} stopped with status {run['status']} "
            f"({run['reason']}) after {run['instr']} instructions",
        )
        return
    writes = io_writes(run["trace"], (DDRB, PORTB))
    if writes != BLINK_WRITES:
        report.fail(
            "blink",
            "io",
            f"DDRB and PORTB saw {listing(writes)}, expected {listing(BLINK_WRITES)}",
        )
        return
    report.passed += 1
    report.ok(
        f"blink: normal exit after {run['instr']} instructions; "
        f"DDRB and PORTB saw {listing(writes)}"
    )


def check_constants(simulator, report):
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
    run = simulator.run(elf, RUN_LIMIT, trace=True)
    if run["status"] != 0:
        report.fail(
            "constants",
            "run",
            f"the {simulator.name} stopped with status {run['status']} "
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
    report.incomplete += 1
    print(
        f"NOT MODELLED   {name}: built with avr-gcc -mmcu=attiny10; {NOT_MODELLED[name]} (not a pass)"
    )


def entry_faults(record, entry, names, follows):
    """What is wrong with one service of INT0, from the entry to the instruction after RETI."""
    first, vector = entry
    addresses, clocks = trace_addresses(record["trace"]), record["clocks"]
    names_run = [line.split()[1] for line in record["trace"]]
    if "RETI" not in names_run[first:]:
        return [f"the handler entered at instruction {first} does not return"]
    last = names_run.index("RETI", first)
    back = follows.get(addresses[first - 1])
    writes = io_writes(record["trace"][first : last + 1], IO_REGISTERS)
    (_, sreg_before, _), (_, sreg_inside, _) = (
        record["states"][n].split() for n in (first - 1, first)
    )
    return [
        f"{what} is {observed}, expected {expected}"
        for what, observed, expected in (
            ("the vector", vector, INT0_VECTOR),
            ("the first address", addresses[first], 2 * INT0_VECTOR),
            ("the entry and its jump, in cycles", clocks[first], ENTRY_CYCLES + RJMP_CYCLES),
            ("SREG in the handler", int(sreg_inside, 16), int(sreg_before, 16) & 0x7F),
            ("the address of the handler", addresses[first + 1], names["__vector_1"]),
            ("what the handler writes to I/O", listing(writes), listing([(PORTB, 0x01)])),
            ("the return, in cycles", clocks[last], RETI_CYCLES),
            ("the address after the return", addresses[last + 1 : last + 2], [back]),
            ("the state after the return", record["states"][last], record["states"][first - 1]),
        )
        if observed != expected
    ]


def check_interrupts(core, report):
    """The testbench puts falling edges on PB2, and the INT0 logic makes the requests. See int0()."""
    report.checks += 1
    elf = BUILD / "interrupts.elf"
    record, names = core.record(elf), symbols(elf)
    served = len(record["entries"])
    if served != len(INT0_GAPS):
        report.fail(
            "interrupts",
            "entry",
            f"the core served {served} of the {len(INT0_GAPS)} requests made by the "
            f"falling edges the testbench put on PB2",
        )
        return
    # Before the first request, the main loop shows which instruction follows which.
    addresses = trace_addresses(record["trace"])[: record["entries"][0][0]]
    follows = dict(zip(addresses, addresses[1:]))
    faults = [
        f"request {number}: {fault}"
        for number, entry in enumerate(record["entries"], start=1)
        for fault in entry_faults(record, entry, names, follows)
    ]
    # The main loop drives PORTB low before the first request and after every one.
    writes = io_writes(record["trace"], IO_REGISTERS)
    levels = [write for write, _ in groupby(writes[len(INT0_WRITES) :])]
    expected = [(PORTB, 0x00)] + [(PORTB, 0x01), (PORTB, 0x00)] * len(record["entries"])
    if writes[: len(INT0_WRITES)] + levels != INT0_WRITES + expected:
        faults.append(
            f"the I/O registers saw {listing(writes[: len(INT0_WRITES)] + levels)} (repeats left "
            f"out), expected {listing(INT0_WRITES + expected)}"
        )
    for fault in faults:
        report.fail("interrupts", "service", fault)
    if not faults:
        report.passed += 1
        report.ok(
            f"interrupts: {len(record['entries'])} falling edges on PB2, and as many interrupts "
            f"served. Each time the handler wrote PORTB and returned, and the main loop went on. "
            f"The requests came from the INT0 logic: the edge detector, EICRA, EIMSK and the flag"
        )


def pwm_faults(runs):
    """What is wrong with the levels of OC0A that were recorded, against pwm.c.

    `runs` is [[level, clocks], ...]. The record starts where the program ended, inside a low
    time: OC0A is 0 until the counter first reaches BOTTOM. So the first run is the rest of
    that low time, at most a period, and the last run may be cut by the end of the record.
    """
    if not runs:
        return ["no waveform was recorded"]
    faults = []
    if runs[0][0] != 0 or runs[0][1] > PWM_PERIOD:
        faults.append(
            f"it starts with {runs[0][1]} clocks at {runs[0][0]}, expected the rest of a low time"
        )
    whole = runs[1:-1]
    periods = len(whole) // 2
    for number in range(periods):
        pair = whole[2 * number : 2 * number + 2]
        if pair != [[1, PWM_HIGH], [0, PWM_LOW]]:
            faults.append(
                f"period {number + 1} is {pair}, expected [[1, {PWM_HIGH}], [0, {PWM_LOW}]]"
            )
    if periods < PWM_PERIODS:
        faults.append(f"it holds {periods} whole periods, expected at least {PWM_PERIODS}")
    return faults


def check_pwm(core, report):
    """The program leaves the timer running in 8-bit fast PWM on OC0A, which is PB0. The
    testbench records the pin for several periods after the program has stopped: see
    waveform() in tests/core_programs/test_programs.py."""
    report.checks += 1
    run = core.run(BUILD / "pwm.elf")
    writes = io_writes(run["trace"], IO_REGISTERS)
    if run["status"] != 0:
        report.fail("pwm", "run", f"the core stopped with status {run['status']} ({run['reason']})")
        return
    if writes != PWM_WRITES:
        report.fail(
            "pwm", "io", f"the I/O registers saw {listing(writes)}, expected {listing(PWM_WRITES)}"
        )
        return
    faults = pwm_faults(core.record(BUILD / "pwm.elf")["waveform"])
    for fault in faults:
        report.fail("pwm", "waveform", fault)
    if not faults:
        report.passed += 1
        report.ok(
            f"pwm: {listing(writes)}, and then OC0A on PB0 has a period of {PWM_PERIOD} clocks "
            f"and is high for {PWM_HIGH} of them, over at least {PWM_PERIODS} periods"
        )


def main():
    ap = argparse.ArgumentParser(
        description="run the compatibility programs on the reference or on the core"
    )
    ap.add_argument(
        "--core", action="store_true", help="run them on rtl/, not on the reference"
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
    simulator = Core if args.core else Reference
    try:
        need(AVR_NM)
        need(AVR_OBJCOPY)
        simulator = Core() if args.core else Reference(REFERENCE)
        if not args.no_build:
            build()
        if args.core:
            simulator.simulate()
        if "instructions" in wanted:
            check_instructions(simulator, report)
        if "blink" in wanted:
            check_blink(simulator, report)
        if "constants" in wanted:
            check_constants(simulator, report)
        for name, check in (("interrupts", check_interrupts), ("pwm", check_pwm)):
            if name in wanted and args.core:
                check(simulator, report)
            elif name in wanted:
                check_built(report, name)
    except CompatError as exc:
        report.failures.append(str(exc))
        print(f"FAIL   {exc}", file=sys.stderr)
    print(
        f"compat on the {simulator.name}: {report.checks} checks: {report.passed} passed, "
        f"{report.listed} {simulator.differences} differences, {report.incomplete} "
        f"{'incomplete' if args.core else 'not modelled'}, {len(report.failures)} failed"
    )
    return 1 if report.failures else 0


if __name__ == "__main__":
    sys.exit(main())
