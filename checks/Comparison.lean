import Hasse
import reference.RiemannHypothesis

/-!
Identify the two completions of the rationals. The small file is compiled
inside the namespace Hasse so that its names can coexist with the reference.
-/
noncomputable section
namespace Comparison
open Classical

local notation "ℝₕ" => Hasse.Real
local notation "ℂₕ" => Hasse.Complex
local notation "ab" => @abs Rat Rat.instLattice Rat.addGroup
local notation "ratRing" => @DivisionRing.toRing Rat Rat.instDivisionRing

abbrev Seq := @CauSeq Rat Rat.instField Rat.linearOrder Rat.instIsStrictOrderedRing
  Rat ratRing ab

theorem abs_eq (x : Rat) : ab x = x.abs := by
  change max x (-x) = x.abs
  rw [Rat.max_def]
  rcases Rat.le_total (a := 0) (b := x) with h | h
  · rw [Rat.abs_of_nonneg h]
    have hn := Rat.neg_le_neg h
    rw [Rat.neg_zero] at hn
    split
    · exact Rat.le_antisymm (Rat.le_trans hn h) (by assumption)
    · rfl
  · rw [Rat.abs_of_nonpos h]
    have hn := Rat.neg_le_neg h
    rw [Rat.neg_zero] at hn
    exact if_pos (Rat.le_trans h hn)

def pack (x : Hasse.CauchySeq) : Seq :=
  ⟨x.val, by
    intro ε hε
    obtain ⟨N, hN⟩ := x.property ε hε
    refine ⟨N, fun j hj => ?_⟩
    rw [abs_eq]
    exact hN j N hj (Nat.le_refl N)⟩

theorem cauchy (x : Seq) : Hasse.Cauchy x.val := by
  intro ε hε
  obtain ⟨N, hN⟩ := @IsCauSeq.cauchy₂ Rat Rat Rat.instField Rat.linearOrder
    Rat.instIsStrictOrderedRing ratRing ab Real.equivCauchy._proof_1 x.val x.property ε hε
  refine ⟨N, fun i j hi hj => ?_⟩
  rw [← abs_eq]
  exact hN i hi j hj

theorem rep_eq (a b : Hasse.CauchySeq) :
    Real.mk (pack a) = Real.mk (pack b) ↔ Hasse.sameLimit a b := by
  rw [Real.mk_eq]
  change (∀ ε : Rat, 0 < ε → ∃ N, ∀ n, N ≤ n → ab (a.val n - b.val n) < ε) ↔ _
  simp only [abs_eq, Hasse.sameLimit]

def toReal : ℝₕ → ℝ :=
  Quot.lift (fun a => Real.mk (pack a)) (fun a b => (rep_eq a b).mpr)

theorem toReal_injective {x y : ℝₕ} (h : toReal x = toReal y) : x = y := by
  induction x using Quot.inductionOn with
  | _ a =>
    induction y using Quot.inductionOn with
    | _ b => exact Quot.sound ((rep_eq a b).mp h)

theorem toReal_surjective (x : ℝ) : ∃ y, toReal y = x := by
  cases x with
  | ofCauchy a =>
    induction a using Quotient.inductionOn with
    | _ f => exact ⟨Quot.mk Hasse.sameLimit ⟨f.val, cauchy f⟩, rfl⟩

theorem map_limitRat (a : Seq) : toReal (Hasse.Real.limitRat a.val) = Real.mk a := by
  unfold Hasse.Real.limitRat
  rw [dif_pos (cauchy a)]
  rfl

def representative (x : ℝₕ) : Seq := pack x.rep

theorem mk_rep (x : ℝₕ) : Real.mk (representative x) = toReal x :=
  congrArg toReal (Classical.choose_spec (Quot.exists_rep x))

attribute [local instance_reducible, local instance] Real.instZero Real.instAdd
  Real.instNeg Real.instMul Real.instSub Real.instInv Complex.instSub

local notation "seqInst" => Real.equivCauchy._proof_1
local instance : Add Seq :=
  @CauSeq.instAdd Rat Rat Rat.instField Rat.linearOrder Rat.instIsStrictOrderedRing ratRing ab seqInst
