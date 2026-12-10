import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Basic.Complex.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NoncommRing

/-!
# Concrete qubit Jordan-Wigner identities for the transfer construction

All operators below are actual finite complex matrices on recursively tensorized
qubits. This file proves the endpoint commutator and parity-conservation steps.
It does not assume or prove the engineered matrix-exponential transfer formula.
-/

open Matrix Kronecker
open scoped BigOperators

namespace PC3084.SpinTransfer

noncomputable section

@[reducible] def Qubits : ℕ → Type
  | 0 => PUnit
  | n + 1 => Qubits n × Fin 2

instance qubitsFintype : (n : ℕ) → Fintype (Qubits n)
  | 0 => inferInstanceAs (Fintype PUnit)
  | n + 1 => by
      change Fintype (Qubits n × Fin 2)
      letI := qubitsFintype n
      infer_instance

instance qubitsDecidableEq : (n : ℕ) → DecidableEq (Qubits n)
  | 0 => inferInstanceAs (DecidableEq PUnit)
  | n + 1 => by
      change DecidableEq (Qubits n × Fin 2)
      letI := qubitsDecidableEq n
      infer_instance

instance qubitsNonempty : (n : ℕ) → Nonempty (Qubits n)
  | 0 => inferInstanceAs (Nonempty PUnit)
  | n + 1 => by
      change Nonempty (Qubits n × Fin 2)
      letI := qubitsNonempty n
      infer_instance

abbrev Op (n : ℕ) := Matrix (Qubits n) (Qubits n) ℂ
abbrev OneQubit := Matrix (Fin 2) (Fin 2) ℂ

def pauliX : OneQubit := !![0, 1; 1, 0]
def pauliZ : OneQubit := !![1, 0; 0, -1]
def lower : OneQubit := !![0, 0; 1, 0]
def upper : OneQubit := !![0, 1; 0, 0]

lemma lower_star : lowerᴴ = upper := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [lower, upper]

lemma pauliX_star : pauliXᴴ = pauliX := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [pauliX]

lemma pauliZ_star : pauliZᴴ = pauliZ := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [pauliZ]

lemma pauliX_sq : pauliX * pauliX = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliX, Matrix.mul_apply, Fin.sum_univ_two]

