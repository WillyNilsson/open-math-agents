import ShiftedFourier

/-! Exact noncommutative Laurent word expansion and shifted-grid equality.
The underlying coefficient algebra can be a full finite complex matrix ring.
No commutation of different word factors is assumed. -/
namespace PhysicsResearch.LocalHierarchy
noncomputable section
open scoped BigOperators
variable {R : Type*} [Ring R] [Algebra ℂ R]

def evalTerms (z : ℂ) (n : ℕ) : List (ℤ × R) → R
  | [] => 0
  | p :: ps => ((z ^ p.1)^n) • p.2 + evalTerms z n ps

def shiftTerms (d : ℤ) (A : R) (ts : List (ℤ × R)) : List (ℤ × R) :=
  ts.map (fun p => (d+p.1,A*p.2))

def expandWord : List (R × R) → List (ℤ × R)
  | [] => [(0,1)]
  | a :: w => shiftTerms 1 a.1 (expandWord w) ++ shiftTerms (-1) a.2 (expandWord w)

def evalWord (z : ℂ) (n : ℕ) : List (R × R) → R
  | [] => 1
  | a :: w => ((z^n) • a.1 + ((z^(-1:ℤ))^n) • a.2) * evalWord z n w

theorem evalTerms_append (z : ℂ) (n : ℕ) (u v : List (ℤ × R)) :
    evalTerms z n (u++v) = evalTerms z n u + evalTerms z n v := by
  induction u with
  | nil => simp [evalTerms]
  | cons a u ih => simp [evalTerms,ih,add_assoc]

theorem evalTerms_shift (z : ℂ) (hz : z≠0) (n : ℕ) (d : ℤ) (A : R)
    (ts : List (ℤ × R)) :
    evalTerms z n (shiftTerms d A ts) =
      ((z^d)^n) • (A*evalTerms z n ts) := by
  induction ts with
  | nil => simp [evalTerms,shiftTerms]
  | cons a ts ih =>
    change ((z^(d+a.1))^n) • (A*a.2) + evalTerms z n (shiftTerms d A ts) =
      ((z^d)^n) • (A*(((z^a.1)^n) • a.2+evalTerms z n ts))
    rw [ih,zpow_add₀ hz,mul_pow,mul_add,smul_add,mul_smul_comm,smul_smul]

theorem evalWord_expansion (z : ℂ) (hz : z≠0) (n : ℕ) (w : List (R × R)) :
    evalWord z n w = evalTerms z n (expandWord w) := by
  induction w with
  | nil => simp [evalWord,expandWord,evalTerms]
  | cons a w ih =>
    rw [evalWord,expandWord,evalTerms_append,evalTerms_shift z hz,
      evalTerms_shift z hz,ih]
    simp only [add_mul,zpow_one,smul_mul_assoc]

theorem expandWord_degree (w : List (R × R)) :
    ∀ a∈expandWord w, a.1.natAbs ≤ w.length := by
  induction w with
  | nil => intro a ha; simp [expandWord] at ha; subst a; simp
  | cons a w ih =>
    intro p hp
    rw [expandWord,List.mem_append] at hp
    rcases hp with hp|hp
    · obtain ⟨q,hq,rfl⟩ := List.mem_map.mp hp
      have hh := ih q hq
      have ht := Int.natAbs_add_le 1 q.1
      have ho : (1:ℤ).natAbs=1 := by decide
      rw [ho] at ht
      simp only [List.length_cons]
      exact ht.trans (by omega)
    · obtain ⟨q,hq,rfl⟩ := List.mem_map.mp hp
      have hh := ih q hq
      have ht := Int.natAbs_add_le (-1) q.1
      have ho : (-1:ℤ).natAbs=1 := by decide
      rw [ho] at ht
      simp only [List.length_cons]
      exact ht.trans (by omega)

theorem shifted_evalTerms (m : ℕ) (z : ℂ) (hz : IsPrimitiveRoot z (2*m))
    (ts : List (ℤ × R)) (h : ∀ a∈ts, a.1.natAbs < m) :
    (∑ j∈Finset.range m, evalTerms z (2*j) ts) =
      ∑ j∈Finset.range m, evalTerms z (2*j+1) ts := by
  induction ts with
  | nil => simp [evalTerms]
  | cons a ts ih =>
    have ha := h a (by simp)
    have ht : ∀ q∈ts, q.1.natAbs < m := fun q hq => h q (List.mem_cons_of_mem _ hq)
    simp only [evalTerms,Finset.sum_add_distrib]
    rw [← Finset.sum_smul,← Finset.sum_smul,
      PhysicsResearch.MomentHierarchy.shifted_harmonic m z hz a.1 ha,ih ht]

/-- Every noncommutative word whose factors have Laurent degree one has
exactly equal operator averages on the shifted grids below order m. -/
theorem shifted_operator_words (m : ℕ) (z : ℂ) (hz : IsPrimitiveRoot z (2*m))
    (w : List (R × R)) (hw : w.length < m) :
    (∑ j∈Finset.range m, evalWord z (2*j) w) =
      ∑ j∈Finset.range m, evalWord z (2*j+1) w := by
  have hz0 : z≠0 := by
    intro he
    have hh := hz.pow_eq_one
    rw [he,zero_pow (by omega : 2*m≠0)] at hh
    exact zero_ne_one hh
  simp_rw [evalWord_expansion z hz0]
  exact shifted_evalTerms m z hz _ (fun a ha => (expandWord_degree w a ha).trans_lt hw)

/-- A common linear state functional preserves the word-average equality.
For matrices this includes a fixed density-matrix trace functional. -/
theorem shifted_state_words (m : ℕ) (z : ℂ) (hz : IsPrimitiveRoot z (2*m))
    (w : List (R × R)) (hw : w.length < m) (f : R →ₗ[ℂ] ℂ) :
    (∑ j∈Finset.range m, f (evalWord z (2*j) w)) =
      ∑ j∈Finset.range m, f (evalWord z (2*j+1) w) := by
  rw [← map_sum,← map_sum,shifted_operator_words m z hz w hw]

end
end PhysicsResearch.LocalHierarchy
