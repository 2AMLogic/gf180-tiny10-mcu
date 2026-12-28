"""Negative controls for `run_compat.py --core`, on the records of its last run.

    make -C verification compat-core

Each test plants an error in what the programs expect, or in what the core did, and
the check has to report it. The records are real. So with an error in every one of the
192 instruction cases, none may pass, which shows that each of them is compared.
"""

import contextlib
import copy
import io
import json
import unittest
from functools import partial
from unittest import mock

import run_compat
from run_compat import BUILD, Core, Report, read_manifest

CASES = 192
OPEN = 3  # OPEN_DIFFERENCES in programs/instructions/cases.py


def outcome(check, core):
    """The report of one check, without what it prints."""
    report = Report()
    with contextlib.redirect_stdout(io.StringIO()):
        check(core, report)
    return report


def instructions(plant):
    """Check the instruction cases after `plant` has changed what each one expects."""

    def planted(chunk):
        manifest = read_manifest(chunk)
        for case in manifest["cases"]:
            plant(case)
        return manifest

    with mock.patch.object(run_compat, "read_manifest", planted):
        return outcome(run_compat.check_instructions, Core())


def tampered(program, change):
    """A core whose record of this program has been changed."""
    core = Core()
    record = copy.deepcopy(core.record(BUILD / f"{program}.elf"))
    change(record)
    core.records[BUILD / f"{program}.elf"] = record
    return core


def replace(old, new):
    """A change to the first line of the trace that contains `old`."""

    def change(record):
        number = next(n for n, line in enumerate(record["trace"]) if old in line)
        record["trace"][number] = record["trace"][number].replace(old, new)

    return change


class InstructionCases(unittest.TestCase):
    def test_as_recorded(self):
        report = instructions(lambda case: None)
        self.assertEqual((report.passed, report.listed), (CASES - OPEN, OPEN))
        self.assertEqual(report.failures, [])

    def test_wrong_flag(self):
        report = instructions(lambda case: case.update(sreg=case["sreg"] ^ 0x01))
        self.assertEqual((report.checks, report.passed, report.listed), (CASES, 0, 0))

    def test_wrong_clock_count(self):
        """One clock more is what the core takes in the listed cases, so there they agree."""
        for error, listed in ((1, 0), (-1, OPEN)):
            report = instructions(lambda case, e=error: case.update(cycles=case["cycles"] + e))
            with self.subTest(error=error):
                self.assertEqual((report.passed, report.listed), (0, listed))
                self.assertEqual(len(report.failures), CASES - listed)

    def test_wrong_register_or_stored_byte(self):
        """Every byte that a case expects is compared, not only the first."""
        for kind in ("regs", "mem"):
            for place in range(3):

                def plant(case, kind=kind, place=place):
                    if place < len(case[kind]):
                        case[kind][list(case[kind])[place]] ^= 0x80

                affected = sum(
                    place < len(case[kind])
                    for chunk in run_compat.chunk_names()
                    for case in read_manifest(chunk)["cases"]
                )
                report = instructions(plant)
                with self.subTest(kind=kind, place=place, affected=affected):
                    self.assertEqual(len(report.failures), affected)

    def test_unlisted_difference(self):
        report = instructions(lambda case: case.update(open={}))
        self.assertEqual((report.passed, len(report.failures)), (CASES - OPEN, OPEN))

    def test_listed_difference_that_does_not_show(self):
        entry = {"cycles": {"core": 9, "why": "planted"}}
        report = instructions(lambda case: case["open"] or case.update(open=entry))
        self.assertEqual((report.passed, report.listed), (0, OPEN))
        self.assertEqual(len(report.failures), CASES - OPEN)


