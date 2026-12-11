import StaticMain

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.PerturbedGibbs
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics
open PC3084.InteractingWitness PC3084.LocalWitness PC3084.LocalStatic
open PC3084.MajoranaCompletion PC3084.ResponseStability ThermalMatrix

local instance sixDecidablePerturbed : DecidableEq (Qubits 6) := qubitsDecidableEq 6

/-- The thermal preparation and the perturbed evolution use this same Hamiltonian. -/
def density (β : ℝ) (V : Op 6) : Op 6 :=
  matrixGibbsDensity β (staticHamiltonian + V)

lemma perturbed_isHermitian (V : Op 6) (hV : V.IsHermitian) :
    (staticHamiltonian + V).IsHermitian := staticHamiltonian_isHermitian.add hV

lemma density_positive (β : ℝ) (V : Op 6) (hV : V.IsHermitian) :
    (density β V).PosSemidef :=
  matrixGibbsDensity_posSemidef β _ (perturbed_isHermitian V hV)

lemma density_trace (β : ℝ) (V : Op 6) (hV : V.IsHermitian) :
    (density β V).trace = 1 :=
  matrixGibbsDensity_trace_one β _ (perturbed_isHermitian V hV)

def affinity (β : ℝ) (V : Op 6) (j : Fin 6) : ℝ :=
  (CFC.sqrt (density β V) * (channel j)ᴴ * CFC.sqrt (density β V) * channel j).trace.re

lemma channel_perturbation_norm (V : Op 6) (j : Fin 6) :
    ‖comm V (channel j)‖ ≤ 2 * ‖V‖ :=
  bracket_norm_le V (channel j) (channel_norm_le j)

lemma perturbed_channel_norm (V : Op 6) (j : Fin 6) :
    ‖comm (staticHamiltonian + V) (channel j)‖ ≤ 4 + 2 * ‖V‖ := by
  rw [PC3084.LocalStatic.comm_add_left]
  exact (norm_add_le _ _).trans
    (add_le_add (static_channel_norm_le_four j) (channel_perturbation_norm V j))

lemma first_two_channel_norm (V : Op 6) (j : Fin 6) (hj : j.val < 2) :
    ‖comm (staticHamiltonian + V) (channel j)‖ ≤ 2 * ‖V‖ := by
  rw [PC3084.LocalStatic.comm_add_left, static_channel_zero j hj, zero_add]
  exact channel_perturbation_norm V j

lemma affinity_lower_of_norm (β : ℝ) (V : Op 6) (hV : V.IsHermitian)
    (j : Fin 6) (c : ℝ) (hc : 0 ≤ c)
    (hbound : ‖comm (staticHamiltonian + V) (channel j)‖ ≤ 2*c) :
    (Real.cosh (|β| * c))⁻¹ ≤ affinity β V j := by
  have hg := (gibbs_unitary_trace_bounds β (staticHamiltonian + V)
    (perturbed_isHermitian V hV) (channelUnitary j)).1
  have ha : |β|/2 * ‖comm (staticHamiltonian + V) (channel j)‖ ≤ |β| * c := by
    nlinarith [mul_le_mul_of_nonneg_left hbound (abs_nonneg β)]
  have hx : 0 ≤ |β|/2 * ‖comm (staticHamiltonian + V) (channel j)‖ := by positivity
  have hy : 0 ≤ |β| * c := mul_nonneg (abs_nonneg β) hc
  have he : Real.cosh (|β|/2 * ‖comm (staticHamiltonian + V) (channel j)‖) ≤ Real.cosh (|β| * c) := Real.cosh_le_cosh.mpr (by
    rw [abs_of_nonneg hx, abs_of_nonneg hy]
    exact ha)
  have hi := one_div_le_one_div_of_le
    (Real.cosh_pos (|β|/2 * ‖comm (staticHamiltonian + V) (channel j)‖)) he
  have hi' : (Real.cosh (|β| * c))⁻¹ ≤
      (Real.cosh (|β|/2 * ‖comm (staticHamiltonian + V) (channel j)‖))⁻¹ := by
    simpa only [one_div] using hi
  exact hi'.trans hg

lemma affinity_lower (β : ℝ) (V : Op 6) (hV : V.IsHermitian) (j : Fin 6) :
    (Real.cosh (|β| * (2+‖V‖)))⁻¹ ≤ affinity β V j := by
  apply affinity_lower_of_norm β V hV j (2+‖V‖) (by positivity)
  nlinarith [perturbed_channel_norm V j]

lemma affinity_first_two_lower (β : ℝ) (V : Op 6) (hV : V.IsHermitian)
    (j : Fin 6) (hj : j.val < 2) :
    (Real.cosh (|β| * ‖V‖))⁻¹ ≤ affinity β V j :=
  affinity_lower_of_norm β V hV j ‖V‖ (norm_nonneg _) (first_two_channel_norm V j hj)

