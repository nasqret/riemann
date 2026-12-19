#!/bin/sh
# A toy run. All files are generated in a new directory isolated from the RH files.
set -eu
cd "$(dirname "$0")/.."
mkdir -p .build
work=$(mktemp -d "$PWD/.build/kernel-demo.XXXXXXXX")
export LEAN_PATH="$work"
unset LEAN_SRC_PATH
lean --version
lean -o "$work/RiemannHypothesis.olean" RiemannHypothesis.lean
leanchecker --fresh --verbose RiemannHypothesis
echo 'Fresh replay of the small definition returned 0.'
cd "$work"
cat > Sound.lean <<'LEAN'
theorem onePlusOne : (1 : Nat) + 1 = 2 := rfl
#print axioms onePlusOne
LEAN
sed 's/= 2/= 3/' Sound.lean > Wrong.lean
cat > Assumed.lean <<'LEAN'
axiom pretend : (1 : Nat) + 1 = 3
theorem followsFromPretend : (1 : Nat) + 1 = 3 := pretend
#print axioms followsFromPretend
LEAN
lean Sound.lean > good.txt
cat good.txt
grep -Fq "'onePlusOne' does not depend on any axioms" good.txt
if lean Wrong.lean > bad.txt 2>&1; then
  echo 'Unexpected acceptance of the changed proof.' >&2
  exit 1
fi
cat bad.txt
grep -Fq 'Type mismatch' bad.txt
grep -Fq 'rfl' bad.txt
grep -Fq '1 + 1 = 3' bad.txt
lean Assumed.lean > assumed.txt
cat assumed.txt
grep -Fq "'followsFromPretend' depends on axioms: [pretend]" assumed.txt
echo 'Controls passed. Lean rejected the bad proof and exposed the added assumption.'
