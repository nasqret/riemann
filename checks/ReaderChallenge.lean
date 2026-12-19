import Mathlib.NumberTheory.LSeries.RiemannZeta

-- The only import is Mathlib. Check the exact target in a small context.
example : RiemannHypothesis =
    (∀ s : ℂ, riemannZeta s = 0 →
      (¬∃ n : ℕ, s = -2 * ((n : ℂ) + 1)) → s ≠ 1 → s.re = (1 : ℝ) / 2) := rfl

-- This is a question for Comparator. Main must provide its own proof.
theorem riemannHypothesis : RiemannHypothesis := by sorry
