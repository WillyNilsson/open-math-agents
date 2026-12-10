import SpinTransfer
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Analysis.CStarAlgebra.Spectrum
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith

/-! Operator-norm and uniform local-energy bounds for the concrete spin chain.
The operator norm throughout is the Euclidean (spectral) matrix norm. -/

open Matrix Kronecker
open scoped BigOperators Matrix.Norms.L2Operator

namespace PC3084.SpinNorms
open PC3084.SpinTransfer
noncomputable section

lemma onSite_zero (n : ℕ) (i : Fin n) : onSite n i 0 = 0 := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) i
      · simp [onSite_last]
      · simp [onSite_castSucc, ih j]

lemma onSite_add (n : ℕ) (i : Fin n) (A B : OneQubit) :
    onSite n i (A + B) = onSite n i A + onSite n i B := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) i
      · simp only [onSite_last, Matrix.kronecker_add]
      · simp only [onSite_castSucc, ih j, Matrix.add_kronecker]

lemma onSite_smul (n : ℕ) (i : Fin n) (z : ℂ) (A : OneQubit) :
    onSite n i (z • A) = z • onSite n i A := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) i
      · simp only [onSite_last, Matrix.kronecker_smul]
      · simp only [onSite_castSucc, ih j, Matrix.smul_kronecker]

def onSiteHom (n : ℕ) (i : Fin n) : OneQubit →⋆ₙₐ[ℂ] Op n where
  toFun := onSite n i
  map_zero' := onSite_zero n i
  map_add' := onSite_add n i
  map_mul' := onSite_mul n i
  map_smul' := onSite_smul n i
  map_star' := fun A => (onSite_star n i A).symm

theorem onSite_norm_le (n : ℕ) (i : Fin n) (A : OneQubit) :
    ‖onSite n i A‖ ≤ ‖A‖ :=
  NonUnitalStarAlgHom.norm_apply_le (onSiteHom n i) A

theorem hermitian_involution_norm {ι : Type*} [Fintype ι] [DecidableEq ι]
    [Nonempty ι] (A : Matrix ι ι ℂ) (hstar : Aᴴ = A) (hsq : A * A = 1) :
    ‖A‖ = 1 := by
  have h := Matrix.l2_opNorm_conjTranspose_mul_self A
  rw [hstar, hsq, norm_one] at h
  nlinarith [norm_nonneg A]

theorem parity_norm (n : ℕ) : ‖parity n‖ = 1 :=
  hermitian_involution_norm _ (parity_star n) (parity_sq n)

theorem onSite_pauliX_norm (n : ℕ) (i : Fin n) : ‖onSite n i pauliX‖ = 1 := by
  apply hermitian_involution_norm
  · rw [onSite_star, pauliX_star]
  · rw [← onSite_mul, pauliX_sq, onSite_one]

theorem lower_norm_le : ‖lower‖ ≤ 1 := by
  have hp : IsStarProjection (lowerᴴ * lower) := by
    constructor
    · change (lowerᴴ * lower) * (lowerᴴ * lower) = lowerᴴ * lower
      ext i j
      fin_cases i <;> fin_cases j <;>
        norm_num [lower, Matrix.mul_apply, Fin.sum_univ_two]
    · exact IsSelfAdjoint.star_mul_self lower
  have h := hp.norm_le
  rw [Matrix.l2_opNorm_conjTranspose_mul_self] at h
  nlinarith [norm_nonneg lower]

theorem upper_norm_le : ‖upper‖ ≤ 1 := by
  rw [← lower_star, Matrix.l2_opNorm_conjTranspose]
  exact lower_norm_le

theorem nearest_hopping_norm_le (n : ℕ) (i : Fin n) :
    ‖hopping (n + 1) i.castSucc i.succ‖ ≤ 2 := by
  have hu (j : Fin (n + 1)) : ‖onSite (n + 1) j upper‖ ≤ 1 :=
    (onSite_norm_le _ _ _).trans upper_norm_le
  have hl (j : Fin (n + 1)) : ‖onSite (n + 1) j lower‖ ≤ 1 :=
    (onSite_norm_le _ _ _).trans lower_norm_le
  rw [nearest_hopping_is_two_site, norm_neg]
  calc
    _ ≤ ‖onSite (n + 1) i.castSucc upper * onSite (n + 1) i.succ lower‖ +
        ‖onSite (n + 1) i.castSucc lower * onSite (n + 1) i.succ upper‖ := norm_add_le _ _
    _ ≤ 1 * 1 + 1 * 1 := add_le_add
      ((norm_mul_le _ _).trans (mul_le_mul (hu _) (hl _) (norm_nonneg _) zero_le_one))
      ((norm_mul_le _ _).trans (mul_le_mul (hl _) (hu _) (norm_nonneg _) zero_le_one))
    _ = 2 := by norm_num

