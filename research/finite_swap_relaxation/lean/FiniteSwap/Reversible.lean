import Mathlib

/-!
# Finite reversible jump operators and Poisson comparison

All operators and energies are defined from actual finite jump rates.
Detailed balance gives the Dirichlet identity; completing the energy square
then proves the Poisson variational principle and monotonicity under added
reversible rates. No inverse of a singular full-space generator is used.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

variable {ι : Type*} [Fintype ι]

def weightedPairing (pi f g : ι → ℝ) : ℝ := ∑ x, pi x * f x * g x

/-- Minus the actual finite jump generator. Self-transition rates cancel. -/
def jumpOperator (rates : ι → ι → ℝ) (u : ι → ℝ) (x : ι) : ℝ :=
  ∑ y, rates x y * (u x - u y)

def jumpBilinear (pi : ι → ℝ) (rates : ι → ι → ℝ) (f g : ι → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ x, ∑ y,
    (pi x * rates x y) * (f x - f y) * (g x - g y)

def jumpEnergy (pi : ι → ℝ) (rates : ι → ι → ℝ) (u : ι → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ x, ∑ y, (pi x * rates x y) * (u x - u y)^2

theorem weightedPairing_comm (pi f g : ι → ℝ) :
    weightedPairing pi f g = weightedPairing pi g f := by
  unfold weightedPairing
  apply Finset.sum_congr rfl
  intro x hx
  ring

theorem weightedPairing_sub_left (pi f g h : ι → ℝ) :
    weightedPairing pi (fun x => f x - g x) h =
      weightedPairing pi f h - weightedPairing pi g h := by
  simp [weightedPairing, mul_sub, sub_mul, Finset.sum_sub_distrib]

theorem jumpOperator_sub (rates : ι → ι → ℝ) (f g : ι → ℝ) :
    jumpOperator rates (fun x => f x - g x) =
      fun x => jumpOperator rates f x - jumpOperator rates g x := by
  funext x
  unfold jumpOperator
  rw [← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro y hy
  ring

theorem jumpOperator_const (rates : ι → ι → ℝ) (a : ℝ) :
    jumpOperator rates (fun _ => a) = fun _ => 0 := by
  funext x
  simp [jumpOperator]

theorem jumpBilinear_comm (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (f g : ι → ℝ) : jumpBilinear pi rates f g = jumpBilinear pi rates g f := by
  unfold jumpBilinear
  congr 1
  apply Finset.sum_congr rfl
  intro x hx
  apply Finset.sum_congr rfl
  intro y hy
  ring

theorem jumpBilinear_self (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (u : ι → ℝ) : jumpBilinear pi rates u u = jumpEnergy pi rates u := by
  unfold jumpBilinear jumpEnergy
  congr 1
  apply Finset.sum_congr rfl
  intro x hx
  apply Finset.sum_congr rfl
  intro y hy
  ring

/-- The finite Dirichlet identity follows from detailed balance itself. -/
theorem weightedPairing_jumpOperator (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hrev : ∀ x y, pi x * rates x y = pi y * rates y x)
    (f g : ι → ℝ) :
    weightedPairing pi f (jumpOperator rates g) = jumpBilinear pi rates f g := by
  let S : ℝ := ∑ x, ∑ y, (pi x * rates x y) * f x * (g x - g y)
  let T : ℝ := ∑ x, ∑ y, (pi x * rates x y) * f y * (g x - g y)
  have hp : weightedPairing pi f (jumpOperator rates g) = S := by
    unfold weightedPairing jumpOperator S
    simp_rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro x hx
    apply Finset.sum_congr rfl
    intro y hy
    ring
  have ht : T = -S := by
    unfold T S
    rw [Finset.sum_comm]
    simp_rw [← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro x hx
    apply Finset.sum_congr rfl
    intro y hy
    rw [hrev y x]
    ring
  have hb : jumpBilinear pi rates f g = (S - T) / 2 := by
    unfold jumpBilinear S T
    rw [← Finset.sum_sub_distrib]
    simp_rw [← Finset.sum_sub_distrib]
    have hs : (∑ x, ∑ y, (pi x * rates x y) * (f x - f y) * (g x - g y)) =
        ∑ x, ∑ y, ((pi x * rates x y) * f x * (g x - g y) -
          (pi x * rates x y) * f y * (g x - g y)) := by
      apply Finset.sum_congr rfl
      intro x hx
      apply Finset.sum_congr rfl
      intro y hy
      ring
    rw [hs]
    ring
  rw [hp, hb, ht]
  ring

theorem jumpEnergy_eq_pairing (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hrev : ∀ x y, pi x * rates x y = pi y * rates y x)
    (u : ι → ℝ) :
    jumpEnergy pi rates u = weightedPairing pi u (jumpOperator rates u) := by
  rw [weightedPairing_jumpOperator pi rates hrev, jumpBilinear_self]

theorem jumpEnergy_nonneg (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hpi : ∀ x, 0 ≤ pi x) (hr : ∀ x y, 0 ≤ rates x y) (u : ι → ℝ) :
    0 ≤ jumpEnergy pi rates u := by
  unfold jumpEnergy
  apply mul_nonneg (by norm_num)
  apply Finset.sum_nonneg
  intro x hx
  apply Finset.sum_nonneg
  intro y hy
  exact mul_nonneg (mul_nonneg (hpi x) (hr x y)) (sq_nonneg _)

theorem jumpEnergy_mono (pi : ι → ℝ) (rates₁ rates₂ : ι → ι → ℝ)
    (hpi : ∀ x, 0 ≤ pi x) (hr : ∀ x y, rates₁ x y ≤ rates₂ x y)
    (u : ι → ℝ) : jumpEnergy pi rates₁ u ≤ jumpEnergy pi rates₂ u := by
  unfold jumpEnergy
  apply mul_le_mul_of_nonneg_left _ (by norm_num)
  apply Finset.sum_le_sum
  intro x hx
  apply Finset.sum_le_sum
  intro y hy
  exact mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left (hr x y) (hpi x)) (sq_nonneg _)

theorem jumpEnergy_sub (pi : ι → ℝ) (rates : ι → ι → ℝ) (h u : ι → ℝ) :
    jumpEnergy pi rates (fun x => h x - u x) =
      jumpEnergy pi rates h + jumpEnergy pi rates u -
        2 * jumpBilinear pi rates h u := by
  unfold jumpEnergy jumpBilinear
  have hs : (∑ x, ∑ y, (pi x * rates x y) *
      ((h x - u x) - (h y - u y))^2) =
      (∑ x, ∑ y, (pi x * rates x y) * (h x - h y)^2) +
      (∑ x, ∑ y, (pi x * rates x y) * (u x - u y)^2) -
      2 * (∑ x, ∑ y, (pi x * rates x y) * (h x - h y) * (u x - u y)) := by
    simp_rw [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl
    intro x hx
    apply Finset.sum_congr rfl
    intro y hy
    ring
  rw [hs]
  ring

/-- Exact completion of the square for a genuine Poisson solution. -/
theorem poisson_variational_identity (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hrev : ∀ x y, pi x * rates x y = pi y * rates y x)
    (f u h : ι → ℝ) (hu : jumpOperator rates u = f) :
    2 * weightedPairing pi f h - jumpEnergy pi rates h =
      weightedPairing pi f u - jumpEnergy pi rates (fun x => h x - u x) := by
  have hh : weightedPairing pi f h = jumpBilinear pi rates h u := by
    rw [weightedPairing_comm, ← hu, weightedPairing_jumpOperator pi rates hrev]
  have hhU : weightedPairing pi f u = jumpEnergy pi rates u := by
    rw [weightedPairing_comm, ← hu, weightedPairing_jumpOperator pi rates hrev,
      jumpBilinear_self]
  rw [hh, hhU, jumpEnergy_sub]
  ring

theorem poisson_variational_upper (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hpi : ∀ x, 0 ≤ pi x) (hr : ∀ x y, 0 ≤ rates x y)
    (hrev : ∀ x y, pi x * rates x y = pi y * rates y x)
    (f u h : ι → ℝ) (hu : jumpOperator rates u = f) :
    2 * weightedPairing pi f h - jumpEnergy pi rates h ≤ weightedPairing pi f u := by
  rw [poisson_variational_identity pi rates hrev f u h hu]
  exact sub_le_self _ (jumpEnergy_nonneg pi rates hpi hr _)

/-- Adding reversible rates decreases the Poisson quadratic form. The
constant kernel is harmless: only actual Poisson equations are required. -/
theorem poisson_comparison (pi : ι → ℝ) (rates₁ rates₂ : ι → ι → ℝ)
    (hpi : ∀ x, 0 ≤ pi x) (hr₁ : ∀ x y, 0 ≤ rates₁ x y)
    (hrev₁ : ∀ x y, pi x * rates₁ x y = pi y * rates₁ y x)
    (hrev₂ : ∀ x y, pi x * rates₂ x y = pi y * rates₂ y x)
    (hr : ∀ x y, rates₁ x y ≤ rates₂ x y)
    (f u₁ u₂ : ι → ℝ)
    (hu₁ : jumpOperator rates₁ u₁ = f) (hu₂ : jumpOperator rates₂ u₂ = f) :
    weightedPairing pi f u₂ ≤ weightedPairing pi f u₁ := by
  have hv := poisson_variational_upper pi rates₁ hpi hr₁ hrev₁ f u₁ u₂ hu₁
  have hm := jumpEnergy_mono pi rates₁ rates₂ hpi hr u₂
  have he : jumpEnergy pi rates₂ u₂ = weightedPairing pi f u₂ := by
    rw [jumpEnergy_eq_pairing pi rates₂ hrev₂, hu₂, weightedPairing_comm]
  rw [he] at hm
  linarith

/-- Exact residual energy, when the trial potential is orthogonal to its
Poisson residual, as in the count-projection argument. -/
theorem poisson_residual_identity (pi : ι → ℝ) (rates : ι → ι → ℝ)
    (hrev : ∀ x y, pi x * rates x y = pi y * rates y x)
    (f u u₀ : ι → ℝ) (hu : jumpOperator rates u = f)
    (horth : weightedPairing pi (fun x => f x - jumpOperator rates u₀ x) u₀ = 0) :
    weightedPairing pi f u - weightedPairing pi f u₀ =
      jumpEnergy pi rates (fun x => u x - u₀ x) := by
  have heu : jumpEnergy pi rates u = weightedPairing pi f u := by
    rw [jumpEnergy_eq_pairing pi rates hrev, hu, weightedPairing_comm]
  have he₀ : jumpEnergy pi rates u₀ = weightedPairing pi f u₀ := by
    rw [weightedPairing_sub_left] at horth
    rw [weightedPairing_comm pi (jumpOperator rates u₀) u₀,
      ← jumpEnergy_eq_pairing pi rates hrev] at horth
    linarith
  have hcross : jumpBilinear pi rates u u₀ = weightedPairing pi f u₀ := by
    rw [jumpBilinear_comm, ← weightedPairing_jumpOperator pi rates hrev, hu,
      weightedPairing_comm]
  rw [jumpEnergy_sub, heu, he₀, hcross]
  ring

end FiniteSwap
