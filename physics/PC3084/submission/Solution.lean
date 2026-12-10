import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Data.Finset.Max
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.FunProp
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic.NormNum
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.Basic.Complex.Basic
import Mathlib.Tactic.NoncommRing
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Order.Filter.AtTopBot.Field
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Analysis.SpecificLimits.Basic

/-!
# PC-3084 partial formal submission

This file consolidates the checked supporting theorems.
It does not declare or prove either complete PC003084 target.
The full Hamiltonian construction remains a written candidate.
-/

/- Module: MatrixCore.lean -/
section

/-!
# PC-3084: finite response-matrix core

This file verifies finite algebra used in Theorem B. It does NOT assume that the
physical response matrix has the properties below without proof: those properties
are explicit hypotheses, and the quantum/analytic derivation is outside this file.
-/

namespace PC3084.MatrixCore

set_option linter.unusedSectionVars false

open scoped BigOperators

variable {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ]

noncomputable def form (M : ι → ι → ℝ) (x z : ι → ℝ) : ℝ :=
  ∑ i, ∑ j, x i * M i j * z j

noncomputable def energy (J x : ι → ℝ) : ℝ := ∑ i, J i * (x i)^2

noncomputable def ind (P : Finset ι) (i : ι) : ℝ := if i ∈ P then 1 else 0

noncomputable def rectangle (M : ι → ι → ℝ) (P Q : Finset ι) : ℝ :=
  ∑ i ∈ P, ∑ j ∈ Q, M i j

noncomputable def mass (J : ι → ℝ) (P : Finset ι) : ℝ := ∑ i ∈ P, J i

noncomputable def layers (a : κ → ℝ) (P : κ → Finset ι) (i : ι) : ℝ :=
  ∑ r, a r * ind (P r) i

lemma form_sum_left (M : ι → ι → ℝ) (x : κ → ι → ℝ) (z : ι → ℝ) :
    form M (fun i => ∑ r, x r i) z = ∑ r, form M (x r) z := by
  unfold form
  simp_rw [Finset.sum_mul]
  calc
    (∑ i, ∑ j, ∑ r, x r i * M i j * z j) =
        ∑ i, ∑ r, ∑ j, x r i * M i j * z j := by
          apply Finset.sum_congr rfl
          intro i _
          exact Finset.sum_comm
    _ = _ := Finset.sum_comm

lemma form_sum_right (M : ι → ι → ℝ) (x : ι → ℝ) (z : κ → ι → ℝ) :
    form M x (fun j => ∑ r, z r j) = ∑ r, form M x (z r) := by
  unfold form
  simp_rw [Finset.mul_sum]
  calc
    (∑ i, ∑ j, ∑ r, x i * M i j * z r j) =
        ∑ i, ∑ r, ∑ j, x i * M i j * z r j := by
          apply Finset.sum_congr rfl
          intro i _
          exact Finset.sum_comm
    _ = _ := Finset.sum_comm

lemma form_scale (M : ι → ι → ℝ) (x z : ι → ℝ) (a b : ℝ) :
    form M (fun i => a * x i) (fun j => b * z j) = (a*b) * form M x z := by
  unfold form
  simp_rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

lemma form_ind (M : ι → ι → ℝ) (P Q : Finset ι) :
    form M (ind P) (ind Q) = rectangle M P Q := by
  simp [form, ind, rectangle, Finset.sum_ite_mem]

lemma form_layers (M : ι → ι → ℝ) (a : κ → ℝ) (P : κ → Finset ι) :
    form M (layers a P) (layers a P) =
      ∑ r, ∑ s, (a r * a s) * rectangle M (P r) (P s) := by
  unfold layers
  rw [form_sum_left]
  apply Finset.sum_congr rfl
  intro r _
  rw [form_sum_right]
  apply Finset.sum_congr rfl
  intro s _
  rw [form_scale, form_ind]

lemma form_diag (J x z : ι → ℝ) :
    form (fun i j => if i = j then J i else 0) x z = ∑ i, J i*x i*z i := by
  simp [form, mul_ite, ite_mul]
  apply Finset.sum_congr rfl
  intro i _
  ring

lemma rectangle_diag (J : ι → ℝ) (P Q : Finset ι) :
    rectangle (fun i j => if i = j then J i else 0) P Q = mass J (P ∩ Q) := by
  rw [← form_ind, form_diag]
  simp [mass, ind, mul_ite, Finset.sum_ite_mem, Finset.inter_comm]

lemma energy_layers (J : ι → ℝ) (a : κ → ℝ) (P : κ → Finset ι) :
    energy J (layers a P) =
      ∑ r, ∑ s, (a r * a s) * mass J (P r ∩ P s) := by
  calc
    energy J (layers a P) =
        form (fun i j => if i=j then J i else 0) (layers a P) (layers a P) := by
          rw [form_diag]
          simp only [energy, pow_two, mul_assoc]
    _ = _ := by rw [form_layers]; simp_rw [rectangle_diag]

/-- The finite layer-cake calculation: no integration or asymptotic assumption. -/
theorem layers_quadratic_bound
    (S : ι → ι → ℝ) (J : ι → ℝ) (c : ℝ)
    (a : κ → ℝ) (P : κ → Finset ι)
    (ha : ∀ r, 0 ≤ a r)
    (hrect : ∀ r s, rectangle S (P r) (P s) ≤ c * mass J (P r ∩ P s)) :
    form S (layers a P) (layers a P) ≤ c * energy J (layers a P) := by
  rw [form_layers, energy_layers]
  simp_rw [Finset.mul_sum]
  apply Finset.sum_le_sum
  intro r _
  apply Finset.sum_le_sum
  intro s _
  calc
    (a r * a s) * rectangle S (P r) (P s) ≤
        (a r*a s)*(c*mass J (P r∩P s)) :=
          mul_le_mul_of_nonneg_left (hrect r s) (mul_nonneg (ha r) (ha s))
    _ = _ := by ring

lemma mass_mono (J : ι → ℝ) (hJ : ∀ i, 0 ≤ J i)
    {P Q : Finset ι} (h : P ⊆ Q) : mass J P ≤ mass J Q := by
  unfold mass
  exact Finset.sum_le_sum_of_subset_of_nonneg h (by intro i _ _; exact hJ i)

/-- The nested-set condition is what turns the minimum of two masses into
    the mass of their intersection. -/
lemma nested_min_mass (J : ι → ℝ) (hJ : ∀ i, 0 ≤ J i) (P Q : Finset ι)
    (hnested : P ⊆ Q ∨ Q ⊆ P) :
    min (mass J P) (mass J Q) = mass J (P ∩ Q) := by
  rcases hnested with h | h
  · rw [min_eq_left (mass_mono J hJ h), Finset.inter_eq_left.mpr h]
  · rw [min_eq_right (mass_mono J hJ h), Finset.inter_eq_right.mpr h]

/-- Rectangle bounds imply the weighted quadratic estimate on every nonnegative
    linear combination of a nested family of indicators. -/
theorem rectangle_to_layers
    (S : ι → ι → ℝ) (J : ι → ℝ) (c : ℝ)
    (a : κ → ℝ) (P : κ → Finset ι)
    (hJ : ∀ i, 0 ≤ J i) (ha : ∀ r, 0 ≤ a r)
    (hchain : ∀ r s, P r ⊆ P s ∨ P s ⊆ P r)
    (hrect : ∀ U V, rectangle S U V ≤ c * min (mass J U) (mass J V)) :
    form S (layers a P) (layers a P) ≤ c * energy J (layers a P) := by
  apply layers_quadratic_bound S J c a P ha
  intro r s
  simpa only [nested_min_mass J hJ (P r) (P s) (hchain r s)] using hrect (P r) (P s)

lemma form_matrix_sub (S K : ι → ι → ℝ) (x z : ι → ℝ) :
    form (fun i j => S i j - K i j) x z = form S x z - form K x z := by
  simp only [form, mul_sub, sub_mul, Finset.sum_sub_distrib]

/-- Subtracting a positive semidefinite Gram term preserves an upper quadratic
    bound. The Gram hypothesis is exactly quantified, not an axiom declaration. -/
theorem gram_subtraction (S K : ι → ι → ℝ) (J x : ι → ℝ) (c : ℝ)
    (hS : form S x x ≤ c * energy J x)
    (hK : 0 ≤ form K x x) :
    form (fun i j => S i j-K i j) x x ≤ c * energy J x := by
  rw [form_matrix_sub]
  linarith

lemma form_nonnegative (M : ι → ι → ℝ) (x z : ι → ℝ)
    (hM : ∀ i j, 0 ≤ M i j) (hx : ∀ i, 0 ≤ x i) (hz : ∀ i, 0 ≤ z i) :
    0 ≤ form M x z := by
  apply Finset.sum_nonneg
  intro i _
  apply Finset.sum_nonneg
  intro j _
  exact mul_nonneg (mul_nonneg (hx i) (hM i j)) (hz j)

lemma abs_form_le (M : ι → ι → ℝ) (x z : ι → ℝ)
    (hM : ∀ i j, 0 ≤ M i j) :
    |form M x z| ≤ form M (fun i => |x i|) (fun i => |z i|) := by
  unfold form
  calc
    |∑ i, ∑ j, x i * M i j * z j| ≤ ∑ i, |∑ j, x i * M i j * z j| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i, ∑ j, |x i * M i j * z j| := by
      apply Finset.sum_le_sum
      intro i _
      exact Finset.abs_sum_le_sum_abs _ _
    _ = _ := by simp_rw [abs_mul, abs_of_nonneg (hM _ _)]

lemma energy_abs (J x : ι → ℝ) : energy J (fun i => |x i|) = energy J x := by
  simp [energy, sq_abs]

/-- A nonnegative response matrix dominated by a Gram-corrected swap matrix
    inherits the full signed quadratic bound. -/
