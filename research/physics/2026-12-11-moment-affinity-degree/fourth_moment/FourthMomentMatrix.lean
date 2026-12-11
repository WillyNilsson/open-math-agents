import ThermalEnvelopeSharpness
import FourthKernel

/-! Complete sharp fourth-moment matrix theorem and Hermitian two-level attainment.
Project direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

/-! ## MomentAveraging -/

/-!
# Finite size-biased Jensen and moment feasibility

These general lemmas underlie the fourth energy-transfer moment inequality.
Willy Nilsson directed the research. ChatGPT performed the formalization.
-/

noncomputable section
open Set
open scoped BigOperators

namespace ThermalOverlap

theorem finite_weighted_moment_feasibility {ι : Type*} (s : Finset ι)
    (w y : ι → ℝ) (hw : ∀ i ∈ s, 0 ≤ w i) :
    (∑ i ∈ s, w i * y i) ^ 2 ≤
      (∑ i ∈ s, w i) * (∑ i ∈ s, w i * y i ^ 2) := by
  apply Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul s hw
    (fun i hi => mul_nonneg (hw i hi) (sq_nonneg _))
  intro i hi
  exact le_of_eq (by ring)

theorem finite_secondMoment_pos {ι : Type*} (s : Finset ι)
    (w y : ι → ℝ) (hw : ∀ i ∈ s, 0 ≤ w i)
    (hV : 0 < ∑ i ∈ s, w i * y i) :
    0 < ∑ i ∈ s, w i * y i ^ 2 := by
  have hR : 0 ≤ ∑ i ∈ s, w i := Finset.sum_nonneg hw
  have hCS := finite_weighted_moment_feasibility s w y hw
  by_contra hn
  have hn' : (∑ i ∈ s, w i * y i ^ 2) ≤ 0 := le_of_not_gt hn
  have hp := mul_nonpos_of_nonneg_of_nonpos hR hn'
  nlinarith [sq_pos_of_pos hV]

/-- Jensen under weights proportional to the original weight times the
nonnegative energy variable. No normalization is assumed on the original mass. -/
theorem finite_sizeBiased_jensen {ι : Type*} (s : Finset ι)
    (w y : ι → ℝ) (hw : ∀ i ∈ s, 0 ≤ w i)
    (hy : ∀ i ∈ s, 0 ≤ y i)
    (hV : 0 < ∑ i ∈ s, w i * y i)
    (f : ℝ → ℝ) (hf : ConvexOn ℝ (Ici (0 : ℝ)) f) :
    (∑ i ∈ s, w i * y i) *
        f ((∑ i ∈ s, w i * y i ^ 2) / (∑ i ∈ s, w i * y i))
      ≤ ∑ i ∈ s, w i * y i * f (y i) := by
  have hJ := hf.map_centerMass_le
    (fun i hi => mul_nonneg (hw i hi) (hy i hi)) hV
    (p := y) (fun i hi => Set.mem_Ici.mpr (hy i hi))
  have hJ' : f ((∑ i ∈ s, w i * y i ^ 2) / (∑ i ∈ s, w i * y i)) ≤
      (∑ i ∈ s, w i * y i * f (y i)) / (∑ i ∈ s, w i * y i) := by
    simpa only [Finset.centerMass, smul_eq_mul, Function.comp_apply, pow_two,
      div_eq_mul_inv, mul_comm, mul_left_comm, mul_assoc] using hJ
  simpa only [mul_comm] using (le_div_iff₀ hV).mp hJ'

variable {ι : Type*} [Fintype ι] [Nonempty ι]

/-- Fourth spectral energy-transfer moment, with the same Gibbs weights
as the existing zeroth and second moments. -/
def fourthEnergyMoment (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) : ℝ :=
  ∑ ij, gibbsWeight β E d ij * gap E ij ^ 4

theorem fourthEnergyMoment_nonneg (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) : 0 ≤ fourthEnergyMoment β E d := by
  apply Finset.sum_nonneg
  intro ij _
  exact mul_nonneg (gibbsWeight_nonneg β E d hd ij) (by positivity)