local instance : Mul Seq :=
  @CauSeq.instMul Rat Rat Rat.instField Rat.linearOrder Rat.instIsStrictOrderedRing ratRing ab seqInst
local instance : Neg Seq :=
  @CauSeq.instNeg Rat Rat Rat.instField Rat.linearOrder Rat.instIsStrictOrderedRing ratRing ab seqInst
local instance : Sub Seq :=
  @CauSeq.instSub Rat Rat Rat.instField Rat.linearOrder Rat.instIsStrictOrderedRing ratRing ab seqInst

theorem map_zero : toReal 0 = 0 := Real.ofCauchy_zero
theorem map_one : toReal 1 = 1 := Real.ofCauchy_one
theorem map_nat (n : ℕ) : toReal (Hasse.Real.ofRat n) = (n : ℝ) :=
  Real.ofCauchy_natCast n

theorem map_add (x y : ℝₕ) : toReal (x + y) = toReal x + toReal y := by
  refine (map_limitRat (representative x + representative y)).trans ?_
  rw [Real.mk_add, mk_rep, mk_rep]

theorem map_mul (x y : ℝₕ) : toReal (x * y) = toReal x * toReal y := by
  refine (map_limitRat (representative x * representative y)).trans ?_
  rw [Real.mk_mul, mk_rep, mk_rep]

theorem map_neg (x : ℝₕ) : toReal (-x) = -toReal x := by
  refine (map_limitRat (-representative x)).trans ?_
  rw [Real.mk_neg, mk_rep]

theorem map_sub (x y : ℝₕ) : toReal (x - y) = toReal x - toReal y := by
  refine (map_limitRat (representative x - representative y)).trans ?_
  have h : representative x - representative y = representative x + -representative y := by
    apply Subtype.ext
    funext j
    exact Rat.sub_eq_add_neg _ _
  rw [h, Real.mk_add, Real.mk_neg, mk_rep, mk_rep]
  rfl

theorem map_two : toReal 2 = 2 := map_nat 2

local notation "realDS" => @DivisionRing.toDivisionSemiring ℝ Real.instDivisionRing
local notation "NullSeq" => @CauSeq.LimZero Rat Rat Rat.instField Rat.linearOrder
  Rat.instIsStrictOrderedRing ratRing ab

theorem not_null (y : ℝₕ) (hy : y ≠ 0) : ¬ NullSeq (representative y) := by
  intro h
  apply hy
  apply toReal_injective
  rw [← mk_rep, map_zero, ← Real.mk_zero, Real.mk_eq]
  intro ε hε
  obtain ⟨N, hN⟩ := h ε hε
  refine ⟨N, fun n hn => ?_⟩
  change ab ((representative y).val n - 0) < ε
  rw [Rat.sub_eq_add_neg, Rat.neg_zero, Rat.add_zero]
  exact hN n hn

theorem map_div (x y : ℝₕ) : toReal (x / y) = toReal x / toReal y := by
  change toReal (if y = 0 then 0 else
    Hasse.Real.limitRat (fun n => x.rep.val n / y.rep.val n)) = _
  split
  next hy =>
    rw [hy, map_zero]
    exact (@div_zero ℝ (@DivisionSemiring.toGroupWithZero ℝ realDS) (toReal x)).symm
  next hy =>
    let g := @CauSeq.inv Rat Rat Rat.instField Rat.linearOrder Rat.instIsStrictOrderedRing
      Rat.instDivisionRing ab seqInst (representative y) (not_null y hy)
    have inv : Real.mk g = (Real.mk (representative y))⁻¹ := by
      rw [← Real.ofCauchy_inv]
      exact congrArg Real.ofCauchy (@CauSeq.Completion.inv_mk Rat Rat.instField Rat.linearOrder
        Rat.instIsStrictOrderedRing Rat Rat.instDivisionRing ab seqInst (representative y)
        (not_null y hy)).symm
    refine (map_limitRat (representative x * g)).trans ?_
    rw [Real.mk_mul, inv, mk_rep, mk_rep]
    rfl