lemma pauliZ_sq : pauliZ * pauliZ = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma lower_pauliX_comm : lower * pauliX - pauliX * lower = -pauliZ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [lower, pauliX, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma upper_pauliX_comm : upper * pauliX - pauliX * upper = pauliZ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [upper, pauliX, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma lower_parity_anti : lower * pauliZ = -(pauliZ * lower) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [lower, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma lower_sq : lower * lower = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [lower, Matrix.mul_apply, Fin.sum_univ_two]

lemma lower_upper_car : lower * upper + upper * lower = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [lower, upper, Matrix.mul_apply, Fin.sum_univ_two]

lemma lower_add_upper : lower + upper = pauliX := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [lower, upper, pauliX]

lemma upper_mul_pauliZ : upper * pauliZ = -upper := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [upper, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma pauliZ_mul_lower : pauliZ * lower = -lower := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [lower, pauliZ, Matrix.mul_apply, Fin.sum_univ_two]

lemma tensor_sub_right {α β : Type*} (A : Matrix α α ℂ) (B C : Matrix β β ℂ) :
    A ⊗ₖ (B - C) = A ⊗ₖ B - A ⊗ₖ C := by
  ext i j
  simp [Matrix.kroneckerMap_apply, mul_sub]

lemma tensor_neg_right {α β : Type*} (A : Matrix α α ℂ) (B : Matrix β β ℂ) :
    A ⊗ₖ (-B) = -(A ⊗ₖ B) := by
  ext i j
  simp [Matrix.kroneckerMap_apply]

lemma tensor_neg_left {α β : Type*} (A : Matrix α α ℂ) (B : Matrix β β ℂ) :
    (-A) ⊗ₖ B = -(A ⊗ₖ B) := by
  ext i j
  simp [Matrix.kroneckerMap_apply]

def parity : (n : ℕ) → Op n
  | 0 => 1
  | n + 1 => parity n ⊗ₖ pauliZ

def endpointX (n : ℕ) : Op (n + 1) := (1 : Op n) ⊗ₖ pauliX

/-- A one-site matrix tensored with identities on every other site. -/
def onSite : (n : ℕ) → Fin n → OneQubit → Op n
  | 0, i, _ => Fin.elim0 i
  | n + 1, i, A => Fin.lastCases
      ((1 : Op n) ⊗ₖ A)
      (fun j => onSite n j A ⊗ₖ (1 : OneQubit)) i

@[simp] lemma onSite_last (n : ℕ) (A : OneQubit) :
    onSite (n + 1) (Fin.last n) A = (1 : Op n) ⊗ₖ A := by
  simp [onSite]

@[simp] lemma onSite_castSucc (n : ℕ) (i : Fin n) (A : OneQubit) :
    onSite (n + 1) i.castSucc A = onSite n i A ⊗ₖ (1 : OneQubit) := by
  simp [onSite]

theorem onSite_one (n : ℕ) (i : Fin n) : onSite n i 1 = 1 := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) i
      · rw [onSite_last, Matrix.one_kronecker_one]
      · rw [onSite_castSucc, ih j, Matrix.one_kronecker_one]

theorem onSite_mul (n : ℕ) (i : Fin n) (A B : OneQubit) :
    onSite n i (A * B) = onSite n i A * onSite n i B := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) i
      · simp only [onSite_last, ← Matrix.mul_kronecker_mul, Matrix.one_mul]
      · simp only [onSite_castSucc, ← Matrix.mul_kronecker_mul, Matrix.one_mul, ih j]

theorem onSite_star (n : ℕ) (i : Fin n) (A : OneQubit) :
    (onSite n i A)ᴴ = onSite n i Aᴴ := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) i
      · simp only [onSite_last, Matrix.conjTranspose_kronecker, Matrix.conjTranspose_one]
      · simp only [onSite_castSucc, Matrix.conjTranspose_kronecker,
          Matrix.conjTranspose_one, ih j]

theorem onSite_commutes_of_ne (n : ℕ) (i j : Fin n) (hij : i ≠ j) (A B : OneQubit) :
    onSite n i A * onSite n j B = onSite n j B * onSite n i A := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      revert j
      refine Fin.lastCases ?_ (fun a => ?_) i
      · intro j
        refine Fin.lastCases ?_ (fun b => ?_) j
        · intro h
          exact (h rfl).elim
        · intro _
          simp only [onSite_last, onSite_castSucc, ← Matrix.mul_kronecker_mul,
            Matrix.one_mul, Matrix.mul_one]
      · intro j
        refine Fin.lastCases ?_ (fun b => ?_) j
        · intro _
          simp only [onSite_last, onSite_castSucc, ← Matrix.mul_kronecker_mul,
            Matrix.one_mul, Matrix.mul_one]
        · intro h
          have hab : a ≠ b := fun heq => h (congrArg Fin.castSucc heq)
          simp only [onSite_castSucc, ← Matrix.mul_kronecker_mul, Matrix.one_mul, ih a b hab]

def annihilator : (n : ℕ) → Fin n → Op n
  | 0, i => Fin.elim0 i
  | n + 1, i => Fin.lastCases
      (parity n ⊗ₖ lower)
      (fun j => annihilator n j ⊗ₖ (1 : OneQubit)) i

def creator (n : ℕ) (i : Fin n) : Op n := (annihilator n i)ᴴ

@[simp] lemma annihilator_last (n : ℕ) :
    annihilator (n + 1) (Fin.last n) = parity n ⊗ₖ lower := by
  simp [annihilator]

@[simp] lemma annihilator_castSucc (n : ℕ) (i : Fin n) :
    annihilator (n + 1) i.castSucc = annihilator n i ⊗ₖ (1 : OneQubit) := by
  simp [annihilator]

lemma parity_star (n : ℕ) : (parity n)ᴴ = parity n := by
  induction n with
  | zero => simp [parity]
  | succ n ih => simp only [parity, Matrix.conjTranspose_kronecker, ih, pauliZ_star]

lemma parity_sq (n : ℕ) : parity n * parity n = 1 := by
  induction n with
  | zero => simp [parity]
  | succ n ih =>
      change (parity n ⊗ₖ pauliZ) * (parity n ⊗ₖ pauliZ) = 1
      rw [← Matrix.mul_kronecker_mul, ih, pauliZ_sq, Matrix.one_kronecker_one]

lemma endpointX_star (n : ℕ) : (endpointX n)ᴴ = endpointX n := by
  simp [endpointX, Matrix.conjTranspose_kronecker, pauliX_star]

lemma endpointX_sq (n : ℕ) : endpointX n * endpointX n = 1 := by
  unfold endpointX
  rw [← Matrix.mul_kronecker_mul, Matrix.one_mul, pauliX_sq, Matrix.one_kronecker_one]

def comm {n : ℕ} (A B : Op n) : Op n := A * B - B * A

/-- Earlier Jordan-Wigner strings do not reach the final site. -/
theorem earlier_endpoint_commutes (n : ℕ) (i : Fin n) :
    comm (annihilator (n + 1) i.castSucc) (endpointX n) = 0 := by
  simp only [comm, annihilator_castSucc, endpointX, ← Matrix.mul_kronecker_mul,
    Matrix.mul_one, Matrix.one_mul, sub_self]

/-- The final Jordan-Wigner string produces the actual full-chain parity matrix. -/
theorem last_endpoint_commutator (n : ℕ) :
    comm (annihilator (n + 1) (Fin.last n)) (endpointX n) = -parity (n + 1) := by
  simp only [comm, annihilator_last, endpointX, ← Matrix.mul_kronecker_mul,
    Matrix.mul_one, Matrix.one_mul]
  rw [← tensor_sub_right, lower_pauliX_comm, tensor_neg_right]
  rfl

theorem annihilator_endpoint_commutator (n : ℕ) (i : Fin (n + 1)) :
    comm (annihilator (n + 1) i) (endpointX n) =
      if i = Fin.last n then -parity (n + 1) else 0 := by
  refine Fin.lastCases ?_ (fun j => ?_) i
  · rw [if_pos rfl]
    exact last_endpoint_commutator n
  · rw [if_neg (Fin.castSucc_ne_last j)]
    exact earlier_endpoint_commutes n j

lemma comm_star {n : ℕ} (A B : Op n) :
    (comm A B)ᴴ = -(comm Aᴴ Bᴴ) := by
  simp only [comm, Matrix.conjTranspose_sub, Matrix.conjTranspose_mul]
  noncomm_ring

theorem creator_endpoint_commutator (n : ℕ) (i : Fin (n + 1)) :
    comm (creator (n + 1) i) (endpointX n) =
      if i = Fin.last n then parity (n + 1) else 0 := by
  have h := congrArg Matrix.conjTranspose (annihilator_endpoint_commutator n i)
  rw [comm_star, endpointX_star] at h
  by_cases hi : i = Fin.last n
  · rw [if_pos hi] at h ⊢
    rw [Matrix.conjTranspose_neg, parity_star (n + 1)] at h
    exact neg_injective h
  · rw [if_neg hi] at h ⊢
    rw [Matrix.conjTranspose_zero] at h
    simpa only [creator, neg_eq_zero] using h

/-- Every concrete Jordan-Wigner annihilator anticommutes with full parity. -/
theorem annihilator_parity_anticommute (n : ℕ) (i : Fin n) :
    annihilator n i * parity n = -(parity n * annihilator n i) := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) i
      · rw [annihilator_last]
        change (parity n ⊗ₖ lower) * (parity n ⊗ₖ pauliZ) =
          -((parity n ⊗ₖ pauliZ) * (parity n ⊗ₖ lower))
        rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
          lower_parity_anti, tensor_neg_right]
      · rw [annihilator_castSucc]
        change (annihilator n j ⊗ₖ (1 : OneQubit)) * (parity n ⊗ₖ pauliZ) =
          -((parity n ⊗ₖ pauliZ) * (annihilator n j ⊗ₖ (1 : OneQubit)))
        rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
          Matrix.one_mul, Matrix.mul_one, ih j, tensor_neg_left]

