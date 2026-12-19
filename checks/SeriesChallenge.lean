import Mathlib

-- Comparator reads this specification separately from the solution.
-- Only this challenge uses holes. FromSeries.lean must never import it.
namespace FromSeries

def Continues (f : ℂ → ℂ) : Prop :=
  DifferentiableOn ℂ f {1}ᶜ ∧
  ∀ s : ℂ, 1 < s.re → HasSum (fun n : ℕ => 1 / ((n + 1 : ℕ) : ℂ) ^ s) (f s)

theorem continuation :
    ∃ f, Continues f ∧ ∀ g, Continues g → Set.EqOn g f {1}ᶜ := by sorry

theorem onLine (f : ℂ → ℂ) (hf : Continues f) :
    ∀ s : ℂ, f s = 0 → (¬∃ n : ℕ, s = -2 * (n + 1)) → s ≠ 1 → s.re = 1 / 2 := by sorry

end FromSeries
