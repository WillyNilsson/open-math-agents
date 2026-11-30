import Assemble12820
import Exception12820
import E12820Witness

namespace Minimum12820

/-- Catalog equation 12820, with arbitrary parenthesized binary operation. -/
def Law12820 {A : Type*} (op : A → A → A) : Prop :=
  ∀ x y z, x = op y (op (op x (op x (op z z))) y)

/-- Equation 33419 is obtained by reversing the arguments at every product. -/
def Law33419 {A : Type*} (op : A → A → A) : Prop :=
  ∀ x y z, x = op (op y (op (op (op z z) x) x)) y

def orders12820 : Set ℕ :=
  {n | 1 < n ∧ ∃ op : Fin n → Fin n → Fin n, Law12820 op}

def orders33419 : Set ℕ :=
  {n | 1 < n ∧ ∃ op : Fin n → Fin n → Fin n, Law33419 op}

theorem dualOrders : orders33419 = orders12820 := by
  ext n
  constructor <;> rintro ⟨hn,op,h⟩ <;> exact ⟨hn, fun a b => op b a, h⟩

theorem lowerBound {A : Type*} [Fintype A] [Nontrivial A] (op : A → A → A)
    (law : Law12820 op) : 26 ≤ Fintype.card A :=
  lowerBound_from_19 Certificate19.exception19 op law

theorem minimum12820 : IsLeast orders12820 26 := by
  refine ⟨⟨by decide,E12820Witness.op,E12820Witness.law⟩,?_⟩
  rintro n ⟨hn,op,h⟩
  have : Nontrivial (Fin n) := Fintype.one_lt_card_iff_nontrivial.mp (by simpa using hn)
  simpa using lowerBound op h

theorem minimum33419 : IsLeast orders33419 26 := dualOrders ▸ minimum12820

end Minimum12820

#print axioms Minimum12820.minimum12820
#print axioms Minimum12820.minimum33419
#print axioms Minimum12820.lowerBound
