import RiemannHypothesis

-- Check the original binder form and the inferred cast on the index.
example : RiemannHypothesis =
    (∀ (s : ℂ) (_ : riemannZeta s = 0) (_ : ¬∃ n : ℕ, s = -2 * (n + 1)) (_ : s ≠ 1),
      s.re = 1 / 2) := rfl

example : RiemannHypothesis =
    (∀ s : ℂ, riemannZeta s = 0 → (¬∃ n : ℕ, s = -2 * ((n : ℂ) + 1)) →
      s ≠ 1 → s.re = (1 : ℝ) / 2) := rfl

example : riemannZeta 1 = 0 := by simp [riemannZeta]
example (f : ℕ → ℂ) : difference f 2 0 = (f 0 - f 1) - (f 1 - f 2) := rfl
example : (Complex.logSucc 0).im = 0 := rfl
example : Complex.partialSum (fun n => n : ℕ → ℕ) 5 = 10 := rfl
example (x : ℝ) : Quot.mk sameLimit x.rep = x := Classical.choose_spec (Quot.exists_rep x)

example (q : ℚ) : Real.limitRat (fun _ => q) = Real.ofRat q := by
  have hc : Cauchy (fun _ => q) := by
    intro ε hε
    exact ⟨0, fun _ _ _ _ => by rwa [Rat.sub_self, Rat.abs_zero]⟩
  unfold Real.limitRat
  rw [dif_pos hc]
  rfl

#print RiemannHypothesis
#print axioms RiemannHypothesis
