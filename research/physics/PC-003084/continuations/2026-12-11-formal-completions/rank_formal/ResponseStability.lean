import InteractingWitness

/-! A dimension-independent operator-norm continuity bound for the square root
of a collective half-density response, and its quantitative orbit witness. -/

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.ResponseStability
noncomputable section

variable {ι J : Type*} [Fintype ι] [DecidableEq ι] [Fintype J]

def bracket (A B : Matrix ι ι ℂ) : Matrix ι ι ℂ := A * B - B * A

def response (ρ X : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ) : ℝ :=
  ∑ j, (CFC.sqrt ρ * (bracket X (B j))ᴴ * CFC.sqrt ρ * bracket X (B j)).trace.re

def fourthRoot (ρ : Matrix ι ι ℂ) : Matrix ι ι ℂ := CFC.sqrt (CFC.sqrt ρ)

lemma fourthRoot_star (ρ : Matrix ι ι ℂ) : (fourthRoot ρ)ᴴ = fourthRoot ρ :=
  (CFC.sqrt_nonneg _).posSemidef.isHermitian.eq

lemma fourthRoot_sq (ρ : Matrix ι ι ℂ) : fourthRoot ρ * fourthRoot ρ = CFC.sqrt ρ :=
  CFC.sqrt_mul_sqrt_self _ (CFC.sqrt_nonneg ρ)

