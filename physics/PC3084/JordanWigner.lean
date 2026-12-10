import QubitTensor
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Tactic.NoncommRing

/-!
# Jordan–Wigner strings in the concrete qubit product basis

All matrices are explicit tensor products on `ι → Fin 2`. The lowering
convention is `(X - I • Y) / 2`, namely the local matrix `!![0,0;1,0]`.
-/

open scoped BigOperators
open PC3084.QubitTensor

namespace PC3084.JordanWigner

noncomputable section

/-- The local Pauli X matrix. -/
def X : Local := !![0, 1; 1, 0]
/-- The local Pauli Y matrix. -/
def Y : Local := !![0, -Complex.I; Complex.I, 0]
/-- The local Pauli Z matrix. -/
def Z : Local := !![1, 0; 0, -1]
/-- The lowering convention `(X - iY)/2`. -/
def lower : Local := !![0, 0; 1, 0]
/-- The adjoint of the lowering matrix. -/
def raise : Local := !![0, 1; 0, 0]

@[simp] theorem X_conjTranspose : X.conjTranspose = X := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [X, Matrix.conjTranspose_apply]

@[simp] theorem Z_conjTranspose : Z.conjTranspose = Z := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Z, Matrix.conjTranspose_apply]

@[simp] theorem lower_conjTranspose : lower.conjTranspose = raise := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [lower, raise, Matrix.conjTranspose_apply]

@[simp] theorem raise_conjTranspose : raise.conjTranspose = lower := by
  rw [← lower_conjTranspose, Matrix.conjTranspose_conjTranspose]

@[simp] theorem Z_sq : Z * Z = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [Z, Matrix.mul_apply, Fin.sum_univ_two]

@[simp] theorem X_sq : X * X = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [X, Matrix.mul_apply, Fin.sum_univ_two]

theorem lower_commutator_X : lower * X - X * lower = -Z := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [lower, X, Z, Matrix.mul_apply, Fin.sum_univ_two]

theorem raise_commutator_X : raise * X - X * raise = Z := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [raise, X, Z, Matrix.mul_apply, Fin.sum_univ_two]

theorem Z_lower : Z * lower = -lower * Z := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [lower, Z, Matrix.mul_apply, Fin.sum_univ_two]

theorem Z_raise : Z * raise = -raise * Z := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [raise, Z, Matrix.mul_apply, Fin.sum_univ_two]

@[simp] theorem Y_conjTranspose : Y.conjTranspose = Y := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Y, Matrix.conjTranspose_apply]

@[simp] theorem Y_sq : Y * Y = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [Y, Matrix.mul_apply, Fin.sum_univ_two]

@[simp] theorem lower_sq : lower * lower = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [lower, Matrix.mul_apply, Fin.sum_univ_two]

@[simp] theorem raise_sq : raise * raise = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [raise, Matrix.mul_apply, Fin.sum_univ_two]

theorem lower_raise_car : lower * raise + raise * lower = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [lower, raise, Matrix.mul_apply, Fin.sum_univ_two]

theorem lower_add_raise : lower + raise = X := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [lower, raise, X]

theorem lower_eq_pauli : lower = (1 / 2 : ℂ) • (X - Complex.I • Y) := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [lower, X, Y]

theorem raise_mul_Z : raise * Z = -raise := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [raise, Z, Matrix.mul_apply, Fin.sum_univ_two]

theorem Y_eq_ladder : Y = Complex.I • (lower - raise) := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [Y, lower, raise]

variable {ι : Type*} [Fintype ι] [LinearOrder ι]

/-- Local Z factors strictly before the chosen site. -/
def prefixFactors (j i : ι) : Local := if i < j then Z else 1

/-- A Jordan–Wigner prefixFactors with the supplied endpoint matrix. -/
def string (j : ι) (A : Local) : Operator ι := tensor (Function.update (prefixFactors j) j A)

def annihilate (j : ι) : Operator ι := string j lower

def create (j : ι) : Operator ι := string j raise

/-- Parity of the initial segment ending at p, with spectator identities after p. -/
def parity (p : ι) : Operator ι := tensor (fun i ↦ if i ≤ p then Z else 1)

theorem parity_eq_string (p : ι) : parity p = string p Z := by
  unfold parity string
  congr 1
  funext i
  by_cases h : i = p
  · subst i
    simp
  · by_cases hl : i < p
    · simp [Function.update_of_ne h, prefixFactors, hl, hl.le]
    · have hnot : ¬ i ≤ p := by simpa [lt_iff_le_and_ne, h] using hl
      simp [Function.update_of_ne h, prefixFactors, hl, hnot]

