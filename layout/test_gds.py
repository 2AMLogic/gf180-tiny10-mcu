"""Exercise both layout CLIs on isolated copies of the reports. No PDK, klt or network."""

import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NAME = "layout/out/core_sram.gds"
REVISION = "a" * 40
OLD = b"route 1"
NEW = b"route 2"
OLD_HASH = hashlib.sha256(OLD).hexdigest()
NEW_HASH = hashlib.sha256(NEW).hexdigest()

# Record the actual input bytes of each command, including request-relative paths.
KLT = """
import json, os, sys
from pathlib import Path

args = sys.argv[1:]
with open("calls", "a") as log:
    print(json.dumps(args), file=log)
command = args[0]
if command == "version":
    print(Path("version.json").read_text())
elif command == "artifact":
    if args[1] == "verify":
        print(Path("verify.json").read_text())
    elif args[1] == "get":
        Path(args[args.index("-o") + 1]).write_bytes(Path("download").read_bytes())
    sys.exit(int(os.environ.get("ARTIFACT_EXIT", "0")))
elif command == "sta":
    print(Path("sta.json").read_text())
else:
    path = Path(args[1])
    if command in ("drc", "lvs"):
        request = json.loads(path.read_text())
        if command == "lvs":
            assert (path.parent / request["reference"]["netlist"]).is_file()
            assert (path.parent / request["layout"]["def_pins"]).is_file()
            request = request["layout"]
        path = path.parent / request["file"]
    Path(command + ".input").write_bytes(path.read_bytes())
    print(json.dumps({"status": "match" if command == "lvs" else "clean",
                      "power_connectivity": {"status": "match"}, "erc_status": "clean"}))
"""


class GDSTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.layout = self.root / "layout"
        ignore = shutil.ignore_patterns(".klt", "build", "__pycache__", "artifacts", "core_sram.gds")
        for directory in ("layout", "flow", "verification/records"):
            shutil.copytree(ROOT / directory, self.root / directory, ignore=ignore)
        self.gds = self.root / NAME
        self.out = self.gds.parent
        self.sidecar = self.gds.with_suffix(".gds.sha256")
        self.gds.write_bytes(OLD)
        self.sidecar.write_text(f"{OLD_HASH}  core_sram.gds\n")
        self.selector = self.layout / "gds-source"
        self.selector.write_text(f"artifact {REVISION}\n")
        self.manifest = self.layout / "artifacts" / REVISION / "manifest.json"
        self.manifest.parent.mkdir(parents=True)
        self.summary = self.manifest.with_name("summary.json")
        self.entry = {
            "name": NAME, "sha256": NEW_HASH, "size": len(NEW), "kind": "evidence",
            "media_type": "application/octet-stream",
            "uri": f"artifact:evidence/2AMLogic__gf180-tiny10-mcu/{NEW_HASH[:2]}/{NEW_HASH}",
            "producer": {"tool": "klt", "version": "fixture", "loom.repo": "2AMLogic/gf180-tiny10-mcu",
                         "commit": REVISION},
        }
        self.manifest.write_text(json.dumps({"schema_version": 1, "entries": [self.entry]}))
        par = json.loads((self.out / "place_and_route.response.json").read_text())["provenance"]
        self.summary.write_text(json.dumps({
            "design_commit": REVISION, "sha256": NEW_HASH, "klt_commit": par["klt_git_commit"],
            "open_pdks_commit": par["pdk"]["version"].split()[-1], "command": "python3 flow/par.py",
            "checks": {"drc_violations": 0, "lvs": "match", "supply_erc": "clean", "sta": "ok"},
        }))
        self.reports = [next((self.out / step).glob("*.report.json")) for step in ("drc", "lvs", "erc")]
        self.sta = self.out / "sta/core_sram.sta.report.json"
        digest = json.loads(self.reports[1].read_text())["environment"]["layout_sha256"]
        for report in self.reports:
            report.write_text(report.read_text().replace(digest, NEW_HASH))
        self.calls = self.root / "calls"
        self.download = self.root / "download"
        self.download.write_bytes(NEW)
        self.ref = str(self.manifest.relative_to(self.root))

    def select_git(self):
        self.selector.write_text(f"git {OLD_HASH}\n")
        for report in self.reports:
            report.write_text(report.read_text().replace(NEW_HASH, OLD_HASH))

    def install_fake(self):
        pin = json.loads((self.layout / "toolchain.json").read_text())
        self.version = self.root / "version.json"
        self.version.write_text(json.dumps({"git_commit": pin["klt_last_verified_commit"],
                                            "commands": [{"name": name} for name in pin["klt_required_commands"]]}))
        klt = self.root / "klt"
        klt.write_text(f"#!{sys.executable}\n" + KLT)
        klt.chmod(0o755)

    def prepare_sta(self):
        macro = json.loads((self.layout / "request-sta.json").read_text())["macros"][0]
        views = [self.layout / name for name in (macro["lef"], *macro["lib"].values())]
        for view in views:
            view.parent.mkdir(parents=True, exist_ok=True)
            view.touch()
        shutil.copyfile(self.sta, self.root / "sta.json")
        return views

    def invoke(self, *args, script="check_layout.py", fail=False, code=0):
        run = subprocess.run([sys.executable, "-I", "layout/" + script, *args], cwd=self.root,
                             env={**os.environ, "PATH": str(self.root), "ARTIFACT_EXIT": str(code)},
                             capture_output=True, text=True, check=False)
        output = run.stdout + run.stderr
        self.assertNotIn("Traceback", output)
        self.assertEqual(run.returncode, int(fail), output)
        return output

    def commands(self):
        return [args for args in map(json.loads, self.calls.read_text().splitlines()) if args[0] != "version"]

    def test_git_requires_bytes_sidecar_and_reports_even_with_a_manifest(self):
        self.select_git()
        self.invoke("--regenerated", NAME)
        self.invoke("--regenerated", "download", fail=True)
        drc = self.reports[0]
        original = drc.read_text()
        drc.write_text(original.replace(OLD_HASH, NEW_HASH))
        self.assertIn("DRC report", self.invoke(fail=True))
        drc.write_text(original)
        self.sidecar.write_text(f"{NEW_HASH}  core_sram.gds\n")
        self.assertIn("sha256 does not match", self.invoke(fail=True))
        self.gds.write_bytes(NEW)
        failure = self.invoke("--regenerated", NAME, fail=True)
        self.assertIn("selected GDS sha256", failure)
        failure = self.invoke(fail=True)
        for report in ("DRC report", "LVS", "supply ERC"):
            self.assertIn(report, failure)
        self.gds.unlink()
        self.assertIn("is missing", self.invoke(fail=True))

    def test_stored_ignores_stale_checkout_and_needs_no_download(self):
        self.assertIn("custody unchecked", self.invoke("--regenerated", "download"))
        self.invoke("--regenerated", NAME, fail=True)
        self.gds.unlink()
        self.sidecar.unlink()
        self.invoke()
        self.assertFalse(self.calls.exists())

    def test_every_report_hash_must_match_the_manifest(self):
        for path in self.reports:
            original = path.read_text()
            with self.subTest(report=path.name):
                path.write_text(original.replace(NEW_HASH, OLD_HASH))
                self.assertIn("published core_sram.gds", self.invoke(fail=True))
                path.write_text(original)

    def test_full_tool_and_pdk_pins_must_agree_across_reports(self):
        self.install_fake()
        responses = (self.out / "synthesize.response.json", self.out / "place_and_route.response.json")
        for path in (*self.reports, self.sta, *responses):
            original = path.read_text()
            report = json.loads(original)
            provenance = report["provenance"]
            commit = provenance["klt_git_commit"]
            wrong = commit[:12] + "0" * 28
            changes = [("klt_git_commit", wrong), ("klt_reinstall_spec", "git+example@" + wrong)]
            pdk = provenance["pdk"]
            if pdk:
                changes.extend([("pdk", dict(pdk, version="open_pdks " + "b" * 40)),
                                ("pdk", dict(pdk, install={"version": "b" * 40})), ("pdk", None)])
            for field, value in changes:
                with self.subTest(report=path.name, field=field, value=value):
                    report["provenance"] = {**provenance, field: value}
                    path.write_text(json.dumps(report))
                    self.assertIn(path.name, self.invoke("--verify-custody", fail=True))
                path.write_text(original)
        self.assertFalse(self.calls.exists())

    def test_stored_still_checks_tool_and_report_pins_and_other_inputs(self):
        path = self.layout / "toolchain.json"
        pin = json.loads(path.read_text())
        pin["klt_required_commands"] = [c for c in pin["klt_required_commands"] if c not in ("artifact", "drc", "lvs")]
        path.write_text(json.dumps(pin))
        self.assertIn("artifact, drc, lvs", self.invoke(fail=True))
        (self.out / "extra.json").write_text("{}")
        for ext in ("v", "def", "spef"):
            with (self.out / "route" / f"core_sram.{ext}").open("a") as stream:
                stream.write("\n")
        failure = self.invoke(fail=True)
        for reason in ("extra.json was not made by the pinned klt", "core_sram.v", "core_sram.def", "core_sram.spef"):
            self.assertIn(reason, failure)

    def test_missing_ambiguous_or_malformed_selection_never_falls_back(self):
        original = self.manifest.read_text()
        self.manifest.unlink()
        self.invoke(fail=True)
        for entries in ([], [self.entry, self.entry], [dict(self.entry, name="other")],
                        [dict(self.entry, sha256="bad")], [dict(self.entry, media_type="")],
                        [dict(self.entry, uri="file:" + NAME)], [dict(self.entry, size=True)]):
            with self.subTest(entries=entries):
                self.manifest.write_text(json.dumps({"schema_version": 1, "entries": entries}))
                self.invoke(fail=True)
        self.manifest.write_text(original.replace('"entries":', '"entries": [], "entries":'))
        self.invoke(fail=True)
        self.manifest.write_text(original)
        self.selector.write_text("artifact " + "b" * 40)
        self.invoke(fail=True)
        self.selector.unlink()
        self.invoke(fail=True)

    def test_summary_is_required_and_matches_the_selected_route(self):
        summary = json.loads(self.summary.read_text())
        self.summary.unlink()
        self.invoke(fail=True)
        for key, value in (("design_commit", "b" * 40), ("sha256", OLD_HASH), ("open_pdks_commit", "c" * 40),
                           ("klt_commit", "d" * 40), ("command", ""), ("checks", {})):
            with self.subTest(key=key):
                self.summary.write_text(json.dumps({**summary, key: value}))
                self.invoke(fail=True)

    def test_drc_count_must_be_an_integer_in_both_summary_and_report(self):
        for path, field in ((self.summary, "drc_violations"), (self.reports[0], "violation_count")):
            original = path.read_text()
            data = json.loads(original)
            for value in (False, 0.0):
                with self.subTest(field=field, value=value):
                    data.get("checks", data)[field] = value
                    path.write_text(json.dumps(data))
                    self.invoke(fail=True)
                path.write_text(original)

    def test_custody_requires_successful_broker_verification_of_this_entry(self):
        self.install_fake()
        result = {"name": NAME, "sha256": NEW_HASH, "size": len(NEW), "status": "ok"}
        report = {"schema_version": 1, "manifest": self.ref, "entry_count": 1,
                  "failed_count": 0, "status": "ok", "entries": [result]}
        verify = self.root / "verify.json"
        verify.write_text(json.dumps(report))
        self.assertIn("broker verified", self.invoke("--verify-custody"))
        self.assertEqual(self.commands(), [["artifact", "verify", self.ref, "--format", "json"]])
        self.invoke("--verify-custody", fail=True, code=1)
        self.invoke("--verify-custody", fail=True, code=3)
        for change in ({"mode": "local"}, {"status": "failed"}, {"entries": []}, {"manifest": "other"},
                       {"entries": [dict(result, name="other")]}, {"entries": [dict(result, sha256=OLD_HASH)]},
                       {"entries": [dict(result, status="missing")]}):
            with self.subTest(change=change):
                verify.write_text(json.dumps({**report, **change}))
                self.invoke("--verify-custody", fail=True)

    def test_replay_uses_fetched_bytes_for_every_gds_input_and_no_fetch_for_sta(self):
        self.install_fake()
        self.prepare_sta()
        self.invoke("sta", script="checks.py")
        self.assertEqual([call[0] for call in self.commands()], ["sta"])
        self.calls.write_text("")
        self.invoke("all", script="checks.py")
        calls = self.commands()
        self.assertEqual(calls[0][:3], ["artifact", "get", self.ref + "#" + NAME])
        self.assertEqual([call[0] for call in calls[1:]], ["sta", "drc", "lvs", "erc", "render"])
        for step in ("drc", "lvs", "erc", "render"):
            self.assertEqual((self.root / (step + ".input")).read_bytes(), NEW)
        self.assertEqual(self.gds.read_bytes(), OLD)

    def test_missing_sram_views_preserve_the_sta_report(self):
        self.install_fake()
        original = self.sta.read_bytes()
        views = self.prepare_sta()
        for steps, missing in ((("sta",), views[0]), (("sta", "render"), views[1]), (("all",), views[-1])):
            with self.subTest(steps=steps, missing=missing):
                missing.unlink()
                self.calls.write_text("")
                error = self.invoke(*steps, script="checks.py", fail=True)
                self.assertIn(missing.name, error)
                self.assertIn("layout/fetch-sram-views.sh", error)
                self.assertEqual(self.sta.read_bytes(), original)
                expected = [] if steps == ("sta",) else [["artifact", "get"]]
                self.assertEqual([args[:2] for args in self.commands()], expected)
            missing.touch()

    def test_incomplete_timing_result_preserves_the_sta_report(self):
        self.install_fake()
        self.prepare_sta()
        original = self.sta.read_bytes()
        (self.root / "sta.json").write_text('{"status":"ok","corners":[]}')
        self.invoke("sta", script="checks.py", fail=True)
        self.assertEqual(self.sta.read_bytes(), original)
        self.assertEqual([call[0] for call in self.commands()], ["sta"])

    def test_git_replay_uses_the_tracked_file_without_a_fetch(self):
        self.select_git()
        self.install_fake()
        self.invoke("drc", "lvs", script="checks.py")
        self.assertEqual([call[0] for call in self.commands()], ["drc", "lvs"])
        for step in ("drc", "lvs"):
            self.assertEqual((self.root / (step + ".input")).read_bytes(), OLD)

    def test_failed_or_corrupt_fetch_leaves_evidence_intact(self):
        self.install_fake()
        previous = self.layout / ".klt" / f"{NEW_HASH}.gds"
        previous.parent.mkdir()
        previous.write_bytes(NEW)
        evidence = {path: path.read_bytes() for path in self.out.rglob("*") if path.is_file()}
        for code, data in ((1, NEW), (0, OLD), (0, NEW[:-1])):
            with self.subTest(code=code, data=data):
                self.calls.write_text("")
                self.download.write_bytes(data)
                self.invoke("all", script="checks.py", fail=True, code=code)
                self.assertEqual([args[:2] for args in self.commands()], [["artifact", "get"]])
                self.assertEqual(previous.read_bytes(), NEW)
                for path, original in evidence.items():
                    self.assertEqual(path.read_bytes(), original, path)

    def test_wrong_tool_or_missing_artifact_command_cannot_access_store(self):
        self.install_fake()
        version = json.loads(self.version.read_text())
        for change in ({"git_commit": "b" * 40}, {"commands": [{"name": "drc"}]}):
            self.version.write_text(json.dumps({**version, **change}))
            self.invoke("drc", script="checks.py", fail=True)
            self.invoke("--verify-custody", fail=True)
        self.assertEqual(self.commands(), [])
