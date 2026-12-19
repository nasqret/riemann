/-!
# What does the Riemann hypothesis say?

Supply the complex and real numbers, their arithmetic, ζ and the real-part
map. The only part of this file that needs those choices is the statement.
The two concrete choices in this repository are checked in checks/Instances.lean.
-/
namespace Explain

variable {ℂ ℝ : Type}
  [OfNat ℂ 0] [OfNat ℂ 1] [OfNat ℂ 2] [NatCast ℂ] [Add ℂ] [Neg ℂ] [Mul ℂ]
  [OfNat ℝ 1] [OfNat ℝ 2] [Div ℝ]

/-- Every nontrivial zero lies on the vertical line through 1/2. -/
def RH (ζ : ℂ → ℂ) (re : ℂ → ℝ) : Prop :=
  ∀ s : ℂ,
    ζ s = 0 →                        -- a zero
    (¬ ∃ n : Nat, s = -2 * (n + 1)) →  -- exclude −2, −4, −6, …
    s ≠ 1 →                          -- exclude the pole
    re s = 1 / 2                     -- the critical line

end Explain