theorem response_quadratic
    (M S K : ι → ι → ℝ) (J : ι → ℝ) (α c : ℝ)
    (hα : 0 ≤ α)
    (hM : ∀ i j, 0 ≤ M i j)
    (hdom : ∀ i j, M i j ≤ α * (S i j-K i j))
    (hS : ∀ x : ι → ℝ, (∀ i, 0 ≤ x i) → form S x x ≤ c * energy J x)
    (hK : ∀ x : ι → ℝ, 0 ≤ form K x x)
    (x : ι → ℝ) :
    |form M x x| ≤ (α*c) * energy J x := by
  have hdomform : form M (fun i => |x i|) (fun i => |x i|) ≤
      α * form (fun i j => S i j-K i j) (fun i => |x i|) (fun i => |x i|) := by
    unfold form
    simp_rw [Finset.mul_sum]
    apply Finset.sum_le_sum
    intro i _
    apply Finset.sum_le_sum
    intro j _
    calc
      |x i| * M i j * |x j| ≤ |x i| * (α * (S i j-K i j)) * |x j| :=
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (hdom i j) (abs_nonneg _)) (abs_nonneg _)
      _ = _ := by ring
  calc
    |form M x x| ≤ form M (fun i => |x i|) (fun i => |x i|) := abs_form_le M x x hM
    _ ≤ α * form (fun i j => S i j-K i j) (fun i => |x i|) (fun i => |x i|) := hdomform
    _ ≤ α * (c * energy J (fun i => |x i|)) :=
      mul_le_mul_of_nonneg_left (gram_subtraction S K J _ c (hS _ (fun i => abs_nonneg _)) (hK _)) hα
    _ = (α*c) * energy J x := by rw [energy_abs]; ring



lemma form_add_left (M : ι → ι → ℝ) (x y z : ι → ℝ) :
    form M (fun i => x i+y i) z = form M x z + form M y z := by
  simp [form, add_mul, Finset.sum_add_distrib]

lemma form_add_right (M : ι → ι → ℝ) (x y z : ι → ℝ) :
    form M x (fun i => y i+z i) = form M x y + form M x z := by
  simp [form, mul_add, Finset.sum_add_distrib]

lemma form_sub_left (M : ι → ι → ℝ) (x y z : ι → ℝ) :
    form M (fun i => x i-y i) z = form M x z - form M y z := by
  simp [form, sub_mul, Finset.sum_sub_distrib]

lemma form_sub_right (M : ι → ι → ℝ) (x y z : ι → ℝ) :
    form M x (fun i => y i-z i) = form M x y - form M x z := by
  simp [form, mul_sub, Finset.sum_sub_distrib]

lemma form_symm (M : ι → ι → ℝ) (hM : ∀ i j, M i j=M j i) (x z : ι → ℝ) :
    form M x z = form M z x := by
  unfold form
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro j _
  apply Finset.sum_congr rfl
  intro i _
  rw [hM i j]
  ring

lemma polarization (M : ι → ι → ℝ) (hM : ∀ i j, M i j=M j i) (x z : ι → ℝ) :
    form M (fun i => x i+z i) (fun i => x i+z i) -
      form M (fun i => x i-z i) (fun i => x i-z i) = 4*form M x z := by
  rw [form_add_left, form_add_right, form_add_right,
      form_sub_left, form_sub_right, form_sub_right, form_symm M hM z x]
  ring

lemma energy_parallelogram (J x z : ι → ℝ) :
    energy J (fun i => x i+z i) + energy J (fun i => x i-z i) =
      2*(energy J x+energy J z) := by
  unfold energy
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  ring

lemma energy_scale (J x : ι → ℝ) (r : ℝ) :
    energy J (fun i => r*x i) = r^2 * energy J x := by
  unfold energy
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  ring

lemma quadratic_to_bilinear_sum
    (M : ι → ι → ℝ) (J : ι → ℝ) (c : ℝ)
    (hM : ∀ i j, M i j=M j i)
    (hq : ∀ x, |form M x x| ≤ c*energy J x)
    (x z : ι → ℝ) :
    2*|form M x z| ≤ c*(energy J x+energy J z) := by
  have h := abs_sub (form M (fun i => x i+z i) (fun i => x i+z i))
      (form M (fun i => x i-z i) (fun i => x i-z i))
  rw [polarization M hM x z, abs_mul, abs_of_nonneg (by norm_num : (0:ℝ) ≤ 4)] at h
  have h2 := add_le_add (hq (fun i => x i+z i)) (hq (fun i => x i-z i))
  rw [← mul_add, energy_parallelogram] at h2
  nlinarith

/-- Weighted bilinear estimate, with the two positive-energy hypotheses explicit.
    Zero-energy vectors can be removed before applying this theorem, as in B. -/
theorem quadratic_to_weighted_bilinear
    (M : ι → ι → ℝ) (J : ι → ℝ) (c : ℝ)
    (hM : ∀ i j, M i j=M j i)
    (hq : ∀ x, |form M x x| ≤ c*energy J x)
    (x z : ι → ℝ) (hx : 0 < energy J x) (hz : 0 < energy J z) :
    |form M x z| ≤ c*Real.sqrt (energy J x)*Real.sqrt (energy J z) := by
  have h := quadratic_to_bilinear_sum M J c hM hq
    (fun i => Real.sqrt (energy J z)*x i)
    (fun i => Real.sqrt (energy J x)*z i)
  rw [form_scale, energy_scale, energy_scale,
    Real.sq_sqrt (le_of_lt hz), Real.sq_sqrt (le_of_lt hx)] at h
  rw [abs_mul, abs_of_pos (mul_pos (Real.sqrt_pos.2 hz) (Real.sqrt_pos.2 hx))] at h
  have sx : (Real.sqrt (energy J x))^2 = energy J x := Real.sq_sqrt (le_of_lt hx)
  have sz : (Real.sqrt (energy J z))^2 = energy J z := Real.sq_sqrt (le_of_lt hz)
  have hpos : 0 < Real.sqrt (energy J z)*Real.sqrt (energy J x) :=
    mul_pos (Real.sqrt_pos.2 hz) (Real.sqrt_pos.2 hx)
  have hscaled : (Real.sqrt (energy J z)*Real.sqrt (energy J x))*|form M x z| ≤
      (Real.sqrt (energy J z)*Real.sqrt (energy J x)) *
        (c*Real.sqrt (energy J x)*Real.sqrt (energy J z)) := by
    have hp : (Real.sqrt (energy J z)*Real.sqrt (energy J x)) *
        (c*Real.sqrt (energy J x)*Real.sqrt (energy J z)) =
          c*(energy J z*energy J x) := by
      calc
        _ = c * (Real.sqrt (energy J z))^2 * (Real.sqrt (energy J x))^2 := by ring
        _ = _ := by rw [sx, sz]; ring
    rw [hp]
    nlinarith only [h]
  exact (mul_le_mul_iff_right₀ hpos).mp hscaled



noncomputable def positiveSupport (x : ι → ℝ) : Finset ι :=
  Finset.univ.filter (fun i => 0 < x i)

/-- Every nonnegative finite vector really has a finite nested indicator
    decomposition. This discharges the representation premise of layer-cake. -/
theorem exists_nested_layers (x : ι → ℝ) (hx : ∀ i, 0 ≤ x i) :
    ∃ (n : ℕ) (a : Fin n → ℝ) (P : Fin n → Finset ι),
      (∀ r, 0 ≤ a r) ∧
      (∀ r s, P r ⊆ P s ∨ P s ⊆ P r) ∧
      (∀ r, P r ⊆ positiveSupport x) ∧
      x = layers a P := by
  have aux : ∀ m : ℕ, ∀ (v : ι → ℝ), (∀ i, 0 ≤ v i) →
      (positiveSupport v).card ≤ m →
      ∃ (n : ℕ) (a : Fin n → ℝ) (P : Fin n → Finset ι),
        (∀ r, 0 ≤ a r) ∧
        (∀ r s, P r ⊆ P s ∨ P s ⊆ P r) ∧
        (∀ r, P r ⊆ positiveSupport v) ∧
        v = layers a P := by
    intro m
    induction m using Nat.strong_induction_on with
    | h m ih =>
      intro v hv hcard
      classical
      let U := positiveSupport v
      by_cases hU : U.Nonempty
      · obtain ⟨p, hp, hpmin⟩ := Finset.exists_min_image U v hU
        have ha : 0 < v p := (Finset.mem_filter.mp hp).2
        let w : ι → ℝ := fun i => if i ∈ U then v i-v p else 0
        have hw : ∀ i, 0 ≤ w i := by
          intro i
          by_cases hi : i ∈ U
          · simp only [w, ite_eq_left hi]
            exact sub_nonneg.mpr (hpmin i hi)
          · simp [w, hi]
        have hsub : positiveSupport w ⊆ U := by
          intro i hi
          have hwi : 0 < w i := (Finset.mem_filter.mp hi).2
          by_contra hn
          simp [w, hn] at hwi
        have hpnot : p ∉ positiveSupport w := by
          simp [positiveSupport, w, hp]
        have hproper : positiveSupport w ⊂ U := by
          refine Finset.ssubset_iff_subset_ne.mpr ⟨hsub, ?_⟩
          intro heq
          apply hpnot
          rw [heq]
          exact hp
        have hc : (positiveSupport w).card < m :=
          lt_of_lt_of_le (Finset.card_lt_card hproper) hcard
        obtain ⟨n, a, P, han, hchain, hsupport, hrep⟩ :=
          ih (positiveSupport w).card hc w hw le_rfl
        refine ⟨n+1, Fin.cons (v p) a, Fin.cons U P, ?_, ?_, ?_, ?_⟩
        · intro r
          refine Fin.cases ?_ (fun r => ?_) r
          · simpa using le_of_lt ha
          · simpa using han r
        · intro r s
          refine Fin.cases ?_ (fun r => ?_) r
          · refine Fin.cases ?_ (fun s => ?_) s
            · exact Or.inl (by simp)
            · exact Or.inr (by simpa using (hsupport s).trans hsub)
          · refine Fin.cases ?_ (fun s => ?_) s
            · exact Or.inl (by simpa using (hsupport r).trans hsub)
            · simpa using hchain r s
        · intro r
          refine Fin.cases ?_ (fun r => ?_) r
          · exact Finset.Subset.refl _
          · exact (hsupport r).trans hsub
        · funext i
          simp only [layers, Fin.sum_univ_succ, Fin.cons_zero, Fin.cons_succ]
          change v i = v p * ind U i + layers a P i
          rw [← hrep]
          by_cases hi : i ∈ U
          · simp only [ind, ite_eq_left hi, mul_one, w]
            ring
          · have hvi : v i = 0 := by
              have hni : ¬ 0 < v i := by
                simpa only [U, positiveSupport, Finset.mem_filter, Finset.mem_univ, true_and] using hi
              exact le_antisymm (le_of_not_gt hni) (hv i)
            simp [ind, w, hi, hvi]
      · refine ⟨0, Fin.elim0, Fin.elim0, ?_, ?_, ?_, ?_⟩
        · exact fun r => Fin.elim0 r
        · exact fun r => Fin.elim0 r
        · exact fun r => Fin.elim0 r
        · funext i
          have hni : ¬ 0 < v i := by
            intro hpos
            apply hU
            exact ⟨i, by simp [U, positiveSupport, hpos]⟩
          have hvi : v i = 0 := le_antisymm (le_of_not_gt hni) (hv i)
          simp [layers, hvi]
  exact aux (positiveSupport x).card x hx le_rfl

