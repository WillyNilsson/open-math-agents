import OrbitComplexity

/-! Exact parity-shifted Fourier quadrature. This proves cancellation for
every Laurent feature of degree strictly below m, using primitive roots
and the actual finite geometric sum. The two-level physical word
polynomial expansion is in the written report. -/
namespace PhysicsResearch.MomentHierarchy
noncomputable section
open scoped BigOperators

theorem shifted_harmonic (m : ℕ) (z : ℂ)
    (hz : IsPrimitiveRoot z (2*m)) (k : ℤ)
    (hk : k.natAbs < m) :
    (∑ j ∈ Finset.range m, (z^k)^(2*j)) =
      ∑ j ∈ Finset.range m, (z^k)^(2*j+1) := by
  by_cases hk0 : k=0
  · subst k
    simp
  have hp : ((z^k)^2)^m=1 := by
    rw [← pow_mul,← zpow_natCast,← zpow_mul]
    apply (hz.zpow_eq_one_iff_dvd _).mpr
    refine ⟨k,?_⟩
    push_cast
    ring
  have hne : (z^k)^2≠1 := by
    intro he
    rw [← zpow_natCast,← zpow_mul] at he
    obtain ⟨c,hc⟩ := (hz.zpow_eq_one_iff_dvd _).mp he
    have hc' : k=(m:ℤ)*c := by
      push_cast at hc
      nlinarith only [hc]
    have hdiv : m ∣ k.natAbs := by
      rw [hc',Int.natAbs_mul,Int.natAbs_natCast]
      exact dvd_mul_right _ _
    have hpos : 0<k.natAbs := Int.natAbs_pos.mpr hk0
    exact (not_le_of_gt hk) (Nat.le_of_dvd hpos hdiv)
  have hg := PhysicsResearch.Orbit.geometric_zero ((z^k)^2) m hp hne
  calc
    _ = ∑ j ∈ Finset.range m, ((z^k)^2)^j := by simp only [pow_mul]
    _ = 0 := hg
    _ = (∑ j ∈ Finset.range m, ((z^k)^2)^j) * z^k := by rw [hg,zero_mul]
    _ = _ := by
      rw [Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro j _
      rw [← pow_mul,pow_succ]

/-- Every finite Laurent combination of frequencies of absolute degree
less than m has exactly equal averages on the two shifted grids. -/
theorem shifted_fourier_features (m : ℕ) (z : ℂ)
    (hz : IsPrimitiveRoot z (2*m)) (s : Finset ℤ) (c : ℤ → ℂ)
    (hs : ∀ k∈s, k.natAbs < m) :
    (∑ j∈Finset.range m, ∑ k∈s, c k*(z^k)^(2*j)) =
      ∑ j∈Finset.range m, ∑ k∈s, c k*(z^k)^(2*j+1) := by
  rw [Finset.sum_comm,Finset.sum_comm (s:=Finset.range m)]
  apply Finset.sum_congr rfl
  intro k hk
  rw [← Finset.mul_sum,← Finset.mul_sum,shifted_harmonic m z hz k (hs k hk)]

/-- The order-m harmonic changes sign between the two grids. -/
theorem first_harmonic_difference (m : ℕ) (z : ℂ)
    (hm : 0 < m) (hz : IsPrimitiveRoot z (2*m)) :
    (∑ j∈Finset.range m, (z^m)^(2*j)) -
      (∑ j∈Finset.range m, (z^m)^(2*j+1)) = (2:ℂ)*(m:ℂ) := by
  have hz2 : (z^m)^2=1 := by
    rw [← pow_mul,mul_comm m 2]
    exact hz.pow_eq_one
  have hne : z^m≠1 := hz.pow_ne_one_of_pos_of_lt (Nat.ne_of_gt hm) (by omega)
  have hzneg : z^m=(-1:ℂ) := by
    have h : (z^m-1)*(z^m+1)=0 := by
      calc
        _ = (z^m)^2-1 := by ring
        _ = 0 := by rw [hz2,sub_self]
    rcases mul_eq_zero.mp h with h|h
    · exact (hne (sub_eq_zero.mp h)).elim
    · linear_combination h
  have h0 (j : ℕ) : (z^m)^(2*j)=1 := by rw [pow_mul,hz2,one_pow]
  have h1 (j : ℕ) : (z^m)^(2*j+1) = -1 := by rw [pow_succ,h0,one_mul,hzneg]
  simp_rw [h0,h1]
  simp
  <;> ring

/-- Finite Laurent coefficient support multiplies additively. A cosine
polynomial of degree r has Laurent exponents of absolute value ≤r. -/
theorem degree_add_bound (a b : ℤ) (r s : ℕ)
    (ha : a.natAbs ≤ r) (hb : b.natAbs ≤ s) :
    (a+b).natAbs≤r+s :=
  (Int.natAbs_add_le _ _).trans (Nat.add_le_add ha hb)

end
end PhysicsResearch.MomentHierarchy
