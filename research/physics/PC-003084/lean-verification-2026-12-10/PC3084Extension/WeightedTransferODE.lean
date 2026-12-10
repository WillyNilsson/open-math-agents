import OneParticleTransfer
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

open Matrix
open scoped Matrix.Norms.Operator

namespace PC3084.WeightedTransferODE

noncomputable section

section MatrixODE

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def columnMap (j : ι) : Matrix ι ι ℂ →L[ℝ] (ι → ℂ) where
  toFun M i := M i j
  map_add' _ _ := rfl
  map_smul' _ _ := rfl
  cont := by fun_prop

def mulVecMap (M : Matrix ι ι ℂ) : (ι → ℂ) →L[ℝ] (ι → ℂ) :=
  ((Matrix.mulVecLin M).restrictScalars ℝ).toContinuousLinearMap

theorem matrix_exp_column_hasDerivAt (M : Matrix ι ι ℂ) (j : ι) (t : ℝ) :
    HasDerivAt (fun s : ℝ => fun i => NormedSpace.exp (s • M) i j)
      (M *ᵥ (fun i => NormedSpace.exp (t • M) i j)) t := by
  exact (columnMap j).hasFDerivAt.comp_hasDerivAt t
    (hasDerivAt_exp_smul_const' M t)

/-- A global solution of the constant matrix ODE with a basis-vector initial
condition is the corresponding column of the actual matrix exponential. -/
theorem eq_matrix_exp_column (M : Matrix ι ι ℂ) (j : ι)
    (v : ℝ → ι → ℂ)
    (hv : ∀ t, HasDerivAt v (M *ᵥ v t) t)
    (hzero : v 0 = fun i => if i = j then 1 else 0) :
    v = fun t i => NormedSpace.exp (t • M) i j := by
  apply ODE_solution_unique_univ
    (v := fun _ x => mulVecMap M x) (s := fun _ => Set.univ)
    (K := ‖mulVecMap M‖₊) (t₀ := 0)
  · intro t
    exact (mulVecMap M).lipschitzWith.lipschitzOnWith
  · intro t
    exact ⟨hv t, Set.mem_univ _⟩
  · intro t
    exact ⟨matrix_exp_column_hasDerivAt M j t, Set.mem_univ _⟩
  · simpa only [zero_smul, NormedSpace.exp_zero, Matrix.one_apply] using hzero

end MatrixODE

def binomialAmplitude (n k : ℕ) : ℝ := Real.sqrt (n.choose k : ℝ)

def hopping (n k : ℕ) : ℝ :=
  Real.sqrt (((k + 1 : ℕ) : ℝ) * ((n - k : ℕ) : ℝ))

lemma binomialAmplitude_nonneg (n k : ℕ) : 0 ≤ binomialAmplitude n k :=
  Real.sqrt_nonneg _

lemma binomialAmplitude_sq (n k : ℕ) : binomialAmplitude n k ^ 2 = (n.choose k : ℝ) :=
  Real.sq_sqrt (Nat.cast_nonneg _)

lemma hopping_nonneg (n k : ℕ) : 0 ≤ hopping n k := Real.sqrt_nonneg _

lemma hopping_sq (n k : ℕ) : hopping n k ^ 2 =
    ((k + 1 : ℕ) : ℝ) * ((n - k : ℕ) : ℝ) :=
  Real.sq_sqrt (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))

theorem hopping_binomial_succ (n k : ℕ) :
    hopping n k * binomialAmplitude n (k + 1) =
      ((n - k : ℕ) : ℝ) * binomialAmplitude n k := by
  apply (sq_eq_sq₀ (mul_nonneg (hopping_nonneg n k) (binomialAmplitude_nonneg n (k + 1)))
    (mul_nonneg (Nat.cast_nonneg _) (binomialAmplitude_nonneg n k))).mp
  rw [mul_pow, mul_pow, hopping_sq, binomialAmplitude_sq, binomialAmplitude_sq]
  have hrec : (n.choose (k + 1) : ℝ) * ((k + 1 : ℕ) : ℝ) =
      (n.choose k : ℝ) * ((n - k : ℕ) : ℝ) := by
    exact_mod_cast Nat.choose_succ_right_eq n k
  calc
    ((k + 1 : ℕ) : ℝ) * ((n - k : ℕ) : ℝ) * (n.choose (k + 1) : ℝ) =
        ((n - k : ℕ) : ℝ) * ((n.choose (k + 1) : ℝ) * ((k + 1 : ℕ) : ℝ)) := by ring
    _ = _ := by rw [hrec]; ring