theorem chainHamiltonian_norm_le (n : ℕ) (w : Fin n → ℝ) (g : ℝ)
    (hg : 0 ≤ g) (hw : ∀ i, |w i| ≤ g) :
    ‖chainHamiltonian n w‖ ≤ 2 * g * n := by
  unfold chainHamiltonian
  calc
    _ ≤ ∑ i : Fin n, ‖(w i : ℂ) • hopping (n + 1) i.castSucc i.succ‖ := norm_sum_le _ _
    _ ≤ ∑ _i : Fin n, g * 2 := Finset.sum_le_sum (fun i _ => by
      rw [norm_smul, Complex.norm_real, Real.norm_eq_abs]
      exact mul_le_mul (hw i) (nearest_hopping_norm_le n i) (norm_nonneg _) hg)
    _ = 2 * g * n := by simp; ring

lemma product_commutes {n : ℕ} (A B O : Op n)
    (hA : A * O = O * A) (hB : B * O = O * B) :
    (A * B) * O = O * (A * B) := by
  rw [mul_assoc, hB, ← mul_assoc, hA, mul_assoc]

theorem nearest_hopping_comm_zero (n : ℕ) (i : Fin n) (j : Fin (n + 1))
    (hi : i.castSucc ≠ j) (hj : i.succ ≠ j) (O : OneQubit) :
    comm (hopping (n + 1) i.castSucc i.succ) (onSite (n + 1) j O) = 0 := by
  have h1 := product_commutes
    (onSite (n + 1) i.castSucc upper) (onSite (n + 1) i.succ lower)
    (onSite (n + 1) j O)
    (onSite_commutes_of_ne _ _ _ hi _ _) (onSite_commutes_of_ne _ _ _ hj _ _)
  have h2 := product_commutes
    (onSite (n + 1) i.castSucc lower) (onSite (n + 1) i.succ upper)
    (onSite (n + 1) j O)
    (onSite_commutes_of_ne _ _ _ hi _ _) (onSite_commutes_of_ne _ _ _ hj _ _)
  rw [nearest_hopping_is_two_site]
  unfold PC3084.SpinTransfer.comm
  simp only [neg_mul, mul_neg, add_mul, mul_add, h1, h2, sub_self]

theorem comm_norm_le {n : ℕ} (A B : Op n) :
    ‖comm A B‖ ≤ 2 * ‖A‖ * ‖B‖ := by
  calc
    _ ≤ ‖A * B‖ + ‖B * A‖ := norm_sub_le _ _
    _ ≤ ‖A‖ * ‖B‖ + ‖B‖ * ‖A‖ := add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
    _ = _ := by ring

theorem weighted_hopping_comm_norm_le (n : ℕ) (i : Fin n) (j : Fin (n + 1))
    (O : OneQubit) (hO : ‖O‖ ≤ 1) (w g : ℝ) (hg : 0 ≤ g) (hw : |w| ≤ g) :
    ‖comm ((w : ℂ) • hopping (n + 1) i.castSucc i.succ) (onSite (n + 1) j O)‖ ≤
      4 * g := by
  rw [comm_smul_left, norm_smul, Complex.norm_real, Real.norm_eq_abs]
  have hB : ‖onSite (n + 1) j O‖ ≤ 1 := (onSite_norm_le _ _ _).trans hO
  have hA := nearest_hopping_norm_le n i
  have hc := comm_norm_le (hopping (n + 1) i.castSucc i.succ) (onSite (n + 1) j O)
  have hb : ‖comm (hopping (n + 1) i.castSucc i.succ) (onSite (n + 1) j O)‖ ≤ 4 := by
    calc
      _ ≤ 2 * ‖hopping (n + 1) i.castSucc i.succ‖ * ‖onSite (n + 1) j O‖ := hc
      _ ≤ 2 * 2 * 1 := mul_le_mul (mul_le_mul_of_nonneg_left hA (by norm_num)) hB
        (norm_nonneg _) (by norm_num)
      _ = 4 := by norm_num
  calc
    _ ≤ g * 4 := mul_le_mul hw hb (norm_nonneg _) hg
    _ = 4 * g := by ring

theorem incident_edges_card_le_two (n : ℕ) (j : Fin (n + 1)) :
    (Finset.univ.filter (fun i : Fin n => i.castSucc = j ∨ i.succ = j)).card ≤ 2 := by
  let l := Finset.univ.filter (fun i : Fin n => i.castSucc = j)
  let r := Finset.univ.filter (fun i : Fin n => i.succ = j)
  have hl : l.card ≤ 1 := Finset.card_le_one.mpr (by
    intro a ha b hb
    have ha' : a.castSucc = j := (Finset.mem_filter.mp ha).2
    have hb' : b.castSucc = j := (Finset.mem_filter.mp hb).2
    exact Fin.castSucc_injective _ (ha'.trans hb'.symm))
  have hr : r.card ≤ 1 := Finset.card_le_one.mpr (by
    intro a ha b hb
    have ha' : a.succ = j := (Finset.mem_filter.mp ha).2
    have hb' : b.succ = j := (Finset.mem_filter.mp hb).2
    exact Fin.succ_injective _ (ha'.trans hb'.symm))
  have hs : Finset.univ.filter (fun i : Fin n => i.castSucc = j ∨ i.succ = j) = l ∪ r := by
    ext i
    simp [l, r]
  rw [hs]
  exact (Finset.card_union_le _ _).trans (by omega)