class Programs(unittest.TestCase):
    def check_fails(self, program, change):
        if program in run_compat.SYSCTRL_PROGRAMS:
            check = partial(run_compat.check_sysctrl, name=program)
        else:
            check = getattr(run_compat, f"check_{program}")
        self.assertEqual(outcome(check, Core()).failures, [])
        report = outcome(check, tampered(program, change))
        self.assertTrue(report.failures)
        self.assertEqual((report.passed, report.incomplete), (0, 0))

    def test_no_final_loop(self):
        for program in ("blink", "constants", "pwm"):
            with self.subTest(program=program):
                self.check_fails(program, lambda record: record.update(stopped=False))

    def test_wrong_byte_or_register(self):
        for program, old, new in (
            ("blink", "(02)<-01", "(02)<-03"),
            ("blink", "(02)<-01", "(03)<-01"),
            ("constants", "(406a)->80", "(406a)->00"),
            ("constants", "(30)<-80", "(30)<-00"),
            ("constants", "(42)<-80", "(42)<-00"),
            ("constants", "(42)<-80", "(52)<-80"),
            ("interrupts", "(15)<-02", "(15)<-03"),
            ("interrupts", "(02)<-01", "(02)<-00"),
            ("pwm", "(2d)<-09", "(2d)<-08"),
        ):
            with self.subTest(program=program, old=old, new=new):
                self.check_fails(program, replace(old, new))

    def test_interrupt_service(self):
        def first(key, move, change):
            """Change one value of the first service, `move` instructions after its first one."""

            def apply(record):
                number = record["entries"][0][0] + move
                record[key][number] = change(record[key][number])

            return apply

        core = Core().record(BUILD / "interrupts.elf")
        start = core["entries"][0][0]
        reti = next(n for n, line in enumerate(core["trace"][start:]) if "RETI" in line)
        for name, change in {
            "the entry takes a clock more": first("clocks", 0, lambda clocks: clocks + 1),
            "the return takes a clock more": first("clocks", reti, lambda clocks: clocks + 1),
            "I stays set": first("states", 0, lambda state: state.replace(" 00 ", " 80 ")),
            "the stack pointer is off": first("states", reti, lambda state: state[:-1] + "f"),
            "R16 is lost": first("states", reti, lambda state: "ff" + state[2:]),
            "another handler runs": first("trace", 1, lambda line: "0026" + line[4:]),
            "it returns elsewhere": first("trace", reti + 1, lambda line: "004e" + line[4:]),
            "another vector": lambda record: record["entries"].__setitem__(0, [start, 2]),
            "no request is served": lambda record: record["entries"].clear(),
        }.items():
            with self.subTest(name):
                self.check_fails("interrupts", change)

    def test_lost_requests(self):
        """The record as a core that acknowledged no request after the first would leave it.
        Only the count check fails on it, so the check is what this control tests."""

        def cut(record):
            second = record["entries"][1][0]
            for key in ("trace", "clocks", "states"):
                del record[key][second:]
            del record["entries"][1:]

        raised = len(run_compat.INT0_GAPS)
        report = outcome(run_compat.check_interrupts, tampered("interrupts", cut))
        self.assertEqual(
            report.failures,
            [
                f"interrupts entry: the core served 1 of the {raised} requests made by the "
                "falling edges the testbench put on PB2"
            ],
        )

    def test_wrong_waveform(self):
        """S5 is judged on the pin, in clocks. A high time or a period that is one clock off
        fails, and so does a pin that does not move, is high at the start, or was not recorded.
        The second run of the record is the first high one, the third the low one after it."""

        def lengthen(run, clocks):
            def apply(record):
                record["waveform"][run][1] += clocks

            return apply

        def move_edge(run, clocks):
            """The period stays: one run grows by `clocks` and the next shrinks."""

            def apply(record):
                record["waveform"][run][1] += clocks
                record["waveform"][run + 1][1] -= clocks

            return apply

        for name, change in {
            "a high time one clock longer": move_edge(1, 1),
            "a high time one clock shorter": move_edge(1, -1),
            "a period one clock longer": lengthen(2, 1),
            "a period one clock shorter": lengthen(2, -1),
            "one low time missing": lambda record: record["waveform"].pop(2),
            "the pin does not move": lambda record: record["waveform"].__setitem__(
                slice(None), [[0, sum(run[1] for run in record["waveform"])]]
            ),
            "the pin is high at the start": lambda record: record["waveform"][0].__setitem__(0, 1),
            "no waveform": lambda record: record.update(waveform=None),
        }.items():
            with self.subTest(name):
                self.check_fails("pwm", change)

    def test_power_down(self):
        def stray_clock(record):
            events = record["events"]
            index = next(i for i, (_, *event) in enumerate(events) if event == ["cpu", 0])
            tick = events[index][0]
            events[index + 1:index + 1] = [[tick + 1, "cpu", 1], [tick + 2, "cpu", 0]]

        def omit_main(record):
            record["events"] = [
                e for e in record["events"] if e[1:] != ["write", run_compat.ECHO, 0]
            ]

        for program in ("sleep_int0", "sleep_pcint"):
            for fault, change in (
                ("a CPU clock before the pin changed", stray_clock),
                ("main never resumed", omit_main),
                ("CPU never stopped again", lambda r: r["events"].pop()),
            ):
                with self.subTest(program=program, fault=fault):
                    self.check_fails(program, change)

    def test_power_down_simulated_faults(self):
        """Records of runs with the fault planted in the simulation: see the bench."""
        for program in ("sleep_int0", "sleep_pcint"):
            int0 = program == "sleep_int0"
            clean = Core().record(run_compat.BUILD / f"{program}.elf")["events"]
            records = {}
            for fault in ("early_pin", "cpu_pulse"):
                path = run_compat.BUILD / f"{program}.{fault}.core.json"
                records[fault] = json.loads(path.read_text())
                with self.subTest(program=program, fault=fault):
                    self.assertIsNotNone(run_compat.sleep_fault(records[fault], int0))

            with self.subTest(program=program, observed="pin and CPU before the drive"):
                events = [event for _, *event in records["early_pin"]["events"]]
                active = 0 if int0 else 1
                drive = events.index(["drive", active])
                self.assertLess(events.index(["pin", active]), drive)
                self.assertLess(events.index(["cpu", 1]), drive)

            with self.subTest(program=program, observed="one pulse between samples"):
                events = records["cpu_pulse"]["events"]
                extra = [event for event in events if event not in clean]
                # The extra edge also takes the write the stopped core holds on its bus.
                held = [150, "write", run_compat.ECHO, 0]
                self.assertEqual(extra, [[150, "cpu", 1], held, [151, "cpu", 0]])
                self.assertEqual([event for event in events if event not in extra], clean)

    def test_protected_clock_write(self):
        def timely_control(record):
            signature, late = record["writes"][1:3]
            late[0] = signature[0] + 4

        def early_speedup(record):
            late = record["writes"][2][0]
            record["edges_ns"][late + 1] -= 1

        def changed_readback(record):
            record["writes"][3][2] = 0

        def wrong_final_period(record):
            record["edges_ns"][-1] += 1

        for fault, change in (
            ("control inside window", timely_control),
            ("late write changed prescaler", changed_readback),
            ("late write changed period", early_speedup),
            ("wrong final period", wrong_final_period),
        ):
            with self.subTest(fault=fault):
                self.check_fails("clock_prescaler", change)

    def test_watchdog_restart(self):
        def wrong_vector(record):
            restart = record["events"].index(["reset"]) + 1
            record["events"][restart] = ["first_pc", 1]

        def wrong_flags(record):
            index = record["events"].index(["flags", 8])
            record["events"][index] = ["flags", 1]

        for fault, change in (
            ("missing reset", lambda r: r["events"].remove(["reset"])),
            ("wrong reset vector", wrong_vector),
            ("PORF on restart", wrong_flags),
            ("missing second path", lambda r: r["events"].remove(["write", run_compat.ECHO, 2])),
        ):
            with self.subTest(fault=fault):
                self.check_fails("watchdog_reset", change)


if __name__ == "__main__":
    unittest.main()