theorem creator_parity_anticommute (n : ℕ) (i : Fin n) :
    creator n i * parity n = -(parity n * creator n i) := by
  have h := congrArg Matrix.conjTranspose (annihilator_parity_anticommute n i)
  simp only [Matrix.conjTranspose_mul, Matrix.conjTranspose_neg, parity_star] at h
  simpa only [creator, neg_neg] using (congrArg Neg.neg h).symm

lemma product_commutes_of_anticommute {n : ℕ} (A B P : Op n)
    (hA : A * P = -(P * A)) (hB : B * P = -(P * B)) :
    (A * B) * P = P * (A * B) := by
  rw [mul_assoc, hB, mul_neg, ← mul_assoc, hA, neg_mul, neg_neg, mul_assoc]

def hopping (n : ℕ) (i j : Fin n) : Op n :=
  creator n i * annihilator n j + creator n j * annihilator n i

/-- Number-conserving hopping on any two sites commutes with the actual parity. -/
theorem hopping_parity_commutes (n : ℕ) (i j : Fin n) :
    hopping n i j * parity n = parity n * hopping n i j := by
  unfold hopping
  rw [add_mul, mul_add,
    product_commutes_of_anticommute _ _ _
      (creator_parity_anticommute n i) (annihilator_parity_anticommute n j),
    product_commutes_of_anticommute _ _ _
      (creator_parity_anticommute n j) (annihilator_parity_anticommute n i)]