theorem string_add (j : ι) (A B : Local) : string j (A + B) = string j A + string j B :=
  tensor_update_add _ _ _ _

theorem string_sub (j : ι) (A B : Local) : string j (A - B) = string j A - string j B :=
  tensor_update_sub _ _ _ _

theorem string_neg (j : ι) (A : Local) : string j (-A) = -string j A :=
  tensor_update_neg _ _ _

theorem string_smul (j : ι) (z : ℂ) (A : Local) : string j (z • A) = z • string j A :=
  tensor_update_smul _ _ _ _

theorem string_mul_onSite (j : ι) (A B : Local) :
    string j A * onSite j B = string j (A * B) := by
  rw [string, tensor_mul_onSite]
  simp only [Function.update_self, Function.update_idem, string]

theorem onSite_mul_string (j : ι) (A B : Local) :
    onSite j B * string j A = string j (B * A) := by
  rw [string, onSite_mul_tensor]
  simp only [Function.update_self, Function.update_idem, string]

theorem string_conjTranspose (j : ι) (A : Local) :
    (string j A).conjTranspose = string j A.conjTranspose := by
  rw [string, tensor_conjTranspose, string]
  congr 1
  funext i
  by_cases h : i = j
  · subst i
    simp
  · simp only [Function.update_of_ne h, prefixFactors]
    split <;> simp

@[simp] theorem annihilate_conjTranspose (j : ι) :
    (annihilate j).conjTranspose = create j := by
  simp [annihilate, create, string_conjTranspose]

@[simp] theorem create_conjTranspose (j : ι) :
    (create j).conjTranspose = annihilate j := by
  simp [annihilate, create, string_conjTranspose]

/-- The last-site annihilator has commutator minus active parity with Pauli X. -/
theorem endpoint_annihilate_commutator (j : ι) :
    annihilate j * onSite j X - onSite j X * annihilate j = -parity j := by
  rw [annihilate, string_mul_onSite, onSite_mul_string, ← string_sub,
    lower_commutator_X, string_neg, parity_eq_string]

/-- The last-site creator has commutator plus active parity with Pauli X. -/
theorem endpoint_create_commutator (j : ι) :
    create j * onSite j X - onSite j X * create j = parity j := by
  rw [create, string_mul_onSite, onSite_mul_string, ← string_sub,
    raise_commutator_X, parity_eq_string]

theorem string_commute_later {i j : ι} (h : i < j) (A B : Local) :
    Commute (string i A) (onSite j B) := by
  apply tensor_commute_onSite
  have hji : j ≠ i := ne_of_gt h
  simp [Function.update_of_ne hji, prefixFactors, not_lt_of_ge h.le, Commute]

/-- Every earlier Jordan–Wigner string commutes with the endpoint Pauli X. -/
theorem annihilate_commute_later {i j : ι} (h : i < j) :
    Commute (annihilate i) (onSite j X) := string_commute_later h _ _

theorem create_commute_later {i j : ι} (h : i < j) :
    Commute (create i) (onSite j X) := string_commute_later h _ _

@[simp] theorem parity_conjTranspose (p : ι) : (parity p).conjTranspose = parity p := by
  rw [parity_eq_string, string_conjTranspose, Z_conjTranspose]

@[simp] theorem parity_sq (p : ι) : parity p * parity p = 1 := by
  rw [parity, tensor_mul]
  convert (tensor_one (ι := ι)) using 1
  congr 1
  funext i
  split <;> simp

theorem parity_unitary (p : ι) : (parity p).conjTranspose * parity p = 1 := by
  rw [parity_conjTranspose, parity_sq]

/-- Active parity anticommutes with a Jordan–Wigner string whose endpoint
matrix anticommutes with local Z. -/
theorem parity_string_anticommute {j p : ι} (hjp : j ≤ p) (A : Local)
    (hA : Z * A = -(A * Z)) :
    parity p * string j A = -(string j A * parity p) := by
  let f : ι → Local := fun i ↦
    (Function.update (prefixFactors j) j A i) * (if i ≤ p then Z else 1)
  have hf : f j = A * Z := by simp [f, hjp]
  have hleft : (fun i ↦ (if i ≤ p then Z else 1) *
      Function.update (prefixFactors j) j A i) = Function.update f j (-(A * Z)) := by
    funext i
    by_cases h : i = j
    · subst i
      simp [hjp, hA]
    · simp only [Function.update_of_ne h, f, prefixFactors]
      split <;> split <;> simp
  rw [parity, string, tensor_mul, hleft, tensor_update_neg]
  congr 1
  rw [← hf, Function.update_eq_self, tensor_mul]

