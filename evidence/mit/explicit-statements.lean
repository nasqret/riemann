import Statements

/-! Prints the five statements as Lean elaborates them, with nothing hidden.
Run in either edition's folder with `lake env lean explicit-statements.lean`. -/

set_option pp.all true
set_option format.width 110

#print RiemannHypothesis
#print RiemannZetaZerosOnLine
#print DirichletLNonvanishingRightOfHalf
#print DirichletLZerosOnLine
#print PrimitiveDirichletLZerosOnLine
