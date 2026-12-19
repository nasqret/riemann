#!/bin/sh
# A positive control first. An unrelated error must not count as a rejection.
set -eu
cd "$(dirname "$0")/.."
export LEAN_PATH="$PWD/.build"
mkdir -p .build
lean -o .build/RiemannHypothesis.olean RiemannHypothesis.lean
cat > .build/TrueLine.lean <<'LEAN'
import RiemannHypothesis
example : RiemannHypothesis =
    (∀ s : ℂ, riemannZeta s = 0 → (¬∃ n : ℕ, s = -2 * (n + 1)) →
      s ≠ 1 → s.re = 1 / 2) := rfl
LEAN
lean .build/TrueLine.lean
echo 'Original statement accepted.'
sed 's|1 / 2|1 / 3|' .build/TrueLine.lean > .build/FalseLine.lean
if lean .build/FalseLine.lean > .build/rejected.log 2>&1; then
  echo 'ERROR: changed statement accepted' >&2
  exit 1
fi
cat .build/rejected.log
grep -q 'rfl' .build/rejected.log
grep -q '1 / 3' .build/rejected.log
echo 'Control passed. Lean rejected the changed conclusion as expected.'