theorem parity_annihilate_anticommute {j p : ι} (hjp : j ≤ p) :
    parity p * annihilate j = -(annihilate j * parity p) := by
  exact parity_string_anticommute hjp lower (by simpa only [neg_mul] using Z_lower)

theorem parity_create_anticommute {j p : ι} (hjp : j ≤ p) :
    parity p * create j = -(create j * parity p) := by
  exact parity_string_anticommute hjp raise (by simpa only [neg_mul] using Z_raise)

/-- Products of two active odd operators preserve parity. -/
theorem parity_commutes_product (P A B : Operator ι)
    (hA : P * A = -(A * P)) (hB : P * B = -(B * P)) : Commute P (A * B) := by
  change P * (A * B) = (A * B) * P
  calc
    P * (A * B) = (P * A) * B := (mul_assoc _ _ _).symm
    _ = -(A * P) * B := by rw [hA]
    _ = A * (-(P * B)) := by noncomm_ring
    _ = A * (B * P) := by rw [hB, neg_neg]
    _ = (A * B) * P := (mul_assoc _ _ _).symm

/-- Every hopping monomial within the active segment preserves its parity. -/
theorem parity_commutes_hopping {i j p : ι} (hi : i ≤ p) (hj : j ≤ p) :
    Commute (parity p) (create i * annihilate j) :=
  parity_commutes_product _ _ _ (parity_create_anticommute hi)
    (parity_annihilate_anticommute hj)

/-- An arbitrary finite weighted sum of active hopping monomials preserves parity. -/
theorem parity_commutes_quadratic (p : ι) (K : ι → ι → ℂ) :
    Commute (parity p)
      (∑ i ∈ Finset.univ.filter (fun i ↦ i ≤ p),
        ∑ j ∈ Finset.univ.filter (fun j ↦ j ≤ p), K i j • (create i * annihilate j)) := by
  apply Commute.sum_right
  intro i hi
  apply Commute.sum_right
  intro j hj
  exact (parity_commutes_hopping (Finset.mem_filter.mp hi).2
    (Finset.mem_filter.mp hj).2).smul_right (K i j)

/-- Multiplication of equal-prefix strings cancels every Z factor. -/
theorem string_mul_same (j : ι) (A B : Local) :
    string j A * string j B = onSite j (A * B) := by
  rw [string, string, tensor_mul, onSite]
  congr 1
  funext i
  by_cases h : i = j
  · subst i
    simp
  · simp only [Function.update_of_ne h, prefixFactors]
    split <;> simp

/-- Strings at distinct ordered sites anticommute when the earlier endpoint
matrix anticommutes with Z. -/
theorem string_anticommute_of_lt {i j : ι} (hij : i < j) (A B : Local)
    (hA : A * Z = -(Z * A)) :
    string i A * string j B = -(string j B * string i A) := by
  apply tensor_anticommute_at _ _ i
  · simpa [Function.update_of_ne (ne_of_lt hij), prefixFactors, hij] using hA
  · intro k hki
    by_cases hkj : k = j
    · subst k
      simp [Function.update_of_ne hki, prefixFactors, not_lt_of_ge hij.le]
    · simp only [Function.update_of_ne hki, Function.update_of_ne hkj, prefixFactors]
      split <;> split <;> simp

@[simp] theorem annihilate_sq (i : ι) : annihilate i * annihilate i = 0 := by
  rw [annihilate, string_mul_same, lower_sq, onSite_zero]

@[simp] theorem create_sq (i : ι) : create i * create i = 0 := by
  rw [create, string_mul_same, raise_sq, onSite_zero]

theorem annihilate_create_same (i : ι) :
    annihilate i * create i + create i * annihilate i = 1 := by
  rw [annihilate, create, string_mul_same, string_mul_same, ← onSite_add,
    lower_raise_car, onSite_one]

theorem annihilate_anticommute (i j : ι) :
    annihilate i * annihilate j = -(annihilate j * annihilate i) := by
  rcases lt_trichotomy i j with hij | hij | hij
  · exact string_anticommute_of_lt hij lower lower (by
      have h := Z_lower
      rw [neg_mul] at h
      simpa only [neg_neg, annihilate, create] using (congrArg Neg.neg h).symm)
  · subst j
    simp
  · have h := string_anticommute_of_lt hij lower lower (by
      have h := Z_lower
      rw [neg_mul] at h
      simpa only [neg_neg, annihilate, create] using (congrArg Neg.neg h).symm)
    simpa only [neg_neg, annihilate, create] using (congrArg Neg.neg h).symm

