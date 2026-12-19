import Mathlib
import Main

/-!
Run inside the compact proof project at 72fead10, with Lean 4.35.0.
The series and identity-theorem arguments adapt Carlos Toledo's Textbook.lean
(7a598256, MIT, copyright 2026 Carlos Toledo, see evidence/Toledo-LICENSE.txt).
Only the last theorem uses the published proof of RH.
-/

namespace FromSeries

/-- A continuation is analytic off 1 and really sums the series on the right. -/
def Continues (f : ℂ → ℂ) : Prop :=
  DifferentiableOn ℂ f {1}ᶜ ∧
  ∀ s : ℂ, 1 < s.re → HasSum (fun n : ℕ => 1 / ((n + 1 : ℕ) : ℂ) ^ s) (f s)

/-- Mathlib indexes an L-series from zero with a zero initial term. Drop it. -/
private theorem removeZero {a : ℕ → ℂ} {s z : ℂ} (h : LSeriesHasSum a s z) :
    HasSum (fun n : ℕ => a (n + 1) / ((n + 1 : ℕ) : ℂ) ^ s) z := by
  have tail : HasSum (fun n : ℕ => LSeries.term a s (n + 1))
      (z - ∑ i ∈ Finset.range 1, LSeries.term a s i) := (hasSum_nat_add_iff' 1).mpr h
  rw [Finset.sum_range_one, LSeries.term_zero, sub_zero] at tail
  convert tail using 2 with n
  rw [LSeries.term_of_ne_zero (Nat.succ_ne_zero n)]

theorem existsZeta : Continues riemannZeta := by
  refine ⟨differentiableOn_riemannZeta, ?_⟩
  intro s hs
  simpa using removeZero (LSeriesHasSum_one hs)

/-- Agreement near 2 forces agreement throughout the punctured plane. -/
theorem unique {f : ℂ → ℂ} (hf : Continues f) : Set.EqOn f riemannZeta {1}ᶜ := by
  have connected : IsPreconnected ({1}ᶜ : Set ℂ) :=
    (isConnected_compl_singleton_of_one_lt_rank
      (by rw [Complex.rank_real_complex]; exact_mod_cast Nat.one_lt_two) (1 : ℂ)).isPreconnected
  have point : (2 : ℂ) ∈ ({1}ᶜ : Set ℂ) := Set.mem_compl_singleton_iff.mpr (by norm_num)
  refine (hf.1.analyticOnNhd isOpen_compl_singleton).eqOn_of_preconnected_of_eventuallyEq
    analyticOn_riemannZeta connected point ?_
  have region : IsOpen {s : ℂ | 1 < s.re} := isOpen_lt continuous_const Complex.continuous_re
  have inside : (2 : ℂ) ∈ {s : ℂ | 1 < s.re} := by simp only [Set.mem_setOf_eq]; norm_num
  filter_upwards [region.mem_nhds inside] with s hs
  exact (hf.2 s hs).unique (existsZeta.2 s hs)

/-- Existence and uniqueness use no assumption about zeros. -/
theorem continuation :
    ∃ f, Continues f ∧ ∀ g, Continues g → Set.EqOn g f {1}ᶜ :=
  ⟨riemannZeta, existsZeta, fun _ hg => unique hg⟩

/-- RH for every continuation of the familiar series. -/
theorem onLine (f : ℂ → ℂ) (hf : Continues f) :
    ∀ s : ℂ, f s = 0 → (¬∃ n : ℕ, s = -2 * (n + 1)) → s ≠ 1 → s.re = 1 / 2 := by
  intro s hz hn hp
  have equal : f s = riemannZeta s := unique hf (Set.mem_compl_singleton_iff.mpr hp)
  exact riemannHypothesis s (equal.symm.trans hz) hn hp

end FromSeries

#print axioms FromSeries.continuation
#print axioms FromSeries.onLine