theorem hopping_binomial_self (n k : ℕ) :
    hopping n k * binomialAmplitude n k =
      ((k + 1 : ℕ) : ℝ) * binomialAmplitude n (k + 1) := by
  apply (sq_eq_sq₀ (mul_nonneg (hopping_nonneg n k) (binomialAmplitude_nonneg n k))
    (mul_nonneg (Nat.cast_nonneg _) (binomialAmplitude_nonneg n (k + 1)))).mp
  rw [mul_pow, mul_pow, hopping_sq, binomialAmplitude_sq, binomialAmplitude_sq]
  have hrec : (n.choose (k + 1) : ℝ) * ((k + 1 : ℕ) : ℝ) =
      (n.choose k : ℝ) * ((n - k : ℕ) : ℝ) := by
    exact_mod_cast Nat.choose_succ_right_eq n k
  calc
    ((k + 1 : ℕ) : ℝ) * ((n - k : ℕ) : ℝ) * (n.choose k : ℝ) =
        ((k + 1 : ℕ) : ℝ) * ((n.choose k : ℝ) * ((n - k : ℕ) : ℝ)) := by ring
    _ = _ := by rw [← hrec]; ring

def candidate (n k : ℕ) (t : ℝ) : ℂ :=
  (binomialAmplitude n k : ℂ) * (-Complex.I) ^ k *
    (Real.sin t : ℂ) ^ k * (Real.cos t : ℂ) ^ (n - k)

theorem candidate_zero (n k : ℕ) : candidate n k 0 = if k = 0 then 1 else 0 := by
  by_cases hk : k = 0
  · subst k
    simp [candidate, binomialAmplitude]
  · simp [candidate, hk, zero_pow hk]

theorem candidate_last (n : ℕ) (t : ℝ) :
    candidate n n t = (-Complex.I) ^ n * (Real.sin t : ℂ) ^ n := by
  simp [candidate, binomialAmplitude]

def candidateDerivative (n k : ℕ) (t : ℝ) : ℂ :=
  (binomialAmplitude n k : ℂ) * (-Complex.I) ^ k * (k : ℂ) *
      (Real.sin t : ℂ) ^ (k - 1) * (Real.cos t : ℂ) ^ (n - k + 1) -
    (binomialAmplitude n k : ℂ) * (-Complex.I) ^ k * ((n - k : ℕ) : ℂ) *
      (Real.sin t : ℂ) ^ (k + 1) * (Real.cos t : ℂ) ^ (n - k - 1)

theorem candidate_hasDerivAt (n k : ℕ) (t : ℝ) :
    HasDerivAt (candidate n k) (candidateDerivative n k t) t := by
  have hs := (Real.hasDerivAt_sin t).ofReal_comp
  have hc := (Real.hasDerivAt_cos t).ofReal_comp
  have hd := (((hs.pow k).mul (hc.pow (n - k))).const_mul
    ((binomialAmplitude n k : ℂ) * (-Complex.I) ^ k))
  convert hd using 1
  · ext s
    simp only [candidate, Pi.mul_apply, Pi.pow_apply]
    ring
  · simp only [candidateDerivative, pow_succ, Complex.ofReal_neg, Pi.pow_apply]
    ring

lemma phase_step_two (k : ℕ) :
    -Complex.I * (-Complex.I) ^ (k + 1) = -((-Complex.I) ^ k) := by
  rw [pow_succ]
  calc
    -Complex.I * ((-Complex.I) ^ k * -Complex.I) =
        (-Complex.I) ^ k * (Complex.I * Complex.I) := by ring
    _ = _ := by rw [Complex.I_mul_I]; ring

theorem upper_flux (n k : ℕ) (t : ℝ) :
    -Complex.I * ((hopping n k : ℂ) * candidate n (k + 1) t) =
      -((binomialAmplitude n k : ℂ) * (-Complex.I) ^ k * ((n - k : ℕ) : ℂ) *
        (Real.sin t : ℂ) ^ (k + 1) * (Real.cos t : ℂ) ^ (n - k - 1)) := by
  have hcoef : (hopping n k : ℂ) * (binomialAmplitude n (k + 1) : ℂ) =
      ((n - k : ℕ) : ℂ) * (binomialAmplitude n k : ℂ) := by
    exact_mod_cast hopping_binomial_succ n k
  unfold candidate
  calc
    -Complex.I * ((hopping n k : ℂ) *
        ((binomialAmplitude n (k + 1) : ℂ) * (-Complex.I) ^ (k + 1) *
          (Real.sin t : ℂ) ^ (k + 1) * (Real.cos t : ℂ) ^ (n - (k + 1)))) =
      ((hopping n k : ℂ) * (binomialAmplitude n (k + 1) : ℂ)) *
        (-Complex.I * (-Complex.I) ^ (k + 1)) * (Real.sin t : ℂ) ^ (k + 1) *
          (Real.cos t : ℂ) ^ (n - (k + 1)) := by ring
    _ = _ := by rw [hcoef, phase_step_two]; simp only [Nat.sub_sub]; ring