theorem annihilate_create_of_ne {i j : ι} (hij : i ≠ j) :
    annihilate i * create j = -(create j * annihilate i) := by
  rcases lt_or_gt_of_ne hij with h | h
  · exact string_anticommute_of_lt h lower raise (by
      have h := Z_lower
      rw [neg_mul] at h
      simpa only [neg_neg, annihilate, create] using (congrArg Neg.neg h).symm)
  · have h := string_anticommute_of_lt h raise lower (by
      have h := Z_raise
      rw [neg_mul] at h
      simpa only [neg_neg, annihilate, create] using (congrArg Neg.neg h).symm)
    simpa only [neg_neg, annihilate, create] using (congrArg Neg.neg h).symm

/-- The full canonical anticommutation identity in the concrete product basis. -/
theorem canonical_anticommutation (i j : ι) :
    annihilate i * create j + create j * annihilate i = if i = j then 1 else 0 := by
  by_cases hij : i = j
  · subst j
    simp [annihilate_create_same]
  · rw [ite_eq_right hij, annihilate_create_of_ne hij, neg_add_cancel]

/-- A quadratic fermion Hamiltonian, represented by explicit qubit matrices. -/
def quadratic (K : Matrix ι ι ℂ) : Operator ι :=
  ∑ i, ∑ j, K i j • (create i * annihilate j)

/-- The CAR reduce the commutator of one hopping monomial exactly. -/
theorem hopping_commutator (i j l : ι) :
    (create i * annihilate j) * annihilate l -
      annihilate l * (create i * annihilate j) =
        if i = l then -annihilate j else 0 := by
  have hanti : annihilate j * annihilate l + annihilate l * annihilate j = 0 := by
    rw [annihilate_anticommute j l, neg_add_cancel]
  have hcar : create i * annihilate l + annihilate l * create i =
      if l = i then 1 else 0 := by
    rw [add_comm, canonical_anticommutation]
  calc
    (create i * annihilate j) * annihilate l -
        annihilate l * (create i * annihilate j) =
        create i * (annihilate j * annihilate l + annihilate l * annihilate j) -
          (create i * annihilate l + annihilate l * create i) * annihilate j := by
      noncomm_ring
    _ = -(if l = i then 1 else 0) * annihilate j := by rw [hanti, hcar]; simp
    _ = if i = l then -annihilate j else 0 := by
      by_cases h : i = l <;> simp [h, Ne.symm]

/-- The exact negative single-particle commutator closure for arbitrary
coefficient matrices, derived from the concrete Jordan–Wigner CAR. -/
theorem quadratic_commutator_closure (K : Matrix ι ι ℂ) (l : ι) :
    quadratic K * annihilate l - annihilate l * quadratic K =
      -(∑ j, K l j • annihilate j) := by
  unfold quadratic
  simp only [Finset.sum_mul, Finset.mul_sum, ← Finset.sum_sub_distrib]
  simp only [smul_mul_assoc, mul_smul_comm, ← smul_sub, hopping_commutator]
  simp only [smul_ite, smul_neg, smul_zero, Finset.sum_ite_irrel, Finset.sum_const_zero]
  simp

theorem quadratic_conjTranspose (K : Matrix ι ι ℂ) :
    (quadratic K).conjTranspose = quadratic K.conjTranspose := by
  unfold quadratic
  simp only [Matrix.conjTranspose_sum, Matrix.conjTranspose_smul,
    Matrix.conjTranspose_mul, annihilate_conjTranspose, create_conjTranspose,
    Matrix.conjTranspose_apply]
  rw [Finset.sum_comm]

theorem quadratic_isHermitian {K : Matrix ι ι ℂ} (hK : K.IsHermitian) :
    (quadratic K).IsHermitian := by
  change (quadratic K).conjTranspose = quadratic K
  rw [quadratic_conjTranspose, hK.eq]

theorem quadratic_commutes_parity (K : Matrix ι ι ℂ) (p : ι)
    (hK : ∀ i j, K i j ≠ 0 → i ≤ p ∧ j ≤ p) :
    Commute (quadratic K) (parity p) := by
  apply Commute.symm
  unfold quadratic
  apply Commute.sum_right
  intro i hi
  apply Commute.sum_right
  intro j hj
  by_cases h : K i j = 0
  · simp [h, Commute]
  · exact (parity_commutes_hopping (hK i j h).1 (hK i j h).2).smul_right (K i j)

