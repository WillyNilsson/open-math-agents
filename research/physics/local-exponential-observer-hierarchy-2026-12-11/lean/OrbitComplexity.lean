import Mathlib

/-! Dimension obstruction for robust representation of an orthonormal
operator trajectory. The abstract real Hilbert-space proof includes
actual approximating vectors; the star-Hamiltonian bridge is written. -/
namespace PhysicsResearch.Orbit
noncomputable section
open scoped BigOperators

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem projection_budget {m d : ℕ} (a : Fin m → E) (ha : Orthonormal ℝ a)
    (b : Fin d → E) (hb : ∀ j, ‖b j‖ = 1) :
    (∑ i, ∑ j, (inner ℝ (a i) (b j)) ^ 2) ≤ (d : ℝ) := by
  rw [Finset.sum_comm]
  calc
    _ ≤ ∑ _j : Fin d, (1 : ℝ) := by
      apply Finset.sum_le_sum
      intro j _
      simpa only [Real.norm_eq_abs, sq_abs, hb j, one_pow] using
        (ha.sum_inner_products_le (b j) (s := Finset.univ))
    _ = _ := by simp

/-- A direct lower bound for approximation by any linear combination of
an orthonormal family, not an assumption of existence of a projection. -/
theorem approximation_residual {d : ℕ} (b : Fin d → E) (hb : Orthonormal ℝ b)
    (x : E) (c : Fin d → ℝ) :
    ‖x‖ ^ 2 - (∑ j, (inner ℝ x (b j)) ^ 2) ≤
      ‖x - ∑ j, c j • b j‖ ^ 2 := by
  let y := ∑ j, c j • b j
  have hn : ‖y‖ ^ 2 = ∑ j, c j ^ 2 := by
    dsimp [y]
    rw [← real_inner_self_eq_norm_sq, hb.inner_sum c c Finset.univ]
    simp [pow_two]
  have hi : inner ℝ x y = ∑ j, c j * inner ℝ x (b j) := by
    simp [y, inner_sum, inner_smul_right]
  have hx := norm_sub_sq_real x y
  rw [hn, hi] at hx
  have hterm : 2 * (∑ j, c j * inner ℝ x (b j)) ≤
      (∑ j, c j ^ 2) + (∑ j, (inner ℝ x (b j)) ^ 2) := by
    rw [Finset.mul_sum, ← Finset.sum_add_distrib]
    apply Finset.sum_le_sum
    intro j _
    nlinarith [sq_nonneg (c j - inner ℝ x (b j))]
  change ‖x‖ ^ 2 - (∑ j, (inner ℝ x (b j)) ^ 2) ≤ ‖x-y‖ ^ 2
  linarith

/-- Robust dimension theorem: m orthonormal sample vectors cannot all be
approximated by a d-dimensional orthonormal span unless d≥m(1-eps²). -/
theorem approximate_dimension {m d : ℕ}
    (a : Fin m → E) (ha : Orthonormal ℝ a)
    (b : Fin d → E) (hb : Orthonormal ℝ b) (eps : ℝ) (heps : 0 ≤ eps)
    (hApprox : ∀ i, ∃ c : Fin d → ℝ, ‖a i - ∑ j, c j • b j‖ ≤ eps) :
    (m : ℝ) * (1 - eps ^ 2) ≤ (d : ℝ) := by
  have hrow (i : Fin m) : 1 - eps^2 ≤ ∑ j, (inner ℝ (a i) (b j))^2 := by
    obtain ⟨c,hc⟩ := hApprox i
    have hr := approximation_residual b hb (a i) c
    rw [ha.norm_eq_one i, one_pow] at hr
    have hsq := (sq_le_sq₀ (norm_nonneg _) heps).2 hc
    linarith
  calc
    _ = ∑ _i : Fin m, (1 - eps^2) := by simp [nsmul_eq_mul] <;> ring
    _ ≤ ∑ i, ∑ j, (inner ℝ (a i) (b j))^2 :=
      Finset.sum_le_sum (fun i _ => hrow i)
    _ ≤ _ := projection_budget a ha b hb.norm_eq_one

theorem geometric_telescoping (z : ℂ) (n : ℕ) :
    (z-1) * (∑ k ∈ Finset.range n, z^k) = z^n-1 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
    ring

theorem geometric_zero (z : ℂ) (n : ℕ) (hpow : z^n=1) (hne : z≠1) :
    (∑ k ∈ Finset.range n, z^k) = 0 := by
  have h := geometric_telescoping z n
  rw [hpow, sub_self] at h
  exact (mul_eq_zero.mp h).resolve_left (sub_ne_zero.mpr hne)

/-- Binary code and signed numerator, least significant bit first. -/
def code : List Bool → ℕ
  | [] => 0
  | b::bs => (if b then 1 else 0) + 2 * code bs

def signedNumerator : List Bool → ℤ
  | [] => 0
  | b::bs => (if b then 1 else -1) + 2 * signedNumerator bs

theorem code_lt_pow (bs : List Bool) : code bs < 2 ^ bs.length := by
  induction bs with
  | nil => decide
  | cons b bs ih =>
    cases b <;> simp [code, pow_succ] <;> omega

theorem signed_numerator_code (bs : List Bool) :
    signedNumerator bs = 2 * (code bs : ℤ) - (2 ^ bs.length - 1) := by
  induction bs with
  | nil => decide
  | cons b bs ih =>
    cases b <;> simp [signedNumerator, code, ih, pow_succ] <;> ring

theorem code_injective_on_length {xs ys : List Bool}
    (hlen : xs.length = ys.length) (hcode : code xs = code ys) : xs = ys := by
  induction xs generalizing ys with
  | nil =>
    cases ys <;> simp_all
  | cons x xs ih =>
    cases ys with
    | nil => simp at hlen
    | cons y ys =>
      have ht : xs.length = ys.length := by simpa using hlen
      have hxy : x=y := by
        cases x <;> cases y <;> simp [code] at hcode ⊢ <;> omega
      subst y
      have hc : code xs = code ys := by
        cases x <;> simp [code] at hcode <;> omega
      exact congrArg (List.cons x) (ih ht hc)

theorem bilinear_dimension_example :
    1 + Nat.choose 16 2 < 2^7 := by decide

theorem exponential_degree_constant :
    (10 : ℕ)^10 < 32 * 9^9 := by decide

end
end PhysicsResearch.Orbit