theorem hopping_hermitian (n : ℕ) (i j : Fin n) :
    (hopping n i j)ᴴ = hopping n i j := by
  simp only [hopping, creator, Matrix.conjTranspose_add,
    Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
  exact add_comm _ _

/-- A real-coupling open chain on `n+1` qubits; coefficients are not yet fixed
to the engineered square-root profile. -/
def chainHamiltonian (n : ℕ) (w : Fin n → ℝ) : Op (n + 1) :=
  ∑ i, (w i : ℂ) • hopping (n + 1) i.castSucc i.succ

theorem chainHamiltonian_hermitian (n : ℕ) (w : Fin n → ℝ) :
    (chainHamiltonian n w)ᴴ = chainHamiltonian n w := by
  unfold chainHamiltonian
  rw [Matrix.conjTranspose_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [Matrix.conjTranspose_smul, hopping_hermitian]
  simp

theorem chainHamiltonian_parity_commutes (n : ℕ) (w : Fin n → ℝ) :
    chainHamiltonian n w * parity (n + 1) = parity (n + 1) * chainHamiltonian n w := by
  simp only [chainHamiltonian, Finset.sum_mul, Finset.mul_sum,
    smul_mul_assoc, mul_smul_comm]
  apply Finset.sum_congr rfl
  intro i _
  rw [hopping_parity_commutes]

@[simp] lemma creator_last (n : ℕ) :
    creator (n + 1) (Fin.last n) = parity n ⊗ₖ upper := by
  unfold creator
  rw [annihilator_last, Matrix.conjTranspose_kronecker, parity_star, lower_star]

@[simp] lemma creator_castSucc (n : ℕ) (i : Fin n) :
    creator (n + 1) i.castSucc = creator n i ⊗ₖ (1 : OneQubit) := by
  unfold creator
  rw [annihilator_castSucc, Matrix.conjTranspose_kronecker, Matrix.conjTranspose_one]

/-- Jordan-Wigner strings cancel on an adjacent pair. Thus each chain term is
an explicitly two-site exchange, despite its fermionic presentation. -/
theorem nearest_hopping_is_two_site (n : ℕ) (i : Fin n) :
    hopping (n + 1) i.castSucc i.succ =
      -(onSite (n + 1) i.castSucc upper * onSite (n + 1) i.succ lower +
        onSite (n + 1) i.castSucc lower * onSite (n + 1) i.succ upper) := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun j => ?_) i
      · simp only [Fin.succ_last, hopping, creator_castSucc, creator_last,
          annihilator_castSucc, annihilator_last, onSite_castSucc, onSite_last,
          parity,
          ← Matrix.mul_kronecker_mul, Matrix.one_mul, Matrix.mul_one,
          parity_sq, upper_mul_pauliZ, pauliZ_mul_lower,
          tensor_neg_right, tensor_neg_left]
        simp only [neg_add]
      · simp only [← Fin.castSucc_succ, hopping, creator_castSucc,
          annihilator_castSucc, onSite_castSucc, ← Matrix.mul_kronecker_mul,
          Matrix.one_mul]
        rw [← creator_castSucc n j, ← annihilator_castSucc n j,
          ← onSite_castSucc n j upper, ← onSite_castSucc n j lower]
        rw [← Matrix.add_kronecker]
        change hopping (n + 1) j.castSucc j.succ ⊗ₖ (1 : OneQubit) = _
        rw [ih j, tensor_neg_left, Matrix.add_kronecker]

/-- Canonical anticommutation of the actual finite qubit annihilation matrices. -/
theorem annihilator_car (n : ℕ) (i j : Fin n) :
    annihilator n i * annihilator n j + annihilator n j * annihilator n i = 0 := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun a => ?_) i
      · refine Fin.lastCases ?_ (fun b => ?_) j
        · rw [annihilator_last]
          rw [← Matrix.mul_kronecker_mul, lower_sq, Matrix.kronecker_zero, zero_add]
        · rw [annihilator_last, annihilator_castSucc]
          rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
            Matrix.mul_one, Matrix.one_mul, ← Matrix.add_kronecker,
            annihilator_parity_anticommute n b, add_neg_cancel, Matrix.zero_kronecker]
      · refine Fin.lastCases ?_ (fun b => ?_) j
        · rw [annihilator_last, annihilator_castSucc]
          rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
            Matrix.mul_one, Matrix.one_mul, ← Matrix.add_kronecker,
            annihilator_parity_anticommute n a, neg_add_cancel, Matrix.zero_kronecker]
        · rw [annihilator_castSucc, annihilator_castSucc]
          rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
            ← Matrix.add_kronecker, ih a b, Matrix.zero_kronecker]