/-! The complex bijection applies the map to the two coordinates separately. -/

def toComplex (s : ℂₕ) : ℂ := Complex.mk (toReal s.re) (toReal s.im)

theorem toComplex_injective {s t : ℂₕ} (h : toComplex s = toComplex t) : s = t := by
  have hr : s.re = t.re := toReal_injective (congrArg Complex.re h)
  have hi : s.im = t.im := toReal_injective (congrArg Complex.im h)
  cases s
  cases t
  exact congrArg₂ Hasse.Complex.mk hr hi

theorem toComplex_surjective (z : ℂ) : ∃ s, toComplex s = z := by
  obtain ⟨x, hx⟩ := toReal_surjective z.re
  obtain ⟨y, hy⟩ := toReal_surjective z.im
  exact ⟨⟨x, y⟩, Complex.ext hx hy⟩

theorem complex_zero : toComplex 0 = 0 := Complex.ext map_zero map_zero
theorem complex_one : toComplex 1 = 1 := Complex.ext map_one map_zero
theorem complex_nat (n : ℕ) : toComplex (n : ℂₕ) = (n : ℂ) := Complex.ext (map_nat n) map_zero
theorem complex_two : toComplex 2 = 2 := complex_nat 2

theorem complex_add (z w : ℂₕ) :
    toComplex (z + w) = toComplex z + toComplex w :=
  Complex.ext (map_add z.re w.re) (map_add z.im w.im)

theorem complex_neg (z : ℂₕ) : toComplex (-z) = -toComplex z :=
  Complex.ext (map_neg z.re) (map_neg z.im)

theorem complex_sub (z w : ℂₕ) :
    toComplex (z - w) = toComplex z - toComplex w :=
  Complex.ext (map_sub z.re w.re) (map_sub z.im w.im)

theorem complex_mul (z w : ℂₕ) :
    toComplex (z * w) = toComplex z * toComplex w := by
  apply Complex.ext
  · rw [Complex.mul_re]
    change toReal (z.re * w.re - z.im * w.im) = _
    rw [map_sub, map_mul, map_mul]
    rfl
  · rw [Complex.mul_im]
    change toReal (z.re * w.im + z.im * w.re) = _
    rw [map_add, map_mul, map_mul]
    rfl

theorem complex_div (z w : ℂₕ) :
    toComplex (z / w) = toComplex z / toComplex w := by
  apply Complex.ext
  · rw [Complex.div_re, Complex.normSq_apply]
    change toReal ((z.re * w.re + z.im * w.im) / (w.re * w.re + w.im * w.im)) = _
    simp only [map_div, map_add, map_mul]
    exact @add_div ℝ realDS _ _ _
  · rw [Complex.div_im, Complex.normSq_apply]
    change toReal ((z.im * w.re - z.re * w.im) / (w.re * w.re + w.im * w.im)) = _
    simp only [map_div, map_sub, map_add, map_mul]
    exact @sub_div ℝ Real.instDivisionRing _ _ _

/-! Limits in the reference completion, expressed using rational representatives.
The indices of the two sequences may be different. All errors are rational. -/

def RatConverges (u : ℕ → Rat) (x : ℝ) : Prop :=
  ∃ a : Seq, Real.mk a = x ∧
    ∀ ε : Rat, 0 < ε → ∃ N, ∀ i j, N ≤ i → N ≤ j → (u i - a.val j).abs < ε

def Converges (u : ℕ → ℝ) (x : ℝ) : Prop :=
  ∃ a : Seq, Real.mk a = x ∧
    ∀ ε : Rat, 0 < ε → ∃ N, ∀ i j, N ≤ i → N ≤ j →
      ∀ b : Seq, Real.mk b = u i → ∃ M, ∀ k, M ≤ k → (b.val k - a.val j).abs < ε

def ConvergesC (u : ℕ → ℂ) (z : ℂ) : Prop :=
  Converges (fun n => (u n).re) z.re ∧ Converges (fun n => (u n).im) z.im

