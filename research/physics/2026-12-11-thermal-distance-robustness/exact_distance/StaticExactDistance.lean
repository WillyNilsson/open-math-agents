import LowDegreeSeparation
import StaticMain

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.ExactDistance
noncomputable section
open PC3084.SpinTransfer PC3084.SpinDynamics PC3084.MajoranaCompletion
open PC3084.InteractingWitness PC3084.LocalWitness PC3084.LocalStatic

/-- An explicit all-size family with exact distance from every lower degree. -/
theorem allX_lowDegree_infDist (n d : ℕ) (hd : d < n) :
    Metric.infDist (allX n) (lowDegreeSpace n d : Set (Op n)) = 1 :=
  lowDegreeSpace_infDist n d hd _ (allX_star n) (allX_sq n) (allX_density_anti n)

theorem allX_bilinear_infDist (n : ℕ) (hn : 3 ≤ n) :
    Metric.infDist (allX n) (bilinearOrbit n) = Real.sqrt 2 :=
  bilinearOrbit_infDist n hn _ (allX_star n) (allX_sq n) (allX_density_anti n)

/-- Exact distance of the actual static, bounded nearest-neighbor evolution
from the entire complex quadratic space in the original Majorana coordinates. -/
theorem static_quadratic_infDist :
    Metric.infDist
      (timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4))
      (quadraticSpace 6 : Set (Op 6)) = 1 := by
  rw [static_exact_transfer]
  exact quadraticSpace_infDist 6 (by norm_num) output output_star output_sq output_anti

/-- Exact distance of the literal evolution from the normalized bilinear orbit. -/
theorem static_bilinear_infDist :
    Metric.infDist
      (timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4))
      (bilinearOrbit 6) = Real.sqrt 2 := by
  rw [static_exact_transfer]
  exact bilinearOrbit_infDist 6 (by norm_num) output output_star output_sq output_anti

/-- All complex Majorana polynomials of degree below six remain at least one away. -/
theorem static_lowDegree_infDist (d : ℕ) (hd : d < 6) :
    Metric.infDist
      (timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4))
      (lowDegreeSpace 6 d : Set (Op 6)) = 1 := by
  rw [static_exact_transfer]
  exact lowDegreeSpace_infDist 6 d hd output output_star output_sq output_anti

theorem static_bilinear_pointwise
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    Real.sqrt 2 ≤
      ‖timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4) -
        rotatedSource 6 R a b‖ := by
  rw [static_exact_transfer]
  exact (bilinearOrbit_distance_exact 6 (by norm_num) output output_star output_sq
    output_anti).1 _ ⟨R,a,b,hR,hab,rfl⟩

/-- Every physical local Z is a minimizing member of the bilinear orbit. -/
theorem static_density_minimizer (j : Fin 6) :
    onSite 6 j pauliZ ∈ bilinearOrbit 6 ∧
      ‖timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4) -
        onSite 6 j pauliZ‖ = Real.sqrt 2 := by
  rw [static_exact_transfer]
  exact ⟨density_mem_bilinearOrbit 6 j,
    distance_eq_sqrt_two_of_anticommute output _ output_star (density_star 6 j)
      output_sq (density_sq 6 j) (output_anti j)⟩

/-- Distance to any fixed operator class loses at most the perturbation norm. -/
theorem infDist_perturbation_lower {ι : Type*} [Fintype ι] [DecidableEq ι]
    (A A' : Matrix ι ι ℂ) (S : Set (Matrix ι ι ℂ)) (r δ : ℝ)
    (hr : Metric.infDist A S = r) (hδ : ‖A'-A‖ ≤ δ) :
    r-δ ≤ Metric.infDist A' S := by
  have h := Metric.infDist_le_infDist_add_dist (x := A) (y := A') (s := S)
  rw [hr,dist_eq_norm,norm_sub_rev] at h
  linarith

/-- A ready-to-use exact class-separation estimate for any nearby evolved observable. -/
theorem static_nearby_quadratic_gap (A' : Op 6) (δ : ℝ)
    (hδ : ‖A' - timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4)‖ ≤ δ) :
    1-δ ≤ Metric.infDist A' (quadraticSpace 6 : Set (Op 6)) :=
  infDist_perturbation_lower _ A' _ 1 δ static_quadratic_infDist hδ

theorem static_nearby_bilinear_gap (A' : Op 6) (δ : ℝ)
    (hδ : ‖A' - timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*Real.pi/4)‖ ≤ δ) :
    Real.sqrt 2-δ ≤ Metric.infDist A' (bilinearOrbit 6) :=
  infDist_perturbation_lower _ A' _ (Real.sqrt 2) δ static_bilinear_infDist hδ

end
end PC3084.ExactDistance