/-- The mixed canonical anticommutation relation, including the identity on the
diagonal. This is proved for the concrete tensor matrices, not assumed as an axiom. -/
theorem mixed_car (n : ℕ) (i j : Fin n) :
    annihilator n i * creator n j + creator n j * annihilator n i =
      if i = j then 1 else 0 := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
      refine Fin.lastCases ?_ (fun a => ?_) i
      · refine Fin.lastCases ?_ (fun b => ?_) j
        · rw [annihilator_last, creator_last]
          rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
            ← Matrix.kronecker_add, parity_sq, lower_upper_car, Matrix.one_kronecker_one]
          simp
        · rw [annihilator_last, creator_castSucc]
          rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
            Matrix.mul_one, Matrix.one_mul, ← Matrix.add_kronecker,
            creator_parity_anticommute n b, add_neg_cancel, Matrix.zero_kronecker]
          simp [Ne.symm (Fin.castSucc_ne_last b)]
      · refine Fin.lastCases ?_ (fun b => ?_) j
        · rw [annihilator_castSucc, creator_last]
          rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
            Matrix.mul_one, Matrix.one_mul, ← Matrix.add_kronecker,
            annihilator_parity_anticommute n a, neg_add_cancel, Matrix.zero_kronecker]
          simp
        · rw [annihilator_castSucc, creator_castSucc]
          rw [← Matrix.mul_kronecker_mul, ← Matrix.mul_kronecker_mul,
            ← Matrix.add_kronecker, ih a b]
          by_cases h : a = b
          · simp [h, Matrix.one_kronecker_one]
          · simp [h, Matrix.zero_kronecker]

lemma comm_add_left {n : ℕ} (A B C : Op n) :
    comm (A + B) C = comm A C + comm B C := by
  unfold comm
  noncomm_ring

lemma comm_smul_left {n : ℕ} (z : ℂ) (A B : Op n) :
    comm (z • A) B = z • comm A B := by
  simp only [comm, smul_mul_assoc, mul_smul_comm, smul_sub]

lemma comm_sum_left {n : ℕ} {ι : Type*} [Fintype ι] (A : ι → Op n) (B : Op n) :
    comm (∑ i, A i) B = ∑ i, comm (A i) B := by
  simp only [comm, Finset.sum_mul, Finset.mul_sum, Finset.sum_sub_distrib]

/-- The quadratic fermion generator acts linearly on annihilation matrices.
This is the algebraic Heisenberg equation, derived from the concrete CAR above. -/
theorem quadratic_commutator (n : ℕ) (i j k : Fin n) :
    comm (creator n i * annihilator n j) (annihilator n k) =
      if i = k then -annihilator n j else 0 := by
  have halg : comm (creator n i * annihilator n j) (annihilator n k) =
      creator n i * (annihilator n j * annihilator n k + annihilator n k * annihilator n j) -
        (annihilator n k * creator n i + creator n i * annihilator n k) * annihilator n j := by
    unfold comm
    noncomm_ring
  rw [halg, annihilator_car, mixed_car, mul_zero, zero_sub]
  by_cases h : i = k
  · simp [h]
  · simp [h, Ne.symm h]

def secondQuantized (n : ℕ) (h : Fin n → Fin n → ℂ) : Op n :=
  ∑ i, ∑ j, h i j • (creator n i * annihilator n j)

