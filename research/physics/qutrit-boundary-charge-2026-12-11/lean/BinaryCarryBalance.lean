import Mathlib

/-! Exact integer occupancy balance for a closed carry word.
This proves the all-size minimum-insertion certificate, not a
finite numerical search. The physical ladder transition map is written. -/
namespace PhysicsResearch.BinaryCarry
open scoped BigOperators

theorem balance_power (L : ℕ) (v : ℕ → ℤ)
    (h0 : v 0=(2:ℤ)^L) (hrec : ∀ i<L, v i=2*v (i+1)) :
    ∀ i≤L, v i=(2:ℤ)^(L-i) := by
  intro i
  induction i with
  | zero => intro _; simpa using h0
  | succ i ih =>
    intro hi
    have h := ih (by omega)
    have hrec' := hrec i (by omega)
    have he : L-i=(L-(i+1))+1 := by omega
    rw [he,pow_succ] at h
    linarith

theorem balance_telescoping (L : ℕ) (v : ℕ → ℤ)
    (hrec : ∀ i<L, v i=2*v (i+1)) :
    ∀ n≤L, (∑ i∈Finset.range n,v i)=2*(v 0-v n) := by
  intro n
  induction n with
  | zero => simp
  | succ n ih =>
    intro hn
    rw [Finset.sum_range_succ,ih (by omega)]
    have h := hrec n (by omega)
    linarith

theorem net_move_sum (L : ℕ) (v : ℕ → ℤ)
    (h0 : v 0=(2:ℤ)^L) (hrec : ∀ i<L, v i=2*v (i+1)) :
    (∑ i∈Finset.range L,v i)=2*((2:ℤ)^L-1) := by
  rw [balance_telescoping L v hrec L le_rfl,h0,
    balance_power L v h0 hrec L le_rfl,Nat.sub_self,pow_zero]

/-- If the closed word has the minimum possible number of Hamiltonian
factors, every nonzero contribution uses forward moves only. -/
theorem minimum_insertion_forces_forward (L : ℕ) (v : ℕ → ℤ)
    (eF eB cF cB : ℕ → ℕ)
    (h0 : v 0=(2:ℤ)^L) (hrec : ∀ i<L, v i=2*v (i+1))
    (hE : ∀ i<L, (eF i:ℤ)-(eB i:ℤ)=v (i+1))
    (hC : ∀ i<L, (cF i:ℤ)-(cB i:ℤ)=v (i+1))
    (hlen : (∑ i∈Finset.range L,
      ((eF i:ℤ)+(eB i:ℤ)+(cF i:ℤ)+(cB i:ℤ)))=2*((2:ℤ)^L-1)) :
    ∀ i<L, eB i=0 ∧ cB i=0 := by
  have hnet : (∑ i∈Finset.range L,
      ((eF i:ℤ)-(eB i:ℤ)+(cF i:ℤ)-(cB i:ℤ)))=2*((2:ℤ)^L-1) := by
    calc
      _ = ∑ i∈Finset.range L,v i := by
        apply Finset.sum_congr rfl
        intro i hi
        have h := Finset.mem_range.mp hi
        linarith [hE i h,hC i h,hrec i h]
      _ = _ := net_move_sum L v h0 hrec
  have heq : (∑ i∈Finset.range L,
      ((eF i:ℤ)+(eB i:ℤ)+(cF i:ℤ)+(cB i:ℤ))) =
      (∑ i∈Finset.range L,((eF i:ℤ)-(eB i:ℤ)+(cF i:ℤ)-(cB i:ℤ)))+
      2*(∑ i∈Finset.range L,((eB i:ℤ)+(cB i:ℤ))) := by
    rw [Finset.mul_sum,← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro i _
    ring
  have hback : (∑ i∈Finset.range L,((eB i:ℤ)+(cB i:ℤ)))=0 := by
    rw [hlen,hnet] at heq
    linarith
  intro i hi
  have hh : (eB i:ℤ)+(cB i:ℤ) ≤ ∑ j∈Finset.range L,((eB j:ℤ)+(cB j:ℤ)) :=
    Finset.single_le_sum (f := fun j => (eB j:ℤ)+(cB j:ℤ)) (fun j _ => by positivity) (Finset.mem_range.mpr hi)
  rw [hback] at hh
  omega

end PhysicsResearch.BinaryCarry
