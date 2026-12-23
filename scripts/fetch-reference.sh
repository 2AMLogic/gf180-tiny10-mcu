#!/usr/bin/env bash
# Fetch and build the reference instruction-set simulator at the commit
# pinned in scripts/setup-env.sh, into build/avrtest/.
#
#   scripts/fetch-reference.sh   clone sprintersb/atest at PIN_ATEST_COMMIT and build avrtest-tiny and avrtest-tiny_log
#
# Already at the pin, it does nothing. Needs git, a C compiler (CC, default
# cc) and make; scripts/setup-env.sh --check verifies the result.
#
# The reference is GPL-2.0-or-later software. It runs as a separate program
# and nothing of it is copied into this repository: build/ is git-ignored.
# The COPYING check below is what catches a licence that is not the pinned one.
# build/avrtest/LICENSE is written from the pin, so scripts/setup-env.sh
# --check reads it only to notice a build made under an older pin.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

eval "$("$ROOT/scripts/setup-env.sh" --pins)"
[[ -n "${PIN_ATEST_URL:-}" && -n "${PIN_ATEST_COMMIT:-}" && -n "${PIN_ATEST_LICENSE:-}" ]] || { echo "PIN_ATEST_* not found in scripts/setup-env.sh" >&2; exit 1; }
URL="$PIN_ATEST_URL"
COMMIT="$PIN_ATEST_COMMIT"
LICENSE="$PIN_ATEST_LICENSE"
BUILD="${COMPAT_REFERENCE:-$ROOT/build/avrtest}"

if [[ -x "$BUILD/avrtest-tiny" && -x "$BUILD/avrtest-tiny_log" && "$(cat "$BUILD/COMMIT" 2>/dev/null)" == "$COMMIT" ]]; then
    echo "reference already built from $COMMIT under ${BUILD#"$ROOT/"}"
    exit 0
fi

for tool in git "${CC:-cc}" make; do
    command -v "$tool" >/dev/null 2>&1 || { echo "$tool is not on PATH: it is needed to build the reference" >&2; exit 1; }
done

rm -rf "$BUILD"
mkdir -p "$BUILD"
git clone -q "$URL" "$BUILD/src"
git -C "$BUILD/src" checkout -q --detach "$COMMIT"
got="$(git -C "$BUILD/src" rev-parse HEAD)"
[[ "$got" == "$COMMIT" ]] || { echo "checked out $got, pinned $COMMIT" >&2; exit 1; }
if ! head -n 3 "$BUILD/src/COPYING" | grep -q "GNU GENERAL PUBLIC LICENSE" || ! grep -q "Version 2, June 1991" "$BUILD/src/COPYING"; then
    echo "the COPYING of $URL@$COMMIT is not the GNU GPL version 2 recorded in scripts/setup-env.sh" >&2
    exit 1
fi
make -C "$BUILD/src" avrtest-tiny avrtest-tiny_log "CC=${CC:-cc}"
cp "$BUILD/src/avrtest-tiny" "$BUILD/src/avrtest-tiny_log" "$BUILD/"
cp "$BUILD/src/COPYING" "$BUILD/COPYING"
printf '%s\n' "$COMMIT" > "$BUILD/COMMIT"
printf '%s\n' "$LICENSE" > "$BUILD/LICENSE"
echo "built avrtest-tiny and avrtest-tiny_log from $URL@$COMMIT ($LICENSE) under ${BUILD#"$ROOT/"}"