/-- A general evolved Majorana probe once its coefficient row is known. -/
def probe (u : ι → ℂ) : Operator ι :=
  (∑ i, u i • annihilate i) + ∑ i, star (u i) • create i

/-- All coefficients before the endpoint drop out of the endpoint commutator;
coefficients after it vanish by the stated support condition. -/
theorem probe_endpoint_commutator (u : ι → ℂ) (p : ι)
    (hu : ∀ i, p < i → u i = 0) :
    probe u * onSite p X - onSite p X * probe u =
      (star (u p) - u p) • parity p := by
  have ha (i : ι) :
      (u i • annihilate i) * onSite p X - onSite p X * (u i • annihilate i) =
        if i = p then (-u p) • parity p else 0 := by
    rw [smul_mul_assoc, mul_smul_comm, ← smul_sub]
    rcases lt_trichotomy i p with h | h | h
    · rw [(annihilate_commute_later h).eq, sub_self, smul_zero,
        ite_eq_right (ne_of_lt h)]
    · subst i
      simp [endpoint_annihilate_commutator]
    · simp [hu i h, ne_of_gt h]
  have hc (i : ι) :
      (star (u i) • create i) * onSite p X - onSite p X * (star (u i) • create i) =
        if i = p then star (u p) • parity p else 0 := by
    rw [smul_mul_assoc, mul_smul_comm, ← smul_sub]
    rcases lt_trichotomy i p with h | h | h
    · rw [(create_commute_later h).eq, sub_self, smul_zero,
        ite_eq_right (ne_of_lt h)]
    · subst i
      simp [endpoint_create_commutator]
    · simp [hu i h, ne_of_gt h]
  unfold probe
  calc
    ((∑ i, u i • annihilate i) + ∑ i, star (u i) • create i) * onSite p X -
        onSite p X * ((∑ i, u i • annihilate i) + ∑ i, star (u i) • create i) =
        ((∑ i, u i • annihilate i) * onSite p X -
          onSite p X * (∑ i, u i • annihilate i)) +
        ((∑ i, star (u i) • create i) * onSite p X -
          onSite p X * (∑ i, star (u i) • create i)) := by noncomm_ring
    _ = (-u p) • parity p + star (u p) • parity p := by
      simp only [Finset.sum_mul, Finset.mul_sum, ← Finset.sum_sub_distrib, ha, hc]
      simp
    _ = (star (u p) - u p) • parity p := by rw [← add_smul]; congr 1; ring

/-- For an imaginary endpoint amplitude the commutator is exactly minus twice
that amplitude times the conserved active parity. -/
theorem imaginary_probe_endpoint_commutator (u : ι → ℂ) (p : ι)
    (hu : ∀ i, p < i → u i = 0) (hp : star (u p) = -u p) :
    probe u * onSite p X - onSite p X * probe u = (-2 * u p) • parity p := by
  rw [probe_endpoint_commutator u p hu, hp]
  congr 1
  ring

/-- The first Jordan–Wigner prefix is empty. -/
theorem string_at_minimum (j : ι) (hmin : ∀ i, ¬i < j) (A : Local) :
    string j A = onSite j A := by
  unfold string onSite
  congr 2
  funext i
  simp [prefixFactors, hmin i]

theorem first_probe_eq_onSite (j : ι) (hmin : ∀ i, ¬i < j) :
    annihilate j + create j = onSite j X := by
  rw [annihilate, create, ← string_add, lower_add_raise, string_at_minimum j hmin]

