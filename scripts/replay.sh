#!/bin/bash
# Linux, Lean via elan, git, sha256sum, tar, bubblewrap. This is a large build.
# A fresh directory for each run keeps published and extended verdicts separate.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
rev=72fead102f663d5c7a407964a13dc0cf9d977207
mode=${1:-published}
case "$mode" in published|reader|series) ;; *) echo 'Usage: scripts/replay.sh [published|reader|series] [--prepare|--from-source]' >&2; exit 2;; esac
case "${2-}" in --prepare|--from-source|'') ;; *) exit 2;; esac
mkdir -p .build
work=$(mktemp -d "$root/.build/$mode.XXXXXXXX")
echo "Replay folder: $work"
git init -q "$work/source"
git -C "$work/source" fetch --no-tags --depth=1 "${REPLAY_SOURCE:-https://github.com/lsernau/grh-lean.git}" "$rev"
test "$(git -C "$work/source" rev-parse FETCH_HEAD)" = "$rev"
git -C "$work/source" archive FETCH_HEAD grh-compact | tar -xf - -C "$work"
# Compare every archived file against the clean upstream tree before compiling.
mkdir "$work/kit"
tar -xzf "$root/evidence/compact/grh-compact.tar.gz" -C "$work/kit"
diff -qr "$work/kit/grh-compact" "$work/grh-compact"
echo 'The bundled compact proof matches the pinned Git tree.'
cd "$work/grh-compact"
test "$(cat lean-toolchain)" = 'leanprover/lean4:v4.35.0'
grep -q '56a005855ea17e0b0958f73ec801ae140b0a1679' lake-manifest.json
cat > "$work/inputs.sha256" <<'HASHES'
e831c518e29e2f1bc06965cda6fed7a8ea77740915c64fdbb96639126ff1c013  src/Main.lean
b729a3ccbc3290cf9d9356d8dd8009ad19b5bad10bb50d5a4711ff3d5133b055  Challenge.lean
af227d4d6a09bd1449d297a745a7a28d1ecd22ecf85ec62deb2825bd0f164304  comparator.json
HASHES
if command -v shasum >/dev/null; then
  shasum -a 256 -c "$work/inputs.sha256"
else
  sha256sum -c "$work/inputs.sha256"
fi
if [[ $mode == reader ]]; then
  cp "$root/checks/ReaderChallenge.lean" .
  cp "$root/checks/reader.json" comparator.json
  cat >> lakefile.toml <<'LIBS'

[[lean_lib]]
name = "ReaderChallenge"
srcDir = ".."
LIBS
elif [[ $mode == series ]]; then
  cp "$root/FromSeries.lean" src/
  cp "$root/checks/SeriesChallenge.lean" .
  cp "$root/checks/series.json" comparator.json
  cat >> lakefile.toml <<'LIBS'

[[lean_lib]]
name = "FromSeries"

[[lean_lib]]
name = "SeriesChallenge"
srcDir = ".."
LIBS
fi
cat comparator.json
if [[ ${2-} == --prepare ]]; then exit 0; fi
test "$(uname -s)" = Linux || { echo 'Run the sandboxed check on Linux.' >&2; exit 1; }
ulimit -s unlimited
unset LEAN_PATH LEAN_SRC_PATH COMPARATOR_BWRAP
lean --version | grep -F 'version 4.35.0,'
cp lake-manifest.json "$work/deps.json"
printf '%s\n' "$rev" > "$work/git-revision.txt"
if [[ ${2-} == --from-source ]]; then
  export MATHLIB_NO_CACHE_ON_UPDATE=1
  echo 'No cache command. Building dependencies from source in a fresh checkout.'
else
  lake exe cache get
fi
lake build Main 2>&1 | tee "$work/build.log"
cmp "$work/deps.json" lake-manifest.json
python3 - <<'PINS'
import subprocess,json
from pathlib import Path
for pkg in json.loads(Path('lake-manifest.json').read_text())['packages']:
    path = Path('.lake/packages') / pkg['name']
    rev = subprocess.check_output(['git','-C',str(path),'rev-parse','HEAD'],text=True).strip()
    if rev != pkg['rev']:
        raise SystemExit('Wrong dependency revision: '+pkg['name'])
    print(pkg['name'], rev)
PINS
cmp .lake/packages/mathlib/Mathlib/NumberTheory/LSeries/RiemannZeta.lean "$root/evidence/compact/RiemannZeta.lean"
lake env lean scripts/PrintAxioms.lean | tee "$work/axioms.txt"
python3 "$root/scripts/audit.py" --axioms "$work/axioms.txt"
lake env lean "$root/evidence/mit/explicit-statements.lean" > "$work/statements.txt"
cmp "$work/statements.txt" "$root/evidence/mit/explicit-statements.out"
if [[ $mode == series ]]; then
  lake env lean src/FromSeries.lean | tee "$work/series-axioms.txt"
fi
"$root/scripts/judge.sh" "$work"
