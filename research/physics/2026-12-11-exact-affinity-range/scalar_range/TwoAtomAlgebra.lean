import AffinityStrict

/-! An explicit two-point family with prescribed first and second moments.
The points represent squared log gaps, so these are the physical second and fourth moments.
-/

noncomputable section
open Set Filter
open scoped BigOperators Topology

namespace ThermalAffinityRange

def atomLow (M δ t : ℝ) : ℝ := M - δ / t
def atomHigh (M t : ℝ) : ℝ := M + t
def atomWeightLow (δ t : ℝ) : ℝ := t ^ 2 / (t ^ 2 + δ)
def atomWeightHigh (δ t : ℝ) : ℝ := δ / (t ^ 2 + δ)

def twoAtomAffinity (M δ t : ℝ) : ℝ :=
  atomWeightLow δ t * affinityFactor (atomLow M δ t) +
    atomWeightHigh δ t * affinityFactor (atomHigh M t)

lemma atomDenom_pos {δ : ℝ} (hδ : 0 < δ) (t : ℝ) : 0 < t ^ 2 + δ :=
  add_pos_of_nonneg_of_pos (sq_nonneg t) hδ

lemma atomParameter_pos {M δ t : ℝ} (hM : 0 < M) (hδ : 0 < δ)
    (ht : δ / M ≤ t) : 0 < t :=
  (div_pos hδ hM).trans_le ht

lemma atomLow_nonneg {M δ t : ℝ} (hM : 0 < M) (hδ : 0 < δ)
    (ht : δ / M ≤ t) : 0 ≤ atomLow M δ t := by
  have htpos := atomParameter_pos hM hδ ht
  unfold atomLow
  apply sub_nonneg.mpr
  apply (div_le_iff₀ htpos).mpr
  have h := (div_le_iff₀ hM).mp ht
  nlinarith

lemma atomLow_lt {M δ t : ℝ} (hδ : 0 < δ) (ht : 0 < t) :
    atomLow M δ t < M := by
  unfold atomLow
  exact sub_lt_self M (div_pos hδ ht)

lemma atomHigh_gt {M t : ℝ} (ht : 0 < t) : M < atomHigh M t := by
  unfold atomHigh
  linarith

lemma atomWeightLow_pos {δ t : ℝ} (hδ : 0 < δ) (ht : 0 < t) :
    0 < atomWeightLow δ t := by
  exact div_pos (sq_pos_of_pos ht) (atomDenom_pos hδ t)

lemma atomWeightHigh_pos {δ : ℝ} (hδ : 0 < δ) (t : ℝ) :
    0 < atomWeightHigh δ t := by
  exact div_pos hδ (atomDenom_pos hδ t)

lemma atomWeights_sum {δ : ℝ} (hδ : 0 < δ) (t : ℝ) :
    atomWeightLow δ t + atomWeightHigh δ t = 1 := by
  unfold atomWeightLow atomWeightHigh
  rw [← add_div, div_self (ne_of_gt (atomDenom_pos hδ t))]

lemma atomWeightLow_eq_one_sub {δ : ℝ} (hδ : 0 < δ) (t : ℝ) :
    atomWeightLow δ t = 1 - atomWeightHigh δ t := by
  linarith [atomWeights_sum hδ t]

lemma twoAtom_firstMoment {M δ t : ℝ} (hδ : 0 < δ) (ht : t ≠ 0) :
    atomWeightLow δ t * atomLow M δ t +
      atomWeightHigh δ t * atomHigh M t = M := by
  unfold atomWeightLow atomLow atomWeightHigh atomHigh
  field_simp [ht, ne_of_gt (atomDenom_pos hδ t)]
  ring

lemma twoAtom_secondMoment {M δ t : ℝ} (hδ : 0 < δ) (ht : t ≠ 0) :
    atomWeightLow δ t * atomLow M δ t ^ 2 +
      atomWeightHigh δ t * atomHigh M t ^ 2 = M ^ 2 + δ := by
  unfold atomWeightLow atomLow atomWeightHigh atomHigh
  field_simp [ht, ne_of_gt (atomDenom_pos hδ t)]
  ring

lemma atomLow_start {M δ : ℝ} (_hM : 0 < M) (hδ : 0 < δ) :
    atomLow M δ (δ / M) = 0 := by
  unfold atomLow
  field_simp
  ring

lemma atomHigh_start {M δ : ℝ} (hM : 0 < M) :
    atomHigh M (δ / M) = (M ^ 2 + δ) / M := by
  unfold atomHigh
  field_simp

lemma atomWeightHigh_start {M δ : ℝ} (hM : 0 < M) (hδ : 0 < δ) :
    atomWeightHigh δ (δ / M) = M ^ 2 / (M ^ 2 + δ) := by
  unfold atomWeightHigh
  field_simp [ne_of_gt (atomDenom_pos hδ (δ / M)),
    ne_of_gt (atomDenom_pos hδ M)]
  ring

lemma twoAtomAffinity_start {M δ : ℝ} (hM : 0 < M) (hδ : 0 < δ) :
    twoAtomAffinity M δ (δ / M) = upperAffinity M (M ^ 2 + δ) := by
  unfold twoAtomAffinity
  rw [atomWeightLow_eq_one_sub hδ, atomWeightHigh_start hM hδ,
    atomLow_start hM hδ, atomHigh_start hM, affinityFactor_zero]
  unfold upperAffinity
  ring

lemma continuous_atomWeightLow {δ : ℝ} (hδ : 0 < δ) :
    Continuous (atomWeightLow δ) := by
  exact (continuous_id.pow 2).div ((continuous_id.pow 2).add continuous_const)
    (fun t => ne_of_gt (atomDenom_pos hδ t))

lemma continuous_atomWeightHigh {δ : ℝ} (hδ : 0 < δ) :
    Continuous (atomWeightHigh δ) := by
  exact continuous_const.div ((continuous_id.pow 2).add continuous_const)
    (fun t => ne_of_gt (atomDenom_pos hδ t))

lemma continuous_atomHigh (M : ℝ) : Continuous (atomHigh M) :=
  continuous_const.add continuous_id

lemma continuousOn_atomLow {M δ : ℝ} (hM : 0 < M) (hδ : 0 < δ) :
    ContinuousOn (atomLow M δ) (Ici (δ / M)) := by
  exact continuousOn_const.sub (continuousOn_const.div continuousOn_id
    (fun t ht => ne_of_gt (atomParameter_pos hM hδ ht)))

theorem continuousOn_twoAtomAffinity {M δ : ℝ} (hM : 0 < M) (hδ : 0 < δ) :
    ContinuousOn (twoAtomAffinity M δ) (Ici (δ / M)) := by
  exact ((continuous_atomWeightLow hδ).continuousOn.mul
    (continuous_affinityFactor.comp_continuousOn (continuousOn_atomLow hM hδ))).add
    ((continuous_atomWeightHigh hδ).continuousOn.mul
      (continuous_affinityFactor.comp (continuous_atomHigh M)).continuousOn)

end ThermalAffinityRange
