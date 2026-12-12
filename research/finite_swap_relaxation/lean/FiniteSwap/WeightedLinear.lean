import FiniteSwap.WeightedJump

/-! Generic square-root conjugation, also usable for configuration generators. -/

noncomputable section

namespace FiniteSwap

variable {ι : Type*} [Fintype ι]

def weightLinearMap (pi : ι → ℝ) : (ι → ℝ) →ₗ[ℝ] EuclideanSpace ℝ ι where
  toFun := weightVector pi
  map_add' f g := by
    apply PiLp.ext
    intro x
    change Real.sqrt (pi x) * (f x + g x) =
      Real.sqrt (pi x) * f x + Real.sqrt (pi x) * g x
    ring
  map_smul' a f := by
    apply PiLp.ext
    intro x
    change Real.sqrt (pi x) * (a * f x) = a * (Real.sqrt (pi x) * f x)
    ring

def unweightLinearMap (pi : ι → ℝ) : EuclideanSpace ℝ ι →ₗ[ℝ] (ι → ℝ) where
  toFun := unweightVector pi
  map_add' v w := by
    funext x
    change (v x + w x) / Real.sqrt (pi x) =
      v x / Real.sqrt (pi x) + w x / Real.sqrt (pi x)
    ring
  map_smul' a v := by
    funext x
    change (a * v x) / Real.sqrt (pi x) = a * (v x / Real.sqrt (pi x))
    ring

def conjugatedWeightedOperator (pi : ι → ℝ) (A : (ι → ℝ) →ₗ[ℝ] (ι → ℝ)) :
    EuclideanSpace ℝ ι →ₗ[ℝ] EuclideanSpace ℝ ι :=
  (weightLinearMap pi).comp (A.comp (unweightLinearMap pi))

theorem conjugatedWeightedOperator_apply (pi : ι → ℝ)
    (A : (ι → ℝ) →ₗ[ℝ] (ι → ℝ)) (v : EuclideanSpace ℝ ι) :
    conjugatedWeightedOperator pi A v = weightVector pi (A (unweightVector pi v)) := rfl

theorem conjugatedWeightedOperator_pairing (pi : ι → ℝ)
    (A : (ι → ℝ) →ₗ[ℝ] (ι → ℝ)) (hpi : ∀ x, 0 < pi x)
    (v w : EuclideanSpace ℝ ι) :
    inner ℝ v (conjugatedWeightedOperator pi A w) =
      weightedPairing pi (unweightVector pi v) (A (unweightVector pi w)) := by
  calc
    _ = inner ℝ (weightVector pi (unweightVector pi v))
        (weightVector pi (A (unweightVector pi w))) := by
      rw [weight_unweightVector pi hpi]
      rfl
    _ = _ := weightVector_inner pi (fun x => le_of_lt (hpi x)) _ _

theorem conjugatedWeightedOperator_isSymmetric (pi : ι → ℝ)
    (A : (ι → ℝ) →ₗ[ℝ] (ι → ℝ)) (hpi : ∀ x, 0 < pi x)
    (hself : ∀ f g, weightedPairing pi (A f) g = weightedPairing pi f (A g)) :
    (conjugatedWeightedOperator pi A).IsSymmetric := by
  intro v w
  calc
    _ = inner ℝ w (conjugatedWeightedOperator pi A v) := real_inner_comm _ _
    _ = weightedPairing pi (unweightVector pi w) (A (unweightVector pi v)) :=
      conjugatedWeightedOperator_pairing pi A hpi w v
    _ = weightedPairing pi (A (unweightVector pi v)) (unweightVector pi w) :=
      weightedPairing_comm pi _ _
    _ = weightedPairing pi (unweightVector pi v) (A (unweightVector pi w)) :=
      hself _ _
    _ = inner ℝ v (conjugatedWeightedOperator pi A w) :=
      (conjugatedWeightedOperator_pairing pi A hpi v w).symm

theorem conjugatedWeightedOperator_nonneg (pi : ι → ℝ)
    (A : (ι → ℝ) →ₗ[ℝ] (ι → ℝ)) (hpi : ∀ x, 0 < pi x)
    (hpos : ∀ f, 0 ≤ weightedPairing pi f (A f))
    (v : EuclideanSpace ℝ ι) :
    0 ≤ inner ℝ v (conjugatedWeightedOperator pi A v) := by
  rw [conjugatedWeightedOperator_pairing pi A hpi]
  exact hpos _

theorem conjugatedWeightedOperator_isPositive (pi : ι → ℝ)
    (A : (ι → ℝ) →ₗ[ℝ] (ι → ℝ)) (hpi : ∀ x, 0 < pi x)
    (hself : ∀ f g, weightedPairing pi (A f) g = weightedPairing pi f (A g))
    (hpos : ∀ f, 0 ≤ weightedPairing pi f (A f)) :
    (conjugatedWeightedOperator pi A).IsPositive := by
  refine ⟨conjugatedWeightedOperator_isSymmetric pi A hpi hself, ?_⟩
  intro v
  change 0 ≤ inner ℝ (conjugatedWeightedOperator pi A v) v
  rw [real_inner_comm]
  exact conjugatedWeightedOperator_nonneg pi A hpi hpos v

theorem conjugatedWeightedOperator_weightVector (pi : ι → ℝ)
    (A : (ι → ℝ) →ₗ[ℝ] (ι → ℝ)) (hpi : ∀ x, 0 < pi x) (u : ι → ℝ) :
    conjugatedWeightedOperator pi A (weightVector pi u) = weightVector pi (A u) := by
  rw [conjugatedWeightedOperator_apply, unweight_weightVector pi hpi]

theorem conjugatedWeightedOperator_poisson (pi : ι → ℝ)
    (A : (ι → ℝ) →ₗ[ℝ] (ι → ℝ)) (hpi : ∀ x, 0 < pi x)
    (f u : ι → ℝ) (hu : A u = f) :
    conjugatedWeightedOperator pi A (weightVector pi u) = weightVector pi f := by
  rw [conjugatedWeightedOperator_weightVector pi A hpi, hu]

end FiniteSwap
