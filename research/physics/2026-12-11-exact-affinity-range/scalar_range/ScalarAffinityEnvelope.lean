import AffinityRange

/-! Complete scalar envelope: strict lower exclusion, fourth-moment upper bound,
and two-point realization of every permitted value.
-/

noncomputable section
open Set Filter
open scoped BigOperators Topology

namespace ThermalAffinityRange

lemma affinityKernel_mul_arg (y : ℝ) :
    y * ThermalOverlap.scaledFourthKernel (1/2) y = 1 - affinityFactor y := by
  by_cases hy : y = 0
  · simp [hy, ThermalOverlap.scaledFourthKernel]
  · unfold ThermalOverlap.scaledFourthKernel affinityFactor
    rw [ite_eq_right hy]
    have he : (1 / 2 : ℝ) * Real.sqrt y = Real.sqrt y / 2 := by ring
    rw [he]
    field_simp

theorem finite_affinity_upper {ι : Type*} (s : Finset ι) (w y : ι → ℝ)
    (hw : ∀ i ∈ s, 0 ≤ w i) (hy : ∀ i ∈ s, 0 ≤ y i)
    (hW : ∑ i ∈ s, w i = 1) (hM : 0 < ∑ i ∈ s, w i * y i) :
    (∑ i ∈ s, w i * affinityFactor (y i)) ≤
      upperAffinity (∑ i ∈ s, w i * y i) (∑ i ∈ s, w i * y i ^ 2) := by
  let M := ∑ i ∈ s, w i * y i
  let J4 := ∑ i ∈ s, w i * y i ^ 2
  have hMpos : 0 < M := hM
  have hJpos : 0 < J4 := (sq_pos_of_pos hM).trans_le (finite_moment_feasibility s w y hw hW)
  have hJ := (ThermalOverlap.convexOn_scaledFourthKernel
      (by norm_num : (0 : ℝ) ≤ 1 / 2)).map_centerMass_le
    (fun i hi => mul_nonneg (hw i hi) (hy i hi)) hM
    (p := y) (fun i hi => Set.mem_Ici.mpr (hy i hi))
  have hJ' : ThermalOverlap.scaledFourthKernel (1/2) (J4 / M) ≤
      (∑ i ∈ s, w i * y i * ThermalOverlap.scaledFourthKernel (1/2) (y i)) / M := by
    simpa only [M, J4, Finset.centerMass, smul_eq_mul, Function.comp_apply,
      pow_two, div_eq_mul_inv, mul_comm, mul_left_comm, mul_assoc] using hJ
  have hm : M * ThermalOverlap.scaledFourthKernel (1/2) (J4 / M) ≤
      ∑ i ∈ s, w i * y i * ThermalOverlap.scaledFourthKernel (1/2) (y i) := by
    simpa only [mul_comm] using (le_div_iff₀ hMpos).mp hJ'
  have hleft : M * ThermalOverlap.scaledFourthKernel (1/2) (J4 / M) =
      M ^ 2 / J4 * (1 - affinityFactor (J4 / M)) := by
    unfold ThermalOverlap.scaledFourthKernel affinityFactor
    rw [ite_eq_right (ne_of_gt (div_pos hJpos hMpos))]
    have he : (1 / 2 : ℝ) * Real.sqrt (J4 / M) = Real.sqrt (J4 / M) / 2 := by ring
    rw [he]
    field_simp
  have hright : (∑ i ∈ s, w i * y i * ThermalOverlap.scaledFourthKernel (1/2) (y i)) =
      1 - ∑ i ∈ s, w i * affinityFactor (y i) := by
    calc
      _ = ∑ i ∈ s, w i * (1 - affinityFactor (y i)) := by
        apply Finset.sum_congr rfl
        intro i hi
        rw [mul_assoc, affinityKernel_mul_arg]
      _ = _ := by simp only [mul_sub, mul_one, Finset.sum_sub_distrib, hW]
  rw [hleft, hright] at hm
  change (∑ i ∈ s, w i * affinityFactor (y i)) ≤
    1 - M ^ 2 / J4 * (1 - affinityFactor (J4 / M))
  linarith

