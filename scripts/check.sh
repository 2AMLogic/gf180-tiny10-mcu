#!/usr/bin/env bash
# The verification gate: the commands .github/workflows/verification.yml runs,
# written once here. Each CI job installs its tools and then calls this
# script; CI-only setup stays in the workflow (the AVR toolchain, the
# reference fetch, the Icarus Verilog source build and the pinned cocotb
# venv). This script installs nothing.
#
#   scripts/check.sh compat   the compatibility programs: built with
#                             avr-gcc -mmcu=attiny10, run on the reference
#                             and compared (verification/run_compat.py)
#   scripts/check.sh cocotb   the cocotb/Icarus bench; reports "no core yet"
#                             until rtl/ has a core, which is not a pass
#   scripts/check.sh lint     shellcheck on scripts/, a byte-compile of the
#                             Python
#   scripts/check.sh all      lint, compat, cocotb
#
# Behind `pnpm check:ci|check:all|test|lint`. Each group first checks the
# pins in scripts/setup-env.sh. A missing tool fails the gate; it never
# skips. A local cocotb goes in a venv at .venv (.venv/bin is picked up if
# present; see scripts/setup-env.sh).
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -z "${PYTHON_BIN:-}" && -x .venv/bin/python3 ]]; then
    export PYTHON_BIN="$PWD/.venv/bin/python3"
    export PATH="$PWD/.venv/bin:$PATH"
fi
PY="${PYTHON_BIN:-python3}"

step() { echo "==> $*"; }

compat() {
    step pins
    scripts/setup-env.sh --check-compat
    step compat
    make -C verification compat
}

cocotb() {
    step pins
    scripts/setup-env.sh --check-cocotb
    step cocotb
    make -C verification cocotb
}

lint() {
    step shellcheck
    shellcheck scripts/*.sh
    step python-byte-compile
    "$PY" -m compileall -q verification scripts
}

case "${1:-}" in
    compat) compat ;;
    cocotb) cocotb ;;
    lint) lint ;;
    all) lint; compat; cocotb ;;
    *) echo "usage: $0 compat|cocotb|lint|all" >&2; exit 2 ;;
esac
