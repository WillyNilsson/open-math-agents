import TwoAtomAlgebra

/-! Every affinity strictly above the Jensen endpoint and at most the sharp
fourth-moment endpoint is attained by two squared-gap atoms.
-/

noncomputable section
open Set Filter
open scoped BigOperators Topology

namespace ThermalAffinityRange

lemma tendsto_atomWeightHigh (δ : ℝ) :
    Tendsto (atomWeightHigh δ) atTop (𝓝 0) := by
  exact tendsto_const_nhds.div_atTop
    (tendsto_atTop_add_const_right atTop δ (tendsto_pow_atTop (by norm_num : (2 : ℕ) ≠ 0)))

lemma tendsto_atomWeightLow {δ : ℝ} (hδ : 0 < δ) :
    Tendsto (atomWeightLow δ) atTop (𝓝 1) := by
  have he : atomWeightLow δ = fun t => 1 - atomWeightHigh δ t :=
    funext (atomWeightLow_eq_one_sub hδ)
  rw [he]
  simpa only [sub_zero] using
    (tendsto_const_nhds (x := (1 : ℝ))).sub (tendsto_atomWeightHigh δ)

lemma tendsto_atomLow (M δ : ℝ) :
    Tendsto (atomLow M δ) atTop (𝓝 M) := by
  have hd : Tendsto (fun t : ℝ => δ / t) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop tendsto_id
  change Tendsto (fun t : ℝ => M - δ / t) atTop (𝓝 M)
  simpa only [sub_zero] using (tendsto_const_nhds (x := M)).sub hd

lemma tendsto_weightedHighAffinity {δ : ℝ} (hδ : 0 < δ) (M : ℝ) :
    Tendsto (fun t => atomWeightHigh δ t * affinityFactor (atomHigh M t))
      atTop (𝓝 0) := by
  apply squeeze_zero
    (fun t => mul_nonneg (atomWeightHigh_pos hδ t).le (affinityFactor_pos _).le)
    (fun t => ?_) (tendsto_atomWeightHigh δ)
  exact mul_le_of_le_one_right (atomWeightHigh_pos hδ t).le (affinityFactor_le_one _)

theorem tendsto_twoAtomAffinity {δ : ℝ} (hδ : 0 < δ) (M : ℝ) :
    Tendsto (twoAtomAffinity M δ) atTop (𝓝 (affinityFactor M)) := by
  have hlow : Tendsto (fun t => affinityFactor (atomLow M δ t))
      atTop (𝓝 (affinityFactor M)) :=
    continuous_affinityFactor.continuousAt.tendsto.comp (tendsto_atomLow M δ)
  have h := ((tendsto_atomWeightLow hδ).mul hlow).add
    (tendsto_weightedHighAffinity hδ M)
  change Tendsto (fun t => atomWeightLow δ t * affinityFactor (atomLow M δ t) +
    atomWeightHigh δ t * affinityFactor (atomHigh M t)) atTop (𝓝 (affinityFactor M))
  simpa only [one_mul, add_zero] using h

theorem twoAtomAffinity_lower_strict {M δ t : ℝ} (hM : 0 < M) (hδ : 0 < δ)
    (ht : δ / M ≤ t) : affinityFactor M < twoAtomAffinity M δ t := by
  have htpos := atomParameter_pos hM hδ ht
  have ha := atomLow_nonneg hM hδ ht
  have hb : 0 ≤ atomHigh M t := hM.le.trans (atomHigh_gt htpos).le
  have hab : atomLow M δ t ≠ atomHigh M t :=
    ne_of_lt ((atomLow_lt hδ htpos).trans (atomHigh_gt htpos))
  have h := strictConvexOn_affinityFactor.2 ha hb hab
    (atomWeightLow_pos hδ htpos) (atomWeightHigh_pos hδ t) (atomWeights_sum hδ t)
  simp only [smul_eq_mul] at h
  rw [twoAtom_firstMoment hδ (ne_of_gt htpos)] at h
  exact h

theorem exists_twoAtomParameter_of_between {M δ A : ℝ}
    (hM : 0 < M) (hδ : 0 < δ)
    (hAl : affinityFactor M < A) (hAu : A ≤ upperAffinity M (M ^ 2 + δ)) :
    ∃ t : ℝ, δ / M ≤ t ∧ twoAtomAffinity M δ t = A := by
  have hsmall : ∀ᶠ t : ℝ in atTop, twoAtomAffinity M δ t < A :=
    (tendsto_twoAtomAffinity hδ M).eventually_lt_const hAl
  obtain ⟨t, ht, htA⟩ := ((eventually_ge_atTop (δ / M)).and hsmall).exists
  have hc : ContinuousOn (twoAtomAffinity M δ) (Icc (δ / M) t) :=
    (continuousOn_twoAtomAffinity hM hδ).mono (fun _ hx => hx.1)
  have hbetween : A ∈ Icc (twoAtomAffinity M δ t) (twoAtomAffinity M δ (δ / M)) := by
    constructor
    · exact le_of_lt htA
    · rw [twoAtomAffinity_start hM hδ]
      exact hAu
  obtain ⟨u, hu, huA⟩ := intermediate_value_Icc' ht hc hbetween
  exact ⟨u, hu.1, huA⟩

theorem exists_twoAtom_affinity_of_between {M J4 A : ℝ}
    (hM : 0 < M) (hJ : M ^ 2 < J4)
    (hAl : affinityFactor M < A) (hAu : A ≤ upperAffinity M J4) :
    ∃ p q a b : ℝ, 0 < p ∧ 0 < q ∧ p + q = 1 ∧
      0 ≤ a ∧ a < M ∧ M < b ∧
      p * a + q * b = M ∧ p * a ^ 2 + q * b ^ 2 = J4 ∧
      p * affinityFactor a + q * affinityFactor b = A := by
  let δ := J4 - M ^ 2
  have hδ : 0 < δ := sub_pos.mpr hJ
  have hJδ : M ^ 2 + δ = J4 := by dsimp [δ]; ring
  obtain ⟨t, ht, htA⟩ := exists_twoAtomParameter_of_between hM hδ hAl
    (by simpa only [hJδ] using hAu)
  have htpos := atomParameter_pos hM hδ ht
  refine ⟨atomWeightLow δ t, atomWeightHigh δ t, atomLow M δ t, atomHigh M t,
    atomWeightLow_pos hδ htpos, atomWeightHigh_pos hδ t, atomWeights_sum hδ t,
    atomLow_nonneg hM hδ ht, atomLow_lt hδ htpos, atomHigh_gt htpos,
    twoAtom_firstMoment hδ (ne_of_gt htpos), ?_, htA⟩
  rw [twoAtom_secondMoment hδ (ne_of_gt htpos), hJδ]

theorem exists_twoAtom_affinity_of_zero_variance {M : ℝ} (hM : 0 ≤ M) :
    ∃ p q a b : ℝ, 0 < p ∧ 0 < q ∧ p + q = 1 ∧
      0 ≤ a ∧ 0 ≤ b ∧ p * a + q * b = M ∧
      p * a ^ 2 + q * b ^ 2 = M ^ 2 ∧
      p * affinityFactor a + q * affinityFactor b = affinityFactor M := by
  refine ⟨1/2, 1/2, M, M, by norm_num, by norm_num, by norm_num,
    hM, hM, ?_, ?_, ?_⟩ <;> ring

end ThermalAffinityRange
