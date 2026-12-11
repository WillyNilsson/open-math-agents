import PerturbedGibbs
import DuhamelStability
import Mathlib.Analysis.Real.Pi.Bounds

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.PerturbedGibbs
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics
open PC3084.InteractingWitness PC3084.LocalWitness PC3084.LocalStatic
open PC3084.MajoranaCompletion PC3084.ResponseStability PC3084.DuhamelStability

local instance sixDecidablePerturbedDynamics : DecidableEq (Qubits 6) := qubitsDecidableEq 6

def evolved (V : Op 6) : Op 6 :=
  timeEvolution (staticHamiltonian+V) (onSite 6 5 pauliZ) (3*Real.pi/4)

theorem evolved_output_error (V : Op 6) (hV : V.IsHermitian) :
    ‖evolved V - output‖ ≤ (3*Real.pi/2)*‖V‖ := by
  unfold evolved
  have h := evolution_perturbation_bound staticHamiltonian V (onSite 6 5 pauliZ)
    staticHamiltonian_isHermitian hV (3*Real.pi/4)
  rw [static_exact_transfer,
    PC3084.SpinNorms.hermitian_involution_norm _ (density_star _ _) (density_sq _ _),
    mul_one, abs_of_nonneg (by positivity : 0 ≤ 3*Real.pi/4)] at h
  convert h using 1; ring

/-- The literal matrix-exponential response, measured in the actual Gibbs
density of the SAME perturbed Hamiltonian, has this explicit lower bound. -/
theorem perturbed_dynamical_gibbs_lower (β : ℝ) (V : Op 6) (hV : V.IsHermitian) :
    (max 0 (Real.sqrt (thermalLower β ‖V‖) - 3*Real.pi*Real.sqrt 6*‖V‖))^2 ≤
      response (density β V) (evolved V) probes := by
  have h := response_lower_of_error β V (evolved V) hV ((3*Real.pi/2)*‖V‖)
    (evolved_output_error V hV)
  have heq : 2*Real.sqrt 6*((3*Real.pi/2)*‖V‖) = 3*Real.pi*Real.sqrt 6*‖V‖ := by ring
  simpa only [heq] using h

lemma cosh_tiny_bound (x : ℝ) (hx : 0 ≤ x) (hmax : x ≤ 1/200) :
    Real.cosh x ≤ 399/398 := by
  have he : Real.exp x ≤ 200/199 := by
    calc
      Real.exp x ≤ Real.exp (1/200 : ℝ) := Real.exp_le_exp.mpr hmax
      _ ≤ 1/(1-(1/200 : ℝ)) := Real.exp_bound_div_one_sub_of_interval (by norm_num) (by norm_num)
      _ = _ := by norm_num
  have hn : Real.exp (-x) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  rw [Real.cosh_eq]
  linarith

lemma cosh_near_one_bound (x : ℝ) (hx : 0 ≤ x) (hmax : x ≤ 201/200) :
    Real.cosh x ≤ 133/66 := by
  have heps : Real.exp (1/100 : ℝ) ≤ 100/99 := by
    convert Real.exp_bound_div_one_sub_of_interval (x := (1/100 : ℝ))
      (by norm_num) (by norm_num) using 1; norm_num
  have he : Real.exp x ≤ 100/33 := by
    calc
      Real.exp x ≤ Real.exp (1+(1/100 : ℝ)) := Real.exp_le_exp.mpr (by linarith)
      _ = Real.exp 1 * Real.exp (1/100 : ℝ) := Real.exp_add _ _
      _ ≤ 3*(100/99 : ℝ) :=
        mul_le_mul Real.exp_one_lt_three.le heps (Real.exp_pos _).le (by norm_num)
      _ = _ := by norm_num
  have hn : Real.exp (-x) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  rw [Real.cosh_eq]
  linarith

