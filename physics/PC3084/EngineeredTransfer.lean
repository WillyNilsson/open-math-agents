import EngineeredWeights
import DickeCompression
import EndpointScalar

/-!
# Exact engineered-chain transfer and thermal response with spectator sites

The active square-root-weighted path is embedded into a larger coefficient
matrix by a rectangular coordinate inclusion. Its transfer amplitude, and
therefore the concrete qubit-chain thermal response, remain unchanged.
-/

open scoped BigOperators
open NormedSpace PC3084.QubitTensor

namespace PC3084.EngineeredTransfer

noncomputable section

variable {N n : ℕ}

def includeIndex (hn : n ≤ N) (i : Fin (n + 1)) : Fin (N + 1) :=
  ⟨i.val, lt_of_lt_of_le i.isLt (Nat.succ_le_succ hn)⟩

@[simp] theorem includeIndex_val (hn : n ≤ N) (i : Fin (n + 1)) :
    (includeIndex hn i).val = i.val := rfl

theorem includeIndex_injective (hn : n ≤ N) : Function.Injective (includeIndex hn) := by
  intro i j h
  apply Fin.ext
  exact congrArg (fun x : Fin (N + 1) => x.val) h

/-- Coordinate inclusion of the active sites into the larger global coefficient space. -/
def inclusion (hn : n ≤ N) : Matrix (Fin (n + 1)) (Fin (N + 1)) ℂ :=
  Matrix.of fun i j => if j = includeIndex hn i then 1 else 0

@[simp] theorem inclusion_apply (hn : n ≤ N) (i : Fin (n + 1)) (j : Fin (N + 1)) :
    inclusion hn i j = if j = includeIndex hn i then 1 else 0 := rfl

theorem inclusion_mul_apply (hn : n ≤ N) (B : Matrix (Fin (N + 1)) (Fin (N + 1)) ℂ)
    (i : Fin (n + 1)) (j : Fin (N + 1)) :
    (inclusion hn * B) i j = B (includeIndex hn i) j := by
  simp [Matrix.mul_apply, inclusion_apply, ite_mul]

theorem mul_inclusion_included (hn : n ≤ N) (A : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ)
    (i j : Fin (n + 1)) :
    (A * inclusion hn) i (includeIndex hn j) = A i j := by
  simp [Matrix.mul_apply, inclusion_apply, (includeIndex_injective hn).eq_iff, mul_ite]

theorem inclusion_zero_of_outside (hn : n ≤ N) (i : Fin (n + 1))
    (j : Fin (N + 1)) (hj : n < j.val) : inclusion hn i j = 0 := by
  have hne : j ≠ includeIndex hn i := by
    intro h
    have hv := congrArg Fin.val h
    simp only [includeIndex_val] at hv
    omega
  simp [inclusion_apply, hne]

theorem kernel_zero_column (j : Fin (N + 1)) (hj : n < j.val) (i : Fin (N + 1)) :
    EngineeredWeights.kernel n N i j = 0 := by
  unfold EngineeredWeights.kernel
  split_ifs with hij hji
  · have hi : n ≤ i.val := by omega
    simp [EngineeredWeights.edgeWeight_zero_of_le hi]
  · simp [EngineeredWeights.edgeWeight_zero_of_le (Nat.le_of_lt hj)]
  · rfl

theorem kernel_on_inclusion (hn : n ≤ N) (i j : Fin (n + 1)) :
    EngineeredWeights.kernel n N (includeIndex hn i) (includeIndex hn j) =
      DickeCompression.pathMatrix n i j := rfl

