#!/usr/bin/env bash
# Pin and prove the toolchain of the compatibility harness.
#
#   scripts/setup-env.sh --check          the compiler, the reference, Icarus and cocotb, each against the pins below
#   scripts/setup-env.sh --check-compat   the compiler and the reference only
#   scripts/setup-env.sh --check-core     the compiler, Icarus and cocotb only
#   scripts/setup-env.sh --check-cocotb   Icarus and cocotb only
#   scripts/setup-env.sh --pins           print every pin as NAME="value", for scripts and CI to read
#
# Every check exits 1 on a missing tool or a version that is not the pin.
#
# This file is the one place the versions are written. CI and
# scripts/fetch-reference.sh read them through --pins (eval or read the
# NAME="value" lines) and install exactly those. This script never installs
# or fetches anything: it checks pins. A local cocotb goes in a venv at
# .venv (python3 -m venv .venv && .venv/bin/pip install "cocotb==2.0.1"),
# which scripts/check.sh picks up.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# ---- pins -----------------------------------------------------------------
# The compiler is the AVR toolchain of Ubuntu 24.04 (noble), pinned by Debian
# package version; the three belong to one bundle (gcc-avr, binutils-avr and
# avr-libc of Atmel 3.7.0). PIN_AVR_APT is what CI installs.
PIN_AVR_GCC="7.3.0"                     # avr-gcc -dumpversion
PIN_AVR_BINUTILS="2.26.20160125"        # avr-objcopy --version, first line
PIN_AVR_LIBC="2.0.0"                    # __AVR_LIBC_VERSION_STRING__ from <avr/version.h>
PIN_AVR_APT="gcc-avr=1:7.3.0+Atmel3.7.0-1 binutils-avr=2.26.20160125+Atmel3.7.0-2 avr-libc=1:2.0.0+Atmel3.7.0-1"
# The reference instruction-set simulator (verification/README.md): AVRtest
# from sprintersb/atest at this commit. Its licence is recorded with the pin
# because the two must be read together: GPL-2.0-or-later, the COPYING file
# of that tree. scripts/fetch-reference.sh fetches it at build time into
# build/, where it is run as a separate program; nothing of it is copied
# into this repository.
PIN_ATEST_URL="https://github.com/sprintersb/atest"
PIN_ATEST_COMMIT="cc096101c11c3ca2c941d24f419123af1447d704"
PIN_ATEST_LICENSE="GPL-2.0-or-later"
# Icarus Verilog: CI builds it from the release source below because Ubuntu
# 24.04 ships 12.0; the archive checksum is of that tarball.
PIN_ICARUS="13.0"
PIN_ICARUS_URL="https://github.com/steveicarus/iverilog/archive/refs/tags/v13_0.tar.gz"
PIN_ICARUS_SHA256="c897bbfa9848688982c6d5c30529fc29d68df0b9ff22ffa73bad89db73a7ce49"
PIN_COCOTB="2.0.1"
# ---------------------------------------------------------------------------

FAILED=0
ok()   { printf 'ok    %-10s %s\n' "$1" "$2"; }
fail() { printf 'FAIL  %-10s %s\n' "$1" "$2" >&2; FAILED=1; }

if [[ -z "${PYTHON_BIN:-}" && -x "$ROOT/.venv/bin/python3" ]]; then
    PYTHON_BIN="$ROOT/.venv/bin/python3"
    export PATH="$ROOT/.venv/bin:$PATH"
fi
PY="${PYTHON_BIN:-python3}"

check_avr_gcc() {
    local got
    if ! command -v avr-gcc >/dev/null 2>&1; then
        fail avr-gcc "not on PATH (pinned ${PIN_AVR_GCC}; on Ubuntu 24.04 install ${PIN_AVR_APT})"
        return
    fi
    got="$(avr-gcc -dumpversion 2>&1)" || true
    if [[ "$got" == "$PIN_AVR_GCC" ]]; then ok avr-gcc "avr-gcc $got"
    else fail avr-gcc "got '${got}', pinned '${PIN_AVR_GCC}'"; fi
}

check_avr_binutils() {
    local got
    if ! command -v avr-objcopy >/dev/null 2>&1; then
        fail binutils "avr-objcopy not on PATH (pinned ${PIN_AVR_BINUTILS})"
        return
    fi
    got="$(avr-objcopy --version 2>&1 | head -n 1)" || true
    if [[ "$got" == "GNU objcopy (GNU Binutils) ${PIN_AVR_BINUTILS}" ]]; then ok binutils "$got"
    else fail binutils "got '${got}', pinned 'GNU objcopy (GNU Binutils) ${PIN_AVR_BINUTILS}'"; fi
}