private theorem close {x y z ε : Rat} (h₁ : (x-y).abs < ε/2) (h₂ : (z-y).abs < ε/2) :
    (x-z).abs < ε := by
  simp only [Rat.abs] at h₁ h₂ ⊢
  split <;> split at h₁ <;> split at h₂ <;> grind

private theorem half_pos {ε : Rat} (h : 0 < ε) : 0 < ε / 2 := by grind

private theorem reciprocal_lt {ε : Rat} (h : 0 < ε) {n : ℕ} (hn : ε.den ≤ n) :
    (↑(n+1) : Rat)⁻¹ < ε := by
  have hp := Rat.num_pos.mpr h
  have ha : (0 : Int) < ↑(n+1) := by omega
  have hm := Int.mul_le_mul_of_nonneg_right (show (1 : Int) ≤ ε.num by omega) (Int.le_of_lt ha)
  rw [Rat.lt_iff, Rat.num_inv, Rat.den_inv, Rat.num_natCast, Rat.den_natCast,
      if_neg (show (↑(n+1) : Int) ≠ 0 by omega), Int.sign_eq_one_of_pos ha]
  simp only [Int.natAbs_natCast, Int.one_mul] at hm ⊢
  omega

theorem limitRat_correct {u : ℕ → Rat} {x : ℝ} (h : RatConverges u x) :
    toReal (Hasse.Real.limitRat u) = x := by
  obtain ⟨a, rfl, ha⟩ := h
  have hu : Hasse.Cauchy u := by
    intro ε hε
    obtain ⟨N, hN⟩ := ha _ (half_pos hε)
    exact ⟨N, fun i j hi hj => close (hN i N hi (Nat.le_refl _)) (hN j N hj (Nat.le_refl _))⟩
  let v : Hasse.CauchySeq := ⟨u, hu⟩
  let w : Hasse.CauchySeq := ⟨a.val, cauchy a⟩
  refine (map_limitRat (pack v)).trans ((rep_eq v w).mpr ?_)
  intro ε hε
  obtain ⟨N, hN⟩ := ha _ hε
  exact ⟨N, fun n hn => hN n n hn hn⟩

theorem limit_correct {u : ℕ → ℝₕ} {x : ℝ} (h : Converges (fun i => toReal (u i)) x) :
    toReal (Hasse.Real.limit u) = x := by
  apply limitRat_correct
  obtain ⟨a, ha, h⟩ := h
  refine ⟨a, ha, ?_⟩
  intro ε hε
  have hp := half_pos hε
  obtain ⟨N, hN⟩ := h _ hp
  refine ⟨max N (ε / 2).den, ?_⟩
  intro i j hi hj
  obtain ⟨M, hM⟩ := hN i j (Nat.le_trans (Nat.le_max_left _ _) hi)
    (Nat.le_trans (Nat.le_max_left _ _) hj) (representative (u i)) (mk_rep (u i))
  have small := reciprocal_lt hp (Nat.le_trans (Nat.le_max_right _ _) hi)
  let r := (u i).rep
  let δ := (↑(i+1) : Rat)⁻¹
  have hδ : 0 < δ := Rat.inv_pos.mpr (Rat.natCast_pos.mpr (Nat.succ_pos i))
  let K := choose (r.property δ hδ)
  let k := max M K
  have hk : (r.val K - r.val k).abs < δ :=
    choose_spec (r.property δ hδ) K k (Nat.le_refl _) (Nat.le_max_right _ _)
  have he : (r.val K - r.val k).abs < ε / 2 := by
    change δ < ε / 2 at small
    exact Std.lt_trans hk small
  have hj' : (r.val k - a.val j).abs < ε / 2 := hM k (Nat.le_max_left _ _)
  rw [Rat.abs_sub_comm] at hj'
  exact close he hj'

theorem limitC_correct {u : ℕ → ℂₕ} {z : ℂ}
    (h : ConvergesC (fun i => toComplex (u i)) z) :
    toComplex ⟨Hasse.Real.limit (fun i => (u i).re), Hasse.Real.limit (fun i => (u i).im)⟩ = z :=
  Complex.ext (limit_correct h.1) (limit_correct h.2)
end Comparison
