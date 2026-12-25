#!/usr/bin/env bash
# Fetch the program SRAM's views at the commit pinned in
# layout/macro-views.lock.json and verify each file against its sha256.
#
#   layout/fetch-sram-views.sh
#
# Writes build/sram/ (Git ignores it). A file that is already there with the
# pinned hash is not downloaded again. The timing views are then copied into
# lib/ with the loads the timing estimate assumes (spec/timing-estimate/
# README.md): 200 fF on every input, because the views declare no pin
# capacitance, and a 100 fF limit on every Q, where their table ends. Those
# copies are what the requests time; pinned/ keeps the files as committed
# upstream. SRAM_VIEWS_BASE_URL overrides the source, for a file:// mirror.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/build/sram"
BASE="${SRAM_VIEWS_BASE_URL:-https://raw.githubusercontent.com/2AMLogic/gf180-sram}"

command -v curl >/dev/null || { echo "fetch-sram-views: curl is not on PATH" >&2; exit 1; }
mapfile -t ENTRIES < <(python3 - "$ROOT/layout/macro-views.lock.json" <<'PY'
import json, sys
lock = json.load(open(sys.argv[1]))
print(lock["commit"])
for f in lock["files"]:
    print(f["upstream"], f["dest"], f["sha256"], sep="\t")
PY
)

mkdir -p "$OUT"
failed=0
for entry in "${ENTRIES[@]:1}"; do
    IFS=$'\t' read -r upstream dest sha <<<"$entry"
    file="$OUT/$dest"
    if [[ -f "$file" && "$(sha256sum "$file" | cut -d' ' -f1)" == "$sha" ]]; then
        continue
    fi
    mkdir -p "$(dirname "$file")"
    echo "fetch-sram-views: $upstream" >&2
    curl -fsSL -o "$file.part" "$BASE/${ENTRIES[0]}/$upstream"
    got="$(sha256sum "$file.part" | cut -d' ' -f1)"
    if [[ "$got" != "$sha" ]]; then
        echo "fetch-sram-views: $upstream at ${ENTRIES[0]} hashes to $got, the lock pins $sha" >&2
        rm -f "$file.part"
        failed=1
        continue
    fi
    mv -f "$file.part" "$file"
done
[[ "$failed" -eq 0 ]] || exit 1

mkdir -p "$OUT/lib"
for pinned in "$OUT"/pinned/*.lib; do
    sed -e 's/direction : input;/& capacitance : 0.200;/' \
        -e 's/direction : output;/& max_capacitance : 0.100;/' \
        "$pinned" > "$OUT/lib/$(basename "$pinned")"
done
echo "fetch-sram-views: $(( ${#ENTRIES[@]} - 1 )) files of gf180-sram at ${ENTRIES[0]} verified in ${OUT#"$ROOT/"}" >&2