/-- Complete finite rectangle-to-quadratic implication, for every nonnegative
    vector; the layer representation is proved, rather than hypothesized. -/
theorem rectangle_to_quadratic
    (S : ι → ι → ℝ) (J : ι → ℝ) (c : ℝ)
    (hJ : ∀ i, 0 ≤ J i)
    (hrect : ∀ U V, rectangle S U V ≤ c * min (mass J U) (mass J V))
    (x : ι → ℝ) (hx : ∀ i, 0 ≤ x i) :
    form S x x ≤ c * energy J x := by
  obtain ⟨n, a, P, ha, hchain, _, rfl⟩ := exists_nested_layers x hx
  exact rectangle_to_layers S J c a P hJ ha hchain hrect



lemma energy_nonnegative (J x : ι → ℝ) (hJ : ∀ i, 0 ≤ J i) :
    0 ≤ energy J x := by
  apply Finset.sum_nonneg
  intro i _
  exact mul_nonneg (hJ i) (sq_nonneg _)

lemma form_scale_left (M : ι → ι → ℝ) (x z : ι → ℝ) (r : ℝ) :
    form M (fun i => r*x i) z = r*form M x z := by
  simpa using form_scale M x z r 1

/-- The zero-energy edge case follows from scaling, without division by zero. -/
lemma zero_energy_form
    (M : ι → ι → ℝ) (J : ι → ℝ) (c : ℝ)
    (hM : ∀ i j, M i j=M j i)
    (hq : ∀ x, |form M x x| ≤ c*energy J x)
    (x z : ι → ℝ) (hx : energy J x = 0) : form M x z = 0 := by
  by_contra hb
  have hbpos : 0 < |form M x z| := abs_pos.mpr hb
  have hc : 0 ≤ c*energy J z := (abs_nonneg _).trans (hq z)
  let r := (c*energy J z+1)/|form M x z|
  have hr : 0 < r := div_pos (by linarith) hbpos
  have h := quadratic_to_bilinear_sum M J c hM hq (fun i => r*x i) z
  rw [form_scale_left, energy_scale, hx, mul_zero, zero_add,
    abs_mul, abs_of_pos hr] at h
  have heq : r*|form M x z| = c*energy J z+1 :=
    div_mul_cancel₀ _ (ne_of_gt hbpos)
  rw [heq] at h
  linarith

/-- The complete weighted bilinear bound, including zero weights and energies. -/
theorem quadratic_to_weighted_bilinear_all
    (M : ι → ι → ℝ) (J : ι → ℝ) (c : ℝ)
    (hJ : ∀ i, 0 ≤ J i)
    (hM : ∀ i j, M i j=M j i)
    (hq : ∀ x, |form M x x| ≤ c*energy J x)
    (x z : ι → ℝ) :
    |form M x z| ≤ c*Real.sqrt (energy J x)*Real.sqrt (energy J z) := by
  by_cases hx : energy J x = 0
  · rw [zero_energy_form M J c hM hq x z hx, hx]
    simp
  by_cases hz : energy J z = 0
  · rw [form_symm M hM x z, zero_energy_form M J c hM hq z x hz, hz]
    simp
  exact quadratic_to_weighted_bilinear M J c hM hq x z
    (lt_of_le_of_ne (energy_nonnegative J x hJ) (Ne.symm hx))
    (lt_of_le_of_ne (energy_nonnegative J z hJ) (Ne.symm hz))

/-- Main verified finite response-matrix theorem.

The physical theorem supplies `hrect` by locality/Bernstein and supplies `hdom`
from the analytic sum rule. Those are explicit interface hypotheses here. The
finite-dimensional implication from them to the weighted bilinear norm estimate
is fully proved, including the layer-cake representation and zero-energy cases.
-/
theorem deterministic_response_bilinear
    (M S K : ι → ι → ℝ) (J : ι → ℝ) (α c : ℝ)
    (hJ : ∀ i, 0 ≤ J i) (hα : 0 ≤ α)
    (hMnonneg : ∀ i j, 0 ≤ M i j)
    (hMsymm : ∀ i j, M i j=M j i)
    (hdom : ∀ i j, M i j ≤ α * (S i j-K i j))
    (hrect : ∀ U V, rectangle S U V ≤ c * min (mass J U) (mass J V))
    (hK : ∀ x : ι → ℝ, 0 ≤ form K x x)
    (x z : ι → ℝ) :
    |form M x z| ≤ (α*c)*Real.sqrt (energy J x)*Real.sqrt (energy J z) := by
  apply quadratic_to_weighted_bilinear_all M J (α*c) hJ hMsymm
  intro v
  exact response_quadratic M S K J α c hα hMnonneg hdom
    (rectangle_to_quadratic S J c hJ hrect) hK v

/-- Total-response consequence of the same hypotheses. -/
theorem deterministic_response_sum
    (M S K : ι → ι → ℝ) (J : ι → ℝ) (α c : ℝ)
    (hJ : ∀ i, 0 ≤ J i) (hα : 0 ≤ α)
    (hMnonneg : ∀ i j, 0 ≤ M i j)
    (hdom : ∀ i j, M i j ≤ α * (S i j-K i j))
    (hrect : ∀ U V, rectangle S U V ≤ c * min (mass J U) (mass J V))
    (hK : ∀ x : ι → ℝ, 0 ≤ form K x x) :
    (∑ i, ∑ j, M i j) ≤ (α*c)*(∑ i, J i) := by
  have h := response_quadratic M S K J α c hα hMnonneg hdom
    (rectangle_to_quadratic S J c hJ hrect) hK (fun _ => 1)
  have h' := (le_abs_self _).trans h
  simpa [form, energy] using h'



/-- The manuscript's exact constant, as a corollary of the finite matrix theorem.
    The analytic and locality premises remain explicit. -/
theorem thermal_constant_response_bilinear
    (M S K : ι → ι → ℝ) (J : ι → ℝ) (β : ℝ) (k : ℕ)
    (hJ : ∀ i, 0 ≤ J i)
    (hMnonneg : ∀ i j, 0 ≤ M i j)
    (hMsymm : ∀ i j, M i j=M j i)
    (hdom : ∀ i j, M i j ≤ (β^2/(2*Real.pi)) * (S i j-K i j))
    (hrect : ∀ U V, rectangle S U V ≤ (2*(k:ℝ)) * min (mass J U) (mass J V))
    (hK : ∀ x : ι → ℝ, 0 ≤ form K x x)
    (x z : ι → ℝ) :
    |form M x z| ≤ ((k:ℝ)*β^2/Real.pi)*Real.sqrt (energy J x)*Real.sqrt (energy J z) := by
  have h := deterministic_response_bilinear M S K J (β^2/(2*Real.pi)) (2*(k:ℝ))
    hJ (by positivity) hMnonneg hMsymm hdom hrect hK x z
  have hc : (β^2/(2*Real.pi))*(2*(k:ℝ)) = (k:ℝ)*β^2/Real.pi := by
    field_simp [Real.pi_ne_zero]
  simpa only [hc] using h

#print axioms exists_nested_layers
#print axioms rectangle_to_quadratic
#print axioms deterministic_response_bilinear
#print axioms thermal_constant_response_bilinear

end PC3084.MatrixCore
end

/- Module: SpectralGram.lean -/
section

/-! Finite energy-basis positivity of the covariance term in the PC-3084 sum rule.
This proves positivity for explicit complex feature arrays. It does not assert
the unformalized equality between these arrays and a physical sum-rule integral. -/

namespace PC3084.SpectralGram

set_option linter.unusedSectionVars false

open scoped BigOperators

variable {ι κ : Type*} [Fintype ι] [Fintype κ]

noncomputable def realGram (w : κ → ℝ) (v : ι → κ → ℝ) (i j : ι) : ℝ :=
  ∑ r, w r * v i r * v j r

noncomputable def complexGram (w : κ → ℝ) (v : ι → κ → ℂ) (i j : ι) : ℝ :=
  ∑ r, w r * (star (v i r) * v j r).re