theorem gibbs_fourthMoment_feasibility (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) :
    energyMoment β E d ^ 2 ≤ symmetricMass β E d * fourthEnergyMoment β E d := by
  have h := finite_weighted_moment_feasibility Finset.univ
    (gibbsWeight β E d) (fun ij => gap E ij ^ 2)
    (fun ij _ => gibbsWeight_nonneg β E d hd ij)
  simpa only [energyMoment, symmetricMass, fourthEnergyMoment, ← pow_mul] using h

theorem fourthEnergyMoment_pos (β : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ)
    (hd : ∀ ij, 0 ≤ d ij) (hV : 0 < energyMoment β E d) :
    0 < fourthEnergyMoment β E d := by
  have h := finite_secondMoment_pos Finset.univ
    (gibbsWeight β E d) (fun ij => gap E ij ^ 2)
    (fun ij _ => gibbsWeight_nonneg β E d hd ij) hV
  simpa only [fourthEnergyMoment, ← pow_mul] using h

end ThermalOverlap

/-! ## FourthMomentMatrixBridge -/

/-! Fourth energy-transfer moments of actual Gibbs matrices.
All spectral identities are derived from the matrix commutator and
the previously proved Hermitian spectral change of basis.
Direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalMatrix
noncomputable section
open ThermalOverlap

variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

def fourthCommutatorMoment (K H D : Matrix ι ι ℂ) : ℝ :=
  commutatorMoment K H (commutator H D)

omit [Nonempty ι] in
theorem fourthCommutatorMoment_conjugate (U : Matrix.unitaryGroup ι ℂ)
    (K H D : Matrix ι ι ℂ) :
    fourthCommutatorMoment (conjugate U K) (conjugate U H) (conjugate U D) =
      fourthCommutatorMoment K H D := by
  unfold fourthCommutatorMoment
  rw [commutator_conjugate, commutatorMoment_conjugate]

theorem diagonal_fourthCommutatorMoment (β : ℝ) (E : ι → ℝ)
    (D : Matrix ι ι ℂ) :
    fourthCommutatorMoment (matrixHalfGibbs β (realDiagonal E)) (realDiagonal E) D =
      fourthEnergyMoment β E (intensity D) := by
  rw [fourthCommutatorMoment, diagonal_commutatorMoment]
  unfold energyMoment fourthEnergyMoment
  apply Finset.sum_congr rfl
  intro ij _
  simp only [gibbsWeight, intensity_diagonal_commutator, gap]
  ring

