import TraceSeparation
import Mathlib.Topology.MetricSpace.HausdorffDistance

open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace PC3084.CliffordTail
noncomputable section
open PC3084.TraceBound PC3084.ExactDistance

variable {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]

lemma norm_eq_sqrt_of_scalar_star_sq (T : Matrix ι ι ℂ) (q : ℝ)
    (hq : 0 ≤ q) (hT : Tᴴ*T = (q:ℂ) • 1) : ‖T‖ = Real.sqrt q := by
  have h := congrArg norm hT
  rw [Matrix.l2_opNorm_conjTranspose_mul_self, norm_smul, norm_one, mul_one] at h
  simp only [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hq] at h
  have hn := norm_nonneg T
  have hs := Real.sq_sqrt hq
  have hp := Real.sqrt_nonneg q
  nlinarith

lemma scalar_tail_lower (S : Submodule ℂ (Matrix ι ι ℂ))
    (L T : Matrix ι ι ℂ) (q : ℝ) (_hq : 0 ≤ q) (hL : L ∈ S)
    (hT : Tᴴ*T = (q:ℂ) • 1)
    (horth : ∀ B ∈ S, (Tᴴ*B).trace = 0)
    (B : Matrix ι ι ℂ) (hB : B ∈ S) : Real.sqrt q ≤ ‖L+T-B‖ := by
  have hc : (0:ℝ) < Fintype.card ι := by exact_mod_cast Fintype.card_pos
  have h := hsSq_le_card_mul_norm_sq (T-(B-L))
  rw [hsSq_sub_of_trace_zero T (B-L) (horth _ (S.sub_mem hB hL))] at h
  have ht : hsSq T = q*(Fintype.card ι:ℝ) := by
    simp [hsSq, hT, Matrix.trace_smul, Matrix.trace_one]
  rw [ht] at h
  have hb := hsSq_nonneg (B-L)
  have heq : T-(B-L) = L+T-B := by abel
  rw [heq] at h
  have hsq : q ≤ ‖L+T-B‖^2 := (mul_le_mul_iff_right₀ hc).mp (by nlinarith)
  exact (Real.sqrt_le_iff).mpr ⟨norm_nonneg _,hsq⟩

/-- A trace-orthogonal scalar-square tail gives an exact operator-norm minimum
over the entire complex subspace. The head itself attains the minimum. -/
theorem scalar_tail_infDist (S : Submodule ℂ (Matrix ι ι ℂ))
    (L T : Matrix ι ι ℂ) (q : ℝ) (hq : 0 ≤ q) (hL : L ∈ S)
    (hT : Tᴴ*T = (q:ℂ) • 1)
    (horth : ∀ B ∈ S, (Tᴴ*B).trace = 0) :
    Metric.infDist (L+T) (S : Set (Matrix ι ι ℂ)) = Real.sqrt q := by
  apply le_antisymm
  · have h := Metric.infDist_le_dist_of_mem (x := L+T) hL
    simpa [dist_eq_norm, norm_eq_sqrt_of_scalar_star_sq T q hq hT] using h
  · apply (Metric.le_infDist ⟨L,hL⟩).2
    intro B hB
    simpa [dist_eq_norm] using scalar_tail_lower S L T q hq hL hT horth B hB

variable {α : Type*} [DecidableEq α]

def cliffordSum (P : α → Matrix ι ι ℂ) (c : α → ℝ) (s : Finset α) : Matrix ι ι ℂ :=
  ∑ i ∈ s, (c i:ℂ) • P i

omit [Fintype ι] [DecidableEq ι] [Nonempty ι] in
lemma cliffordSum_insert (P : α → Matrix ι ι ℂ) (c : α → ℝ)
    (s : Finset α) (a : α) (ha : a ∉ s) :
    cliffordSum P c (insert a s) = (c a:ℂ) • P a + cliffordSum P c s := by
  simp [cliffordSum,ha]

omit [Fintype ι] [DecidableEq ι] [Nonempty ι] [DecidableEq α] in
lemma cliffordSum_star (P : α → Matrix ι ι ℂ) (c : α → ℝ)
    (s : Finset α) (hP : ∀ i, (P i)ᴴ=P i) :
    (cliffordSum P c s)ᴴ = cliffordSum P c s := by
  simp [cliffordSum, Matrix.conjTranspose_sum, hP]

omit [Nonempty ι] [DecidableEq α] in
lemma cliffordSum_anti (P : α → Matrix ι ι ℂ) (c : α → ℝ)
    (s : Finset α) (a : α)
    (hanti : ∀ i ∈ s, P a * P i = -(P i * P a)) :
    P a * cliffordSum P c s = -(cliffordSum P c s * P a) := by
  simp only [cliffordSum, Finset.mul_sum, Finset.sum_mul,
    mul_smul_comm, smul_mul_assoc, ← Finset.sum_neg_distrib]
  apply Finset.sum_congr rfl
  intro i hi
  rw [hanti i hi, smul_neg]

