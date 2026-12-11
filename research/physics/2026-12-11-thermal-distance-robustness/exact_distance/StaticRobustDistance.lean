import StaticExactDistance
import DuhamelStability

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.ExactDistance
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics
open PC3084.InteractingWitness PC3084.LocalStatic

/-- The actual perturbed static evolution is close to the exact transferred observable. -/
lemma static_perturbation_error (V : Op 6) (hV : V.IsHermitian) :
    ‖timeEvolution (staticHamiltonian+V) (onSite 6 5 pauliZ) (3*Real.pi/4) -
      timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4)‖ ≤
      (3*Real.pi/2)*‖V‖ := by
  have h := PC3084.DuhamelStability.evolution_perturbation_bound
    staticHamiltonian V (onSite 6 5 pauliZ) staticHamiltonian_isHermitian hV (3*Real.pi/4)
  have hn : ‖onSite 6 5 pauliZ‖ = 1 :=
    PC3084.SpinNorms.hermitian_involution_norm _ (density_star _ _) (density_sq _ _)
  rw [hn,mul_one,abs_of_nonneg (by positivity : 0 ≤ 3*Real.pi/4)] at h
  convert h using 1; ring

/-- Quantitative robustness to an arbitrary Hermitian perturbation of the
actual Hamiltonian, with no sparsity or parity assumption on the perturbation. -/
theorem static_perturbed_quadratic_gap (V : Op 6) (hV : V.IsHermitian) :
    1-(3*Real.pi/2)*‖V‖ ≤
      Metric.infDist
        (timeEvolution (staticHamiltonian+V) (onSite 6 5 pauliZ) (3*Real.pi/4))
        (quadraticSpace 6 : Set (Op 6)) :=
  static_nearby_quadratic_gap _ _ (static_perturbation_error V hV)

theorem static_perturbed_bilinear_gap (V : Op 6) (hV : V.IsHermitian) :
    Real.sqrt 2-(3*Real.pi/2)*‖V‖ ≤
      Metric.infDist
        (timeEvolution (staticHamiltonian+V) (onSite 6 5 pauliZ) (3*Real.pi/4))
        (bilinearOrbit 6) :=
  static_nearby_bilinear_gap _ _ (static_perturbation_error V hV)

theorem static_perturbed_lowDegree_gap (V : Op 6) (hV : V.IsHermitian)
    (d : ℕ) (hd : d < 6) :
    1-(3*Real.pi/2)*‖V‖ ≤
      Metric.infDist
        (timeEvolution (staticHamiltonian+V) (onSite 6 5 pauliZ) (3*Real.pi/4))
        (lowDegreeSpace 6 d : Set (Op 6)) :=
  infDist_perturbation_lower _ _ _ 1 _ (static_lowDegree_infDist d hd)
    (static_perturbation_error V hV)

/-- A nonzero open operator-norm neighborhood excludes every quadratic approximation. -/
theorem static_perturbed_quadratic_positive (V : Op 6) (hV : V.IsHermitian)
    (hsmall : ‖V‖ < 2/(3*Real.pi)) :
    0 < Metric.infDist
      (timeEvolution (staticHamiltonian+V) (onSite 6 5 pauliZ) (3*Real.pi/4))
      (quadraticSpace 6 : Set (Op 6)) := by
  have h := (lt_div_iff₀ (by positivity : 0 < 3*Real.pi)).mp hsmall
  have hb := static_perturbed_quadratic_gap V hV
  nlinarith

theorem static_perturbed_bilinear_positive (V : Op 6) (hV : V.IsHermitian)
    (hsmall : ‖V‖ < 2*Real.sqrt 2/(3*Real.pi)) :
    0 < Metric.infDist
      (timeEvolution (staticHamiltonian+V) (onSite 6 5 pauliZ) (3*Real.pi/4))
      (bilinearOrbit 6) := by
  have h := (lt_div_iff₀ (by positivity : 0 < 3*Real.pi)).mp hsmall
  have hb := static_perturbed_bilinear_gap V hV
  nlinarith

end
end PC3084.ExactDistance