lemma response_channel (β : ℝ) (V : Op 6) (j : Fin 6) :
    sourceDensityResponse 6 output (density β V) j = 4 * affinity β V j := by
  unfold sourceDensityResponse
  rw [output_commutator]
  change (CFC.sqrt (density β V) * ((2 : ℂ) • channel j)ᴴ *
    CFC.sqrt (density β V) * ((2 : ℂ) • channel j)).trace.re = _
  simp only [Matrix.conjTranspose_smul, smul_mul_assoc, mul_smul_comm,
    smul_smul, Matrix.trace_smul, affinity]
  norm_num [Complex.mul_re]

/-- The output string is tested in the Gibbs density of H+V, without assuming
that it is the exact endpoint of that perturbed evolution. -/
def thermalLower (β v : ℝ) : ℝ :=
  8 * (Real.cosh (|β| * v))⁻¹ + 16 * (Real.cosh (|β| * (2+v)))⁻¹

lemma thermalLower_nonneg (β v : ℝ) : 0 ≤ thermalLower β v := by
  unfold thermalLower
  positivity

theorem output_perturbed_gibbs_lower (β : ℝ) (V : Op 6) (hV : V.IsHermitian) :
    thermalLower β ‖V‖ ≤ ∑ j, sourceDensityResponse 6 output (density β V) j := by
  simp only [response_channel]
  have h0 := affinity_first_two_lower β V hV 0 (by norm_num)
  have h1 := affinity_first_two_lower β V hV 1 (by norm_num)
  have h2 := affinity_lower β V hV 2
  have h3 := affinity_lower β V hV 3
  have h4 := affinity_lower β V hV 4
  have h5 := affinity_lower β V hV 5
  unfold thermalLower
  norm_num [Fin.sum_univ_succ]
  linarith

def probes : Fin 6 → Op 6 := fun j ↦ onSite 6 j pauliZ

lemma probes_norm (j : Fin 6) : ‖probes j‖ ≤ 1 :=
  (PC3084.SpinNorms.hermitian_involution_norm _ (density_star _ _) (density_sq _ _)).le

/-- A bound for the actual half-density matrix response, requiring only an
operator-norm approximation to the exact unperturbed output. -/
theorem sqrt_response_lower_of_error (β : ℝ) (V X : Op 6) (hV : V.IsHermitian)
    (ε : ℝ) (herror : ‖X-output‖ ≤ ε) :
    Real.sqrt (thermalLower β ‖V‖) - 2*Real.sqrt 6*ε ≤
      Real.sqrt (response (density β V) X probes) := by
  have hL : thermalLower β ‖V‖ ≤ response (density β V) output probes :=
    output_perturbed_gibbs_lower β V hV
  have hs := Real.sqrt_le_sqrt hL
  have h := sqrt_response_lipschitz (density β V) X output probes
    (density_positive β V hV) (density_trace β V hV) probes_norm
  have ha := neg_abs_le (Real.sqrt (response (density β V) X probes) -
    Real.sqrt (response (density β V) output probes))
  have he : 2*Real.sqrt 6*‖X-output‖ ≤ 2*Real.sqrt 6*ε := by gcongr
  simp only [Fintype.card_fin, Nat.cast_ofNat] at h
  linarith

/-- Squaring is protected by max zero; the bound is valid for every finite
inverse temperature and every error size, including a vacuous zero lower bound. -/
theorem response_lower_of_error (β : ℝ) (V X : Op 6) (hV : V.IsHermitian)
    (ε : ℝ) (herror : ‖X-output‖ ≤ ε) :
    (max 0 (Real.sqrt (thermalLower β ‖V‖) - 2*Real.sqrt 6*ε))^2 ≤
      response (density β V) X probes := by
  have h := sqrt_response_lower_of_error β V X hV ε herror
  have hm := max_le (Real.sqrt_nonneg (response (density β V) X probes)) h
  have hsq := (sq_le_sq₀ (le_max_left _ _) (Real.sqrt_nonneg _)).2 hm
  rwa [Real.sq_sqrt (response_nonneg _ _ _)] at hsq

/-- A positive margin over the actual finite-size bilinear budget suffices
for exclusion in the same perturbed Gibbs state. -/
theorem exceeds_budget_of_margin (β : ℝ) (V X : Op 6) (hV : V.IsHermitian)
    (ε : ℝ) (herror : ‖X-output‖ ≤ ε)
    (hmargin : Real.sqrt (40/3 : ℝ) + 2*Real.sqrt 6*ε <
      Real.sqrt (thermalLower β ‖V‖)) :
    (40/3 : ℝ) < response (density β V) X probes := by
  have h := sqrt_response_lower_of_error β V X hV ε herror
  have hs : Real.sqrt (40/3 : ℝ) < Real.sqrt (response (density β V) X probes) := by linarith
  exact (Real.sqrt_lt_sqrt_iff (by norm_num)).mp hs

end
end PC3084.PerturbedGibbs