lemma thermalLower_rational (β v : ℝ) (hβ : |β| ≤ 1/2)
    (hv0 : 0 ≤ v) (hv : v ≤ 1/100) :
    (199/50 : ℝ)^2 ≤ thermalLower β v := by
  have ha : |β| * v ≤ 1/200 := by nlinarith [abs_nonneg β]
  have hb : |β| * (2+v) ≤ 201/200 := by nlinarith [abs_nonneg β]
  have hca := cosh_tiny_bound (|β| * v) (by positivity) ha
  have hcb := cosh_near_one_bound (|β| * (2+v)) (by positivity) hb
  have hia := one_div_le_one_div_of_le (Real.cosh_pos (|β| * v)) hca
  have hib := one_div_le_one_div_of_le (Real.cosh_pos (|β| * (2+v))) hcb
  norm_num only [one_div] at hia hib
  unfold thermalLower
  linarith

lemma dynamical_loss_rational (v : ℝ) (hv0 : 0 ≤ v) (hv : v ≤ 1/100) :
    3*Real.pi*Real.sqrt 6*v ≤ 1/4 := by
  have hp : Real.pi ≤ 10/3 := by linarith [Real.pi_lt_d2]
  have hs : Real.sqrt (6:ℝ) ≤ 5/2 := (Real.sqrt_le_iff).mpr ⟨by norm_num, by norm_num⟩
  calc
    _ ≤ 3*(10/3 : ℝ)*(5/2)*(1/100) := by gcongr
    _ = _ := by norm_num

/-- A fully explicit, nonzero robustness window at all physical temperatures
T>=2 in the original bounded-bond energy units. The hypothesis is the GLOBAL
operator norm of V, not an unscaled per-bond error. -/
theorem perturbed_response_uniform_window (β : ℝ) (V : Op 6) (hV : V.IsHermitian)
    (hβ : |β| ≤ 1/2) (hVnorm : ‖V‖ ≤ 1/100) :
    (373/100 : ℝ)^2 ≤ response (density β V) (evolved V) probes := by
  have ht := thermalLower_rational β ‖V‖ hβ (norm_nonneg _) hVnorm
  have hs : (199/50 : ℝ) ≤ Real.sqrt (thermalLower β ‖V‖) := by
    exact (Real.le_sqrt (by norm_num) (thermalLower_nonneg _ _)).mpr ht
  have he := dynamical_loss_rational ‖V‖ (norm_nonneg _) hVnorm
  have hr := sqrt_response_lower_of_error β V (evolved V) hV
    ((3*Real.pi/2)*‖V‖) (evolved_output_error V hV)
  have hre : 2*Real.sqrt 6*((3*Real.pi/2)*‖V‖) = 3*Real.pi*Real.sqrt 6*‖V‖ := by ring
  rw [hre] at hr
  have hlow : (373/100 : ℝ) ≤ Real.sqrt (response (density β V) (evolved V) probes) := by linarith
  have hsq := (sq_le_sq₀ (by norm_num : (0:ℝ) ≤ 373/100) (Real.sqrt_nonneg _)).mpr hlow
  rwa [Real.sq_sqrt (response_nonneg _ _ _)] at hsq

theorem perturbed_exceeds_bilinear_budget (β : ℝ) (V : Op 6) (hV : V.IsHermitian)
    (hβ : |β| ≤ 1/2) (hVnorm : ‖V‖ ≤ 1/100) :
    (40/3 : ℝ) < response (density β V) (evolved V) probes := by
  have h := perturbed_response_uniform_window β V hV hβ hVnorm
  norm_num at h ⊢
  linarith

theorem perturbed_not_bilinear (β : ℝ) (V : Op 6) (hV : V.IsHermitian)
    (hβ : |β| ≤ 1/2) (hVnorm : ‖V‖ ≤ 1/100)
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R*Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    evolved V ≠ rotatedSource 6 R a b := by
  intro heq
  have hbudget := six_mode_sharp_budget R hR a b hab (density β V)
    (density_positive β V hV) (density_trace β V hV)
  have hl := perturbed_exceeds_bilinear_budget β V hV hβ hVnorm
  rw [heq] at hl
  exact (not_lt_of_ge hbudget) hl

end
end PC3084.PerturbedGibbs
