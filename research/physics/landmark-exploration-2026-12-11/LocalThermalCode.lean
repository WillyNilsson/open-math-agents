import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.Basic.Complex.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
An independent audit of the standard three-qutrit secret-sharing code of
Cleve, Gottesman, and Lo (1999), arXiv:quant-ph/9901025.

This verifies an exact finite-dimensional counterexample to the inference
"input-independent one-party marginals imply loss of the input state."
It is not a black-hole model, a new secret-sharing construction, or a proof
of Physics Commons PC-000005. The channel-norm bound in the accompanying
research note is a separate written argument, not certified by this file.
-/

namespace LandmarkExploration.LocalThermalCode

noncomputable section

abbrev Q := ZMod 3
abbrev Triple := Q × Q × Q

lemma q_univ : (Finset.univ : Finset Q) = {0, 1, 2} := by decide

lemma q_sum (f : Q → ℂ) : (∑ i, f i) = f 0 + f 1 + f 2 := by
  rw [q_univ]
  rw [Finset.sum_insert (by decide), Finset.sum_insert (by decide),
    Finset.sum_singleton]
  exact (add_assoc _ _ _).symm

lemma q_cases (q : Q) : q = 0 ∨ q = 1 ∨ q = 2 := by
  have h : q ∈ ({0, 1, 2} : Finset Q) := by rw [← q_univ]; exact Finset.mem_univ _
  simpa using h

@[simp] lemma q_neg_one : (-1 : Q) = 2 := by decide
@[simp] lemma q_neg_two : (-2 : Q) = 1 := by decide
@[simp] lemma q_three : (3 : Q) = 0 := by decide
@[simp] lemma q_four : (4 : Q) = 1 := by decide
@[simp] lemma q_zero_ne_two : (0 : Q) ≠ 2 := by decide
@[simp] lemma q_one_ne_two : (1 : Q) ≠ 2 := by decide
@[simp] lemma q_two_ne_zero : (2 : Q) ≠ 0 := by decide
@[simp] lemma q_two_ne_one : (2 : Q) ≠ 1 := by decide

/-- Unnormalized encoding: |s> maps to the sum of |r,r+s,r+2s>. -/
def encoding : Matrix Triple Q ℂ := fun a s =>
  if a.2.2 = 2 * a.2.1 - a.1 then
    if s = a.2.1 - a.1 then 1 else 0
  else 0

/-- The encoded matrix E ρ E† / 3, written in sparse coordinates. -/
def encode (ρ : Matrix Q Q ℂ) : Matrix Triple Triple ℂ := fun a b =>
  (1 / 3 : ℂ) *
    if a.2.2 = 2 * a.2.1 - a.1 ∧ b.2.2 = 2 * b.2.1 - b.1
    then ρ (a.2.1 - a.1) (b.2.1 - b.1) else 0

theorem encode_eq_matrix (ρ : Matrix Q Q ℂ) :
    encode ρ = (1 / 3 : ℂ) • (encoding * ρ * encoding.conjTranspose) := by
  ext a b
  by_cases ha : a.2.2 = 2 * a.2.1 - a.1 <;>
    by_cases hb : b.2.2 = 2 * b.2.1 - b.1 <;>
    simp [encode, encoding, Matrix.mul_apply, Matrix.conjTranspose_apply, ha, hb]

/-- Normalization: dividing the encoding by sqrt(3) gives an isometry. -/
theorem encoding_gram :
    encoding.conjTranspose * encoding = (3 : ℂ) • (1 : Matrix Q Q ℂ) := by
  ext i j
  rcases q_cases i with rfl | rfl | rfl <;>
    rcases q_cases j with rfl | rfl | rfl <;>
    norm_num [encoding, Matrix.mul_apply, Matrix.conjTranspose_apply,
      Fintype.sum_prod_type, q_sum, Matrix.one_apply,
      Matrix.smul_apply, smul_eq_mul] <;> simp <;> ring

/-- Trace out the second and third shares. -/
def marginal0 (ρ : Matrix Q Q ℂ) : Matrix Q Q ℂ := fun i j =>
  ∑ b : Q, ∑ c : Q, encode ρ (i, b, c) (j, b, c)

