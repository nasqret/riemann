#!/bin/bash
# Use only on a fresh isolated Linux host. Requires curl, sha256sum, zstd, elan, bwrap and Python.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
[[ $(uname -s) == Linux ]] || { echo 'This large replay needs Linux.' >&2; exit 1; }
mkdir -p .build
work=$(mktemp -d "$root/.build/exports.XXXXXXXX")
echo "Replay folder: $work"
python3 scripts/audit.py
cd "$work"
printf '%s\n' leanprover/lean4:v4.35.0 > lean-toolchain
cp "$root/evidence/compact/comparator.json" .
base=https://math.mit.edu/~drew/shortgrh
for f in challenge.ndjson.zst compact-solution.ndjson.zst; do
  curl -fLSs --proto '=https' --proto-redir '=https' "$base/$f" -o "$f"
done
sha256sum -c <<'HASHES'
ddc9f046c1f4f60954fad7e903075016488385fdccd3f571495a6250b7a15a05  challenge.ndjson.zst
d558294b0c2c659b76118cc8af8aa24c42464a22e1c0180440fa46997a4518c3  compact-solution.ndjson.zst
HASHES
zstd -dc challenge.ndjson.zst > challenge.ndjson
zstd -dc compact-solution.ndjson.zst > solution.ndjson
test "$(wc -c < challenge.ndjson)" -eq 354827875
test "$(wc -c < solution.ndjson)" -eq 5172274528
sha256sum -c <<'HASHES'
20eb99a04b40f6afe1b44931e7ee82b15208542517dc588ace9634acffc41694  challenge.ndjson
ab7b4223b9bd748a1aa68bdb63afb6d6264121fc834aadba7ba3d3796c32115b  solution.ndjson
HASHES
sha256sum *.ndjson *.zst > inputs.sha256
"$root/scripts/judge.sh" "$work" --challenge-from-export "$work/challenge.ndjson" \
  --solution-from-export "$work/solution.ndjson"