theorem lower_flux (n k : ℕ) (t : ℝ) (hk : k + 1 ≤ n) :
    -Complex.I * ((hopping n k : ℂ) * candidate n k t) =
      (binomialAmplitude n (k + 1) : ℂ) * (-Complex.I) ^ (k + 1) * ((k + 1 : ℕ) : ℂ) *
        (Real.sin t : ℂ) ^ k * (Real.cos t : ℂ) ^ (n - (k + 1) + 1) := by
  have hcoef : (hopping n k : ℂ) * (binomialAmplitude n k : ℂ) =
      ((k + 1 : ℕ) : ℂ) * (binomialAmplitude n (k + 1) : ℂ) := by
    exact_mod_cast hopping_binomial_self n k
  have he : n - k = n - (k + 1) + 1 := by omega
  unfold candidate
  calc
    -Complex.I * ((hopping n k : ℂ) *
        ((binomialAmplitude n k : ℂ) * (-Complex.I) ^ k * (Real.sin t : ℂ) ^ k *
          (Real.cos t : ℂ) ^ (n - k))) =
      ((hopping n k : ℂ) * (binomialAmplitude n k : ℂ)) *
        (-Complex.I * (-Complex.I) ^ k) * (Real.sin t : ℂ) ^ k *
          (Real.cos t : ℂ) ^ (n - k) := by ring
    _ = _ := by rw [hcoef, ← pow_succ', he]; ring

theorem candidateDerivative_recurrence (n k : ℕ) (t : ℝ) (hk : k ≤ n) :
    candidateDerivative n k t = -Complex.I *
      ((if k = 0 then 0 else (hopping n (k - 1) : ℂ) * candidate n (k - 1) t) +
        (hopping n k : ℂ) * candidate n (k + 1) t) := by
  cases k with
  | zero =>
      simp only [ite_true, zero_add]
      rw [upper_flux]
      simp [candidateDerivative]
  | succ k =>
      rw [ite_eq_right (Nat.succ_ne_zero k), Nat.add_sub_cancel, mul_add,
        lower_flux n k t hk, upper_flux n (k + 1) t]
      simp only [candidateDerivative, Nat.add_sub_cancel]
      ring

def pathMatrix (n : ℕ) (w : Fin n → ℝ) : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ :=
  ∑ i : Fin n, (w i : ℂ) •
    (Matrix.single i.castSucc i.succ 1 + Matrix.single i.succ i.castSucc 1)

def weightedPath (n : ℕ) : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ :=
  pathMatrix n (fun i => hopping n i.val)

lemma fin_sum_nat_eq (n k : ℕ) (f : ℕ → ℂ) :
    (∑ i : Fin n, if i.val = k then f i.val else 0) = if k < n then f k else 0 := by
  by_cases hk : k < n
  · rw [ite_eq_left hk]
    rw [Finset.sum_eq_single (⟨k, hk⟩ : Fin n)]
    · simp
    · intro b _ hb
      have hbk : b.val ≠ k := fun he => hb (Fin.ext he)
      simp [hbk]
    · simp
  · rw [ite_eq_right hk]
    apply Finset.sum_eq_zero
    intro i _
    have hne : i.val ≠ k := by intro he; subst k; exact hk i.isLt
    simp [hne]

lemma fin_sum_succ_eq (n k : ℕ) (f : ℕ → ℂ) :
    (∑ i : Fin n, if i.val + 1 = k then f i.val else 0) =
      if k = 0 then 0 else if k - 1 < n then f (k - 1) else 0 := by
  cases k with
  | zero => simp
  | succ k => simpa using fin_sum_nat_eq n k f

theorem pathMatrix_mulVec_entry (n : ℕ) (w : Fin n → ℝ) (f : ℕ → ℂ)
    (k : Fin (n + 1)) :
    (pathMatrix n w *ᵥ (fun j => f j.val)) k =
      (∑ i : Fin n, if i.val = k.val then (w i : ℂ) * f (i.val + 1) else 0) +
      (∑ i : Fin n, if i.val + 1 = k.val then (w i : ℂ) * f i.val else 0) := by
  simp [pathMatrix, Matrix.sum_mulVec, Matrix.add_mulVec,
    Matrix.single_mulVec, Function.update_apply, Fin.ext_iff,
    Finset.sum_add_distrib, eq_comm]

theorem weightedPath_mulVec_entry (n : ℕ) (f : ℕ → ℂ) (k : Fin (n + 1)) :
    (weightedPath n *ᵥ (fun j => f j.val)) k =
      (if k.val = 0 then 0 else (hopping n (k.val - 1) : ℂ) * f (k.val - 1)) +
        (hopping n k.val : ℂ) * f (k.val + 1) := by
  unfold weightedPath
  rw [pathMatrix_mulVec_entry]
  rw [fin_sum_nat_eq n k.val (fun j => (hopping n j : ℂ) * f (j + 1)),
    fin_sum_succ_eq n k.val (fun j => (hopping n j : ℂ) * f j)]
  have hk : k.val ≤ n := Nat.le_of_lt_succ k.isLt
  by_cases hzero : k.val = 0
  · simp only [ite_eq_left hzero, add_zero, zero_add]
    by_cases hkn : k.val < n
    · rw [ite_eq_left hkn]
    · have he : k.val = n := by omega
      simp [he, hopping]
  · have hpred : k.val - 1 < n := by omega
    simp only [hzero, ite_false, hpred, ite_true]
    by_cases hkn : k.val < n
    · rw [ite_eq_left hkn, add_comm]
    · have he : k.val = n := by omega
      simp [he, hopping]

theorem candidate_vector_hasDerivAt (n : ℕ) (t : ℝ) :
    HasDerivAt (fun s : ℝ => fun k : Fin (n + 1) => candidate n k.val s)
      (((-Complex.I) • weightedPath n) *ᵥ
        (fun k : Fin (n + 1) => candidate n k.val t)) t := by
  apply hasDerivAt_pi.mpr
  intro k
  have h := candidate_hasDerivAt n k.val t
  rw [candidateDerivative_recurrence n k.val t (Nat.le_of_lt_succ k.isLt)] at h
  simpa only [Matrix.smul_mulVec, Pi.smul_apply, smul_eq_mul,
    weightedPath_mulVec_entry n (fun j => candidate n j t) k] using h

/-- Exact entire first column of the weighted path propagator. -/
theorem weighted_path_column (n : ℕ) (t : ℝ) (k : Fin (n + 1)) :
    NormedSpace.exp (t • ((-Complex.I) • weightedPath n)) k 0 = candidate n k.val t := by
  have he := eq_matrix_exp_column ((-Complex.I) • weightedPath n) (0 : Fin (n + 1))
    (fun s k => candidate n k.val s) (candidate_vector_hasDerivAt n) (by
      funext i
      simp only [candidate_zero, Fin.ext_iff, Fin.val_zero])
  exact (congrArg (fun f : ℝ → Fin (n + 1) → ℂ => f t k) he).symm

/-- Exact endpoint amplitude for the engineered square-root weighted path. -/
theorem weighted_path_endpoint (n : ℕ) (t : ℝ) :
    NormedSpace.exp (t • ((-Complex.I) • weightedPath n)) (Fin.last n) 0 =
      (-Complex.I) ^ n * (Real.sin t : ℂ) ^ n := by
  rw [weighted_path_column]
  exact candidate_last n t


#print axioms matrix_exp_column_hasDerivAt
#print axioms eq_matrix_exp_column
#print axioms binomialAmplitude_nonneg
#print axioms binomialAmplitude_sq
#print axioms hopping_nonneg
#print axioms hopping_sq
#print axioms hopping_binomial_succ
#print axioms hopping_binomial_self
#print axioms candidate_zero
#print axioms candidate_last
#print axioms candidate_hasDerivAt
#print axioms phase_step_two
#print axioms upper_flux
#print axioms lower_flux
#print axioms candidateDerivative_recurrence
#print axioms fin_sum_nat_eq
#print axioms fin_sum_succ_eq
#print axioms pathMatrix_mulVec_entry
#print axioms weightedPath_mulVec_entry
#print axioms candidate_vector_hasDerivAt
#print axioms weighted_path_column
#print axioms weighted_path_endpoint

end
end PC3084.WeightedTransferODE