lemma realGram_identity (w : κ → ℝ) (v : ι → κ → ℝ) (x : ι → ℝ) :
    (∑ i, ∑ j, x i * realGram w v i j * x j) =
      ∑ r, w r * (∑ i, x i*v i r)^2 := by
  unfold realGram
  simp_rw [Finset.mul_sum, Finset.sum_mul]
  calc
    (∑ i, ∑ j, ∑ r, x i * (w r * v i r * v j r) * x j) =
        ∑ r, ∑ i, ∑ j, x i * (w r * v i r * v j r) * x j := by
      calc
        _ = ∑ i, ∑ r, ∑ j, x i * (w r * v i r * v j r) * x j := by
          apply Finset.sum_congr rfl
          intro i _
          exact Finset.sum_comm
        _ = _ := Finset.sum_comm
    _ = _ := by
      apply Finset.sum_congr rfl
      intro r _
      rw [pow_two]
      simp_rw [Finset.sum_mul, Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i _
      apply Finset.sum_congr rfl
      intro j _
      ring

lemma complexGram_eq_realGrams (w : κ → ℝ) (v : ι → κ → ℂ) (i j : ι) :
    complexGram w v i j = realGram w (fun i r => (v i r).re) i j +
      realGram w (fun i r => (v i r).im) i j := by
  unfold complexGram realGram
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro r _
  simp [Complex.mul_re]
  ring

/-- Exact sum-of-squares representation of the signed covariance quadratic form. -/
theorem complexGram_identity (w : κ → ℝ) (v : ι → κ → ℂ) (x : ι → ℝ) :
    (∑ i, ∑ j, x i * complexGram w v i j * x j) =
      ∑ r, w r * ((∑ i, x i*(v i r).re)^2 + (∑ i, x i*(v i r).im)^2) := by
  simp_rw [complexGram_eq_realGrams, mul_add, add_mul, Finset.sum_add_distrib]
  rw [realGram_identity, realGram_identity]

/-- Nonnegative spectral weights imply PSD, without requiring the Gram entries
    themselves to be nonnegative. -/
theorem complexGram_nonnegative (w : κ → ℝ) (v : ι → κ → ℂ)
    (hw : ∀ r, 0 ≤ w r) (x : ι → ℝ) :
    0 ≤ ∑ i, ∑ j, x i * complexGram w v i j * x j := by
  rw [complexGram_identity]
  apply Finset.sum_nonneg
  intro r _
  exact mul_nonneg (hw r) (add_nonneg (sq_nonneg _) (sq_nonneg _))

lemma thermal_weight_nonnegative (h ω : ℝ) (hh : 0 ≤ h) :
    0 ≤ ω * Real.tanh (h*ω) := by
  rw [Real.tanh_eq_sinh_div_cosh]
  by_cases hω : 0 ≤ ω
  · exact mul_nonneg hω (div_nonneg (Real.sinh_nonneg_iff.mpr (mul_nonneg hh hω))
      (Real.cosh_pos _).le)
  · have hω' : ω ≤ 0 := le_of_not_ge hω
    exact mul_nonneg_of_nonpos_of_nonpos hω'
      (div_nonpos_of_nonpos_of_nonneg
        (Real.sinh_nonpos_iff.mpr (mul_nonpos_of_nonneg_of_nonpos hh hω'))
        (Real.cosh_pos _).le)

/-- PSD for exactly the thermal energy-gap weights used in Theorem A. -/
theorem thermal_spectralGram_nonnegative
    (ω : κ → ℝ) (v : ι → κ → ℂ) (h : ℝ) (hh : 0 ≤ h) (x : ι → ℝ) :
    0 ≤ ∑ i, ∑ j, x i * complexGram (fun r => ω r*Real.tanh (h*ω r)) v i j * x j := by
  apply complexGram_nonnegative
  intro r
  exact thermal_weight_nonnegative h (ω r) hh

#print axioms complexGram_identity
#print axioms thermal_spectralGram_nonnegative

end PC3084.SpectralGram
end

/- Module: GrowthWindow.lean -/
section

/-!
# PC-3084: exponential windows under a thermal integral budget

This file proves the analytic consequences of an explicit weighted-integral
budget. Deriving that budget from a quantum Hamiltonian is a separate theorem;
it is not claimed or hidden as a custom axiom here.
-/

open Filter MeasureTheory Set
open scoped Topology

namespace PC3084.GrowthWindow

noncomputable section

def thermalWeight (Λ u : ℝ) : ℝ := (Real.cosh (Λ * u))⁻¹

lemma thermalWeight_pos (Λ u : ℝ) : 0 < thermalWeight Λ u := by
  exact inv_pos.mpr (Real.cosh_pos _)

lemma thermalWeight_continuous (Λ : ℝ) : Continuous (thermalWeight Λ) := by
  unfold thermalWeight
  exact (Real.continuous_cosh.comp (continuous_const.mul continuous_id)).inv₀
    (fun u => ne_of_gt (Real.cosh_pos (Λ*u)))

/-- On nonnegative times, the thermal kernel dominates its exponential tail. -/
theorem thermalWeight_lower (Λ u : ℝ) (hΛ : 0 ≤ Λ) (hu : 0 ≤ u) :
    Real.exp (-Λ*u) ≤ thermalWeight Λ u := by
  have hx : 0 ≤ Λ*u := mul_nonneg hΛ hu
  have hex : Real.exp (-(Λ*u)) ≤ Real.exp (Λ*u) :=
    Real.exp_le_exp.mpr (by linarith)
  have hcosh : Real.cosh (Λ*u) ≤ Real.exp (Λ*u) := by
    rw [Real.cosh_eq]
    linarith
  have hi := one_div_le_one_div_of_le (Real.cosh_pos (Λ*u)) hcosh
  simpa [thermalWeight, Real.exp_neg, one_div, neg_mul] using hi

lemma exp_integrable (r s t : ℝ) :
    IntervalIntegrable (fun u : ℝ => Real.exp (r*u)) volume s t := by
  apply Continuous.intervalIntegrable
  fun_prop

/-- A nondecaying transformed exponential consumes at least the window length. -/
theorem length_le_exponential_integral (Λ rate s t : ℝ)
    (hs : 0 ≤ s) (hst : s ≤ t) (hrate : Λ ≤ rate) :
    t-s ≤ ∫ u in s..t, Real.exp ((rate-Λ)*u) := by
  have hmono := intervalIntegral.integral_mono_on hst
    (intervalIntegrable_const : IntervalIntegrable (fun _ : ℝ => (1:ℝ)) volume s t)
    (exp_integrable (rate-Λ) s t) (fun u hu => by
      apply Real.one_le_exp_iff.mpr
      exact mul_nonneg (sub_nonneg.mpr hrate) (hs.trans hu.1))
  simpa only [intervalIntegral.integral_const, smul_eq_mul, mul_one] using hmono

/-- Finite-window version: once the window exceeds its integral budget, the
    fitted rate is strictly below the thermal rate. -/
theorem rate_lt_of_long_window (Λ rate s t B : ℝ)
    (hs : 0 ≤ s) (hst : s ≤ t) (hlong : B < t-s)
    (hbudget : (∫ u in s..t, Real.exp ((rate-Λ)*u)) ≤ B) :
    rate < Λ := by
  by_contra h
  have hl := length_le_exponential_integral Λ rate s t hs hst (le_of_not_gt h)
  linarith

/-- The strict fixed-rate conclusion, including exclusion of exact saturation. -/
theorem fixed_rate_lt_of_diverging_windows
    (Λ rate B : ℝ) (left right : ℕ → ℝ)
    (hwindow : ∀ᶠ n in atTop, 0 ≤ left n ∧ left n ≤ right n)
    (hlength : Tendsto (fun n => right n-left n) atTop atTop)
    (hbudget : ∀ᶠ n in atTop,
      (∫ u in (left n)..(right n), Real.exp ((rate-Λ)*u)) ≤ B) :
    rate < Λ := by
  have hlong : ∀ᶠ n in atTop, B < right n-left n :=
    hlength.eventually (eventually_gt_atTop B)
  obtain ⟨n, hnwin, hnlong, hnbudget⟩ :=
    (hwindow.and (hlong.and hbudget)).exists
  exact rate_lt_of_long_window Λ rate (left n) (right n) B
    hnwin.1 hnwin.2 hnlong hnbudget

/-- The finite-size rate deficit follows from the minimum integrand at the
    terminal time. There is no claim of an N-independent positive rate gap. -/
theorem finite_window_deficit (Λ rate s t B : ℝ)
    (hs : 0 ≤ s) (hst : s < t) (hB : 0 < B) (hlong : B < t-s)
    (hbudget : (∫ u in s..t, Real.exp ((rate-Λ)*u)) ≤ B) :
    Real.log ((t-s)/B) / t ≤ Λ-rate := by
  have hrate := rate_lt_of_long_window Λ rate s t B hs hst.le hlong hbudget
  have hneg : rate-Λ ≤ 0 := by linarith
  have hmono := intervalIntegral.integral_mono_on hst.le
    (intervalIntegrable_const : IntervalIntegrable
      (fun _ : ℝ => Real.exp ((rate-Λ)*t)) volume s t)
    (exp_integrable (rate-Λ) s t) (fun u hu =>
      Real.exp_le_exp.mpr (mul_le_mul_of_nonpos_left hu.2 hneg))
  have hlow : (t-s)*Real.exp ((rate-Λ)*t) ≤ B := by
    have hh : (t-s)*Real.exp ((rate-Λ)*t) ≤
        ∫ u in s..t, Real.exp ((rate-Λ)*u) := by
      simpa only [intervalIntegral.integral_const, smul_eq_mul] using hmono
    exact hh.trans hbudget
  have hlen : 0 < t-s := sub_pos.mpr hst
  have hlog := Real.log_le_log (mul_pos hlen (Real.exp_pos _)) hlow
  rw [Real.log_mul (ne_of_gt hlen) (ne_of_gt (Real.exp_pos _)), Real.log_exp] at hlog
  apply (div_le_iff₀ (lt_of_le_of_lt hs hst)).mpr
  rw [Real.log_div (ne_of_gt hlen) (ne_of_gt hB)]
  nlinarith

/-- A relative fit with error at most one half supplies the required lower
    envelope. This is the only part of the uniform fit used in the theorem. -/
theorem relative_fit_lower (C a rate t : ℝ) (_ha : 0 ≤ a)
    (hfit : |C-a*Real.exp (rate*t)| ≤ (1/2:ℝ)*(a*Real.exp (rate*t))) :
    (a/2)*Real.exp (rate*t) ≤ C := by
  have h := (abs_le.mp hfit).1
  nlinarith

/-- The integral budget is connected to the observable itself, including the
    thermal kernel and inverse-size normalization, rather than assumed for the
    transformed exponential. -/
theorem observable_to_exponential_budget
    (C : ℝ → ℝ) (Λ rate s t a K N : ℝ)
    (hC : Continuous C) (hΛ : 0 ≤ Λ) (hs : 0 ≤ s) (hst : s ≤ t)
    (ha : 0 < a) (hN : 0 < N)
    (hlower : ∀ u ∈ Icc s t, (a/N)*Real.exp (rate*u) ≤ C u)
    (hbudget : (∫ u in s..t, thermalWeight Λ u * C u) ≤ K/N) :
    (∫ u in s..t, Real.exp ((rate-Λ)*u)) ≤ K/a := by
  have han : 0 < a/N := div_pos ha hN
  have hmono := intervalIntegral.integral_mono_on hst
    ((exp_integrable (rate-Λ) s t).const_mul (a/N))
    (((thermalWeight_continuous Λ).mul hC).intervalIntegrable s t)
    (fun u hu => by
      have hu0 : 0 ≤ u := hs.trans hu.1
      calc
        (a/N)*Real.exp ((rate-Λ)*u) =
            Real.exp (-Λ*u)*((a/N)*Real.exp (rate*u)) := by
              rw [← mul_assoc, mul_comm (Real.exp (-Λ*u)) (a/N), mul_assoc,
                ← Real.exp_add]
              congr 2
              ring
        _ ≤ thermalWeight Λ u * ((a/N)*Real.exp (rate*u)) :=
          mul_le_mul_of_nonneg_right (thermalWeight_lower Λ u hΛ hu0)
            (mul_nonneg han.le (Real.exp_nonneg _))
        _ ≤ thermalWeight Λ u*C u :=
          mul_le_mul_of_nonneg_left (hlower u hu) (thermalWeight_pos Λ u).le)
  rw [intervalIntegral.integral_const_mul] at hmono
  have hfinal : (a/N)*(∫ u in s..t, Real.exp ((rate-Λ)*u)) ≤ K/N :=
    hmono.trans hbudget
  apply (le_div_iff₀ ha).mpr
  have hscaled := (div_le_div_iff_of_pos_right hN).mp (show
      a*(∫ u in s..t, Real.exp ((rate-Λ)*u))/N ≤ K/N by
        simpa [div_mul_eq_mul_div] using hfinal)
  simpa [mul_comm] using hscaled

/-- Full scalar growth consequence of the explicit thermal budget. The
    half-prefactor accounts for eventual uniform relative error at most 1/2. -/
theorem collective_rate_strict
    (C : ℕ → ℝ → ℝ) (Λ rate a K : ℝ) (left right : ℕ → ℝ)
    (hC : ∀ n, Continuous (C n)) (hΛ : 0 ≤ Λ) (ha : 0 < a)
    (hwindow : ∀ᶠ n in atTop, 0 ≤ left n ∧ left n ≤ right n)
    (hlength : Tendsto (fun n => right n-left n) atTop atTop)
    (hlower : ∀ᶠ n in atTop, ∀ u ∈ Icc (left n) (right n),
      (a/((n:ℝ)+2))*Real.exp (rate*u) ≤ C n u)
    (hbudget : ∀ᶠ n in atTop,
      (∫ u in (left n)..(right n), thermalWeight Λ u * C n u) ≤ K/((n:ℝ)+2)) :
    rate < Λ := by
  apply fixed_rate_lt_of_diverging_windows Λ rate (K/a) left right hwindow hlength
  filter_upwards [hwindow, hlower, hbudget] with n hn hlow hbud
  exact observable_to_exponential_budget (C n) Λ rate (left n) (right n) a K
    ((n:ℝ)+2) (hC n) hΛ hn.1 hn.2 ha (by positivity) hlow hbud

/-- Restricting a nonnegative integrable response to any positive-orientation
    time interval cannot increase its total integral. -/
theorem interval_budget_of_global (C : ℝ → ℝ) (Λ s t B : ℝ)
    (hC : ∀ u, 0 ≤ C u) (hst : s ≤ t)
    (hint : Integrable (fun u => thermalWeight Λ u * C u))
    (hglobal : (∫ u : ℝ, thermalWeight Λ u * C u) ≤ B) :
    (∫ u in s..t, thermalWeight Λ u * C u) ≤ B := by
  rw [intervalIntegral.integral_of_le hst]
  apply le_trans (MeasureTheory.setIntegral_le_integral hint ?_) hglobal
  exact Filter.Eventually.of_forall (fun u =>
    mul_nonneg (thermalWeight_pos Λ u).le (hC u))

/-- A uniform inverse-size exponential fit and a global thermal integral budget
    imply the strict collective rate bound. The hypotheses here are ordinary
    real analysis; no Hamiltonian theorem is assumed as an axiom declaration. -/
theorem collective_rate_of_uniform_relative_fit
    (C : ℕ → ℝ → ℝ) (Λ rate a K : ℝ) (pref left right : ℕ → ℝ)
    (hC : ∀ n, Continuous (C n)) (hnonneg : ∀ n u, 0 ≤ C n u)
    (hΛ : 0 ≤ Λ) (ha : 0 < a)
    (hwindow : ∀ᶠ n in atTop, 0 ≤ left n ∧ left n ≤ right n)
    (hlength : Tendsto (fun n => right n-left n) atTop atTop)
    (hscale : ∀ᶠ n : ℕ in atTop, a/((n:ℝ)+2) ≤ pref n)
    (hfit : ∀ ε > 0, ∀ᶠ n in atTop, ∀ u ∈ Icc (left n) (right n),
      |C n u-pref n*Real.exp (rate*u)| ≤ ε*(pref n*Real.exp (rate*u)))
    (hint : ∀ n, Integrable (fun u => thermalWeight Λ u*C n u))
    (hglobal : ∀ᶠ n in atTop,
      (∫ u : ℝ, thermalWeight Λ u*C n u) ≤ K/((n:ℝ)+2)) :
    rate < Λ := by
  apply collective_rate_strict C Λ rate (a/2) K left right hC hΛ
    (by positivity) hwindow hlength
  · filter_upwards [hscale, hfit (1/2) (by norm_num)] with n hpn hfn
    intro u hu
    have hN : 0 < (n:ℝ)+2 := by positivity
    have hp : 0 ≤ pref n := (div_pos ha hN).le.trans hpn
    calc
      ((a/2)/((n:ℝ)+2))*Real.exp (rate*u) =
          ((a/((n:ℝ)+2))/2)*Real.exp (rate*u) := by ring
      _ ≤ (pref n/2)*Real.exp (rate*u) :=
        mul_le_mul_of_nonneg_right
          (div_le_div_of_nonneg_right hpn (by norm_num)) (Real.exp_nonneg _)
      _ ≤ C n u := relative_fit_lower (C n u) (pref n) rate u hp (hfn u hu)
  · filter_upwards [hwindow, hglobal] with n hn hgn
    exact interval_budget_of_global (C n) Λ (left n) (right n)
      (K/((n:ℝ)+2)) (hnonneg n) hn.2 (hint n) hgn

#print axioms thermalWeight_lower
#print axioms fixed_rate_lt_of_diverging_windows
#print axioms finite_window_deficit
#print axioms observable_to_exponential_budget
#print axioms collective_rate_strict
#print axioms interval_budget_of_global
#print axioms collective_rate_of_uniform_relative_fit

end
end PC3084.GrowthWindow
end

/- Module: TransferWindow.lean -/
section

/-!
# Scalar transfer-window estimates

This file proves scalar analytic facts used by the engineered-transfer construction.
It does not assert that a matrix Hamiltonian realizes this profile, and does not prove
either target in the official PC-003084 challenge.
-/

open Set Filter
open scoped Topology

namespace PC3084.TransferWindow

noncomputable section

def logSin (x : ℝ) : ℝ := Real.log (Real.sin x)

def cot (x : ℝ) : ℝ := Real.cos x / Real.sin x

def angleInterval : Set ℝ := Icc (Real.pi / 6) (Real.pi / 3)

lemma sin_lower {x : ℝ} (hx : x ∈ angleInterval) : 1 / 2 ≤ Real.sin x := by
  have hp := Real.pi_pos
  have h := Real.sin_le_sin_of_le_of_le_pi_div_two
    (x := Real.pi / 6) (y := x) (by linarith)
    (by rcases hx with ⟨hl, hr⟩; linarith) hx.1
  simpa only [Real.sin_pi_div_six] using h

lemma sin_ne_zero {x : ℝ} (hx : x ∈ angleInterval) : Real.sin x ≠ 0 := by
  have := sin_lower hx
  linarith

lemma hasDerivAt_logSin {x : ℝ} (hx : Real.sin x ≠ 0) :
    HasDerivAt logSin (cot x) x := by
  change HasDerivAt (fun z ↦ Real.log (Real.sin z)) (Real.cos x / Real.sin x) x
  exact (Real.hasDerivAt_sin x).log hx

lemma hasDerivAt_cot {x : ℝ} (hx : Real.sin x ≠ 0) :
    HasDerivAt cot (-1 / Real.sin x ^ 2) x := by
  change HasDerivAt (fun z ↦ Real.cos z / Real.sin z) (-1 / Real.sin x ^ 2) x
  have hnum : -Real.sin x * Real.sin x - Real.cos x * Real.cos x = -1 := by
    nlinarith [Real.sin_sq_add_cos_sq x]
  simpa only [hnum] using (Real.hasDerivAt_cos x).fun_div (Real.hasDerivAt_sin x) hx

lemma cot_derivative_norm {x : ℝ} (hx : x ∈ angleInterval) :
    ‖(-1 : ℝ) / Real.sin x ^ 2‖ ≤ 4 := by
  have h := sin_lower hx
  have hp : 0 < Real.sin x ^ 2 := sq_pos_of_pos (by linarith)
  rw [Real.norm_eq_abs, abs_div, abs_neg, abs_one, abs_of_pos hp]
  apply (div_le_iff₀ hp).2
  nlinarith

lemma cot_lipschitz {x y : ℝ} (hx : x ∈ angleInterval) (hy : y ∈ angleInterval) :
    |cot y - cot x| ≤ 4 * |y - x| := by
  simpa only [Real.norm_eq_abs] using
    (convex_Icc (Real.pi / 6) (Real.pi / 3)).norm_image_sub_le_of_norm_hasDerivWithin_le
      (fun z hz ↦ (hasDerivAt_cot (sin_ne_zero hz)).hasDerivWithinAt)
      (fun z hz ↦ cot_derivative_norm hz) hx hy

lemma center_mem : Real.pi / 4 ∈ angleInterval := by
  constructor <;> linarith [Real.pi_pos]

lemma cot_center : cot (Real.pi / 4) = 1 := by
  unfold cot
  rw [Real.cos_pi_div_four, Real.sin_pi_div_four]
  apply div_self
  positivity

/-- A finite quantitative estimate for the logarithmic transfer profile. -/
theorem logSin_tangent_bound {x : ℝ} (hx : x ∈ angleInterval) :
    |logSin x - logSin (Real.pi / 4) - (x - Real.pi / 4)| ≤
      4 * (x - Real.pi / 4) ^ 2 := by
  let f : ℝ → ℝ := fun z ↦ logSin z - logSin (Real.pi / 4) - (z - Real.pi / 4)
  have hsub : uIcc (Real.pi / 4) x ⊆ angleInterval :=
    uIcc_subset_Icc center_mem hx
  have hd : ∀ z ∈ uIcc (Real.pi / 4) x,
      HasDerivWithinAt f (cot z - 1) (uIcc (Real.pi / 4) x) z := by
    intro z hz
    exact (((hasDerivAt_logSin (sin_ne_zero (hsub hz))).sub_const _).sub
      ((hasDerivAt_id z).sub_const _)).hasDerivWithinAt
  have hb : ∀ z ∈ uIcc (Real.pi / 4) x,
      ‖cot z - 1‖ ≤ 4 * |x - Real.pi / 4| := by
    intro z hz
    rw [Real.norm_eq_abs, ← cot_center]
    exact (cot_lipschitz center_mem (hsub hz)).trans
      (mul_le_mul_of_nonneg_left (abs_sub_left_of_mem_uIcc hz) (by norm_num))
  have hmv := (convex_uIcc (Real.pi / 4) x).norm_image_sub_le_of_norm_hasDerivWithin_le
    hd hb left_mem_uIcc right_mem_uIcc
  simpa [f, Real.norm_eq_abs, mul_assoc, ← sq, sq_abs] using hmv

/-- Rescaling the transfer angle produces a logarithmic error bounded by
`8*g^2*u^2/n`, the estimate needed for any width `o(sqrt n)`. -/
theorem scaled_log_profile_bound {n g u : ℝ} (hn : 0 < n)
    (ha : Real.pi / 4 + g * u / n ∈ angleInterval) :
    |2 * n * (logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4)) - 2 * g * u| ≤
      8 * g ^ 2 * u ^ 2 / n := by
  have h := logSin_tangent_bound ha
  have hn0 : n ≠ 0 := ne_of_gt hn
  have heq :
      2 * n * (logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4)) - 2 * g * u =
      (2 * n) * (logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4) -
        (Real.pi / 4 + g * u / n - Real.pi / 4)) := by
    field_simp
    ring
  rw [heq, abs_mul, abs_of_pos (by positivity : 0 < 2 * n)]
  calc
    2 * n * |logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4) -
      (Real.pi / 4 + g * u / n - Real.pi / 4)| ≤
        2 * n * (4 * (Real.pi / 4 + g * u / n - Real.pi / 4) ^ 2) :=
          mul_le_mul_of_nonneg_left h (by positivity)
    _ = 8 * g ^ 2 * u ^ 2 / n := by field_simp; ring