theorem finite_affinity_interval_of_variance_pos {ι : Type*} (s : Finset ι)
    (w y : ι → ℝ) (hw : ∀ i ∈ s, 0 ≤ w i) (hy : ∀ i ∈ s, 0 ≤ y i)
    (hW : ∑ i ∈ s, w i = 1) (hM : 0 < ∑ i ∈ s, w i * y i)
    (hvar : (∑ i ∈ s, w i * y i) ^ 2 < ∑ i ∈ s, w i * y i ^ 2) :
    (∑ i ∈ s, w i * affinityFactor (y i)) ∈
      Ioc (affinityFactor (∑ i ∈ s, w i * y i))
        (upperAffinity (∑ i ∈ s, w i * y i) (∑ i ∈ s, w i * y i ^ 2)) :=
  ⟨finite_affinity_lower_strict s w y hw hy hW hvar,
    finite_affinity_upper s w y hw hy hW hM⟩

lemma twoAtom_affinity_upper {p q a b M J4 : ℝ}
    (hp : 0 ≤ p) (hq : 0 ≤ q) (hW : p + q = 1)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hM : 0 < M)
    (hfirst : p * a + q * b = M) (hsecond : p * a ^ 2 + q * b ^ 2 = J4) :
    p * affinityFactor a + q * affinityFactor b ≤ upperAffinity M J4 := by
  let w : Bool → ℝ := fun i => if i then p else q
  let y : Bool → ℝ := fun i => if i then a else b
  have hw : ∀ i ∈ (Finset.univ : Finset Bool), 0 ≤ w i := by
    intro i hi
    cases i
    · exact hq
    · exact hp
  have hy : ∀ i ∈ (Finset.univ : Finset Bool), 0 ≤ y i := by
    intro i hi
    cases i
    · exact hb
    · exact ha
  have hmass : ∑ i : Bool, w i = 1 := by simpa [w, Fintype.sum_bool] using hW
  have hm : ∑ i : Bool, w i * y i = M := by
    simpa [w, y, Fintype.sum_bool] using hfirst
  have hj : ∑ i : Bool, w i * y i ^ 2 = J4 := by
    simpa [w, y, Fintype.sum_bool] using hsecond
  have h := finite_affinity_upper Finset.univ w y hw hy hmass (by simpa only [hm] using hM)
  rw [hm, hj] at h
  simpa [w, y, Fintype.sum_bool] using h

theorem exists_twoAtom_affinity_iff {M J4 A : ℝ} (hM : 0 < M) (hJ : M ^ 2 < J4) :
    (∃ p q a b : ℝ, 0 < p ∧ 0 < q ∧ p + q = 1 ∧
      0 ≤ a ∧ a < M ∧ M < b ∧
      p * a + q * b = M ∧ p * a ^ 2 + q * b ^ 2 = J4 ∧
      p * affinityFactor a + q * affinityFactor b = A) ↔
      A ∈ Ioc (affinityFactor M) (upperAffinity M J4) := by
  constructor
  · rintro ⟨p, q, a, b, hp, hq, hW, ha, haM, hMb, hfirst, hsecond, haff⟩
    have hb : 0 ≤ b := hM.le.trans hMb.le
    constructor
    · have h := strictConvexOn_affinityFactor.2 ha hb (ne_of_lt (haM.trans hMb)) hp hq hW
      simpa only [smul_eq_mul, hfirst, haff] using h
    · rw [← haff]
      exact twoAtom_affinity_upper hp.le hq.le hW ha hb hM hfirst hsecond
  · intro h
    exact exists_twoAtom_affinity_of_between hM hJ h.1 h.2

theorem lower_lt_upper {M J4 : ℝ} (hM : 0 < M) (hJ : M ^ 2 < J4) :
    affinityFactor M < upperAffinity M J4 := by
  have hδ : 0 < J4 - M ^ 2 := sub_pos.mpr hJ
  have h := twoAtomAffinity_lower_strict hM hδ (le_refl ((J4 - M ^ 2) / M))
  rw [twoAtomAffinity_start hM hδ] at h
  have he : M ^ 2 + (J4 - M ^ 2) = J4 := by ring
  simpa only [he] using h

lemma upperAffinity_diagonal {M : ℝ} (hM : 0 < M) :
    upperAffinity M (M ^ 2) = affinityFactor M := by
  unfold upperAffinity
  rw [div_self (pow_ne_zero _ (ne_of_gt hM))]
  have he : M ^ 2 / M = M := by field_simp
  rw [he]
  ring

end ThermalAffinityRange
