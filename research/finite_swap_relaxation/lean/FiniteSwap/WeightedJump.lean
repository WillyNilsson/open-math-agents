import FiniteSwap.Reversible

/-!
# Square-root-weight conjugation of finite reversible jump generators

This module constructs a genuine linear operator on Euclidean space from
finite jump rates and proves its symmetry and positivity from detailed
balance. Poisson solutions transfer through an explicit invertible weight map.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

variable {ι : Type*} [Fintype ι]

def weightVector (pi f : ι → ℝ) : EuclideanSpace ℝ ι :=
  WithLp.toLp 2 (fun x => Real.sqrt (pi x) * f x)

def unweightVector (pi : ι → ℝ) (v : EuclideanSpace ℝ ι) : ι → ℝ :=
  fun x => v x / Real.sqrt (pi x)

theorem unweight_weightVector (pi : ι → ℝ) (hpi : ∀ x, 0 < pi x) (f : ι → ℝ) :
    unweightVector pi (weightVector pi f) = f := by
  funext x
  change Real.sqrt (pi x) * f x / Real.sqrt (pi x) = f x
  have hs : Real.sqrt (pi x) ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (hpi x))
  field_simp [hs]

theorem weight_unweightVector (pi : ι → ℝ) (hpi : ∀ x, 0 < pi x)
    (v : EuclideanSpace ℝ ι) : weightVector pi (unweightVector pi v) = v := by
  apply PiLp.ext
  intro x
  change Real.sqrt (pi x) * (v x / Real.sqrt (pi x)) = v x
  have hs : Real.sqrt (pi x) ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (hpi x))
  field_simp [hs]

theorem weightVector_inner (pi : ι → ℝ) (hpi : ∀ x, 0 ≤ pi x) (f g : ι → ℝ) :
    inner ℝ (weightVector pi f) (weightVector pi g) = weightedPairing pi f g := by
  unfold weightVector weightedPairing
  rw [EuclideanSpace.inner_toLp_toLp]
  simp only [dotProduct, Pi.star_apply, star_trivial]
  apply Finset.sum_congr rfl
  intro x hx
  calc
    _ = (Real.sqrt (pi x)) ^ 2 * f x * g x := by ring
    _ = _ := by rw [Real.sq_sqrt (hpi x)]

/-- The actual similarity transform `sqrt(pi) H sqrt(pi)^(-1)`. -/
def conjugatedJumpOperator (pi : ι → ℝ) (rates : ι → ι → ℝ) :
    EuclideanSpace ℝ ι →ₗ[ℝ] EuclideanSpace ℝ ι where
  toFun v := weightVector pi (jumpOperator rates (unweightVector pi v))
  map_add' v w := by
    apply PiLp.ext
    intro x
    change Real.sqrt (pi x) *
        (∑ y, rates x y * ((v x + w x) / Real.sqrt (pi x) -
          (v y + w y) / Real.sqrt (pi y))) =
      Real.sqrt (pi x) * (∑ y, rates x y * (v x / Real.sqrt (pi x) -
          v y / Real.sqrt (pi y))) +
        Real.sqrt (pi x) * (∑ y, rates x y * (w x / Real.sqrt (pi x) -
          w y / Real.sqrt (pi y)))
    rw [← mul_add, ← Finset.sum_add_distrib]
    congr 1
    apply Finset.sum_congr rfl
    intro y hy
    ring
  map_smul' a v := by
    apply PiLp.ext
    intro x
    change Real.sqrt (pi x) *
        (∑ y, rates x y * ((a * v x) / Real.sqrt (pi x) -
          (a * v y) / Real.sqrt (pi y))) =
      a * (Real.sqrt (pi x) * (∑ y, rates x y * (v x / Real.sqrt (pi x) -
          v y / Real.sqrt (pi y))))
    have hs : (∑ y, rates x y * ((a * v x) / Real.sqrt (pi x) -
        (a * v y) / Real.sqrt (pi y))) =
        a * (∑ y, rates x y * (v x / Real.sqrt (pi x) -
          v y / Real.sqrt (pi y))) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro y hy
      ring
    rw [hs]
    ring