/-- Trace out the first and third shares. -/
def marginal1 (ρ : Matrix Q Q ℂ) : Matrix Q Q ℂ := fun i j =>
  ∑ a : Q, ∑ c : Q, encode ρ (a, i, c) (a, j, c)

/-- Trace out the first and second shares. -/
def marginal2 (ρ : Matrix Q Q ℂ) : Matrix Q Q ℂ := fun i j =>
  ∑ a : Q, ∑ b : Q, encode ρ (a, b, i) (a, b, j)

theorem marginal0_eq (ρ : Matrix Q Q ℂ) :
    marginal0 ρ = (Matrix.trace ρ / 3) • (1 : Matrix Q Q ℂ) := by
  ext i j
  rcases q_cases i with rfl | rfl | rfl <;>
    rcases q_cases j with rfl | rfl | rfl <;>
    norm_num [marginal0, encode, Matrix.trace, q_sum, Matrix.one_apply,
      Matrix.smul_apply, smul_eq_mul] <;> simp <;> ring

theorem marginal1_eq (ρ : Matrix Q Q ℂ) :
    marginal1 ρ = (Matrix.trace ρ / 3) • (1 : Matrix Q Q ℂ) := by
  ext i j
  rcases q_cases i with rfl | rfl | rfl <;>
    rcases q_cases j with rfl | rfl | rfl <;>
    norm_num [marginal1, encode, Matrix.trace, q_sum, Matrix.one_apply,
      Matrix.smul_apply, smul_eq_mul] <;> simp <;> ring

theorem marginal2_eq (ρ : Matrix Q Q ℂ) :
    marginal2 ρ = (Matrix.trace ρ / 3) • (1 : Matrix Q Q ℂ) := by
  ext i j
  rcases q_cases i with rfl | rfl | rfl <;>
    rcases q_cases j with rfl | rfl | rfl <;>
    norm_num [marginal2, encode, Matrix.trace, q_sum, Matrix.one_apply,
      Matrix.smul_apply, smul_eq_mul] <;> simp <;> ring

/-- A permutation decoder on the first two shares, leaving the third alone. -/
def decode01 : Triple ≃ Triple where
  toFun a := (a.2.1 - a.1, 2 * a.2.1 - a.1, a.2.2)
  invFun a := (a.2.1 - 2 * a.1, a.2.1 - a.1, a.2.2)
  left_inv a := by ext <;> simp <;> ring
  right_inv a := by ext <;> simp <;> ring

theorem decoded_entry (ρ : Matrix Q Q ℂ) (s z k t w l : Q) :
    encode ρ (decode01.symm (s, z, k)) (decode01.symm (t, w, l)) =
      (1 / 3 : ℂ) * (if k = z ∧ l = w then ρ s t else 0) := by
  have h1 : 2 * (z - s) - (z - 2 * s) = z := by ring
  have h2 : (z - s) - (z - 2 * s) = s := by ring
  have h3 : 2 * (w - t) - (w - 2 * t) = w := by ring
  have h4 : (w - t) - (w - 2 * t) = t := by ring
  simp [encode, decode01, h1, h2, h3, h4]

/-- Apply the permutation to shares 0,1 and discard the two other outputs. -/
def recover01 (ρ : Matrix Q Q ℂ) : Matrix Q Q ℂ := fun s t =>
  ∑ z : Q, ∑ k : Q,
    encode ρ (decode01.symm (s, z, k)) (decode01.symm (t, z, k))

theorem recover01_eq (ρ : Matrix Q Q ℂ) : recover01 ρ = ρ := by
  ext s t
  simp only [recover01, decoded_entry]
  norm_num [q_sum]
  ring

/-- Every input matrix is recoverable while all three one-share outputs agree. -/
theorem local_thermal_and_recoverable (ρ : Matrix Q Q ℂ) (hρ : Matrix.trace ρ = 1) :
    marginal0 ρ = (1 / 3 : ℂ) • (1 : Matrix Q Q ℂ) ∧
    marginal1 ρ = (1 / 3 : ℂ) • (1 : Matrix Q Q ℂ) ∧
    marginal2 ρ = (1 / 3 : ℂ) • (1 : Matrix Q Q ℂ) ∧ recover01 ρ = ρ := by
  simp [marginal0_eq, marginal1_eq, marginal2_eq, recover01_eq, hρ]

end

end LandmarkExploration.LocalThermalCode
