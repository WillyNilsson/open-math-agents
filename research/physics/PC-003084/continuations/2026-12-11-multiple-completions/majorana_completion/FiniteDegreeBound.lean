import MajoranaAlgebra
import Mathlib.Algebra.Order.Chebyshev

/-! All-state collective bounds for arbitrary finite products of real Majorana
fields. This is an operator-algebra statement; no Hamiltonian ODE is assumed. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.MajoranaCompletion
noncomputable section
open PC3084.SpinTransfer

def majoranaProduct (n : ℕ) : (k : ℕ) → (Fin k → Fin n → ℂ) → Op n
  | 0, _ => 1
  | k + 1, u => majoranaField n (u 0) * majoranaProduct n k (fun r ↦ u r.succ)

def phasedMajoranaProduct (n k : ℕ) (η : ℂ) (u : Fin k → Fin n → ℂ) : Op n :=
  η • majoranaProduct n k u

theorem majoranaProduct_norm_le (n k : ℕ) (u : Fin k → Fin n → ℂ)
    (hu : ∀ r, ∑ j, ‖u r j‖ ^ 2 = 1) : ‖majoranaProduct n k u‖ ≤ 1 := by
  induction k with
  | zero => simp [majoranaProduct]
  | succ k ih =>
      rw [majoranaProduct]
      calc
        _ ≤ ‖majoranaField n (u 0)‖ * ‖majoranaProduct n k (fun r ↦ u r.succ)‖ :=
          norm_mul_le _ _
        _ ≤ 1 := by
          rw [majoranaField_norm n (u 0) (hu 0), one_mul]
          exact ih _ (fun r ↦ hu r.succ)

lemma comm_product (n : ℕ) (A B C : Op n) :
    comm (A * B) C = A * comm B C + comm A C * B := by
  unfold PC3084.SpinTransfer.comm
  noncomm_ring

theorem majoranaProduct_comm_norm_le (n k : ℕ) (u : Fin k → Fin n → ℂ)
    (hu : ∀ r, ∑ j, ‖u r j‖ ^ 2 = 1) (j : Fin n) :
    ‖comm (majoranaProduct n k u) (onSite n j pauliZ)‖ ≤
      2 * ∑ r, ‖u r j‖ := by
  induction k with
  | zero => simp [majoranaProduct, PC3084.SpinTransfer.comm]
  | succ k ih =>
      rw [majoranaProduct, comm_product]
      calc
        _ ≤ ‖majoranaField n (u 0) *
            comm (majoranaProduct n k (fun r ↦ u r.succ)) (onSite n j pauliZ)‖ +
            ‖comm (majoranaField n (u 0)) (onSite n j pauliZ) *
              majoranaProduct n k (fun r ↦ u r.succ)‖ := norm_add_le _ _
        _ ≤ ‖majoranaField n (u 0)‖ *
            ‖comm (majoranaProduct n k (fun r ↦ u r.succ)) (onSite n j pauliZ)‖ +
            ‖comm (majoranaField n (u 0)) (onSite n j pauliZ)‖ *
              ‖majoranaProduct n k (fun r ↦ u r.succ)‖ :=
          add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
        _ ≤ 2 * ∑ r : Fin k, ‖u r.succ j‖ + 2 * ‖u 0 j‖ := by
          rw [majoranaField_norm n (u 0) (hu 0), one_mul,
            majoranaField_density_comm_norm]
          have hp := majoranaProduct_norm_le n k (fun r ↦ u r.succ) (fun r ↦ hu r.succ)
          have hc := ih _ (fun r ↦ hu r.succ)
          calc
            _ ≤ (2 * ∑ r : Fin k, ‖u r.succ j‖) + (2 * ‖u 0 j‖) * 1 := by gcongr
            _ = _ := by ring
        _ = 2 * ∑ r : Fin (k + 1), ‖u r j‖ := by rw [Fin.sum_univ_succ]; ring

theorem majoranaProduct_collective_norm_bound (n k : ℕ) (u : Fin k → Fin n → ℂ)
    (hu : ∀ r, ∑ j, ‖u r j‖ ^ 2 = 1) :
    ∑ j, ‖comm (majoranaProduct n k u) (onSite n j pauliZ)‖ ^ 2 ≤ 4 * (k : ℝ) ^ 2 := by
  have hpoint (j : Fin n) :
      ‖comm (majoranaProduct n k u) (onSite n j pauliZ)‖ ^ 2 ≤
        (4 * (k : ℝ)) * ∑ r, ‖u r j‖ ^ 2 := by
    have hn := majoranaProduct_comm_norm_le n k u hu j
    have hsq := (sq_le_sq₀ (norm_nonneg _) (by positivity)).2 hn
    have hc : (∑ r : Fin k, ‖u r j‖) ^ 2 ≤
        (k : ℝ) * ∑ r : Fin k, ‖u r j‖ ^ 2 := by
      simpa using (_root_.sq_sum_le_card_mul_sum_sq
        (s := Finset.univ) (f := fun r : Fin k ↦ ‖u r j‖))
    nlinarith
  calc
    _ ≤ ∑ j, (4 * (k : ℝ)) * ∑ r, ‖u r j‖ ^ 2 := Finset.sum_le_sum (fun j _ ↦ hpoint j)
    _ = (4 * (k : ℝ)) * ∑ r, ∑ j, ‖u r j‖ ^ 2 := by
      rw [← Finset.mul_sum, Finset.sum_comm]
    _ = 4 * (k : ℝ) ^ 2 := by simp [hu]; ring

