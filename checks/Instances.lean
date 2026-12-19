import Explain
import Hasse
import reference.RiemannHypothesis

/-- Substituting the concrete reference symbols reproduces its exact proposition. -/
theorem reference_statement :
    Explain.RH riemannZeta Complex.re = RiemannHypothesis := rfl

/-- Substituting the symbols of the standalone construction does the same. -/
theorem hasse_statement :
    Explain.RH Hasse.riemannZeta Hasse.Complex.re = Hasse.RiemannHypothesis := rfl

#print axioms reference_statement
#print axioms hasse_statement
