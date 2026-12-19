import Init.Data.Rat.Basic

/-!
A rational form of Lagarias's criterion. Each proposed witness k can be
checked by finite arithmetic. The equivalence with RH uses Theorem 1.1 of
https://arxiv.org/pdf/math/0008177 and the two power series below.
-/
namespace Lagarias

/-- Sum over 1 ≤ j ≤ m. -/
def sum (m : Nat) (f : Nat → Rat) : Rat :=
  (List.range m).foldl (fun s i => s + f (i + 1)) 0

def sigma (n : Nat) := sum n fun d => if n % d = 0 then (d : Rat) else 0
def harmonic (n : Nat) := sum n fun j => 1 / (j : Rat)

def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * factorial n

/-- Increasing lower bounds for h + exp(h) log(h) when h > 1. -/
def bound (h : Rat) (k : Nat) : Rat :=
  let E := 1 + sum k (fun j => h ^ j / (factorial j : Rat))
  let L := sum k (fun j => ((h - 1) / h) ^ j / (j : Rat))
  h + E * L

/-- The case n = 1 is equality. For n ≥ 2 we need strict inequality. -/
def RH : Prop :=
  ∀ n : Nat, 2 ≤ n → ∃ k : Nat, sigma n < bound (harmonic n) k

end Lagarias