lemma abs_exp_sub_one {e δ : ℝ} (h : |e| ≤ δ) :
    |Real.exp e - 1| ≤ Real.exp δ - 1 := by
  obtain ⟨hl, hr⟩ := abs_le.mp h
  apply abs_le.mpr
  constructor
  · have h₁ := Real.add_one_le_exp e
    have h₂ := Real.add_one_le_exp δ
    linarith
  · have := Real.exp_le_exp.mpr hr
    linarith

theorem exp_profile_relative_error {n g u : ℝ} (hn : 0 < n)
    (ha : Real.pi / 4 + g * u / n ∈ angleInterval) :
    |Real.exp (2 * n * logSin (Real.pi / 4 + g * u / n)) /
        Real.exp (2 * n * logSin (Real.pi / 4) + 2 * g * u) - 1| ≤
      Real.exp (8 * g ^ 2 * u ^ 2 / n) - 1 := by
  rw [← Real.exp_sub]
  have heq :
      2 * n * logSin (Real.pi / 4 + g * u / n) -
          (2 * n * logSin (Real.pi / 4) + 2 * g * u) =
      2 * n * (logSin (Real.pi / 4 + g * u / n) - logSin (Real.pi / 4)) - 2 * g * u := by
    ring
  rw [heq]
  exact abs_exp_sub_one (scaled_log_profile_bound hn ha)

