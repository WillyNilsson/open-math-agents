import TraceSeparation
import InteractingWitness

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.ExactDistance
noncomputable section
open PC3084.SpinTransfer PC3084.MajoranaCompletion PC3084.InteractingWitness

lemma basisMajorana_commutes_density (n : ℕ) (a : MajoranaCoordinates n) (j : Fin n)
    (hja : j ≠ a.1) :
    basisMajorana n a * onSite n j pauliZ = onSite n j pauliZ * basisMajorana n a := by
  have hz : encodeCoordinates n (coordinateBasis n a) j = 0 := by
    simp [encodeCoordinates, coordinateBasis, Prod.ext_iff, hja]
  have h := majoranaField_density_comm_norm n (encodeCoordinates n (coordinateBasis n a)) j
  rw [hz, norm_zero, mul_zero] at h
  exact sub_eq_zero.mp (norm_eq_zero.mp h)

lemma quadratic_basis_commutes_density (n : ℕ) (a b : MajoranaCoordinates n) (j : Fin n)
    (hja : j ≠ a.1) (hjb : j ≠ b.1) :
    (basisMajorana n a * basisMajorana n b) * onSite n j pauliZ =
      onSite n j pauliZ * (basisMajorana n a * basisMajorana n b) := by
  rw [mul_assoc, basisMajorana_commutes_density n b j hjb, ← mul_assoc,
    basisMajorana_commutes_density n a j hja, mul_assoc]

lemma exists_site_away_from_pair (n : ℕ) (hn : 3 ≤ n) (a b : Fin n) :
    ∃ j : Fin n, j ≠ a ∧ j ≠ b := by
  classical
  by_contra hex
  push Not at hex
  have hsub : (Finset.univ : Finset (Fin n)) ⊆ {a,b} := by
    intro j _
    by_cases hja : j = a
    · simp [hja]
    · have hjb := hex j hja
      simp [hjb]
  have hc := Finset.card_le_card hsub
  have hp : ({a,b} : Finset (Fin n)).card ≤ 2 := by
    simpa using Finset.card_insert_le a ({b} : Finset (Fin n))
  simp only [Finset.card_univ, Fintype.card_fin] at hc
  omega

/-- The complete complex quadratic operator space, including its constant term. -/
def quadraticSpace (n : ℕ) : Submodule ℂ (Op n) :=
  Submodule.span ℂ ({1} ∪ Set.range (fun p : MajoranaCoordinates n × MajoranaCoordinates n =>
    basisMajorana n p.1 * basisMajorana n p.2))

lemma one_mem_quadraticSpace (n : ℕ) : (1 : Op n) ∈ quadraticSpace n :=
  Submodule.subset_span (Or.inl rfl)

lemma basis_product_mem_quadraticSpace (n : ℕ) (a b : MajoranaCoordinates n) :
    basisMajorana n a * basisMajorana n b ∈ quadraticSpace n :=
  Submodule.subset_span (Or.inr ⟨(a,b),rfl⟩)

lemma trace_zero_of_all_density_anti (n : ℕ) (hn : 0 < n) (A : Op n)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A)) : A.trace = 0 := by
  let j : Fin n := ⟨0,hn⟩
  apply trace_eq_zero_of_anticommute A (onSite n j pauliZ) (density_sq n j)
  rw [hanti j]
  simp

lemma trace_quadratic_basis_zero (n : ℕ) (hn : 3 ≤ n) (A : Op n) (hA : Aᴴ = A)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A))
    (a b : MajoranaCoordinates n) :
    (Aᴴ * (basisMajorana n a * basisMajorana n b)).trace = 0 := by
  obtain ⟨j,hja,hjb⟩ := exists_site_away_from_pair n hn a.1 b.1
  exact trace_inner_zero_of_commute A _ _ hA (density_sq n j) (hanti j)
    (quadratic_basis_commutes_density n a b j hja hjb)

/-- An observable that anticommutes with every local density is orthogonal
in trace to the entire complex quadratic space whenever at least three sites exist. -/
theorem trace_quadraticSpace_zero (n : ℕ) (hn : 3 ≤ n) (A : Op n) (hA : Aᴴ = A)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A))
    (B : Op n) (hB : B ∈ quadraticSpace n) : (Aᴴ * B).trace = 0 := by
  induction hB using Submodule.span_induction with
  | mem B hB =>
      rcases hB with hB | ⟨⟨a,b⟩,rfl⟩
      · rcases hB with rfl
        simpa [hA] using trace_zero_of_all_density_anti n (by omega) A hanti
      · exact trace_quadratic_basis_zero n hn A hA hanti a b
  | zero => simp
  | add X Y hX hY ihX ihY => simp [mul_add, Matrix.trace_add, ihX, ihY]
  | smul c X hX ihX => simp [Matrix.trace_smul, ihX]

