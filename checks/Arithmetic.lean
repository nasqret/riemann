import Arithmetic
open Lagarias

example : sigma 6 = 12 := by decide +kernel
example : harmonic 6 = 49 / 20 := by decide +kernel
example : sigma 1 = bound (harmonic 1) 3 := by decide +kernel
example : ¬sigma 6 < bound (harmonic 6) 4 := by decide +kernel
example : sigma 6 < bound (harmonic 6) 5 := by decide +kernel
#print axioms Lagarias.RH