lemma exp_logSin_mul_nat (n : ℕ) {x : ℝ} (hx : x ∈ angleInterval) :
    Real.exp (2 * (n : ℝ) * logSin x) = Real.sin x ^ (2 * n) := by
  have hsin : 0 < Real.sin x := by have := sin_lower hx; linarith
  have hcast : 2 * (n : ℝ) = ((2 * n : ℕ) : ℝ) := by simp
  rw [hcast, Real.exp_nat_mul, logSin, Real.exp_log hsin]

lemma exp_logSin_center (n : ℕ) :
    Real.exp (2 * (n : ℝ) * logSin (Real.pi / 4)) = (1 / 2 : ℝ) ^ n := by
  rw [exp_logSin_mul_nat n center_mem, pow_mul]
  have hsq : Real.sin (Real.pi / 4) ^ 2 = (1 / 2 : ℝ) := by
    have h := Real.sin_sq_add_cos_sq (Real.pi / 4)
    rw [Real.cos_pi_div_four, Real.sin_pi_div_four] at h
    rw [Real.sin_pi_div_four]
    linarith
  rw [hsq]

/-- The actual scalar sine-power profile has a relative exponential approximation.
The constant `4` in the physical correlator cancels from this ratio. -/
theorem sin_power_exponential_fit (n : ℕ) (hn : 0 < n) (g u : ℝ)
    (ha : Real.pi / 4 + g * u / (n : ℝ) ∈ angleInterval) :
    |Real.sin (Real.pi / 4 + g * u / (n : ℝ)) ^ (2 * n) /
        ((1 / 2 : ℝ) ^ n * Real.exp (2 * g * u)) - 1| ≤
      Real.exp (8 * g ^ 2 * u ^ 2 / (n : ℝ)) - 1 := by
  have h := exp_profile_relative_error (n := (n : ℝ)) (g := g) (u := u)
    (Nat.cast_pos.mpr hn) ha
  simpa only [Real.exp_add, exp_logSin_mul_nat n ha, exp_logSin_center n] using h

lemma angle_mem_of_small_shift {v : ℝ} (hv : |v| ≤ Real.pi / 12) :
    Real.pi / 4 + v ∈ angleInterval := by
  obtain ⟨hl, hr⟩ := abs_le.mp hv
  constructor <;> linarith

/-- A bound valid simultaneously at every time displacement `|u| ≤ w`. -/
theorem sin_power_uniform_fit (n : ℕ) (hn : 0 < n) (g w : ℝ)
    (_hw : 0 ≤ w) (hphase : |g| * w / (n : ℝ) ≤ Real.pi / 12) :
    ∀ u : ℝ, |u| ≤ w →
      |Real.sin (Real.pi / 4 + g * u / (n : ℝ)) ^ (2 * n) /
          ((1 / 2 : ℝ) ^ n * Real.exp (2 * g * u)) - 1| ≤
        Real.exp (8 * g ^ 2 * w ^ 2 / (n : ℝ)) - 1 := by
  intro u hu
  have hnR : 0 < (n : ℝ) := Nat.cast_pos.mpr hn
  have hsmall : |g * u / (n : ℝ)| ≤ Real.pi / 12 := by
    rw [abs_div, abs_mul, abs_of_pos hnR]
    exact (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hu (abs_nonneg g)) (le_of_lt hnR)).trans hphase
  have hfit := sin_power_exponential_fit n hn g u (angle_mem_of_small_shift hsmall)
  have hsq : u ^ 2 ≤ w ^ 2 := by
    have h := mul_self_le_mul_self (abs_nonneg u) hu
    simpa only [← sq, sq_abs] using h
  exact hfit.trans (sub_le_sub_right (Real.exp_le_exp.mpr
    (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hsq (by positivity))
      (le_of_lt hnR))) 1)

/-- If the width squared divided by chain length tends to zero, the scalar
relative fit tends to zero uniformly throughout the entire window. The hypotheses
here are conditions on the chosen widths and lengths, with no physics assumptions. -/
theorem sin_power_uniform_relative_limit (n : ℕ → ℕ) (w : ℕ → ℝ) (g : ℝ)
    (hn : ∀ᶠ m in atTop, 0 < n m)
    (hw : ∀ᶠ m in atTop, 0 ≤ w m)
    (hphase : ∀ᶠ m in atTop, |g| * w m / (n m : ℝ) ≤ Real.pi / 12)
    (hquad : Tendsto (fun m ↦ w m ^ 2 / (n m : ℝ)) atTop (𝓝 0)) :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ u : ℝ, |u| ≤ w m →
      |Real.sin (Real.pi / 4 + g * u / (n m : ℝ)) ^ (2 * n m) /
          ((1 / 2 : ℝ) ^ n m * Real.exp (2 * g * u)) - 1| ≤ ε := by
  have hδ : Tendsto (fun m ↦ 8 * g ^ 2 * w m ^ 2 / (n m : ℝ)) atTop (𝓝 0) := by
    simpa only [mul_zero, mul_div_assoc] using
      (tendsto_const_nhds (x := 8 * g ^ 2)).mul hquad
  have hlim : Tendsto (fun m ↦ Real.exp (8 * g ^ 2 * w m ^ 2 / (n m : ℝ)) - 1)
      atTop (𝓝 0) := by
    have hexp := Real.continuous_exp.continuousAt.tendsto.comp hδ
    simpa using hexp.sub_const 1
  intro ε hε
  have hbound : ∀ᶠ m in atTop, Real.exp (8 * g ^ 2 * w m ^ 2 / (n m : ℝ)) - 1 < ε :=
    (tendsto_order.1 hlim).2 ε hε
  filter_upwards [hn, hw, hphase, hbound] with m hnm hwm hpm hbm
  intro u hu
  exact (sin_power_uniform_fit (n m) hnm g (w m) hwm hpm u hu).trans hbm.le

end

end PC3084.TransferWindow