theorem conjugatedJumpOperator_pairing (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hpi : ∀ x, 0 < pi x) (v w : EuclideanSpace ℝ ι) :
    inner ℝ v (conjugatedJumpOperator pi rates w) =
      weightedPairing pi (unweightVector pi v)
        (jumpOperator rates (unweightVector pi w)) := by
  calc
    _ = inner ℝ (weightVector pi (unweightVector pi v))
        (weightVector pi (jumpOperator rates (unweightVector pi w))) := by
      rw [weight_unweightVector pi hpi]
      rfl
    _ = _ := weightVector_inner pi (fun x => le_of_lt (hpi x)) _ _

theorem conjugatedJumpOperator_isSymmetric (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hpi : ∀ x, 0 < pi x)
    (hrev : ∀ x y, pi x * rates x y = pi y * rates y x) :
    (conjugatedJumpOperator pi rates).IsSymmetric := by
  intro v w
  calc
    _ = inner ℝ w (conjugatedJumpOperator pi rates v) := real_inner_comm _ _
    _ = jumpBilinear pi rates (unweightVector pi w) (unweightVector pi v) := by
      rw [conjugatedJumpOperator_pairing pi rates hpi,
        weightedPairing_jumpOperator pi rates hrev]
    _ = jumpBilinear pi rates (unweightVector pi v) (unweightVector pi w) :=
      jumpBilinear_comm pi rates _ _
    _ = inner ℝ v (conjugatedJumpOperator pi rates w) := by
      rw [conjugatedJumpOperator_pairing pi rates hpi,
        weightedPairing_jumpOperator pi rates hrev]

theorem conjugatedJumpOperator_nonneg (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hpi : ∀ x, 0 < pi x) (hr : ∀ x y, 0 ≤ rates x y)
    (hrev : ∀ x y, pi x * rates x y = pi y * rates y x)
    (v : EuclideanSpace ℝ ι) :
    0 ≤ inner ℝ v (conjugatedJumpOperator pi rates v) := by
  rw [conjugatedJumpOperator_pairing pi rates hpi,
    weightedPairing_jumpOperator pi rates hrev, jumpBilinear_self]
  exact jumpEnergy_nonneg pi rates (fun x => le_of_lt (hpi x)) hr _

theorem conjugatedJumpOperator_isPositive (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hpi : ∀ x, 0 < pi x) (hr : ∀ x y, 0 ≤ rates x y)
    (hrev : ∀ x y, pi x * rates x y = pi y * rates y x) :
    (conjugatedJumpOperator pi rates).IsPositive := by
  refine ⟨conjugatedJumpOperator_isSymmetric pi rates hpi hrev, ?_⟩
  intro v
  change 0 ≤ inner ℝ (conjugatedJumpOperator pi rates v) v
  rw [real_inner_comm]
  exact conjugatedJumpOperator_nonneg pi rates hpi hr hrev v

theorem conjugatedJumpOperator_weightVector (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hpi : ∀ x, 0 < pi x) (u : ι → ℝ) :
    conjugatedJumpOperator pi rates (weightVector pi u) =
      weightVector pi (jumpOperator rates u) := by
  change weightVector pi (jumpOperator rates (unweightVector pi (weightVector pi u))) = _
  rw [unweight_weightVector pi hpi]

theorem conjugatedJumpOperator_poisson (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hpi : ∀ x, 0 < pi x) (f u : ι → ℝ) (hu : jumpOperator rates u = f) :
    conjugatedJumpOperator pi rates (weightVector pi u) = weightVector pi f := by
  rw [conjugatedJumpOperator_weightVector pi rates hpi, hu]

end FiniteSwap
