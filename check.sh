#!/bin/sh
# Build all local modules from source. The large reference is opt-in.
set -eu
cd "$(dirname "$0")"
case "${1-}" in
  ""|--full) ;;
  *) echo "Usage: ./check.sh [--full]" >&2; exit 2 ;;
esac
mkdir -p .build/checks .build/reference
export LEAN_PATH="$PWD/.build"
unset LEAN_SRC_PATH
lean --version
lean -o .build/Explain.olean Explain.lean
lean -o .build/Arithmetic.olean Arithmetic.lean
lean checks/Arithmetic.lean
lean -o .build/RiemannHypothesis.olean RiemannHypothesis.lean
lean checks/Statement.lean
if [ "${1-}" != --full ]; then exit 0; fi

# Only the namespace and the scope of notation declarations change.
# Compile before importing the reference so inference cannot use its instances.
awk '
  NR == 1 { print; print "namespace Hasse"; next }
  /^notation / { print "local " $0; next }
  { print }
  END { print "end Hasse" }
' RiemannHypothesis.lean >.build/Hasse.lean
lean -R .build -o .build/Hasse.olean .build/Hasse.lean
lean -o .build/reference/RiemannHypothesis.olean reference/RiemannHypothesis.lean
lean checks/Instances.lean
lean -o .build/checks/Comparison.olean checks/Comparison.lean
lean -o .build/checks/Equivalence.olean checks/Equivalence.lean

# Read the literal RH body from the compact edition's Mathlib pin. Interpret
# that syntax in each local environment, without importing the remote proof.
for env in RiemannHypothesis reference.RiemannHypothesis; do
  {
    echo "import $env"
    echo "theorem matchesPinnedBinders : RiemannHypothesis = ("
    sed -n '/^def RiemannHypothesis : Prop :=$/ { n; p; }' evidence/compact/RiemannZeta.lean
    echo ") := rfl"
    echo "#print axioms matchesPinnedBinders"
  } > .build/Binders.lean
  echo "Checking the Mathlib 56a00585 binders in $env"
  lean .build/Binders.lean
done