theorem phasedMajoranaProduct_collective_norm_bound (n k : ℕ) (η : ℂ)
    (hη : ‖η‖ = 1) (u : Fin k → Fin n → ℂ)
    (hu : ∀ r, ∑ j, ‖u r j‖ ^ 2 = 1) :
    ∑ j, ‖comm (phasedMajoranaProduct n k η u) (onSite n j pauliZ)‖ ^ 2 ≤
      4 * (k : ℝ) ^ 2 := by
  simp only [phasedMajoranaProduct, comm_smul_left, norm_smul, hη, one_mul]
  exact majoranaProduct_collective_norm_bound n k u hu

/-- Literal half-density regularization for the specified source and local density target. -/
def sourceDensityResponse (n : ℕ) (A ρ : Op n) (j : Fin n) : ℝ :=
  let D := comm A (onSite n j pauliZ)
  (CFC.sqrt ρ * Dᴴ * CFC.sqrt ρ * D).trace.re

/-- Any finite Majorana degree, any density matrix, with no orthogonality needed
for this norm estimate. A physical observable is a subclass of these products. -/
theorem finite_degree_all_state_bound (n k : ℕ) (η : ℂ) (hη : ‖η‖ = 1)
    (u : Fin k → Fin n → ℂ) (hu : ∀ r, ∑ j, ‖u r j‖ ^ 2 = 1)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    ∑ j, sourceDensityResponse n (phasedMajoranaProduct n k η u) ρ j ≤
      4 * (k : ℝ) ^ 2 := by
  calc
    _ ≤ ∑ j, ‖comm (phasedMajoranaProduct n k η u) (onSite n j pauliZ)‖ ^ 2 := by
      apply Finset.sum_le_sum
      intro j _
      exact PC3084.TraceBound.density_regularized_trace_le _ _ hρ (by rw [htrace]; rfl)
    _ ≤ _ := phasedMajoranaProduct_collective_norm_bound n k η hη u hu

theorem finite_degree_average_bound (n k : ℕ) (η : ℂ) (hη : ‖η‖ = 1)
    (u : Fin k → Fin n → ℂ) (hu : ∀ r, ∑ j, ‖u r j‖ ^ 2 = 1)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    (∑ j, sourceDensityResponse n (phasedMajoranaProduct n k η u) ρ j) / (n : ℝ) ≤
      (4 * (k : ℝ) ^ 2) / (n : ℝ) :=
  div_le_div_of_nonneg_right
    (finite_degree_all_state_bound n k η hη u hu ρ hρ htrace) (Nat.cast_nonneg n)

theorem even_degree_all_state_bound (n r : ℕ) (η : ℂ) (hη : ‖η‖ = 1)
    (u : Fin (2 * r) → Fin n → ℂ) (hu : ∀ q, ∑ j, ‖u q j‖ ^ 2 = 1)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    ∑ j, sourceDensityResponse n (phasedMajoranaProduct n (2 * r) η u) ρ j ≤
      16 * (r : ℝ) ^ 2 := by
  have h := finite_degree_all_state_bound n (2 * r) η hη u hu ρ hρ htrace
  convert h using 1 <;> push_cast <;> ring

lemma majoranaProduct_two (n : ℕ) (u v : Fin n → ℂ) :
    majoranaProduct n 2 ![u, v] = majoranaField n u * majoranaField n v := by
  simp [majoranaProduct]

/-- The degree-two constant 16 applies to arbitrary unit Majorana directions. -/
theorem majorana_bilinear_all_state_bound (n : ℕ) (u v : Fin n → ℂ)
    (hu : ∑ j, ‖u j‖ ^ 2 = 1) (hv : ∑ j, ‖v j‖ ^ 2 = 1)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    ∑ j, sourceDensityResponse n (majoranaBilinear n u v) ρ j ≤ 16 := by
  have huv : ∀ r : Fin 2, ∑ j, ‖(![u, v]) r j‖ ^ 2 = 1 := by
    intro r
    fin_cases r
    · simpa using hu
    · simpa using hv
  have h := finite_degree_all_state_bound n 2 Complex.I (by simp) ![u, v] huv ρ hρ htrace
  simpa only [phasedMajoranaProduct, majoranaProduct_two, majoranaBilinear,
    Nat.cast_ofNat, show (4 : ℝ) * 2 ^ 2 = 16 by norm_num] using h

/-- Orthonormal real directions give an actual Hermitian involution source,
and the all-state collective response bound holds for this concrete observable. -/
theorem orthonormal_bilinear_observable_and_bound (n : ℕ) (u v : Fin n → ℂ)
    (hu : ∑ j, ‖u j‖ ^ 2 = 1) (hv : ∑ j, ‖v j‖ ^ 2 = 1)
    (huv : realPairing n u v = 0)
    (ρ : Op n) (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) :
    (majoranaBilinear n u v).IsHermitian ∧
      majoranaBilinear n u v * majoranaBilinear n u v = 1 ∧
      (∑ j, sourceDensityResponse n (majoranaBilinear n u v) ρ j) ≤ 16 :=
  ⟨majoranaBilinear_isHermitian n u v huv, majoranaBilinear_sq n u v hu hv huv,
    majorana_bilinear_all_state_bound n u v hu hv ρ hρ htrace⟩

end
end PC3084.MajoranaCompletion