/-- The bound quantifies over every norm-at-most-one matrix on any site.
It is independent of the number of chain sites. -/
theorem chainHamiltonian_local_commutator_bound (n : ℕ) (w : Fin n → ℝ)
    (g : ℝ) (hg : 0 ≤ g) (hw : ∀ i, |w i| ≤ g)
    (j : Fin (n + 1)) (O : OneQubit) (hO : ‖O‖ ≤ 1) :
    ‖comm (chainHamiltonian n w) (onSite (n + 1) j O)‖ ≤ 8 * g := by
  let s := Finset.univ.filter (fun i : Fin n => i.castSucc = j ∨ i.succ = j)
  let f := fun i : Fin n => comm ((w i : ℂ) • hopping (n + 1) i.castSucc i.succ)
    (onSite (n + 1) j O)
  have hs : ∑ i : Fin n, f i = ∑ i ∈ s, f i := by
    symm
    apply Finset.sum_subset (Finset.filter_subset _ _)
    intro i _ hi
    have hne : ¬ (i.castSucc = j ∨ i.succ = j) := by
      simpa only [s, Finset.mem_filter, Finset.mem_univ, true_and] using hi
    change comm ((w i : ℂ) • hopping (n + 1) i.castSucc i.succ)
      (onSite (n + 1) j O) = 0
    rw [comm_smul_left, nearest_hopping_comm_zero n i j
      (fun h => hne (Or.inl h)) (fun h => hne (Or.inr h)), smul_zero]
  unfold chainHamiltonian
  rw [comm_sum_left]
  change ‖∑ i : Fin n, f i‖ ≤ _
  rw [hs]
  calc
    _ ≤ ∑ i ∈ s, ‖f i‖ := norm_sum_le _ _
    _ ≤ ∑ _i ∈ s, 4 * g := Finset.sum_le_sum (fun i _ =>
      weighted_hopping_comm_norm_le n i j O hO (w i) g hg (hw i))
    _ = (s.card : ℝ) * (4 * g) := by simp
    _ ≤ 2 * (4 * g) := mul_le_mul_of_nonneg_right
      (by exact_mod_cast incident_edges_card_le_two n j) (by positivity)
    _ = 8 * g := by ring

/-- The engineered transfer-chain coefficient on edge `i`--`i+1`. -/
def engineeredWeight (n : ℕ) (g : ℝ) (i : Fin n) : ℝ :=
  g * Real.sqrt (((i.val : ℝ) + 1) * ((n : ℝ) - i.val)) / n

theorem engineeredWeight_abs_le (n : ℕ) (g : ℝ) (hg : 0 ≤ g) (i : Fin n) :
    |engineeredWeight n g i| ≤ g := by
  have hn : (0 : ℝ) < n := by
    exact_mod_cast (lt_of_le_of_lt (Nat.zero_le i.val) i.isLt)
  have hi : (i.val : ℝ) + 1 ≤ n := by exact_mod_cast i.isLt
  have hi0 : (0 : ℝ) ≤ i.val := by positivity
  have ha0 : (0 : ℝ) ≤ (i.val : ℝ) + 1 := by positivity
  have hb0 : (0 : ℝ) ≤ (n : ℝ) - i.val := by linarith
  have hb : (n : ℝ) - i.val ≤ n := by linarith
  have hprod : ((i.val : ℝ) + 1) * ((n : ℝ) - i.val) ≤ (n : ℝ) ^ 2 := by
    simpa only [pow_two] using mul_le_mul hi hb hb0 (le_of_lt hn)
  have hs : Real.sqrt (((i.val : ℝ) + 1) * ((n : ℝ) - i.val)) ≤ n :=
    (Real.sqrt_le_iff).mpr ⟨le_of_lt hn, hprod⟩
  have hw : 0 ≤ engineeredWeight n g i := by
    unfold engineeredWeight
    positivity
  rw [abs_of_nonneg hw]
  unfold engineeredWeight
  calc
    _ ≤ g * n / n := div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hs hg) (le_of_lt hn)
    _ = g := by field_simp

theorem engineered_chain_global_bound (n : ℕ) (g : ℝ) (hg : 0 ≤ g) :
    ‖chainHamiltonian n (engineeredWeight n g)‖ ≤ 2 * g * n :=
  chainHamiltonian_norm_le n _ g hg (engineeredWeight_abs_le n g hg)

theorem engineered_chain_local_bound (n : ℕ) (g : ℝ) (hg : 0 ≤ g)
    (j : Fin (n + 1)) (O : OneQubit) (hO : ‖O‖ ≤ 1) :
    ‖comm (chainHamiltonian n (engineeredWeight n g)) (onSite (n + 1) j O)‖ ≤ 8 * g :=
  chainHamiltonian_local_commutator_bound n _ g hg
    (engineeredWeight_abs_le n g hg) j O hO

end
end PC3084.SpinNorms