theorem secondQuantized_commutator (n : ℕ) (h : Fin n → Fin n → ℂ) (k : Fin n) :
    comm (secondQuantized n h) (annihilator n k) =
      -(∑ j, h k j • annihilator n j) := by
  unfold secondQuantized
  rw [comm_sum_left (n := n)]
  simp_rw [comm_sum_left (n := n), comm_smul_left (n := n), quadratic_commutator]
  rw [Finset.sum_eq_single k]
  · simp only [ite_true, smul_neg, Finset.sum_neg_distrib]
  · intro j _ hj
    simp [hj]
  · simp

theorem hopping_commutator (n : ℕ) (i j k : Fin n) :
    comm (hopping n i j) (annihilator n k) =
      (if i = k then -annihilator n j else 0) +
        (if j = k then -annihilator n i else 0) := by
  unfold hopping
  rw [comm_add_left (n := n), quadratic_commutator, quadratic_commutator]

/-- Exact local Heisenberg generator for the open chain, with no dynamical or
large-system assumption. -/
theorem chainHamiltonian_commutator (n : ℕ) (w : Fin n → ℝ) (k : Fin (n + 1)) :
    comm (chainHamiltonian n w) (annihilator (n + 1) k) =
      ∑ i, (w i : ℂ) •
        ((if i.castSucc = k then -annihilator (n + 1) i.succ else 0) +
          (if i.succ = k then -annihilator (n + 1) i.castSucc else 0)) := by
  unfold chainHamiltonian
  rw [comm_sum_left (n := n + 1)]
  simp_rw [comm_smul_left (n := n + 1), hopping_commutator]

/-- The first local Pauli probe is exactly the first creation/annihilation field;
its Jordan-Wigner string is empty. -/
theorem source_pauli_field (n : ℕ) :
    annihilator (n + 1) 0 + creator (n + 1) 0 = onSite (n + 1) 0 pauliX := by
  induction n with
  | zero =>
      change annihilator 1 (Fin.last 0) + creator 1 (Fin.last 0) =
        onSite 1 (Fin.last 0) pauliX
      rw [annihilator_last, creator_last, onSite_last]
      change (1 : Op 0) ⊗ₖ lower + (1 : Op 0) ⊗ₖ upper = (1 : Op 0) ⊗ₖ pauliX
      rw [← Matrix.kronecker_add, lower_add_upper]
  | succ n ih =>
      change annihilator (n + 2) (0 : Fin (n + 1)).castSucc +
          creator (n + 2) (0 : Fin (n + 1)).castSucc =
        onSite (n + 2) (0 : Fin (n + 1)).castSucc pauliX
      rw [annihilator_castSucc, creator_castSucc, onSite_castSucc,
        ← Matrix.add_kronecker, ih]

def fermionField (n : ℕ) (u : Fin n → ℂ) : Op n :=
  ∑ i, (u i • annihilator n i + star (u i) • creator n i)

/-- Once a linear fermionic evolution is supplied, all non-endpoint terms cancel
from the commutator. The parity matrix here is explicitly constructed above. -/
theorem field_endpoint_commutator (n : ℕ) (u : Fin (n + 1) → ℂ) :
    comm (fermionField (n + 1) u) (endpointX n) =
      (star (u (Fin.last n)) - u (Fin.last n)) • parity (n + 1) := by
  unfold fermionField
  rw [comm_sum_left (n := n + 1)]
  simp_rw [comm_add_left (n := n + 1), comm_smul_left (n := n + 1),
    annihilator_endpoint_commutator n, creator_endpoint_commutator n]
  rw [Finset.sum_eq_single (Fin.last n)]
  · simp only [ite_true, smul_neg]
    rw [sub_smul]
    exact add_comm _ _
  · intro j _ hj
    simp [hj]
  · simp

/-- The imaginary endpoint coefficient gives exactly the manuscript's `-2u P`. -/
theorem field_endpoint_commutator_of_imaginary (n : ℕ) (u : Fin (n + 1) → ℂ)
    (hu : star (u (Fin.last n)) = -u (Fin.last n)) :
    comm (fermionField (n + 1) u) (endpointX n) =
      (-2 * u (Fin.last n)) • parity (n + 1) := by
  rw [field_endpoint_commutator, hu]
  congr 1
  ring

#print axioms field_endpoint_commutator
#print axioms field_endpoint_commutator_of_imaginary
#print axioms hopping_parity_commutes
#print axioms parity_sq
#print axioms nearest_hopping_is_two_site
#print axioms annihilator_car
#print axioms mixed_car
#print axioms secondQuantized_commutator
#print axioms chainHamiltonian_commutator
#print axioms source_pauli_field

end
end PC3084.SpinTransfer
