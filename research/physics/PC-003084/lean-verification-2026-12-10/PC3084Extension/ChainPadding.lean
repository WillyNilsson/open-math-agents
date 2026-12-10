import ReindexGibbs

/-! Zero coefficients beyond the active chain are exactly identity spectators.
This module proves the full matrix-correlator identity at every finite size. -/

open Matrix Kronecker
namespace PC3084.ChainPadding
noncomputable section
open PC3084.SpinTransfer PC3084.AssemblyBridge PC3084.ParityGibbs

/-- Extend an initial segment of edge coefficients by zeros. -/
def extendWeights (n N : ℕ) (w : Fin n → ℝ) (i : Fin N) : ℝ :=
  if h : i.val < n then w ⟨i.val, h⟩ else 0

def paddedWeights (n s : ℕ) (w : Fin n → ℝ) : Fin (n + s) → ℝ :=
  extendWeights n (n + s) w

lemma extendWeights_bound (n N : ℕ) (w : Fin n → ℝ) (g : ℝ)
    (hg : 0 ≤ g) (hw : ∀ i, |w i| ≤ g) (i : Fin N) :
    |extendWeights n N w i| ≤ g := by
  unfold extendWeights
  split
  · exact hw _
  · simpa using hg

lemma paddedWeights_zero (n : ℕ) (w : Fin n → ℝ) : paddedWeights n 0 w = w := by
  funext i
  simp [paddedWeights, extendWeights]

lemma paddedWeights_succ (n s : ℕ) (w : Fin n → ℝ) :
    paddedWeights n (s + 1) w = Fin.lastCases 0 (paddedWeights n s w) := by
  funext i
  refine Fin.lastCases ?_ (fun j ↦ ?_) i
  · simp [paddedWeights, extendWeights]
  · simp [paddedWeights, extendWeights]

lemma hopping_castSucc (n : ℕ) (i j : Fin n) :
    hopping (n + 1) i.castSucc j.castSucc = hopping n i j ⊗ₖ (1 : OneQubit) := by
  simp only [hopping, creator_castSucc, annihilator_castSucc,
    ← Matrix.mul_kronecker_mul, Matrix.one_mul, ← Matrix.add_kronecker]

lemma chainHamiltonian_zero_last (n : ℕ) (w : Fin n → ℝ) :
    chainHamiltonian (n + 1) (Fin.lastCases 0 w) =
      chainHamiltonian n w ⊗ₖ (1 : OneQubit) := by
  unfold chainHamiltonian
  rw [Fin.sum_univ_castSucc]
  simp only [Fin.lastCases_castSucc, Fin.lastCases_last, Complex.ofReal_zero,
    zero_smul, add_zero]
  change _ = padHom (β := Fin 2) (∑ i, (w i : ℂ) • hopping (n + 1) i.castSucc i.succ)
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [← Fin.castSucc_succ, hopping_castSucc, pad_smul]
  rfl

/-- Append actual identity spectator qubits to an `(n+1)`-site operator. -/
def appendSpectators (n : ℕ) : (s : ℕ) → Op (n + 1) → Op (n + s + 1)
  | 0, A => A
  | s + 1, A => appendSpectators n s A ⊗ₖ (1 : OneQubit)

lemma chainHamiltonian_padded (n s : ℕ) (w : Fin n → ℝ) :
    chainHamiltonian (n + s) (paddedWeights n s w) =
      appendSpectators n s (chainHamiltonian n w) := by
  induction s with
  | zero => rw [paddedWeights_zero]; rfl
  | succ s ih =>
      rw [paddedWeights_succ]
      change chainHamiltonian ((n + s) + 1) (Fin.lastCases 0 (paddedWeights n s w)) = _
      rw [chainHamiltonian_zero_last, ih]
      rfl

/-- Keep the physical site number when spectators are appended. -/
def initialSite (n s : ℕ) (i : Fin (n + 1)) : Fin (n + s + 1) :=
  ⟨i.val, by have := i.isLt; omega⟩

lemma onSite_padded (n s : ℕ) (i : Fin (n + 1)) (A : OneQubit) :
    onSite (n + s + 1) (initialSite n s i) A =
      appendSpectators n s (onSite (n + 1) i A) := by
  induction s with
  | zero => rfl
  | succ s ih =>
      have hi : initialSite n (s + 1) i = (initialSite n s i).castSucc := by
        ext
        rfl
      rw [hi, onSite_castSucc]
      change onSite (n + s + 1) (initialSite n s i) A ⊗ₖ (1 : OneQubit) = _
      rw [ih]
      rfl

/-- The actual matrix thermal squared commutator. -/
def spinCorrelator {α : Type*} [Fintype α] [DecidableEq α]
    (H A B : Matrix α α ℂ) (T t : ℝ) : ℝ :=
  normalizedGibbsTrace H (matrixHeisenberg H A t * B - B * matrixHeisenberg H A t) T

lemma spinCorrelator_pad {n : ℕ} (H A B : Op n) (T t : ℝ) :
    spinCorrelator (H ⊗ₖ (1 : OneQubit)) (A ⊗ₖ (1 : OneQubit))
      (B ⊗ₖ (1 : OneQubit)) T t = spinCorrelator H A B T t :=
  padded_correlator_identity H A B T t

lemma appendSpectators_correlator (n s : ℕ) (H A B : Op (n + 1)) (T t : ℝ) :
    spinCorrelator (appendSpectators n s H) (appendSpectators n s A)
      (appendSpectators n s B) T t = spinCorrelator H A B T t := by
  induction s with
  | zero => rfl
  | succ s ih =>
      change spinCorrelator (_ ⊗ₖ (1 : OneQubit)) (_ ⊗ₖ (1 : OneQubit))
        (_ ⊗ₖ (1 : OneQubit)) T t = _
      rw [spinCorrelator_pad, ih]

/-- A chain with zero edges beyond an initial segment has exactly the active
chain's thermal endpoint correlator, at every temperature and time. -/
theorem extended_chain_correlator (n N : ℕ) (hnN : n ≤ N) (w : Fin n → ℝ)
    (i j : Fin (n + 1)) (A B : OneQubit) (T t : ℝ) :
    spinCorrelator (chainHamiltonian N (extendWeights n N w))
      (onSite (N + 1) ⟨i.val, by have := i.isLt; omega⟩ A)
      (onSite (N + 1) ⟨j.val, by have := j.isLt; omega⟩ B) T t =
    spinCorrelator (chainHamiltonian n w)
      (onSite (n + 1) i A) (onSite (n + 1) j B) T t := by
  obtain ⟨s, rfl⟩ := Nat.exists_eq_add_of_le hnN
  change spinCorrelator (chainHamiltonian (n + s) (paddedWeights n s w))
    (onSite (n + s + 1) (initialSite n s i) A)
    (onSite (n + s + 1) (initialSite n s j) B) T t = _
  rw [chainHamiltonian_padded, onSite_padded, onSite_padded]
  exact appendSpectators_correlator n s _ _ _ T t

end
end PC3084.ChainPadding