check_avr_libc() {
    local got
    if ! command -v avr-gcc >/dev/null 2>&1; then fail avr-libc "avr-gcc not on PATH (pinned ${PIN_AVR_LIBC})"; return; fi
    got="$(printf '#include <avr/version.h>\n__AVR_LIBC_VERSION_STRING__\n' | avr-gcc -E -P -x c - 2>/dev/null | tail -n 1)" || true
    got="${got%\"}"; got="${got#\"}"
    if [[ "$got" == "$PIN_AVR_LIBC" ]]; then ok avr-libc "avr-libc $got"
    else fail avr-libc "got '${got}', pinned '${PIN_AVR_LIBC}'"; fi
}

check_reference() {
    local dir="${COMPAT_REFERENCE:-$ROOT/build/avrtest}" got
    if [[ ! -x "$dir/avrtest-tiny" || ! -x "$dir/avrtest-tiny_log" ]]; then
        fail reference "not built under ${dir#"$ROOT/"}: run scripts/fetch-reference.sh (${PIN_ATEST_URL}@${PIN_ATEST_COMMIT:0:12})"
        return
    fi
    got="$(cat "$dir/COMMIT" 2>/dev/null || true)"
    if [[ "$got" != "$PIN_ATEST_COMMIT" ]]; then
        fail reference "built from '${got}', pinned ${PIN_ATEST_COMMIT}: run scripts/fetch-reference.sh"
        return
    fi
    got="$(cat "$dir/LICENSE" 2>/dev/null || true)"
    if [[ "$got" != "$PIN_ATEST_LICENSE" ]]; then
        fail reference "licenced '${got}', pinned ${PIN_ATEST_LICENSE}"
        return
    fi
    ok reference "avrtest-tiny from ${PIN_ATEST_URL##*/}@${PIN_ATEST_COMMIT:0:12}, ${PIN_ATEST_LICENSE}"
}

check_iverilog() {
    local out
    if ! command -v iverilog >/dev/null 2>&1; then fail iverilog "not on PATH (pinned ${PIN_ICARUS}; CI builds ${PIN_ICARUS_URL##*/})"; return; fi
    out="$(iverilog -V 2>&1 | head -n 1)" || true
    if [[ "$out" == *"version ${PIN_ICARUS} "* ]]; then ok iverilog "$out"
    else fail iverilog "got '${out}', pinned 'version ${PIN_ICARUS}'"; fi
}

check_cocotb() {
    local got
    got="$("$PY" -c 'import cocotb; print(cocotb.__version__)' 2>/dev/null || true)"
    if [[ -z "$got" ]]; then fail cocotb "not importable by $PY (pinned ${PIN_COCOTB})"
    elif [[ "$got" == "$PIN_COCOTB" ]]; then ok cocotb "$got"
    else fail cocotb "got ${got}, pinned ${PIN_COCOTB}"; fi
}

pins() {
    printf '%s="%s"\n' PIN_AVR_GCC "$PIN_AVR_GCC"
    printf '%s="%s"\n' PIN_AVR_BINUTILS "$PIN_AVR_BINUTILS"
    printf '%s="%s"\n' PIN_AVR_LIBC "$PIN_AVR_LIBC"
    printf '%s="%s"\n' PIN_AVR_APT "$PIN_AVR_APT"
    printf '%s="%s"\n' PIN_ATEST_URL "$PIN_ATEST_URL"
    printf '%s="%s"\n' PIN_ATEST_COMMIT "$PIN_ATEST_COMMIT"
    printf '%s="%s"\n' PIN_ATEST_LICENSE "$PIN_ATEST_LICENSE"
    printf '%s="%s"\n' PIN_ICARUS "$PIN_ICARUS"
    printf '%s="%s"\n' PIN_ICARUS_URL "$PIN_ICARUS_URL"
    printf '%s="%s"\n' PIN_ICARUS_SHA256 "$PIN_ICARUS_SHA256"
    printf '%s="%s"\n' PIN_COCOTB "$PIN_COCOTB"
}

case "${1:-}" in
    --pins)         pins; exit 0 ;;
    --check)        check_avr_gcc; check_avr_binutils; check_avr_libc; check_reference; check_iverilog; check_cocotb ;;
    --check-compat) check_avr_gcc; check_avr_binutils; check_avr_libc; check_reference ;;
    --check-core)   check_avr_gcc; check_avr_binutils; check_avr_libc; check_iverilog; check_cocotb ;;
    --check-cocotb) check_iverilog; check_cocotb ;;
    *) echo "usage: $0 --check | --check-compat | --check-core | --check-cocotb | --pins" >&2; exit 2 ;;
esac
if [[ "$FAILED" -ne 0 ]]; then
    echo "environment does not match the pins in scripts/setup-env.sh" >&2
    exit 1
fi
echo "environment matches the pins"