theorem matrix_spectral_fourthMoment (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) :
    fourthCommutatorMoment (matrixHalfGibbs β H) H D =
      fourthEnergyMoment β hH.eigenvalues (intensity (energyBasisProbe H hH D)) := by
  let U := hH.eigenvectorUnitary
  let E := hH.eigenvalues
  let A := energyBasisProbe H hH D
  have hD : conjugate U A = D := (conjugate U).apply_symm_apply D
  have hH' : H = conjugate U (realDiagonal E) := hH.spectral_theorem
  have hK : matrixHalfGibbs β H = conjugate U (matrixHalfGibbs β (realDiagonal E)) := by
    rw [matrixHalfGibbs_diagonal]
    exact matrixHalfGibbs_spectral β H hH
  calc
    _ = fourthCommutatorMoment (matrixHalfGibbs β (realDiagonal E)) (realDiagonal E) A := by
      rw [hK, hH', ← hD, fourthCommutatorMoment_conjugate]
    _ = _ := diagonal_fourthCommutatorMoment β E A

theorem gibbs_trace_fourthMoment_spectral (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) :
    traceResponse (matrixGibbsDensity β H) (commutator H (commutator H D)) =
      fourthEnergyMoment β hH.eigenvalues (intensity (energyBasisProbe H hH D)) := by
  have h := matrix_spectral_fourthMoment β H hH D
  rw [← matrixHalfGibbs_eq_sqrt β H hH] at h
  simpa only [fourthCommutatorMoment, commutatorMoment,
    symmetricResponse_sqrt _ _ (matrixGibbsDensity_posSemidef β H hH)] using h

theorem matrix_fourthMoment_feasibility (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) :
    commutatorMoment (matrixHalfGibbs β H) H D ^ 2 ≤
      symmetricResponse (matrixHalfGibbs β H) D *
        fourthCommutatorMoment (matrixHalfGibbs β H) H D := by
  obtain ⟨hR, _, hV⟩ := matrix_spectral_responses β H hH D
  rw [hR, hV, matrix_spectral_fourthMoment β H hH D]
  exact gibbs_fourthMoment_feasibility β hH.eigenvalues
    (intensity (energyBasisProbe H hH D)) (intensity_nonneg _)

end
end ThermalMatrix

/-! ## FourthMomentSpectral -/

/-! A sharp fourth-moment thermal envelope, with no energy-bandwidth input.
The zero-transfer case and all real inverse temperatures are included.
Direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

noncomputable section
open Set
open scoped BigOperators

namespace ThermalOverlap

lemma scaledFourthKernel_mul_arg (c y : ℝ) :
    y * scaledFourthKernel c y = 1 - (Real.cosh (c * Real.sqrt y))⁻¹ := by
  by_cases hy : y = 0
  · simp [hy, scaledFourthKernel]
  · simp only [scaledFourthKernel, ite_eq_right hy]
    field_simp

lemma scaledFourthKernel_mul_sq (a x : ℝ) :
    x ^ 2 * scaledFourthKernel |a| (x ^ 2) =
      1 - (Real.cosh (a * x))⁻¹ := by
  rw [scaledFourthKernel_mul_arg, Real.sqrt_sq_eq_abs, ← abs_mul, Real.cosh_abs]

theorem finite_fourthMoment_deficit_of_pos {ι : Type*} (s : Finset ι)
    (w x : ι → ℝ) (hw : ∀ i ∈ s, 0 ≤ w i)
    (hV : 0 < ∑ i ∈ s, w i * x i ^ 2) (a : ℝ) :
    (∑ i ∈ s, w i * x i ^ 2) ^ 2 / (∑ i ∈ s, w i * x i ^ 4) *
        (1 - (Real.cosh (|a| * Real.sqrt
          ((∑ i ∈ s, w i * x i ^ 4) / (∑ i ∈ s, w i * x i ^ 2))))⁻¹)
      ≤ (∑ i ∈ s, w i) - (∑ i ∈ s, w i / Real.cosh (a * x i)) := by
  have hW : 0 < ∑ i ∈ s, w i * x i ^ 4 := by
    simpa only [← pow_mul] using finite_secondMoment_pos s w
      (fun i => x i ^ 2) hw hV
  have hJ := finite_sizeBiased_jensen s w (fun i => x i ^ 2) hw
    (fun i _ => sq_nonneg _) hV (scaledFourthKernel |a|)
    (convexOn_scaledFourthKernel (abs_nonneg a))
  simp only [← pow_mul] at hJ
  have hleft : (∑ i ∈ s, w i * x i ^ 2) *
      scaledFourthKernel |a| ((∑ i ∈ s, w i * x i ^ 4) /
        (∑ i ∈ s, w i * x i ^ 2)) =
      (∑ i ∈ s, w i * x i ^ 2) ^ 2 / (∑ i ∈ s, w i * x i ^ 4) *
        (1 - (Real.cosh (|a| * Real.sqrt
          ((∑ i ∈ s, w i * x i ^ 4) / (∑ i ∈ s, w i * x i ^ 2))))⁻¹) := by
    rw [scaledFourthKernel, ite_eq_right (ne_of_gt (div_pos hW hV))]
    field_simp
  have hright : (∑ i ∈ s, w i * x i ^ 2 * scaledFourthKernel |a| (x i ^ 2)) =
      (∑ i ∈ s, w i) - (∑ i ∈ s, w i / Real.cosh (a * x i)) := by
    calc
      _ = ∑ i ∈ s, w i * (1 - (Real.cosh (a * x i))⁻¹) := by
        apply Finset.sum_congr rfl
        intro i hi
        rw [mul_assoc, scaledFourthKernel_mul_sq]
      _ = _ := by
        simp only [mul_sub, mul_one, Finset.sum_sub_distrib, div_eq_mul_inv]
  rwa [hleft, hright] at hJ

theorem finite_fourthMoment_deficit {ι : Type*} (s : Finset ι)
    (w x : ι → ℝ) (hw : ∀ i ∈ s, 0 ≤ w i) (a : ℝ) :
    (∑ i ∈ s, w i * x i ^ 2) ^ 2 / (∑ i ∈ s, w i * x i ^ 4) *
        (1 - (Real.cosh (|a| * Real.sqrt
          ((∑ i ∈ s, w i * x i ^ 4) / (∑ i ∈ s, w i * x i ^ 2))))⁻¹)
      ≤ (∑ i ∈ s, w i) - (∑ i ∈ s, w i / Real.cosh (a * x i)) := by
  by_cases hV : 0 < ∑ i ∈ s, w i * x i ^ 2
  · exact finite_fourthMoment_deficit_of_pos s w x hw hV a
  · have hz : (∑ i ∈ s, w i * x i ^ 2) = 0 :=
      le_antisymm (le_of_not_gt hV)
        (Finset.sum_nonneg fun i hi => mul_nonneg (hw i hi) (sq_nonneg _))
    simp only [hz, zero_pow (by decide : 2 ≠ 0), zero_div, zero_mul]
    exact sub_nonneg.mpr (finite_spectral_upper_bound s w (fun i => a*x i) hw)

variable {ι : Type*} [Fintype ι] [Nonempty ι]

theorem gibbsOverlap_fourthMoment_upper (β : ℝ) (E : ι → ℝ)
    (d : ι × ι → ℝ) (hd : ∀ ij, 0 ≤ d ij) :
    gibbsOverlap β E d ≤ symmetricMass β E d -
      energyMoment β E d ^ 2 / fourthEnergyMoment β E d *
        (1 - (Real.cosh ((|β| / 2) * Real.sqrt
          (fourthEnergyMoment β E d / energyMoment β E d)))⁻¹) := by
  have h := finite_fourthMoment_deficit Finset.univ (gibbsWeight β E d) (gap E)
    (fun ij _ => gibbsWeight_nonneg β E d hd ij) (β / 2)
  rw [← gibbsOverlap_spectral] at h
  have ha : |β / 2| = |β| / 2 := by rw [abs_div, abs_of_pos (by norm_num : (0:ℝ)<2)]
  rw [ha] at h
  change energyMoment β E d ^ 2 / fourthEnergyMoment β E d *
    (1 - (Real.cosh ((|β| / 2) * Real.sqrt
      (fourthEnergyMoment β E d / energyMoment β E d)))⁻¹) ≤
    symmetricMass β E d - gibbsOverlap β E d at h
  linarith

end ThermalOverlap

/-! ## FourthMomentMatrix -/

/-! Sharp fourth-moment upper bounds for literal Gibbs densities.
Willy Nilsson directed the research. ChatGPT performed the formalization.
-/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalMatrix
noncomputable section
open ThermalOverlap

variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

theorem matrix_gibbs_fourthMoment_upper (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) :
    regularizedTrace (matrixHalfGibbs β H) D ≤
      symmetricResponse (matrixHalfGibbs β H) D -
        commutatorMoment (matrixHalfGibbs β H) H D ^ 2 /
          fourthCommutatorMoment (matrixHalfGibbs β H) H D *
        (1 - (Real.cosh ((|β| / 2) * Real.sqrt
          (fourthCommutatorMoment (matrixHalfGibbs β H) H D /
            commutatorMoment (matrixHalfGibbs β H) H D)))⁻¹) := by
  obtain ⟨hR, hQ, hV⟩ := matrix_spectral_responses β H hH D
  rw [hR, hQ, hV, matrix_spectral_fourthMoment β H hH D]
  exact gibbsOverlap_fourthMoment_upper β hH.eigenvalues
    (intensity (energyBasisProbe H hH D)) (intensity_nonneg _)

/-- A two-sided moment envelope for every finite-dimensional Hermitian
Hamiltonian and every complex probe. No spectral bandwidth is assumed. -/
theorem gibbs_trace_fourthMoment_bounds (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) :
    let ρ := matrixGibbsDensity β H
    let K := CFC.sqrt ρ
    let R := traceResponse ρ D
    let V := traceResponse ρ (commutator H D)
    let W := traceResponse ρ (commutator H (commutator H D))
    R / Real.cosh ((|β| / 2) * Real.sqrt (V / R)) ≤
        (K * Dᴴ * K * D).trace.re ∧
      (K * Dᴴ * K * D).trace.re ≤
        R - V ^ 2 / W * (1 - (Real.cosh ((|β| / 2) * Real.sqrt (W / V)))⁻¹) := by
  have hl := (gibbs_trace_moment_bounds β H hH D).1
  have hu := matrix_gibbs_fourthMoment_upper β H hH D
  rw [← matrixHalfGibbs_eq_sqrt β H hH] at hu
  dsimp only at hl ⊢
  refine ⟨hl, ?_⟩
  simpa only [fourthCommutatorMoment, commutatorMoment, regularizedTrace,
    symmetricResponse_sqrt _ _ (matrixGibbsDensity_posSemidef β H hH)] using hu

theorem gibbs_trace_fourthMoment_deficit (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (D : Matrix ι ι ℂ) :
    let ρ := matrixGibbsDensity β H
    let K := CFC.sqrt ρ
    let R := traceResponse ρ D
    let V := traceResponse ρ (commutator H D)
    let W := traceResponse ρ (commutator H (commutator H D))
    V ^ 2 / W * (1 - (Real.cosh ((|β| / 2) * Real.sqrt (W / V)))⁻¹) ≤
      R - (K * Dᴴ * K * D).trace.re := by
  have hu := (gibbs_trace_fourthMoment_bounds β H hH D).2
  dsimp only at hu ⊢
  linarith

theorem gibbs_unitary_fourthMoment_upper (β : ℝ) (H : Matrix ι ι ℂ)
    (hH : H.IsHermitian) (U : Matrix.unitaryGroup ι ℂ) :
    let V := commutatorMoment (matrixHalfGibbs β H) H (U : Matrix ι ι ℂ)
    let W := fourthCommutatorMoment (matrixHalfGibbs β H) H (U : Matrix ι ι ℂ)
    regularizedTrace (matrixHalfGibbs β H) (U : Matrix ι ι ℂ) ≤
      1 - V ^ 2 / W * (1 - (Real.cosh ((|β| / 2) * Real.sqrt (W / V)))⁻¹) := by
  simpa only [matrix_unitary_response_one β H hH U] using
    matrix_gibbs_fourthMoment_upper β H hH (U : Matrix ι ι ℂ)

end
end ThermalMatrix

/-! ## FourthMomentSharpness -/

/-! Actual two-level Gibbs matrices attain the fourth-moment upper envelope.
Willy Nilsson directed the research. ChatGPT performed the formalization.
-/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace ThermalOverlap
noncomputable section

theorem mixedTwoLevel_fourthMoment (β Ω r : ℝ) :
    fourthEnergyMoment β (twoLevelEnergy Ω) (mixedTwoLevelIntensity r) = r * Ω ^ 4 := by
  have hp := sum_gibbsProbability β (twoLevelEnergy Ω)
  simp only [Fintype.sum_bool] at hp
  calc
    _ = (gibbsProbability β (twoLevelEnergy Ω) true +
          gibbsProbability β (twoLevelEnergy Ω) false) * r * Ω ^ 4 := by
      simp only [fourthEnergyMoment, Fintype.sum_prod_type, Fintype.sum_bool,
        gibbsWeight, mixedTwoLevelIntensity, gap, twoLevelEnergy]
      norm_num only [Bool.true_eq_false, Bool.false_eq_true, ite_true, ite_false]
      ring
    _ = r * Ω ^ 4 := by rw [hp, one_mul]

variable {ι : Type*} [Fintype ι]

theorem symmetricMass_scale (β a : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) :
    symmetricMass β E (fun ij => a * d ij) = a * symmetricMass β E d := by
  simp only [symmetricMass, gibbsWeight, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro ij _
  ring

theorem energyMoment_scale (β a : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) :
    energyMoment β E (fun ij => a * d ij) = a * energyMoment β E d := by
  simp only [energyMoment, gibbsWeight, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro ij _
  ring

theorem fourthEnergyMoment_scale (β a : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) :
    fourthEnergyMoment β E (fun ij => a * d ij) = a * fourthEnergyMoment β E d := by
  simp only [fourthEnergyMoment, gibbsWeight, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro ij _
  ring

theorem gibbsOverlap_scale (β a : ℝ) (E : ι → ℝ) (d : ι × ι → ℝ) :
    gibbsOverlap β E (fun ij => a * d ij) = a * gibbsOverlap β E d := by
  simp only [gibbsOverlap, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro ij _
  ring

end
end ThermalOverlap

namespace ThermalMatrix
noncomputable section
open ThermalOverlap

theorem mixed_unitary_matrix_fourthMoment (β Ω r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    fourthCommutatorMoment (matrixHalfGibbs β (twoLevelHamiltonian Ω))
      (twoLevelHamiltonian Ω) (mixedUnitaryProbe r) = r * Ω ^ 4 := by
  rw [twoLevelHamiltonian, diagonal_fourthCommutatorMoment,
    mixedUnitaryProbe_intensity r hr hr1]
  exact mixedTwoLevel_fourthMoment β Ω r

theorem intensity_real_smul {ι : Type*} (D : Matrix ι ι ℂ) (c : ℝ) :
    intensity ((c : ℂ) • D) = fun ij => c ^ 2 * intensity D ij := by
  funext ij
  simp only [intensity, Matrix.smul_apply, smul_eq_mul, norm_mul,
    Complex.norm_real, Real.norm_eq_abs, mul_pow, sq_abs]

def mixedHermitianProbe (r : ℝ) : Matrix Bool Bool ℂ :=
  fun i j => if i = j then
    (if i then -(Real.sqrt (1-r) : ℂ) else (Real.sqrt (1-r) : ℂ))
    else (Real.sqrt r : ℂ)

theorem mixedHermitianProbe_isHermitian (r : ℝ) : (mixedHermitianProbe r).IsHermitian := by
  change (mixedHermitianProbe r)ᴴ = mixedHermitianProbe r
  ext i j
  cases i <;> cases j <;> simp [mixedHermitianProbe, Matrix.conjTranspose_apply]

theorem mixedHermitianProbe_intensity (r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    intensity (mixedHermitianProbe r) = mixedTwoLevelIntensity r := by
  funext ij
  rcases ij with ⟨i,j⟩
  cases i <;> cases j <;>
    simp [intensity, mixedHermitianProbe, mixedTwoLevelIntensity,
      Complex.norm_real, Real.norm_eq_abs, Real.sq_sqrt hr,
      Real.sq_sqrt (sub_nonneg.mpr hr1)]

theorem mixedHermitianProbe_sq (r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    mixedHermitianProbe r * mixedHermitianProbe r = 1 := by
  have ha : (Real.sqrt (1-r) : ℂ) ^ 2 = ((1-r : ℝ) : ℂ) := by
    exact_mod_cast Real.sq_sqrt (sub_nonneg.mpr hr1)
  have hb : (Real.sqrt r : ℂ) ^ 2 = (r : ℂ) := by
    exact_mod_cast Real.sq_sqrt hr
  ext i j
  cases i <;> cases j <;> simp [Matrix.mul_apply, mixedHermitianProbe]
  all_goals ring_nf
  all_goals simp_all

theorem mixedHermitianProbe_mem (r : ℝ) (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    mixedHermitianProbe r ∈ Matrix.unitaryGroup Bool ℂ := by
  apply Matrix.mem_unitaryGroup_iff'.mpr
  change (mixedHermitianProbe r)ᴴ * mixedHermitianProbe r = 1
  rw [(mixedHermitianProbe_isHermitian r).eq, mixedHermitianProbe_sq r hr hr1]

def scaledMixedUnitaryProbe (R r : ℝ) : Matrix Bool Bool ℂ :=
  (Real.sqrt R : ℂ) • mixedHermitianProbe r

theorem scaledMixedUnitaryProbe_isHermitian (R r : ℝ) :
    (scaledMixedUnitaryProbe R r).IsHermitian := by
  exact (mixedHermitianProbe_isHermitian r).smul (by simp [isSelfAdjoint_iff])

theorem scaledMixedUnitaryProbe_intensity (R r : ℝ) (hR : 0 ≤ R)
    (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    intensity (scaledMixedUnitaryProbe R r) = fun ij => R * mixedTwoLevelIntensity r ij := by
  rw [scaledMixedUnitaryProbe, intensity_real_smul, Real.sq_sqrt hR,
    mixedHermitianProbe_intensity r hr hr1]

theorem scaled_mixed_matrix_moments (β Ω R r : ℝ) (hR : 0 ≤ R)
    (hr : 0 ≤ r) (hr1 : r ≤ 1) :
    let H := twoLevelHamiltonian Ω
    let K := matrixHalfGibbs β H
    let D := scaledMixedUnitaryProbe R r
    symmetricResponse K D = R ∧
      commutatorMoment K H D = R * r * Ω ^ 2 ∧
      fourthCommutatorMoment K H D = R * r * Ω ^ 4 ∧
      regularizedTrace K D = R * (1 - r + r / Real.cosh (β * Ω / 2)) := by
  dsimp only
  rw [twoLevelHamiltonian, diagonal_symmetricResponse, diagonal_commutatorMoment,
    diagonal_fourthCommutatorMoment, diagonal_regularizedTrace,
    scaledMixedUnitaryProbe_intensity R r hR hr hr1,
    symmetricMass_scale, energyMoment_scale, fourthEnergyMoment_scale, gibbsOverlap_scale,
    mixedTwoLevel_symmetricMass, mixedTwoLevel_energyMoment,
    mixedTwoLevel_fourthMoment, mixedTwoLevel_exact_overlap]
  constructor
  · ring
  constructor
  · ring
  constructor
  · ring
  · rfl

/-- Every feasible positive second/fourth-moment triple is realized by an
actual two-dimensional Gibbs model attaining the proposed upper boundary. -/
theorem every_feasible_fourthMoment_attained (β R V W : ℝ)
    (hR : 0 < R) (hV : 0 < V) (hfeas : V ^ 2 ≤ R * W) :
    ∃ H D : Matrix Bool Bool ℂ, H.IsHermitian ∧ D.IsHermitian ∧
      symmetricResponse (matrixHalfGibbs β H) D = R ∧
      commutatorMoment (matrixHalfGibbs β H) H D = V ∧
      fourthCommutatorMoment (matrixHalfGibbs β H) H D = W ∧
      regularizedTrace (matrixHalfGibbs β H) D =
        R - V ^ 2 / W * (1 - (Real.cosh ((|β| / 2) * Real.sqrt (W / V)))⁻¹) := by
  have hW : 0 < W := by
    have hRW : 0 < R * W := lt_of_lt_of_le (sq_pos_of_pos hV) hfeas
    exact (mul_pos_iff_of_pos_left hR).mp hRW
  let r := V ^ 2 / (R * W)
  let Ω := Real.sqrt (W / V)
  have hr : 0 ≤ r := (div_pos (sq_pos_of_pos hV) (mul_pos hR hW)).le
  have hr1 : r ≤ 1 := (div_le_one (mul_pos hR hW)).mpr hfeas
  have hΩ : Ω ^ 2 = W / V := Real.sq_sqrt (div_pos hW hV).le
  have hΩ4 : Ω ^ 4 = (W / V) ^ 2 := by rw [show (4:ℕ) = 2*2 from rfl, pow_mul, hΩ]
  have hsecond : R * r * Ω ^ 2 = V := by
    rw [hΩ]
    dsimp [r]
    field_simp
  have hfourth : R * r * Ω ^ 4 = W := by
    rw [hΩ4]
    dsimp [r]
    field_simp
  have hcosh : Real.cosh (β * Ω / 2) = Real.cosh ((|β| / 2) * Ω) := by
    rw [← Real.cosh_abs (β * Ω / 2), abs_div, abs_mul,
      abs_of_nonneg (Real.sqrt_nonneg (W/V)), abs_of_pos (by norm_num : (0:ℝ)<2)]
    congr 1
    ring
  obtain ⟨hmR, hmV, hmW, hmQ⟩ := scaled_mixed_matrix_moments β Ω R r hR.le hr hr1
  refine ⟨twoLevelHamiltonian Ω, scaledMixedUnitaryProbe R r,
    twoLevelHamiltonian_isHermitian Ω, scaledMixedUnitaryProbe_isHermitian R r,
    hmR, hmV.trans hsecond, hmW.trans hfourth, ?_⟩
  rw [hmQ, hcosh]
  dsimp [r, Ω]
  field_simp
  ring

end
end ThermalMatrix
