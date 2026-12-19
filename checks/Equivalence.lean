import checks.Comparison

/-!
The three analytic inputs below are propositions in the reference number
system. No axiom is added. The final theorem takes these inputs as arguments.
-/
noncomputable section
namespace Comparison

local notation "ℂₕ" => Hasse.Complex
attribute [local instance_reducible, local instance] Complex.instSub

/-- Finite sums with indices 0 through n−1. -/
def sum {A : Type} [OfNat A 0] [Add A] (f : ℕ → A) : ℕ → A
  | 0 => 0
  | n+1 => sum f n + f n

def SumsTo (f : ℕ → ℂ) (z : ℂ) : Prop := ConvergesC (sum f) z

def logTerm (k j : ℕ) : Rat :=
  ((k : Rat) / ↑(k + 1)) ^ (j + 1) / ↑(j + 1)

def expTerm (z : ℂ) : ℕ → ℂ
  | 0 => 1
  | n+1 => expTerm z n * z / (↑(n+1) : ℂ)

def diff (f : ℕ → ℂ) : ℕ → ℕ → ℂ
  | 0, k => f k
  | n+1, k => diff f n k - diff f n (k+1)

def power (s : ℂ) (k : ℕ) : ℂ :=
  Complex.exp ((1 - s) * Complex.ofReal (Real.log (↑(k+1) : ℝ)))

def row (s : ℂ) (n : ℕ) : ℂ := diff (power s) n 0 / (↑(n+1) : ℂ)

/-- The series for −log(1−t) at t = k/(k+1). -/
def LogSeries : Prop :=
  ∀ k : ℕ, RatConverges (sum (logTerm k)) (Real.log (↑(k+1) : ℝ))

/-- The Taylor series of the complex exponential. -/
def ExpSeries : Prop :=
  ∀ z : ℂ, SumsTo (expTerm z) (Complex.exp z)

/-- Hasse's expansion of (s−1)ζ(s), in the order of its outer partial sums. -/
def HasseSeries : Prop :=
  ∀ s : ℂ, s ≠ 1 → ∃ z, SumsTo (row s) z ∧ z / (s - 1) = riemannZeta s

theorem map_sum (f : ℕ → ℂₕ) (g : ℕ → ℂ) (h : ∀ n, toComplex (f n) = g n) (n : ℕ) :
    toComplex (Hasse.Complex.partialSum f n) = sum g n := by
  induction n with
  | zero => exact complex_zero
  | succ n ih => rw [Hasse.Complex.partialSum, sum, complex_add, ih, h]

theorem map_series (f : ℕ → ℂₕ) (g : ℕ → ℂ) (h : ∀ n, toComplex (f n) = g n)
    {z : ℂ} (hz : SumsTo g z) : toComplex (Hasse.Complex.series f) = z := by
  apply limitC_correct (u := Hasse.Complex.partialSum f)
  rw [funext (map_sum f g h)]
  exact hz

theorem map_log (hl : LogSeries) (k : ℕ) :
    toComplex (Hasse.Complex.logSucc k) = Complex.ofReal (Real.log (↑(k+1) : ℝ)) := by
  have he : Hasse.Complex.partialSum (logTerm k) = sum (logTerm k) := by
    funext n
    induction n with
    | zero => rfl
    | succ n ih => rw [Hasse.Complex.partialSum, sum, ih]
  apply Complex.ext
  · change toReal (Hasse.Real.limitRat (Hasse.Complex.partialSum (logTerm k))) = _
    rw [he]
    exact limitRat_correct (hl k)
  · exact map_zero

theorem map_exp (he : ExpSeries) (z : ℂₕ) :
    toComplex (Hasse.Complex.exp z) = Complex.exp (toComplex z) := by
  refine map_series (Hasse.Complex.expTerm z) _ ?_ (he (toComplex z))
  intro n
  induction n with
  | zero => exact complex_one
  | succ n ih =>
    rw [Hasse.Complex.expTerm, expTerm, complex_div, complex_mul, ih]
    exact congrArg (fun q : ℂ => expTerm (toComplex z) n * toComplex z / q) (complex_nat (n+1))