#print axioms PC3084.TransferWindow.logSin_tangent_bound
#print axioms PC3084.TransferWindow.sin_power_exponential_fit
#print axioms PC3084.TransferWindow.sin_power_uniform_fit
#print axioms PC3084.TransferWindow.sin_power_uniform_relative_limit
end

/- Module: GibbsParity.lean -/
section

/-!
# Gibbs trace of a scalar times a conserved unitary

This matrix-algebra lemma is the final thermal trace calculation in the
engineered-transfer construction. It assumes the already computed commutator is
a scalar times a unitary commuting with the Gibbs numerator. It does not construct
that Hamiltonian or prove the official counterexample target.
-/

namespace PC3084.GibbsParity

open scoped ComplexConjugate

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

theorem conserved_unitary_trace (K P : Matrix ι ι ℂ) (z : ℂ)
    (hP : P.conjTranspose * P = 1) (hKP : K * P = P * K) :
    (K * (z • P).conjTranspose * K * (z • P)).trace =
      (Complex.normSq z : ℂ) * (K * K).trace := by
  have hmatrix : K * P.conjTranspose * K * P = K * K := by
    calc
      K * P.conjTranspose * K * P = K * (P.conjTranspose * (K * P)) := by
        noncomm_ring
      _ = K * (P.conjTranspose * (P * K)) := by rw [hKP]
      _ = K * ((P.conjTranspose * P) * K) := by noncomm_ring
      _ = K * K := by rw [hP, one_mul]
  have hscale :
      K * (z • P).conjTranspose * K * (z • P) =
        (star z * z) • (K * P.conjTranspose * K * P) := by
    simp only [Matrix.conjTranspose_smul, Matrix.mul_smul, Matrix.smul_mul, smul_smul]
    rw [mul_comm z (star z)]
  rw [hscale, hmatrix, Matrix.trace_smul]
  simp only [smul_eq_mul, Complex.star_def, Complex.normSq_eq_conj_mul_self]

/-- Division by the Gibbs partition function cancels exactly once it has been
identified as `trace (K*K)`. The real part is exactly the squared scalar magnitude. -/
theorem conserved_unitary_correlator (K P : Matrix ι ι ℂ) (z : ℂ)
    (hP : P.conjTranspose * P = 1) (hKP : K * P = P * K)
    (hZ : (K * K).trace ≠ 0) :
    (((K * (z • P).conjTranspose * K * (z • P)).trace) / (K * K).trace).re =
      Complex.normSq z := by
  rw [conserved_unitary_trace K P z hP hKP, mul_div_cancel_right₀ _ hZ]
  exact Complex.ofReal_re _

end PC3084.GibbsParity

#print axioms PC3084.GibbsParity.conserved_unitary_trace
#print axioms PC3084.GibbsParity.conserved_unitary_correlator
end

/- Module: TransferIndex.lean -/
section

/-!
# Integer indexing and the inverse-system-size prefactor

These are arithmetic and asymptotic lemmas for the transfer construction. They do
not define a physical Hamiltonian or prove the official challenge target.
-/

open Filter
open scoped Topology

namespace PC3084.TransferIndex

noncomputable section

def oddRound (x : ℝ) : ℕ := 2 * ⌊x / 2⌋₊ + 1

theorem oddRound_positive (x : ℝ) : 0 < oddRound x := by
  exact Nat.zero_lt_succ _

theorem oddRound_odd (x : ℝ) : Odd (oddRound x) := by
  exact ⟨⌊x / 2⌋₊, rfl⟩

theorem oddRound_error {x : ℝ} (hx : 0 ≤ x) :
    |(oddRound x : ℝ) - x| ≤ 1 := by
  have h₁ := Nat.floor_le (show 0 ≤ x / 2 by positivity)
  have h₂ := Nat.lt_floor_add_one (x / 2)
  simp only [oddRound, Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat]
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Rounding to an odd chain length changes the inverse-N prefactor only by
fixed multiplicative factors `exp(±c)`. -/
theorem inverse_size_prefactor (N c : ℝ) (hN : 1 ≤ N) (hc : 0 < c) :
    4 * Real.exp (-c) / N ≤ 4 * Real.exp (-c * (oddRound (Real.log N / c) : ℝ)) ∧
    4 * Real.exp (-c * (oddRound (Real.log N / c) : ℝ)) ≤ 4 * Real.exp c / N := by
  have hNpos : 0 < N := by linarith
  have hl := Real.log_nonneg hN
  have he := oddRound_error (show 0 ≤ Real.log N / c from div_nonneg hl hc.le)
  obtain ⟨hel, her⟩ := abs_le.mp he
  have hcancel : c * (Real.log N / c) = Real.log N := by field_simp
  have hlo : -c - Real.log N ≤ -c * (oddRound (Real.log N / c) : ℝ) := by
    have := mul_le_mul_of_nonneg_left her hc.le
    nlinarith
  have hhi : -c * (oddRound (Real.log N / c) : ℝ) ≤ c - Real.log N := by
    have := mul_le_mul_of_nonneg_left hel hc.le
    nlinarith
  have helo := Real.exp_le_exp.mpr hlo
  have hehi := Real.exp_le_exp.mpr hhi
  rw [Real.exp_sub, Real.exp_log hNpos] at helo hehi
  constructor
  · simpa only [mul_div_assoc] using
      mul_le_mul_of_nonneg_left helo (by norm_num : (0 : ℝ) ≤ 4)
  · simpa only [mul_div_assoc] using
      mul_le_mul_of_nonneg_left hehi (by norm_num : (0 : ℝ) ≤ 4)

theorem oddRound_tendsto :
    Tendsto (fun x : ℝ ↦ (oddRound x : ℝ)) atTop atTop := by
  apply tendsto_atTop.2
  intro b
  filter_upwards [eventually_ge_atTop (max 0 (b + 1))] with x hx
  have hx0 : 0 ≤ x := (le_max_left _ _).trans hx
  have hxb : b + 1 ≤ x := (le_max_right _ _).trans hx
  have he := (abs_le.mp (oddRound_error hx0)).1
  linarith

/-- The actual index used for the experiment with `N=m+2` diverges. -/
theorem odd_log_index_tendsto {c : ℝ} (hc : 0 < c) :
    Tendsto (fun m : ℕ ↦ (oddRound (Real.log ((m : ℝ) + 2) / c) : ℝ))
      atTop atTop := by
  have hN : Tendsto (fun m : ℕ ↦ (m : ℝ) + 2) atTop atTop :=
    tendsto_atTop_mono (fun m ↦ by linarith : ∀ m : ℕ, (m : ℝ) ≤ (m : ℝ) + 2)
      tendsto_natCast_atTop_atTop
  exact oddRound_tendsto.comp ((Real.tendsto_log_atTop.comp hN).atTop_div_const hc)

end

end PC3084.TransferIndex

#print axioms PC3084.TransferIndex.oddRound_error
#print axioms PC3084.TransferIndex.inverse_size_prefactor
#print axioms PC3084.TransferIndex.oddRound_tendsto
#print axioms PC3084.TransferIndex.odd_log_index_tendsto
end

/- Module: ScalarWindow.lean -/
section

/-!
# A complete scalar exponential window

This file assembles the explicit sine-power function into the quantitative window
conditions. It does not show that `Family.correlator` of the official Hamiltonian
model equals this function. That quantum-model bridge remains unformalized.
-/

open Filter Set
open scoped Topology

namespace PC3084.ScalarWindow

noncomputable section

def cost : ℝ := Real.log 2 + Real.pi / 2
def chain (m : ℕ) : ℕ := TransferIndex.oddRound (Real.log ((m : ℝ) + 2) / cost)
def size (m : ℕ) : ℝ := (chain m : ℝ)
def center (m : ℕ) : ℝ := size m * Real.pi / 16
def width (m : ℕ) : ℝ := (size m) ^ (1 / 4 : ℝ) / 4
def left (m : ℕ) : ℝ := center m - width m
def right (m : ℕ) : ℝ := center m + width m
def prefactor (m : ℕ) : ℝ := 4 * Real.exp (-cost * size m)
def response (m : ℕ) (t : ℝ) : ℝ := 4 * Real.sin (4 * t / size m) ^ (2 * chain m)

lemma cost_pos : 0 < cost := by
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  dsimp [cost]
  linarith [Real.pi_pos]

lemma chain_pos (m : ℕ) : 0 < chain m := TransferIndex.oddRound_positive _

lemma size_pos (m : ℕ) : 0 < size m := Nat.cast_pos.mpr (chain_pos m)

lemma width_nonneg (m : ℕ) : 0 ≤ width m := by
  unfold width
  exact div_nonneg (Real.rpow_nonneg (size_pos m).le _) (by norm_num)

lemma size_tendsto : Tendsto size atTop atTop :=
  TransferIndex.odd_log_index_tendsto cost_pos

lemma chain_tendsto : Tendsto chain atTop atTop :=
  tendsto_natCast_atTop_iff.mp size_tendsto

lemma width_tendsto : Tendsto width atTop atTop := by
  exact ((tendsto_rpow_atTop (by norm_num : (0 : ℝ) < 1 / 4)).comp size_tendsto).atTop_div_const
    (by norm_num : (0 : ℝ) < 4)

lemma width_ratio (m : ℕ) : width m / size m = (size m) ^ (-(3 / 4 : ℝ)) / 4 := by
  have hp := size_pos m
  have hr := Real.rpow_sub_one hp.ne' (1 / 4 : ℝ)
  norm_num at hr
  dsimp [width]
  rw [hr]
  ring

lemma width_square_ratio (m : ℕ) : width m ^ 2 / size m = (size m) ^ (-(1 / 2 : ℝ)) / 16 := by
  have hp := size_pos m
  have hsq : ((size m) ^ (1 / 4 : ℝ)) ^ 2 = (size m) ^ (1 / 2 : ℝ) := by
    have h := Real.rpow_mul_natCast hp.le (1 / 4 : ℝ) 2
    norm_num at h
    exact h.symm
  have hr := Real.rpow_sub_one hp.ne' (1 / 2 : ℝ)
  norm_num at hr
  dsimp [width]
  rw [div_pow, hsq, hr]
  ring

lemma width_ratio_tendsto : Tendsto (fun m ↦ width m / size m) atTop (𝓝 0) := by
  have h := ((tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 3 / 4)).comp size_tendsto).div_const 4
  simpa only [zero_div, width_ratio, Function.comp_def] using h

