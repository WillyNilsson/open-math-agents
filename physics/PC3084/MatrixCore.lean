import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Data.Finset.Max
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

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
