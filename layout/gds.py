"""Select the published core_sram GDS independently of the local route and sidecar."""

import hashlib
import json
import re
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path

import toolchain_pin

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
NAME = "layout/out/core_sram.gds"
GDS = ROOT / NAME


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def unique_keys(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("duplicate JSON key in layout evidence")
    return result


def json_object(text):
    result = json.loads(text, object_pairs_hook=unique_keys)
    if not isinstance(result, dict):
        raise TypeError("expected a JSON object for layout evidence")
    return result


def read_json(path):
    return json_object(path.read_text())


@dataclass(frozen=True)
class Source:
    digest: str
    manifest: Path | None = None
    size: int | None = None

    def check_bytes(self, path):
        if self.size is not None and path.stat().st_size != self.size:
            raise ValueError(f"{path} does not match the manifest size")
        if sha256(path) != self.digest:
            raise ValueError(f"{path} does not match the selected GDS sha256 {self.digest}")

    def verify(self):
        """Only the pinned broker-backed verifier can establish store custody."""
        toolchain_pin.check(["artifact"])
        manifest = str(self.manifest.relative_to(ROOT))
        result = subprocess.run(["klt", "artifact", "verify", manifest, "--format", "json"],
                                cwd=ROOT, stdout=subprocess.PIPE, check=True)
        report = json_object(result.stdout)
        expected = {"name": NAME, "sha256": self.digest, "size": self.size, "status": "ok"}
        if (report.get("schema_version") != 1 or report.get("manifest") != manifest or "mode" in report
                or report.get("status") != "ok" or report.get("failed_count") != 0
                or report.get("entry_count") != 1 or report.get("entries") != [expected]):
            raise ValueError(f"broker did not verify {NAME} at {self.digest}")

    def fetch(self):
        """Always fetch afresh. Keep the verified input at a stable path for report replay."""
        toolchain_pin.check(["artifact"])
        scratch = HERE / ".klt"
        scratch.mkdir(exist_ok=True)
        target = scratch / f"{self.digest}.gds"
        with tempfile.TemporaryDirectory(dir=scratch) as tmp:
            path = Path(tmp) / GDS.name
            ref = f"{self.manifest.relative_to(ROOT)}#{NAME}"
            subprocess.run(["klt", "artifact", "get", ref, "-o", str(path)], cwd=ROOT, check=True)
            self.check_bytes(path)
            path.replace(target)
        return target


def selected():
    """Read exactly the committed selector. Never discover a revision by scanning files."""
    selector = (HERE / "gds-source").read_text().strip()
    if match := re.fullmatch(r"git ([0-9a-f]{64})", selector):
        return Source(match[1])
    match = re.fullmatch(r"artifact ([0-9a-f]{40})", selector)
    if not match:
        raise ValueError("layout/gds-source must name git SHA256 or artifact DESIGN_COMMIT")
    revision = match[1]
    directory = HERE / "artifacts" / revision
    manifest = directory / "manifest.json"
    data = read_json(manifest)
    entries = data.get("entries")
    if (type(data.get("schema_version")) is not int or data["schema_version"] != 1
            or not isinstance(entries, list) or len(entries) != 1
            or not isinstance(entries[0], dict) or entries[0].get("name") != NAME):
        raise ValueError(f"{manifest} must be a v1 manifest with one entry for {NAME}")
    entry = entries[0]
    digest = entry.get("sha256")
    producer = entry.get("producer")
    if (set(entry) != {"name", "sha256", "media_type", "size", "uri", "kind", "producer"}
            or not re.fullmatch(r"[0-9a-f]{64}", digest)
            or not re.fullmatch(r"[\w.+-]+/[\w.+-]+", entry["media_type"])
            or entry["kind"] != "evidence" or type(entry["size"]) is not int or entry["size"] <= 0
            or not re.fullmatch(r"artifact:[^/\s]\S*/" + digest, entry["uri"])):
        raise ValueError(f"invalid {NAME} entry in {manifest}")
    if (not isinstance(producer, dict) or set(producer) != {"tool", "version", "loom.repo", "commit"}
            or not all(isinstance(value, str) and value.strip() for value in producer.values())
            or producer["commit"] != revision):
        raise ValueError(f"invalid producer or wrong design revision in {manifest}")
    return Source(digest, manifest, entry["size"])
