module
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Algebra.BigOperators.Pi
public import Mathlib.Algebra.BigOperators.Group.Finset.Basic
public import Mathlib.Algebra.Field.Rat
public import Mathlib.Algebra.Order.Ring.Int
public import Mathlib.Algebra.Order.Ring.Abs
public import Mathlib.Algebra.Module.BigOperators
public import Mathlib.Data.Fintype.Pi
public import Mathlib.Data.Nat.Log
public import D6Main
public import D16Threshold


@[expose] public section

namespace LRPalomar

def FlatLines {I R : Type*} [CommRing R] [DecidableEq I] (f : (I → Fin 3) → R) : Prop :=
  ∀ (j : I) (x : I → Fin 3), f (Function.update x j 0) + f (Function.update x j 1) +
    f (Function.update x j 2) = 0

def FlatCircuit {I : Type*} [DecidableEq I] (f : (I → Fin 3) → ℚ) : Prop :=
  FlatLines f ∧ f ≠ 0 ∧ ∀ g : (I → Fin 3) → ℚ, FlatLines g →
    (∀ x, f x = 0 → g x = 0) → ∃ k : ℚ, ∀ x, g x = k * f x

def FlatProfile {I : Type*} [DecidableEq I] (n : ℕ) (f : (I → Fin 3) → ℤ) : Prop :=
  FlatLines f ∧ FlatCircuit (fun x => (f x : ℚ)) ∧
  (∀ g : (I → Fin 3) → ℤ, FlatLines g → (∀ x, f x = 0 → g x = 0) →
    ∃ k : ℤ, ∀ x, g x = k * f x) ∧
  (∀ d : ℤ, (∀ i, d ∣ f i) → IsUnit d) ∧
  (∃ i, |f i| = 2^(n+1)) ∧ (∃ i, |f i| = 3 * 2^(n+1)) ∧
  (∀ i, f i = 0 ∨ ((2:ℤ)^(n+1) ≤ |f i| ∧ |f i| ≤ 3 * 2^(n+1)))

abbrev Grid (q : ℕ) (I : Type*) := I → Fin q

def Lines {q : ℕ} {I R : Type*} [DecidableEq I] [AddCommMonoid R]
    (f : Grid q I → R) : Prop :=
  ∀ (j : I) (x : Grid q I), ∑ t : Fin q, f (Function.update x j t) = 0

def Supported {X R S : Type*} [Zero R] [Zero S] (f : X → R) (g : X → S) : Prop :=
  ∀ x, f x = 0 → g x = 0

abbrev Cell {X : Type*} (m : X → ℤ) := {x // m x ≠ 0}

def coeffCost (a : ℤ) : ℕ :=
  if a = 0 then 0 else 2 * Nat.clog 2 (a.natAbs + 1) + 2

def rowCost {V : ℕ} (a : Fin V → ℤ) : ℕ := ∑ j, coeffCost (a j)

def matrixCost {R V : ℕ} (A : Fin R → Fin V → ℤ) : ℕ := ∑ i, rowCost (A i)

theorem threshold_and_growth_D6 :
    (∀ (D : ℕ) (f : (Fin D → Fin 3) → ℤ),
      FlatCircuit (fun x => (f x : ℚ)) →
      (∀ a : ℤ, (∀ i, a ∣ f i) → IsUnit a) →
      (∀ x y, f y ≠ 0 → |f x| < 3 * |f y|) →
      ∀ x, |f x| ≤ 2) ∧
    (∀ D : ℕ, 2*(24*3^10)+32*3^10 ≤ D →
      ∃ f : (Fin D → Fin 3) → ℤ,
        FlatProfile (2^((D-32*3^10)/(24*3^10)-2)) f)  := by
  exact LRDiscovery.threshold_and_growth_D6

theorem ternary_sparse_dimension {R V : ℕ} (a : Fin R → Fin V → ℤ) :
    ∃ (D : ℕ) (M : Grid 3 (Fin D) → ℤ) (p : Fin V → Cell M),
      D ≤ Nat.clog 2 (1 + V + matrixCost a) +
          2 * Nat.clog 2 (1 + R + matrixCost a) + 6 ∧
      Function.Injective p ∧
      ∀ (G : Type) [AddCommGroup G] (x : Fin V → G),
        ((∀ i, ∑ j, a i j • x j = 0) ↔
          ∃! g : Grid 3 (Fin D) → G, (Lines g ∧ Supported M g) ∧
            (fun j => g (p j).val) = x) ∧
        (∀ g : Grid 3 (Fin D) → G, Lines g → Supported M g →
          (fun j => g (p j).val) = x → ∀ i, ∑ j, a i j • x j = 0)  := by
  exact GQ.ternary_sparse_dimension a

#print axioms threshold_and_growth_D6
#print axioms ternary_sparse_dimension
end LRPalomar