omit [Nonempty ι] in
lemma cliffordSum_sq (P : α → Matrix ι ι ℂ) (c : α → ℝ)
    (hPsq : ∀ i, P i*P i=1)
    (hanti : ∀ i j, i ≠ j → P i*P j=-(P j*P i)) (s : Finset α) :
    cliffordSum P c s * cliffordSum P c s = ((∑ i ∈ s, (c i)^2 : ℝ):ℂ) • 1 := by
  induction s using Finset.induction_on with
  | empty => simp [cliffordSum]
  | @insert a s ha ih =>
    have haB : P a * cliffordSum P c s = -(cliffordSum P c s * P a) := by
      apply cliffordSum_anti
      intro i hi
      exact hanti a i (by intro heq; subst i; exact ha hi)
    have hsanti : ((c a:ℂ) • P a) * cliffordSum P c s =
        -(cliffordSum P c s * ((c a:ℂ) • P a)) := by
      rw [smul_mul_assoc,haB,smul_neg,mul_smul_comm]
    have hsq : ((c a:ℂ) • P a) * ((c a:ℂ) • P a) = (((c a)^2:ℝ):ℂ) • (1 : Matrix ι ι ℂ) := by
      rw [smul_mul_assoc,mul_smul_comm,smul_smul,hPsq]
      simp only [pow_two,Complex.ofReal_mul]
    rw [cliffordSum_insert P c s a ha]
    calc
      _ = ((c a:ℂ) • P a) * ((c a:ℂ) • P a) + cliffordSum P c s * cliffordSum P c s := by
        rw [add_mul,mul_add,mul_add,hsanti]
        abel
      _ = _ := by
        rw [hsq,ih]
        simp [Finset.sum_insert,ha,add_smul]

omit [Nonempty ι] in
lemma cliffordSum_star_sq (P : α → Matrix ι ι ℂ) (c : α → ℝ)
    (hP : ∀ i, (P i)ᴴ=P i) (hPsq : ∀ i, P i*P i=1)
    (hanti : ∀ i j, i ≠ j → P i*P j=-(P j*P i)) (s : Finset α) :
    (cliffordSum P c s)ᴴ * cliffordSum P c s = ((∑ i ∈ s, (c i)^2 : ℝ):ℂ) • 1 := by
  rw [cliffordSum_star P c s hP]
  exact cliffordSum_sq P c hPsq hanti s

variable [Fintype α]

/-- General finite Clifford-tail theorem. The assumptions are actual Hermitian
CAR matrices and trace orthogonality to a full complex comparison subspace.
It does not assume a norm estimate, an infimum distance, or a minimizing claim. -/
theorem finite_clifford_tail_infDist (P : α → Matrix ι ι ℂ) (c : α → ℝ)
    (hP : ∀ i, (P i)ᴴ=P i) (hPsq : ∀ i, P i*P i=1)
    (hanti : ∀ i j, i ≠ j → P i*P j=-(P j*P i))
    (S : Submodule ℂ (Matrix ι ι ℂ)) (s : Finset α)
    (hinside : ∀ i ∈ s, P i ∈ S)
    (houtside : ∀ i ∉ s, ∀ B ∈ S, ((P i)ᴴ*B).trace=0) :
    Metric.infDist (cliffordSum P c Finset.univ) (S : Set (Matrix ι ι ℂ)) =
      Real.sqrt (∑ i ∈ sᶜ, (c i)^2) := by
  have hL : cliffordSum P c s ∈ S := by
    apply Submodule.sum_mem
    intro i hi
    exact S.smul_mem (c i:ℂ) (hinside i hi)
  have horth : ∀ B ∈ S, ((cliffordSum P c sᶜ)ᴴ*B).trace=0 := by
    intro B hB
    rw [cliffordSum_star P c sᶜ hP]
    simp only [cliffordSum, Finset.sum_mul, smul_mul_assoc, Matrix.trace_sum, Matrix.trace_smul]
    apply Finset.sum_eq_zero
    intro i hi
    have hz := houtside i (Finset.mem_compl.mp hi) B hB
    rw [hP i] at hz
    rw [hz,smul_zero]
  have heq : cliffordSum P c s + cliffordSum P c sᶜ = cliffordSum P c Finset.univ := by
    exact Finset.sum_add_sum_compl s (fun i ↦ (c i:ℂ) • P i)
  rw [← heq]
  exact scalar_tail_infDist S _ _ _ (Finset.sum_nonneg (fun _ _ ↦ sq_nonneg _)) hL
    (cliffordSum_star_sq P c hP hPsq hanti sᶜ) horth

end
end PC3084.CliffordTail