/-- For adjacent sites the Jordan–Wigner strings cancel, leaving the
negative local raising/lowering product dictated by our convention. -/
theorem neighbor_hopping_product {i j : ι} (hij : i < j)
    (hgap : ∀ k, i < k → k < j → False) :
    create i * annihilate j = -(onSite i raise * onSite j lower) := by
  let f : ι → Local := fun k ↦
    Function.update (fun _ : ι ↦ (1 : Local)) i raise k *
      Function.update (fun _ : ι ↦ (1 : Local)) j lower k
  have hf : f i = raise := by simp [f, Function.update_of_ne (ne_of_lt hij)]
  have heq : (fun k ↦ Function.update (prefixFactors i) i raise k *
      Function.update (prefixFactors j) j lower k) = Function.update f i (-raise) := by
    funext k
    by_cases hki : k = i
    · subst k
      simp [Function.update_of_ne (ne_of_lt hij), prefixFactors, hij, raise_mul_Z]
    · by_cases hkj : k = j
      · subst k
        simp [Function.update_of_ne hki, prefixFactors, not_lt_of_ge hij.le, f]
      · by_cases hklt : k < i
        · have hkjlt : k < j := hklt.trans hij
          simp [Function.update_of_ne hki, Function.update_of_ne hkj,
            prefixFactors, hklt, hkjlt, f]
        · have hikt : i < k := lt_of_le_of_ne (le_of_not_gt hklt) (Ne.symm hki)
          have hnot : ¬ k < j := fun h ↦ hgap k hikt h
          simp [Function.update_of_ne hki, Function.update_of_ne hkj,
            prefixFactors, hklt, hnot, f]
  rw [create, annihilate, string, string, tensor_mul, heq, tensor_update_neg]
  have hup : Function.update f i raise = f := by rw [← hf, Function.update_eq_self]
  rw [hup]
  congr 1
  rw [onSite, onSite, tensor_mul]

/-- The reverse adjacent hopping term is the adjoint of the forward term. -/
theorem neighbor_hopping_reverse {i j : ι} (hij : i < j)
    (hgap : ∀ k, i < k → k < j → False) :
    create j * annihilate i = -(onSite i lower * onSite j raise) := by
  have h := congrArg Matrix.conjTranspose (neighbor_hopping_product hij hgap)
  simp only [Matrix.conjTranspose_mul, Matrix.conjTranspose_neg,
    annihilate_conjTranspose, create_conjTranspose, onSite_conjTranspose,
    lower_conjTranspose, raise_conjTranspose] at h
  rw [(onSite_commute_of_ne (ne_of_gt hij) raise lower).eq] at h
  exact h

/-- The local XX+YY exchange written in raising/lowering matrices. -/
theorem pauli_exchange_eq_ladder (i j : ι) :
    onSite i X * onSite j X + onSite i Y * onSite j Y =
      (2 : ℂ) • (onSite i raise * onSite j lower + onSite i lower * onSite j raise) := by
  rw [← lower_add_raise, Y_eq_ladder]
  simp only [onSite_add, onSite_sub, onSite_smul, smul_mul_assoc, mul_smul_comm,
    smul_smul, Complex.I_mul_I, neg_one_smul, two_smul]
  noncomm_ring

/-- The exact nearest-neighbor Jordan–Wigner/Pauli Hamiltonian identity. -/
theorem neighbor_hopping_eq_pauli {i j : ι} (hij : i < j)
    (hgap : ∀ k, i < k → k < j → False) :
    create i * annihilate j + create j * annihilate i =
      (-1 / 2 : ℂ) • (onSite i X * onSite j X + onSite i Y * onSite j Y) := by
  rw [neighbor_hopping_product hij hgap, neighbor_hopping_reverse hij hgap,
    pauli_exchange_eq_ladder, smul_smul]
  norm_num

/-- Consecutive finite indices satisfy the no-intermediate-site hypothesis. -/
theorem fin_neighbor_hopping_eq_pauli {N : ℕ} (k : Fin N) :
    create k.castSucc * annihilate k.succ + create k.succ * annihilate k.castSucc =
      (-1 / 2 : ℂ) •
        (onSite k.castSucc X * onSite k.succ X + onSite k.castSucc Y * onSite k.succ Y) := by
  apply neighbor_hopping_eq_pauli
  · exact Fin.castSucc_lt_succ
  · intro l hkl hlk
    have h1 : k.val < l.val := hkl
    have h2 : l.val < k.val + 1 := hlk
    omega

end
end PC3084.JordanWigner

#print axioms PC3084.JordanWigner.canonical_anticommutation
#print axioms PC3084.JordanWigner.quadratic_commutator_closure
#print axioms PC3084.JordanWigner.quadratic_isHermitian
#print axioms PC3084.JordanWigner.parity_unitary
#print axioms PC3084.JordanWigner.quadratic_commutes_parity
#print axioms PC3084.JordanWigner.endpoint_annihilate_commutator
#print axioms PC3084.JordanWigner.endpoint_create_commutator
#print axioms PC3084.JordanWigner.probe_endpoint_commutator
#print axioms PC3084.JordanWigner.imaginary_probe_endpoint_commutator
#print axioms PC3084.JordanWigner.first_probe_eq_onSite
#print axioms PC3084.JordanWigner.fin_neighbor_hopping_eq_pauli
