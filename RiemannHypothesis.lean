import Init.Data.Rat.Lemmas

/-!
# The Riemann hypothesis, from rational numbers to ζ

Start with the last two definitions. Work upwards to see how each symbol is built.
This file uses Lean 4.33.1 alone. It states RH using Hasse's series. Convergence
and agreement with other constructions of ζ are separate mathematical theorems.
-/

noncomputable section
open Classical

notation "ℕ" => Nat
notation "ℚ" => Rat

/-! ## 1. Real numbers as limits of rational Cauchy sequences -/

def Cauchy (a : ℕ → ℚ) : Prop :=
  ∀ ε : ℚ, 0 < ε → ∃ N, ∀ i j, N ≤ i → N ≤ j → (a i - a j).abs < ε

abbrev CauchySeq := {a : ℕ → ℚ // Cauchy a}

/-- Two sequences represent the same number when their difference tends to zero. -/
def sameLimit (a b : CauchySeq) : Prop :=
  ∀ ε : ℚ, 0 < ε → ∃ N, ∀ n, N ≤ n → (a.val n - b.val n).abs < ε

abbrev Real := Quot sameLimit
notation "ℝ" => Real

namespace Real

/-- A rational number embeds as a constant sequence. -/
def ofRat (q : ℚ) : ℝ :=
  Quot.mk sameLimit ⟨fun _ => q, by
    intro ε hε
    exact ⟨0, fun _ _ _ _ => by rwa [Rat.sub_self, Rat.abs_zero]⟩⟩

instance (n : ℕ) : OfNat ℝ n := ⟨ofRat n⟩

/-- Take the limit of a rational sequence, assigning zero if it diverges. -/
def limitRat (a : ℕ → ℚ) : ℝ :=
  if h : Cauchy a then Quot.mk sameLimit ⟨a, h⟩ else 0

/-- Choose one representative of a real number. -/
def rep (x : ℝ) : CauchySeq := choose (Quot.exists_rep x)

-- Arithmetic on representatives, followed by passage to the limit.
instance : Add ℝ := ⟨fun x y => limitRat fun n => x.rep.val n + y.rep.val n⟩
instance : Sub ℝ := ⟨fun x y => limitRat fun n => x.rep.val n - y.rep.val n⟩
instance : Mul ℝ := ⟨fun x y => limitRat fun n => x.rep.val n * y.rep.val n⟩
instance : Neg ℝ := ⟨fun x => limitRat fun n => -x.rep.val n⟩
instance : Div ℝ := ⟨fun x y =>
  if y = 0 then 0 else limitRat fun n => x.rep.val n / y.rep.val n⟩

/-- Pick a term in the tail where the oscillation is less than 1/(n+1). -/
def approx (x : ℝ) (n : ℕ) : ℚ :=
  let ε := (↑(n + 1) : ℚ)⁻¹
  have pos : 0 < ε := Rat.inv_pos.mpr (Rat.natCast_pos.mpr (Nat.succ_pos n))
  x.rep.val (choose (x.rep.property ε pos))

/-- For a convergent sequence, one rational approximation per term suffices. -/
def limit (x : ℕ → ℝ) : ℝ := limitRat fun n => (x n).approx n

end Real

/-! ## 2. Complex arithmetic and infinite series -/

structure Complex where
  re : ℝ
  im : ℝ

notation "ℂ" => Complex

namespace Complex

def ofNat (n : ℕ) : ℂ := ⟨Real.ofRat n, 0⟩
instance : NatCast ℂ := ⟨ofNat⟩
instance (n : ℕ) : OfNat ℂ n := ⟨ofNat n⟩

instance : Add ℂ := ⟨fun z w => ⟨z.re + w.re, z.im + w.im⟩⟩
instance : Sub ℂ := ⟨fun z w => ⟨z.re - w.re, z.im - w.im⟩⟩
instance : Neg ℂ := ⟨fun z => ⟨-z.re, -z.im⟩⟩
instance : Mul ℂ := ⟨fun z w =>
  ⟨z.re * w.re - z.im * w.im, z.re * w.im + z.im * w.re⟩⟩
instance : Div ℂ := ⟨fun z w =>
  let d := w.re * w.re + w.im * w.im
  ⟨(z.re * w.re + z.im * w.im) / d, (z.im * w.re - z.re * w.im) / d⟩⟩

/-- Sum the first N terms, starting at index zero. -/
def partialSum {α : Type} [OfNat α 0] [Add α] (f : ℕ → α) : ℕ → α
  | 0 => 0
  | n + 1 => partialSum f n + f n

/-- Sum a complex series by taking limits of both coordinates. -/
def series (f : ℕ → ℂ) : ℂ :=
  let S := partialSum f
  ⟨Real.limit (fun n => (S n).re), Real.limit (fun n => (S n).im)⟩

/-- The nth term zⁿ/n! of the exponential series. -/
def expTerm (z : ℂ) : ℕ → ℂ
  | 0 => 1
  | n + 1 => expTerm z n * z / ofNat (n + 1)

def exp (z : ℂ) : ℂ := series (expTerm z)

/-- log(k+1) = ∑_{j≥1} tʲ/j, with t = k/(k+1) in [0,1). -/
def logSucc (k : ℕ) : ℂ :=
  let t : ℚ := (k : ℚ) / ↑(k + 1)
  let term (j : ℕ) : ℚ := t ^ (j + 1) / ↑(j + 1)
  ⟨Real.limitRat (partialSum term), 0⟩

end Complex

/-! ## 3. Hasse's formula and the hypothesis -/

open Complex

/-- At k = 0 the nth difference is ∑_{k=0}^n (−1)ᵏ binom(n,k) f(k). -/
def difference (f : ℕ → ℂ) : ℕ → ℕ → ℂ
  | 0, k => f k
  | n + 1, k => difference f n k - difference f n (k + 1)

/--
For s ≠ 1, Hasse's series gives
  ζ(s) = (1/(s−1)) ∑_{n≥0} (1/(n+1)) ∑_{k=0}^n (−1)ᵏ binom(n,k) (k+1)^(1−s).

See [Guillera and Sondow, Theorem 2.2](https://arxiv.org/pdf/math/0506319#page=5),
equation (23) with u = 1.
The pole is assigned zero and is explicitly excluded below.
-/
def riemannZeta (s : ℂ) : ℂ :=
  if s = 1 then 0 else
    let f (k : ℕ) := exp ((1 - s) * logSucc k)  -- (k+1)^(1−s)
    series (fun n => difference f n 0 / ofNat (n + 1)) / (s - 1)

/-- Every nontrivial zero of ζ has real part 1/2. (Wikidata Q205966.) -/
def RiemannHypothesis : Prop :=
  ∀ s : ℂ,
    riemannZeta s = 0 →
    (¬∃ n : ℕ, s = -2 * (n + 1)) →
    s ≠ 1 →
    s.re = 1 / 2

end
