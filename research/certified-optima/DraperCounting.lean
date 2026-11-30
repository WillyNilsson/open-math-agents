import Mathlib.Order.Interval.Finset.Fin
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset

open scoped BigOperators
open Finset

namespace Draper

/-- For outgoing rank a, count the remote module b whose incoming partner
has outgoing rank p b at most a. The module and its rank use the same labels
after sorting the outgoing tokens. -/
def remoteAt {m : ℕ} (p : Equiv.Perm (Fin m)) (a : Fin m) : Finset (Fin m) :=
  ((Iic a).map p.symm.toEmbedding).erase a

theorem mem_remoteAt {m : ℕ} (p : Equiv.Perm (Fin m)) (a b : Fin m) :
    b ∈ remoteAt p a ↔ b ≠ a ∧ p b ≤ a := by
  simp [remoteAt]

/-- Each rank a has a+1 possible partners; deleting its own module loses at most one. -/
theorem rank_le_remoteAt_card {m : ℕ} (p : Equiv.Perm (Fin m)) (a : Fin m) :
    (a : ℕ) ≤ (remoteAt p a).card := by
  have h := Finset.pred_card_le_card_erase (s := (Iic a).map p.symm.toEmbedding) (a := a)
  simpa [remoteAt, Fin.card_Iic] using h

/-- A permutation factor always contributes at least m(m−1)/2 remote ordered pairs. -/
theorem remote_factor_bound {m : ℕ} (p : Equiv.Perm (Fin m)) :
    m * (m - 1) / 2 ≤ ∑ a : Fin m, (remoteAt p a).card := by
  calc
    m * (m - 1) / 2 = ∑ i ∈ range m, i := (Finset.sum_range_id m).symm
    _ = ∑ a : Fin m, (a : ℕ) := (Fin.sum_univ_eq_sum_range (fun i => i) m).symm
    _ ≤ _ := Finset.sum_le_sum fun a _ => rank_le_remoteAt_card p a

#print axioms remote_factor_bound
end Draper