/-- Positive trace as a literal Hilbert–Schmidt norm square, valid even when
the density has a kernel. No inverse of the density is introduced. -/
theorem regularized_eq_hsSq (ρ D : Matrix ι ι ℂ) :
    (CFC.sqrt ρ * Dᴴ * CFC.sqrt ρ * D).trace.re =
      PC3084.TraceBound.hsSq (fourthRoot ρ * D * fourthRoot ρ) := by
  unfold PC3084.TraceBound.hsSq
  rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul, fourthRoot_star]
  have h : (fourthRoot ρ * (Dᴴ * fourthRoot ρ)) * (fourthRoot ρ * D * fourthRoot ρ) =
      (fourthRoot ρ * Dᴴ * (fourthRoot ρ * fourthRoot ρ) * D) * fourthRoot ρ := by
    noncomm_ring
  rw [h]
  conv_rhs => rw [Matrix.trace_mul_comm]
  have h' : fourthRoot ρ * (fourthRoot ρ * Dᴴ * (fourthRoot ρ * fourthRoot ρ) * D) =
      (fourthRoot ρ * fourthRoot ρ) * Dᴴ * (fourthRoot ρ * fourthRoot ρ) * D := by
    noncomm_ring
  rw [h', fourthRoot_sq]

def responseVector (ρ X : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ) :
    EuclideanSpace ℂ (J × ι × ι) :=
  (EuclideanSpace.equiv (J × ι × ι) ℂ).symm fun q =>
    (fourthRoot ρ * bracket X (B q.1) * fourthRoot ρ) q.2.2 q.2.1

theorem responseVector_norm_sq (ρ X : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ) :
    ‖responseVector ρ X B‖^2 = response ρ X B := by
  rw [EuclideanSpace.norm_sq_eq]
  simp only [responseVector, Fintype.sum_prod_type, response]
  apply Finset.sum_congr rfl
  intro j _
  rw [regularized_eq_hsSq, PC3084.TraceBound.hsSq_eq_sum]
  rfl

theorem response_nonneg (ρ X : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ) :
    0 ≤ response ρ X B := by
  rw [← responseVector_norm_sq]
  positivity

theorem sqrt_response_eq_norm (ρ X : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ) :
    Real.sqrt (response ρ X B) = ‖responseVector ρ X B‖ := by
  rw [← responseVector_norm_sq, Real.sqrt_sq (norm_nonneg _)]

omit [Fintype J] in
lemma responseVector_sub (ρ X Y : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ) :
    responseVector ρ (X-Y) B = responseVector ρ X B - responseVector ρ Y B := by
  ext q
  change (fourthRoot ρ * bracket (X-Y) (B q.1) * fourthRoot ρ) q.2.2 q.2.1 =
    (fourthRoot ρ * bracket X (B q.1) * fourthRoot ρ) q.2.2 q.2.1 -
    (fourthRoot ρ * bracket Y (B q.1) * fourthRoot ρ) q.2.2 q.2.1
  have h : fourthRoot ρ * bracket (X-Y) (B q.1) * fourthRoot ρ =
      fourthRoot ρ * bracket X (B q.1) * fourthRoot ρ -
        fourthRoot ρ * bracket Y (B q.1) * fourthRoot ρ := by
    unfold bracket; noncomm_ring
  rw [h]
  rfl

lemma bracket_norm_le (X B : Matrix ι ι ℂ) (hB : ‖B‖ ≤ 1) :
    ‖bracket X B‖ ≤ 2 * ‖X‖ := by
  calc
    _ ≤ ‖X * B‖ + ‖B * X‖ := norm_sub_le _ _
    _ ≤ ‖X‖ * ‖B‖ + ‖B‖ * ‖X‖ := add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
    _ ≤ ‖X‖ * 1 + 1 * ‖X‖ := by gcongr
    _ = _ := by ring

theorem response_le_card_norm (ρ X : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (hB : ∀ j, ‖B j‖ ≤ 1) :
    response ρ X B ≤ 4 * (Fintype.card J : ℝ) * ‖X‖^2 := by
  have hpoint (j : J) :
      (CFC.sqrt ρ * (bracket X (B j))ᴴ * CFC.sqrt ρ * bracket X (B j)).trace.re ≤
        4 * ‖X‖^2 := by
    have ht := PC3084.TraceBound.density_regularized_trace_le ρ (bracket X (B j)) hρ
      (by rw [htrace]; rfl)
    have hb := (sq_le_sq₀ (norm_nonneg _) (by positivity)).2 (bracket_norm_le X (B j) (hB j))
    nlinarith
  calc
    _ ≤ ∑ j : J, 4 * ‖X‖^2 := Finset.sum_le_sum (fun j _ => hpoint j)
    _ = _ := by simp; ring

theorem responseVector_norm_le (ρ X : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (hB : ∀ j, ‖B j‖ ≤ 1) :
    ‖responseVector ρ X B‖ ≤ 2 * Real.sqrt (Fintype.card J : ℝ) * ‖X‖ := by
  apply (sq_le_sq₀ (norm_nonneg _) (by positivity)).mp
  rw [responseVector_norm_sq]
  calc
    _ ≤ 4 * (Fintype.card J : ℝ) * ‖X‖^2 := response_le_card_norm ρ X B hρ htrace hB
    _ = _ := by rw [mul_pow, mul_pow, Real.sq_sqrt (Nat.cast_nonneg _)]; ring

/-- Uniform continuity for any density matrix and any finite family of
operator-norm contractions; the target observables need not be Hermitian. -/
theorem sqrt_response_lipschitz (ρ X Y : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (hB : ∀ j, ‖B j‖ ≤ 1) :
    |Real.sqrt (response ρ X B) - Real.sqrt (response ρ Y B)| ≤
      2 * Real.sqrt (Fintype.card J : ℝ) * ‖X-Y‖ := by
  rw [sqrt_response_eq_norm, sqrt_response_eq_norm]
  calc
    _ ≤ ‖responseVector ρ X B - responseVector ρ Y B‖ := abs_norm_sub_norm_le _ _
    _ = ‖responseVector ρ (X-Y) B‖ := by rw [responseVector_sub]
    _ ≤ _ := responseVector_norm_le ρ (X-Y) B hρ htrace hB

/-- A response budget becomes a quantitative distance lower bound. -/
theorem distance_lower_bound (ρ X Y : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (hB : ∀ j, ‖B j‖ ≤ 1)
    (hJ : 0 < Fintype.card J) (C : ℝ) (hY : response ρ Y B ≤ C) :
    max 0 (Real.sqrt (response ρ X B) - Real.sqrt C) /
        (2 * Real.sqrt (Fintype.card J : ℝ)) ≤ ‖X-Y‖ := by
  have hcard : 0 < (Fintype.card J : ℝ) := by exact_mod_cast hJ
  have hden : 0 < 2 * Real.sqrt (Fintype.card J : ℝ) := by positivity
  apply (div_le_iff₀ hden).mpr
  apply max_le
  · positivity
  · have hl := sqrt_response_lipschitz ρ X Y B hρ htrace hB
    have hy := Real.sqrt_le_sqrt hY
    have ha := le_abs_self (Real.sqrt (response ρ X B) - Real.sqrt (response ρ Y B))
    nlinarith

/-- Any operator-norm approximation to a response-budget class has a controlled
collective response. This includes singular and nonstationary density matrices. -/
theorem response_le_of_approximation (ρ X Y : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (hB : ∀ j, ‖B j‖ ≤ 1)
    (C ε : ℝ) (hY : response ρ Y B ≤ C) (herror : ‖X-Y‖ ≤ ε) :
    response ρ X B ≤ (Real.sqrt C + 2 * Real.sqrt (Fintype.card J : ℝ) * ε)^2 := by
  have hε : 0 ≤ ε := (norm_nonneg _).trans herror
  have hl := sqrt_response_lipschitz ρ X Y B hρ htrace hB
  have hy := Real.sqrt_le_sqrt hY
  have ha := le_abs_self (Real.sqrt (response ρ X B) - Real.sqrt (response ρ Y B))
  have herr : 2 * Real.sqrt (Fintype.card J : ℝ) * ‖X-Y‖ ≤
      2 * Real.sqrt (Fintype.card J : ℝ) * ε := by gcongr
  have hroot : Real.sqrt (response ρ X B) ≤
      Real.sqrt C + 2 * Real.sqrt (Fintype.card J : ℝ) * ε := by linarith
  have hs := (sq_le_sq₀ (Real.sqrt_nonneg _) (by positivity)).2 hroot
  rwa [Real.sq_sqrt (response_nonneg ρ X B)] at hs

/-- The pointwise distance bound also bounds the infimum over a nonempty class. -/
theorem class_distance_lower_bound (ρ X : Matrix ι ι ℂ) (B : J → Matrix ι ι ℂ)
    (hρ : ρ.PosSemidef) (htrace : ρ.trace = 1) (hB : ∀ j, ‖B j‖ ≤ 1)
    (hJ : 0 < Fintype.card J) (C : ℝ) (Ω : Set (Matrix ι ι ℂ))
    (hne : Ω.Nonempty) (hΩ : ∀ Y ∈ Ω, response ρ Y B ≤ C) :
    max 0 (Real.sqrt (response ρ X B) - Real.sqrt C) /
        (2 * Real.sqrt (Fintype.card J : ℝ)) ≤ sInf ((fun Y => ‖X-Y‖) '' Ω) := by
  apply le_csInf (hne.image _)
  rintro d ⟨Y, hY, rfl⟩
  exact distance_lower_bound ρ X Y B hρ htrace hB hJ C (hΩ Y hY)

section SixMode
open PC3084.SpinTransfer PC3084.SpinDynamics
open PC3084.MajoranaCompletion PC3084.InteractingWitness

local instance qubitsSixDecidableEq : DecidableEq (Qubits 6) := qubitsDecidableEq 6

def sixModeGap : ℝ := (Real.sqrt 24 - 4) / (2 * Real.sqrt 6)

theorem sixModeGap_pos : 0 < sixModeGap := by
  have hs : (4 : ℝ) < Real.sqrt 24 := (Real.lt_sqrt (by norm_num)).2 (by norm_num)
  exact div_pos (sub_pos.mpr hs) (by positivity)

/-- A positive, temperature-independent operator-norm separation from every
orthogonal Majorana bilinear, with the actual interacting Gibbs state used
to establish the witness. The bound is approximately 0.1835. -/
theorem six_mode_distance_from_orthogonal_bilinear (T : ℝ) (hT : 0 < T)
    (R : Matrix (MajoranaCoordinates 6) (MajoranaCoordinates 6) ℝ)
    (hR : R * Rᵀ = 1) (a b : MajoranaCoordinates 6) (hab : a ≠ b) :
    sixModeGap ≤ ‖timeEvolution (quenchHamiltonian 6 (Fin.last 5))
        (onSite 6 (Fin.last 5) pauliZ) (Real.pi / 4) - rotatedSource 6 R a b‖ := by
  let ρ := gibbsDensity (quenchHamiltonian 6 (Fin.last 5)) T
  let X := timeEvolution (quenchHamiltonian 6 (Fin.last 5))
    (onSite 6 (Fin.last 5) pauliZ) (Real.pi / 4)
  let B : Fin 6 → Op 6 := fun j => onSite 6 j pauliZ
  have hρ : ρ.PosSemidef := gibbsDensity_posSemidef _ T (quenchHamiltonian_isHermitian _ _) hT
  have htrace : ρ.trace = 1 := gibbsDensity_trace _ T (quenchHamiltonian_isHermitian _ _) hT
  have hB (j : Fin 6) : ‖B j‖ ≤ 1 := by
    have h := PC3084.SpinNorms.hermitian_involution_norm (onSite 6 j pauliZ)
      (density_star _ _) (density_sq _ _)
    exact h.le
  have hX : response ρ X B = 24 := by
    change (∑ j, sourceDensityResponse 6 X ρ j) = 24
    rw [quench_collective_response _ _ T hT]
    norm_num
  have hY : response ρ (rotatedSource 6 R a b) B ≤ 16 :=
    (orthogonal_source_all_state_bound 6 R hR a b hab ρ hρ htrace).2.2
  have hd := distance_lower_bound ρ X (rotatedSource 6 R a b) B hρ htrace hB
    (by norm_num) 16 hY
  rw [hX] at hd
  have hs : (0 : ℝ) ≤ Real.sqrt 24 - 4 := by
    have h := (Real.lt_sqrt (show (0 : ℝ) ≤ 4 by norm_num)).2 (show (4 : ℝ)^2 < 24 by norm_num)
    linarith
  have h16 : Real.sqrt (16 : ℝ) = 4 := by
    rw [show (16 : ℝ) = 4^2 by norm_num, Real.sqrt_sq (by norm_num)]
  simpa only [h16, max_eq_right hs, Fintype.card_fin, Nat.cast_ofNat, sixModeGap] using hd

end SixMode

end
end PC3084.ResponseStability
