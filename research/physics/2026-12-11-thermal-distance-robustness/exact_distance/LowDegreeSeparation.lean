import MajoranaSeparation
import Mathlib.Topology.MetricSpace.HausdorffDistance

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.ExactDistance
noncomputable section
open PC3084.SpinTransfer PC3084.MajoranaCompletion PC3084.InteractingWitness

/-- Products may contain repeated coordinates. Their length is the degree cutoff. -/
def coordinateMonomial (n : ℕ) (l : List (MajoranaCoordinates n)) : Op n :=
  (l.map (basisMajorana n)).prod

/-- All complex linear combinations of Majorana words of length at most d. -/
def lowDegreeSpace (n d : ℕ) : Submodule ℂ (Op n) :=
  Submodule.span ℂ {B | ∃ l : List (MajoranaCoordinates n),
    l.length ≤ d ∧ B = coordinateMonomial n l}

lemma monomial_commutes_missing_density (n : ℕ) (l : List (MajoranaCoordinates n))
    (j : Fin n) (hj : ∀ a ∈ l, j ≠ a.1) :
    coordinateMonomial n l * onSite n j pauliZ =
      onSite n j pauliZ * coordinateMonomial n l := by
  induction l with
  | nil => simp [coordinateMonomial]
  | cons a l ih =>
      have ha := hj a (by simp)
      have hl := ih (fun b hb => hj b (by simp [hb]))
      change (basisMajorana n a * coordinateMonomial n l) * onSite n j pauliZ =
        onSite n j pauliZ * (basisMajorana n a * coordinateMonomial n l)
      rw [mul_assoc,hl,← mul_assoc,basisMajorana_commutes_density n a j ha,mul_assoc]

lemma monomial_has_missing_site (n : ℕ) (l : List (MajoranaCoordinates n))
    (hl : l.length < n) : ∃ j : Fin n, ∀ a ∈ l, j ≠ a.1 := by
  classical
  let s : Finset (Fin n) := (l.map Prod.fst).toFinset
  have hs : s.card < (Finset.univ : Finset (Fin n)).card := by
    have hb := (l.map Prod.fst).toFinset_card_le
    simp only [List.length_map] at hb
    simpa using lt_of_le_of_lt hb hl
  obtain ⟨j,_,hj⟩ := Finset.exists_mem_notMem_of_card_lt_card hs
  refine ⟨j,?_⟩
  intro a ha hja
  apply hj
  simp only [s, List.mem_toFinset, List.mem_map]
  exact ⟨a,ha,hja.symm⟩

/-- The full degree-cutoff subspace is trace-orthogonal, without any restriction
on its complex coefficients or on repeated coordinates in its generators. -/
theorem trace_lowDegreeSpace_zero (n d : ℕ) (hd : d < n) (A : Op n) (hA : Aᴴ = A)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A))
    (B : Op n) (hB : B ∈ lowDegreeSpace n d) : (Aᴴ * B).trace = 0 := by
  induction hB using Submodule.span_induction with
  | mem B hB =>
      obtain ⟨l,hl,rfl⟩ := hB
      obtain ⟨j,hj⟩ := monomial_has_missing_site n l (lt_of_le_of_lt hl hd)
      exact trace_inner_zero_of_commute A _ _ hA (density_sq n j) (hanti j)
        (monomial_commutes_missing_density n l j hj)
  | zero => simp
  | add X Y hX hY ihX ihY => simp [mul_add, Matrix.trace_add, ihX, ihY]
  | smul c X hX ihX => simp [Matrix.trace_smul, ihX]

/-- Exact operator-norm distance one from every degree-cutoff subspace below n. -/
theorem lowDegreeSpace_distance_exact (n d : ℕ) (hd : d < n) (A : Op n)
    (hA : Aᴴ = A) (hsq : A * A = 1)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A)) :
    (∀ B ∈ lowDegreeSpace n d, 1 ≤ ‖A-B‖) ∧
      ∃ B ∈ lowDegreeSpace n d, ‖A-B‖ = 1 := by
  constructor
  · intro B hB
    apply one_le_distance_of_trace_zero A B
    · rw [hA,hsq]
    · exact trace_lowDegreeSpace_zero n d hd A hA hanti B hB
  · exact ⟨0, Submodule.zero_mem _, by
      simpa using PC3084.SpinNorms.hermitian_involution_norm A hA hsq⟩

lemma infDist_eq_of_minimum {ι : Type*} [Fintype ι] [DecidableEq ι]
    (A : Matrix ι ι ℂ) (S : Set (Matrix ι ι ℂ)) (r : ℝ)
    (hl : ∀ B ∈ S, r ≤ ‖A-B‖) (hu : ∃ B ∈ S, ‖A-B‖ = r) :
    Metric.infDist A S = r := by
  obtain ⟨B,hB,heq⟩ := hu
  apply le_antisymm
  · simpa [dist_eq_norm,heq] using Metric.infDist_le_dist_of_mem (x := A) hB
  · apply (Metric.le_infDist ⟨B,hB⟩).2
    intro Y hY
    simpa [dist_eq_norm] using hl Y hY

/-- Literal infimum distance, in the Euclidean matrix operator norm. -/
theorem lowDegreeSpace_infDist (n d : ℕ) (hd : d < n) (A : Op n)
    (hA : Aᴴ = A) (hsq : A * A = 1)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A)) :
    Metric.infDist A (lowDegreeSpace n d : Set (Op n)) = 1 := by
  obtain ⟨hl,hu⟩ := lowDegreeSpace_distance_exact n d hd A hA hsq hanti
  exact infDist_eq_of_minimum A _ 1 hl hu

theorem quadraticSpace_infDist (n : ℕ) (hn : 3 ≤ n) (A : Op n)
    (hA : Aᴴ = A) (hsq : A * A = 1)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A)) :
    Metric.infDist A (quadraticSpace n : Set (Op n)) = 1 := by
  obtain ⟨hl,hu⟩ := quadraticSpace_distance_exact n hn A hA hsq hanti
  exact infDist_eq_of_minimum A _ 1 hl hu

theorem bilinearOrbit_infDist (n : ℕ) (hn : 3 ≤ n) (A : Op n)
    (hA : Aᴴ = A) (hsq : A * A = 1)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A)) :
    Metric.infDist A (bilinearOrbit n) = Real.sqrt 2 := by
  obtain ⟨hl,hu⟩ := bilinearOrbit_distance_exact n hn A hA hsq hanti
  exact infDist_eq_of_minimum A _ (Real.sqrt 2) hl hu

end
end PC3084.ExactDistance
