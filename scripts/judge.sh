#!/bin/bash
# Called in a prepared directory with the toolchain pinned. Never disable the sandbox.
set -euo pipefail
out=$1
shift
here=$(cd "$(dirname "$0")" && pwd)
[[ $(uname -s) == Linux ]] || { echo 'Comparator needs a Linux sandbox.' >&2; exit 1; }
ulimit -s unlimited
unset COMPARATOR_BWRAP LEAN_PATH LEAN_SRC_PATH
prefix=$(lean --print-prefix)
export PATH="$prefix/bin:$PATH"
lean --version | tee "$out/version.txt"
grep -Fq 'version 4.35.0,' "$out/version.txt"
lake --version >> "$out/version.txt"
uname -sm >> "$out/version.txt"
# Resolve even the configurable nanoda invocation to the toolchain directory.
(
  cd "$prefix/bin"
  sha256sum lean lake leanexport leanchecker leanchecker-paranoid lean4lean nanoda_bin con-leche con-ron
) > "$out/tools.sha256"
cp comparator.json "$out/targets.json"
sha256sum comparator.json > "$out/config.sha256"
command -v bwrap > "$out/sandbox.txt"
bwrap --version >> "$out/sandbox.txt"
printf '%q ' lake comparator --paranoid "$@" > "$out/command.txt"
printf '\n' >> "$out/command.txt"
# Keep the real exit status. Failure, interruption or a malformed transcript must fail.
set +e
lake comparator --paranoid "$@" 2>&1 | tee "$out/comparator.log"
rc=("${PIPESTATUS[@]}")
set -e
echo "${rc[0]}" > "$out/exit.txt"
[[ ${rc[0]} == 0 && ${rc[1]} == 0 ]]
python3 "$here/audit.py" --log "$out/comparator.log"
echo "Comparator returned zero. Review $out/targets.json, tools.sha256, exit.txt and comparator.log."