lemma width_square_ratio_tendsto : Tendsto (fun m ↦ width m ^ 2 / size m) atTop (𝓝 0) := by
  have h := ((tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 1 / 2)).comp size_tendsto).div_const 16
  simpa only [zero_div, width_square_ratio, Function.comp_def] using h

theorem prefactor_bounds (m : ℕ) :
    (4 * Real.exp (-cost)) / ((m : ℝ) + 2) ≤ prefactor m ∧
      prefactor m ≤ (4 * Real.exp cost) / ((m : ℝ) + 2) := by
  exact TransferIndex.inverse_size_prefactor ((m : ℝ) + 2) cost
    (by have := Nat.cast_nonneg (α := ℝ) m; linarith) cost_pos

theorem window_length_tendsto : Tendsto (fun m ↦ right m - left m) atTop atTop := by
  have h := width_tendsto.const_mul_atTop (by norm_num : (0 : ℝ) < 2)
  convert h using 1
  ext m
  dsimp [right, left]
  ring

theorem microscopic_cutoff : ∀ᶠ m in atTop, 1 ≤ left m ∧ left m ≤ right m := by
  have hsmall : ∀ᶠ m in atTop, width m / size m < Real.pi / 32 :=
    (tendsto_order.1 width_ratio_tendsto).2 _ (by positivity)
  have hlarge : ∀ᶠ m in atTop, 1 ≤ size m * (Real.pi / 32) :=
    (size_tendsto.atTop_mul_const (by positivity : 0 < Real.pi / 32)).eventually
      (eventually_ge_atTop 1)
  filter_upwards [hsmall, hlarge] with m hs hl
  have hw := (div_lt_iff₀ (size_pos m)).mp hs
  have hw0 := width_nonneg m
  dsimp [left, right, center]
  constructor <;> nlinarith

lemma phase_bound : ∀ᶠ m in atTop, |(4 : ℝ)| * width m / size m ≤ Real.pi / 12 := by
  have hlim : Tendsto (fun m ↦ 4 * width m / size m) atTop (𝓝 0) := by
    simpa only [mul_zero, mul_div_assoc] using width_ratio_tendsto.const_mul 4
  have hsmall := (tendsto_order.1 hlim).2 (Real.pi / 12) (by positivity)
  filter_upwards [hsmall] with m hm
  norm_num only [abs_of_pos (by norm_num : (0 : ℝ) < 4)]
  exact hm.le

lemma center_amplitude (m : ℕ) :
    prefactor m * Real.exp (8 * center m) = 4 * (1 / 2 : ℝ) ^ chain m := by
  unfold prefactor
  rw [mul_assoc, ← Real.exp_add]
  have heq : -cost * size m + 8 * center m = size m * (-Real.log 2) := by
    dsimp [cost, center]
    ring
  rw [heq]
  dsimp [size]
  rw [Real.exp_nat_mul, Real.exp_neg, Real.exp_log (by norm_num : (0 : ℝ) < 2)]
  norm_num

lemma reference_identity (m : ℕ) (s : ℝ) :
    prefactor m * Real.exp (8 * (center m + s)) =
      4 * ((1 / 2 : ℝ) ^ chain m * Real.exp (8 * s)) := by
  rw [mul_add, Real.exp_add, ← mul_assoc, center_amplitude]
  ring

lemma angle_identity (m : ℕ) (s : ℝ) :
    4 * (center m + s) / size m = Real.pi / 4 + 4 * s / size m := by
  have hn := (size_pos m).ne'
  dsimp [center]
  field_simp
  ring

lemma offset_bound {m : ℕ} {t : ℝ} (ht : t ∈ Icc (left m) (right m)) :
    |t - center m| ≤ width m := by
  dsimp [left, right] at ht
  exact abs_le.mpr ⟨by linarith [ht.1], by linarith [ht.2]⟩

theorem relative_fit :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ Icc (left m) (right m),
      |response m t - prefactor m * Real.exp (8 * t)| ≤
        ε * (prefactor m * Real.exp (8 * t)) := by
  have hfit := TransferWindow.sin_power_uniform_relative_limit chain width 4
    (Filter.Eventually.of_forall chain_pos) (Filter.Eventually.of_forall width_nonneg)
    phase_bound width_square_ratio_tendsto
  intro ε hε
  filter_upwards [hfit ε hε] with m hm
  intro t ht
  have hu := offset_bound ht
  have h := hm (t - center m) hu
  have hbase : 0 < (1 / 2 : ℝ) ^ chain m * Real.exp (8 * (t - center m)) := by positivity
  norm_num only [show (2 : ℝ) * 4 = 8 by norm_num] at h
  rw [div_sub_one hbase.ne', abs_div, abs_of_pos hbase] at h
  have he := (div_le_iff₀ hbase).mp h
  have href := reference_identity m (t - center m)
  have hang := angle_identity m (t - center m)
  have htime : center m + (t - center m) = t := by ring
  rw [htime] at href hang
  rw [href, response, hang]
  rw [← mul_sub, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 4)]
  dsimp only [size]
  nlinarith

lemma geometric_base : 0 ≤ Real.sin (Real.pi / 3) ∧ Real.sin (Real.pi / 3) < 1 := by
  constructor
  · exact (Real.sin_pos_of_pos_of_lt_pi (by positivity) (by linarith [Real.pi_pos])).le
  · have h := Real.sin_lt_sin_of_lt_of_le_pi_div_two
      (x := Real.pi / 3) (y := Real.pi / 2)
      (by linarith [Real.pi_pos]) le_rfl (by linarith [Real.pi_pos])
    simpa only [Real.sin_pi_div_two] using h

lemma geometric_bound (m : ℕ)
    (hm : |(4 : ℝ)| * width m / size m ≤ Real.pi / 12)
    {t : ℝ} (ht : t ∈ Icc (left m) (right m)) :
    |response m t| ≤ 4 * (Real.sin (Real.pi / 3) ^ 2) ^ chain m := by
  have hu := offset_bound ht
  have hsmall : |4 * (t - center m) / size m| ≤ Real.pi / 12 := by
    rw [abs_div, abs_mul, abs_of_pos (size_pos m)]
    exact (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hu (abs_nonneg (4 : ℝ))) (size_pos m).le).trans hm
  have ha := TransferWindow.angle_mem_of_small_shift hsmall
  have hang := angle_identity m (t - center m)
  have htime : center m + (t - center m) = t := by ring
  rw [htime] at hang
  rw [← hang] at ha
  have hs0 : 0 ≤ Real.sin (4 * t / size m) := by
    have := TransferWindow.sin_lower ha
    linarith
  have hsle : Real.sin (4 * t / size m) ≤ Real.sin (Real.pi / 3) := by
    apply Real.sin_le_sin_of_le_of_le_pi_div_two
    · have h := ha.1
      linarith [Real.pi_pos]
    · linarith [Real.pi_pos]
    · exact ha.2
  have hp := pow_le_pow_left₀ hs0 hsle (2 * chain m)
  have hr0 : 0 ≤ response m t := mul_nonneg (by norm_num) (pow_nonneg hs0 _)
  rw [abs_of_nonneg hr0, response]
  calc
    4 * Real.sin (4 * t / size m) ^ (2 * chain m) ≤
        4 * Real.sin (Real.pi / 3) ^ (2 * chain m) := by linarith
    _ = 4 * (Real.sin (Real.pi / 3) ^ 2) ^ chain m := by rw [pow_mul]

theorem uniformly_small :
    ∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ Icc (left m) (right m), |response m t| ≤ ε := by
  have hq0 : 0 ≤ Real.sin (Real.pi / 3) ^ 2 := sq_nonneg _
  have hqlt : Real.sin (Real.pi / 3) ^ 2 < 1 := by
    obtain ⟨hl, hr⟩ := geometric_base
    nlinarith
  have hlim : Tendsto (fun m ↦ 4 * (Real.sin (Real.pi / 3) ^ 2) ^ chain m) atTop (𝓝 0) := by
    have h := ((tendsto_pow_atTop_nhds_zero_of_lt_one hq0 hqlt).comp chain_tendsto).const_mul 4
    simpa only [mul_zero, Function.comp_def] using h
  intro ε hε
  have hsmall := (tendsto_order.1 hlim).2 ε hε
  filter_upwards [phase_bound, hsmall] with m hm hs
  intro t ht
  exact (geometric_bound m hm ht).trans hs.le

/-- The scalar profile satisfies every quantitative condition in the registered
early-window predicate, with explicit prefactor and endpoints. This theorem does
not identify that scalar profile with a Hamiltonian family's correlator. -/
theorem complete_scalar_window :
    (0 : ℝ) < 8 ∧
    (∃ c₁ c₂ : ℝ, 0 < c₁ ∧ 0 < c₂ ∧
      ∀ᶠ (m : ℕ) in atTop, c₁ / ((m : ℝ) + 2) ≤ prefactor m ∧
        prefactor m ≤ c₂ / ((m : ℝ) + 2)) ∧
    (∃ t₀ : ℝ, 0 < t₀ ∧ ∀ᶠ m in atTop, t₀ ≤ left m ∧ left m ≤ right m) ∧
    Tendsto (fun m ↦ right m - left m) atTop atTop ∧
    (∀ ε > 0, ∀ᶠ m in atTop, ∀ t ∈ Icc (left m) (right m),
      |response m t - prefactor m * Real.exp (8 * t)| ≤
        ε * (prefactor m * Real.exp (8 * t)) ∧ |response m t| ≤ ε) := by
  refine ⟨by norm_num, ?_, ?_, window_length_tendsto, ?_⟩
  · refine ⟨4 * Real.exp (-cost), 4 * Real.exp cost, by positivity, by positivity, ?_⟩
    exact Filter.Eventually.of_forall prefactor_bounds
  · exact ⟨1, by norm_num, microscopic_cutoff⟩
  · intro ε hε
    filter_upwards [relative_fit ε hε, uniformly_small ε hε] with m hf hs
    intro t ht
    exact ⟨hf t ht, hs t ht⟩

end

end PC3084.ScalarWindow

#print axioms PC3084.ScalarWindow.complete_scalar_window
end