theorem map_diff (f : ℕ → ℂₕ) (g : ℕ → ℂ) (h : ∀ k, toComplex (f k) = g k) (n k : ℕ) :
    toComplex (Hasse.difference f n k) = diff g n k := by
  induction n generalizing k with
  | zero => exact h k
  | succ n ih =>
    rw [Hasse.difference, diff, complex_sub, ih, ih]

theorem zeta_eq (hl : LogSeries) (he : ExpSeries) (hs : HasseSeries)
    (s : ℂₕ) (h1 : s ≠ 1) :
    toComplex (Hasse.riemannZeta s) = riemannZeta (toComplex s) := by
  have hn : toComplex s ≠ 1 := fun h => h1 (toComplex_injective (h.trans complex_one.symm))
  obtain ⟨z, hz, eq⟩ := hs (toComplex s) hn
  let f (k : ℕ) := Hasse.Complex.exp ((1 - s) * Hasse.Complex.logSucc k)
  have hf (k : ℕ) : toComplex (f k) = power (toComplex s) k := by
    unfold f power
    rw [map_exp he, complex_mul, complex_sub, complex_one, map_log hl]
  let term (n : ℕ) := Hasse.difference f n 0 / Hasse.Complex.ofNat (n+1)
  have ht (n : ℕ) : toComplex (term n) = row (toComplex s) n := by
    unfold term row
    rw [complex_div, map_diff _ _ hf]
    exact congrArg (fun q : ℂ => diff (power (toComplex s)) n 0 / q) (complex_nat (n+1))
  rw [Hasse.riemannZeta, if_neg h1]
  change toComplex (Hasse.Complex.series term / (s - 1)) = _
  rw [complex_div, map_series _ _ ht hz, complex_sub, complex_one, eq]

theorem equal_iff (s t : ℂₕ) : toComplex s = toComplex t ↔ s = t :=
  ⟨toComplex_injective, congrArg toComplex⟩

theorem pole_iff (s : ℂₕ) : toComplex s ≠ 1 ↔ s ≠ 1 := by
  simp only [Ne, ← complex_one, equal_iff]

theorem trivial_iff (s : ℂₕ) :
    (∃ n : ℕ, toComplex s = -2 * (n + 1)) ↔ (∃ n : ℕ, s = -2 * (n + 1)) := by
  apply exists_congr
  intro n
  have map : toComplex (-2 * (n + 1)) = -2 * (n + 1) := by
    rw [complex_mul, complex_neg, complex_two, complex_add, complex_nat, complex_one]
  rw [← map, equal_iff]

theorem line_iff (s : ℂₕ) :
    (toComplex s).re = 1 / 2 ↔ s.re = 1 / 2 := by
  have map : toReal (1 / 2) = 1 / 2 := by rw [map_div, map_one, map_two]
  change toReal s.re = 1 / 2 ↔ _
  rw [← map]
  exact ⟨toReal_injective, congrArg toReal⟩

/-- Only zeros outside the two exclusions matter. -/
theorem transfer
    (hz : ∀ s : ℂₕ, s ≠ 1 → (¬∃ n : ℕ, s = -2 * (n + 1)) →
      (riemannZeta (toComplex s) = 0 ↔ Hasse.riemannZeta s = 0)) :
    Hasse.RiemannHypothesis ↔ RiemannHypothesis := by
  constructor
  · intro h z hzero ht hp
    obtain ⟨s, rfl⟩ := toComplex_surjective z
    have h1 := (pole_iff s).mp hp
    have hn := mt (trivial_iff s).mpr ht
    exact (line_iff s).mpr (h s ((hz s h1 hn).mp hzero) hn h1)
  · intro h s hzero ht hp
    exact (line_iff s).mp (h (toComplex s) ((hz s hp ht).mpr hzero)
      (mt (trivial_iff s).mp ht) ((pole_iff s).mpr hp))

/-- The two concrete definitions, with exactly the three stated analytic inputs. -/
theorem equivalent (hl : LogSeries) (he : ExpSeries) (hs : HasseSeries) :
    Hasse.RiemannHypothesis ↔ RiemannHypothesis := by
  apply transfer
  intro s h1 _
  rw [← zeta_eq hl he hs s h1, ← complex_zero, equal_iff]

end Comparison
#print axioms Comparison.equivalent
#check Comparison.equivalent