/-- Every orthogonally rotated normalized bilinear is in the full quadratic space.
The membership itself does not require orthogonality of the coefficient matrix. -/
theorem rotatedSource_mem_quadraticSpace (n : ℕ)
    (R : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (a b : MajoranaCoordinates n) : rotatedSource n R a b ∈ quadraticSpace n := by
  unfold rotatedSource majoranaBilinear
  rw [← field_coordinates_expansion, ← field_coordinates_expansion]
  apply Submodule.smul_mem
  rw [Finset.sum_mul]
  apply Submodule.sum_mem
  intro c _
  rw [Finset.mul_sum]
  apply Submodule.sum_mem
  intro d _
  rw [smul_mul_assoc, mul_smul_comm, smul_smul]
  exact Submodule.smul_mem _ _ (basis_product_mem_quadraticSpace n c d)

/-- The exact minimum distance from the full complex quadratic space is one. -/
theorem quadraticSpace_distance_exact (n : ℕ) (hn : 3 ≤ n) (A : Op n)
    (hA : Aᴴ = A) (hsq : A * A = 1)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A)) :
    (∀ B ∈ quadraticSpace n, 1 ≤ ‖A-B‖) ∧
      ∃ B ∈ quadraticSpace n, ‖A-B‖ = 1 := by
  constructor
  · intro B hB
    apply one_le_distance_of_trace_zero A B
    · rw [hA,hsq]
    · exact trace_quadraticSpace_zero n hn A hA hanti B hB
  · exact ⟨0, Submodule.zero_mem _, by
      simpa using PC3084.SpinNorms.hermitian_involution_norm A hA hsq⟩


/-- The specified original normalized Majorana-bilinear orbit. -/
def bilinearOrbit (n : ℕ) : Set (Op n) :=
  {Y | ∃ (R : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (a b : MajoranaCoordinates n), R * Rᵀ = 1 ∧ a ≠ b ∧ Y = rotatedSource n R a b}

lemma density_mem_bilinearOrbit (n : ℕ) (j : Fin n) :
    onSite n j pauliZ ∈ bilinearOrbit n := by
  refine ⟨1,(j,0),(j,1),by simp,by simp,?_⟩
  exact (identity_rotation_is_onSite_Z n j).symm

lemma rotatedSource_unitary (n : ℕ)
    (R : Matrix (MajoranaCoordinates n) (MajoranaCoordinates n) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates n) (hab : a ≠ b) :
    (rotatedSource n R a b)ᴴ * rotatedSource n R a b = 1 := by
  have hp := orthogonal_rows_realPairing n R hR a b hab
  have hstar := (majoranaBilinear_isHermitian n _ _ hp).eq
  have hsq := majoranaBilinear_sq n _ _
    (orthogonal_row_normalized n R hR a) (orthogonal_row_normalized n R hR b) hp
  change (majoranaBilinear n _ _)ᴴ * majoranaBilinear n _ _ = 1
  rw [hstar,hsq]

/-- The exact minimum operator-norm distance from the normalized bilinear orbit. -/
theorem bilinearOrbit_distance_exact (n : ℕ) (hn : 3 ≤ n) (A : Op n)
    (hA : Aᴴ = A) (hsq : A * A = 1)
    (hanti : ∀ j, A * onSite n j pauliZ = -(onSite n j pauliZ * A)) :
    (∀ Y ∈ bilinearOrbit n, Real.sqrt 2 ≤ ‖A-Y‖) ∧
      ∃ Y ∈ bilinearOrbit n, ‖A-Y‖ = Real.sqrt 2 := by
  constructor
  · rintro Y ⟨R,a,b,hR,hab,rfl⟩
    apply sqrt_two_le_distance_of_trace_zero A _
    · rw [hA,hsq]
    · exact rotatedSource_unitary n R hR a b hab
    · exact trace_quadraticSpace_zero n hn A hA hanti _
        (rotatedSource_mem_quadraticSpace n R a b)
  · let j : Fin n := ⟨0,by omega⟩
    exact ⟨onSite n j pauliZ,density_mem_bilinearOrbit n j,
      distance_eq_sqrt_two_of_anticommute A _ hA (density_star n j) hsq
        (density_sq n j) (hanti j)⟩

end
end PC3084.ExactDistance
