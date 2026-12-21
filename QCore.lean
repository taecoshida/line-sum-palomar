module
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Data.Fintype.Pi
public import Mathlib.Algebra.Order.Ring.Int
public import Mathlib.Algebra.Field.Rat
public import Mathlib.Tactic.FinCases
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.NormNum

@[expose] public section

namespace Q4

abbrev Grid (I : Type*) := I → Fin 4

def Lines {I R : Type*} [DecidableEq I] [AddMonoid R] (f : Grid I → R) : Prop :=
  ∀ (j : I) (x : Grid I), f (Function.update x j 0) + f (Function.update x j 1) +
    f (Function.update x j 2) + f (Function.update x j 3) = 0

def Supported {X R S : Type*} [Zero R] [Zero S] (f : X → R) (g : X → S) : Prop :=
  ∀ x, f x = 0 → g x = 0

def Circuit {I : Type*} [DecidableEq I] (f : Grid I → ℚ) : Prop :=
  Lines f ∧ f ≠ 0 ∧ ∀ g : Grid I → ℚ, Lines g → Supported f g →
    ∃ k : ℚ, ∀ x, g x = k * f x

def Primitive {X : Type*} (f : X → ℤ) : Prop :=
  ∀ d : ℤ, (∀ x, d ∣ f x) → IsUnit d

def Magnitudes {X Y : Type*} (f : X → ℤ) (w : Y → ℤ) : Prop :=
  (∀ x, f x = 0 ∨ ∃ y, |f x| = |w y|) ∧
  (∀ y, ∃ x, |f x| = |w y|)

def Profile {I : Type*} [DecidableEq I] (m H : ℤ) (f : Grid I → ℤ) : Prop :=
  Lines f ∧ Circuit (fun x => (f x : ℚ)) ∧ Primitive f ∧
  (∃ x, |f x| = m) ∧ (∃ x, |f x| = H) ∧
  ∀ x, f x = 0 ∨ (m ≤ |f x| ∧ |f x| ≤ H)

end Q4
