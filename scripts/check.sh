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
#   scripts/check.sh compat-core
#                             the same programs, run on rtl/ with cocotb and
#                             Icarus Verilog and compared
#   scripts/check.sh cocotb   the cocotb tests of rtl/ on Icarus Verilog
#                             (verification/tests), and that every row of the
#                             instruction summary has one
#   scripts/check.sh lint     shellcheck on scripts/ and layout/, a byte-compile
#                             of the Python, spec/calc.py: the arithmetic
#                             behind spec/target-spec.md, which fails when a
#                             bound stops covering its estimate, the floorplan
#                             (layout/floorplan.py): the tests of layout/, then
#                             both variants checked against the recorded
#                             outlines, and layout/check_layout.py: what the
#                             committed layout reports say, and that
#                             rtl/sar_ctrl.v is still the pinned file (DR-0008)
#   scripts/check.sh all      lint, compat, compat-core, cocotb
#
# Synthesis, place and route and the layout checks are not here, because CI
# has no PDK: see flow/README.md and layout/README.md.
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

compat_core() {
    step pins
    scripts/setup-env.sh --check-core
    step compat-core
    make -C verification compat-core
}

cocotb() {
    step pins
    scripts/setup-env.sh --check-cocotb
    step cocotb
    make -C verification cocotb
}

lint() {
    step shellcheck
    shellcheck scripts/*.sh layout/*.sh
    step python-byte-compile
    "$PY" -m compileall -q verification scripts flow spec layout
    step spec-arithmetic
    "$PY" spec/calc.py
    step floorplan
    "$PY" -m unittest discover -s layout -p 'test_*.py'
    "$PY" layout/floorplan.py --check
    step layout-reports
    "$PY" -I layout/check_layout.py
    step adc-sequencer-pin
    # rtl/sar_ctrl.v is gf180-sar-adc's sar_ctrl.v at 7a03c75, verbatim (DR-0008)
    echo "3b6f34fe70cc2fd70d953125f2428a194e8ef8aed4e5f2ff9eeb6bd4fda83287  rtl/sar_ctrl.v" | sha256sum -c -
}

case "${1:-}" in
    compat) compat ;;
    compat-core) compat_core ;;
    cocotb) cocotb ;;
    lint) lint ;;
    all) lint; compat; compat_core; cocotb ;;
    *) echo "usage: $0 compat|compat-core|cocotb|lint|all" >&2; exit 2 ;;
esac
