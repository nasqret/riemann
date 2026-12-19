/-
The logical step behind Löb's theorem and Gödel's second theorem.
Run with Lean 4.33.1. No Mathlib is needed.

S is a type of sentences. T.proves p says, from outside T, that T proves p.
T.box p is a sentence inside T saying "p is provable in T".
T.imp forms an implication inside T.

The fields below are inputs. For an actual theory, one must construct the
coding of proofs, verify the rules and establish the diagonal lemma.
This file does not do that for Lean or prove anything about a binary.
-/

namespace Reflection

structure Theory (S : Type) where
  proves : S → Prop
  imp : S → S → S
  box : S → S
  -- Three ordinary rules about implication.
  mp : ∀ {p q}, proves (imp p q) → proves p → proves q
  chain : ∀ {p q r}, proves (imp p q) → proves (imp q r) → proves (imp p r)
  applyUnder : ∀ {p q r}, proves (imp p (imp q r)) →
    proves (imp p q) → proves (imp p r)
  -- Three derivability conditions on the provability predicate.
  quoteProof : ∀ {p}, proves p → proves (box p)
  distribute : ∀ p q, proves (imp (box (imp p q)) (imp (box p) (box q)))
  quoteBox : ∀ p, proves (imp (box p) (box (box p)))
  -- The instance of the diagonal lemma needed here. D ↔ (□D → P).
  diagonal : ∀ p, ∃ d, proves (imp d (imp (box d) p)) ∧
                        proves (imp (imp (box d) p) d)

variable {S : Type} (T : Theory S)

theorem loeb (p : S) (reflect : T.proves (T.imp (T.box p) p)) :
    T.proves p := by
  obtain ⟨d, forward, backward⟩ := T.diagonal p
  -- From D → (□D → P) obtain □D → □(□D → P).
  have lift := T.mp (T.distribute d (T.imp (T.box d) p)) (T.quoteProof forward)
  -- Combine □D → (□□D → □P) with □D → □□D.
  have underBox := T.chain lift (T.distribute (T.box d) p)
  have toBox := T.applyUnder underBox (T.quoteBox d)
  -- From □D → □P and □P → P obtain □D → P, hence D, then □D and P.
  have toP := T.chain toBox reflect
  have proofD := T.mp backward toP
  exact T.mp toP (T.quoteProof proofD)

-- Take bottom to represent a contradiction. Consistency is an input.
theorem noSelfConsistency (bottom : S) (consistent : ¬ T.proves bottom) :
    ¬ T.proves (T.imp (T.box bottom) bottom) :=
  fun claimed => consistent (loeb T bottom claimed)

#print Theory
#check loeb
#print axioms loeb
#check noSelfConsistency
#print axioms noSelfConsistency

end Reflection