/-- The active weighted path intertwines with the full kernel, including every spectator. -/
theorem inclusion_intertwining (hn : n ≤ N) :
    DickeCompression.pathMatrix n * inclusion hn =
      inclusion hn * EngineeredWeights.kernel n N := by
  ext i j
  rw [inclusion_mul_apply]
  by_cases hj : j.val ≤ n
  · let k : Fin (n + 1) := ⟨j.val, Nat.lt_succ_of_le hj⟩
    have he : includeIndex hn k = j := Fin.ext rfl
    rw [← he, mul_inclusion_included, kernel_on_inclusion]
  · have hj' : n < j.val := Nat.lt_of_not_ge hj
    rw [kernel_zero_column j hj']
    rw [Matrix.mul_apply]
    apply Finset.sum_eq_zero
    intro k hk
    rw [inclusion_zero_of_outside hn k j hj', mul_zero]

theorem inclusion_zero_row (hn : n ≤ N) (j : Fin (N + 1)) :
    inclusion hn 0 j = if j = 0 then 1 else 0 := by
  have he : includeIndex hn (0 : Fin (n + 1)) = 0 := Fin.ext rfl
  simp only [inclusion_apply, he]

theorem inclusion_endpoint_column (hn : n ≤ N) (i : Fin (n + 1)) :
    inclusion hn i ⟨n, Nat.lt_succ_of_le hn⟩ = if i = Fin.last n then 1 else 0 := by
  simp [inclusion_apply, Fin.ext_iff, eq_comm]

/-- Exact endpoint amplitude in the larger coefficient matrix, with no transfer premise. -/
theorem global_endpoint_amplitude (hn : n ≤ N) (t : ℝ) :
    exp ((-((t : ℂ) * Complex.I)) • ((4 / (n : ℂ)) • EngineeredWeights.kernel n N))
        0 ⟨n, Nat.lt_succ_of_le hn⟩ =
      (-Complex.I) ^ n * (Real.sin (4 * t / n) : ℂ) ^ n := by
  have hs : ((4 / (n : ℂ)) • DickeCompression.pathMatrix n) * inclusion hn =
      inclusion hn * ((4 / (n : ℂ)) • EngineeredWeights.kernel n N) := by
    rw [Matrix.smul_mul, Matrix.mul_smul, inclusion_intertwining hn]
  have he := PerfectTransfer.endpoint_amplitude_of_intertwining
    ((4 / (n : ℂ)) • DickeCompression.pathMatrix n)
    ((4 / (n : ℂ)) • EngineeredWeights.kernel n N) (inclusion hn) hs
    0 (Fin.last n) 0 ⟨n, Nat.lt_succ_of_le hn⟩
    (inclusion_zero_row hn) (inclusion_endpoint_column hn) (-((t : ℂ) * Complex.I))
  rw [← he]
  exact DickeCompression.weighted_path_endpoint_amplitude n t

/-- The coefficient matrix of the actual concrete chain has this exact propagator entry. -/
theorem engineered_propagator (hn : n ≤ N) (t : ℝ) :
    ChainThermal.propagator (ChainMatrix.coefficient (EngineeredWeights.weights (N := N) n)) t
        0 ⟨n, Nat.lt_succ_of_le hn⟩ = EndpointScalar.amplitude n (4 * t / n) := by
  unfold ChainThermal.propagator EndpointScalar.amplitude
  rw [EngineeredWeights.coefficient_weights_eq]
  exact global_endpoint_amplitude hn t

/-- The full normalized finite-temperature response of the explicit engineered XX chain.
For odd active length it is exactly the scalar sine-power profile, at every temperature. -/
theorem engineered_chain_correlator (hn : n ≤ N) (hodd : Odd n) (T t : ℝ) :
    ChainThermal.correlator
        (AdmissibilityBounds.chainHamiltonian (EngineeredWeights.weights (N := N) n))
        (onSite 0 JordanWigner.X) (onSite ⟨n, Nat.lt_succ_of_le hn⟩ JordanWigner.X) T t =
      4 * Real.sin (4 * t / n) ^ (2 * n) := by
  rw [ChainMatrix.chain_endpoint_correlator _ _
    (fun k hk => EngineeredWeights.weights_support_endpoint hn k hk),
    engineered_propagator hn t]
  exact EndpointScalar.odd_commutator_normSq hodd (4 * t / n)

end
end PC3084.EngineeredTransfer

#print axioms PC3084.EngineeredTransfer.inclusion_intertwining
#print axioms PC3084.EngineeredTransfer.global_endpoint_amplitude
#print axioms PC3084.EngineeredTransfer.engineered_propagator
#print axioms PC3084.EngineeredTransfer.engineered_chain_correlator
