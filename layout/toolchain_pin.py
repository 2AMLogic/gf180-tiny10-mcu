"""The klt pin every runner under flow/ and layout/ checks before it runs.

    sys.path.insert(0, "layout"); import toolchain_pin; toolchain_pin.check()

Reads toolchain.json, next to this file. Raises SystemExit(1), naming what is
wrong and the install spec that fixes it, unless `klt` on PATH reports the
pinned commit and lists every command in `klt_required_commands`. `klt
--version` is a version string that can lag behind what an install has, so
the commit and the command list are read from `klt version --format json`.
"""

import json
import shutil
import subprocess
import sys
from pathlib import Path

TOOLCHAIN = Path(__file__).resolve().parent / "toolchain.json"


def check(needed=None):
    """Check the pin; `needed`, given, narrows the commands to those the caller runs."""
    pin = json.loads(TOOLCHAIN.read_text())
    commit = pin["klt_last_verified_commit"]
    problem = _problem(pin, commit, pin["klt_required_commands"] if needed is None else needed)
    if problem:
        print(f"FAIL   {problem}", file=sys.stderr)
        print(f"       the pin in layout/toolchain.json is {commit}; run klt from a throwaway environment of it:",
              f'uvx --from "klayout-tools @ {pin["klt_install"]}" klt ...', sep="\n       ", file=sys.stderr)
        raise SystemExit(1)


def _problem(pin, commit, commands):
    if not shutil.which("klt"):
        return "klt is not on PATH"
    run = subprocess.run(["klt", "version", "--format", "json"], capture_output=True, text=True, check=False)
    if run.returncode:
        return f"`klt version --format json` ended with status {run.returncode}: {run.stderr.strip()}"
    try:
        info = json.loads(run.stdout)
    except json.JSONDecodeError:
        return "`klt version --format json` did not print JSON"
    if info.get("git_commit") != commit:
        return f"klt on PATH is built from {info.get('git_commit') or 'an unknown commit'}, not from the pin"
    have = {command["name"] for command in info.get("commands", [])}
    missing = [name for name in commands if name not in have]
    if missing:
        return f"klt at {commit[:12]} has no command(s) {', '.join(missing)}"
    return None


if __name__ == "__main__":
    check()
    print("ok     klt matches layout/toolchain.json")
