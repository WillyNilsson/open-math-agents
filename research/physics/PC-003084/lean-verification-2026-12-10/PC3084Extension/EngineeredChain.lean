import SpinDynamics
import SpinNorms
import WeightedTransferODE
import Mathlib.Algebra.Ring.Parity

/-! Exact finite-temperature endpoint correlator for the actual engineered
nearest-neighbor XX chain.  The one-particle matrix exponential, Jordan-Wigner
evolution, parity reduction and Gibbs normalization are all proved. -/

open Matrix

namespace PC3084.EngineeredChain

noncomputable section

open PC3084.SpinTransfer PC3084.SpinDynamics PC3084.SpinNorms

theorem engineeredWeight_eq_scaled_hopping (n : ℕ) (g : ℝ) (i : Fin n) :
    engineeredWeight n g i = (g / (n : ℝ)) *
      PC3084.WeightedTransferODE.hopping n i.val := by
  unfold engineeredWeight PC3084.WeightedTransferODE.hopping
  rw [Nat.cast_add, Nat.cast_one, Nat.cast_sub (Nat.le_of_lt i.isLt)]
  ring

theorem engineered_oneParticle (n : ℕ) (g : ℝ) :
    chainOneParticle n (engineeredWeight n g) =
      ((g / (n : ℝ) : ℝ) : ℂ) • PC3084.WeightedTransferODE.weightedPath n := by
  unfold chainOneParticle PC3084.WeightedTransferODE.weightedPath
    PC3084.WeightedTransferODE.pathMatrix
  rw [Finset.smul_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [engineeredWeight_eq_scaled_hopping, Complex.ofReal_mul, mul_smul]

theorem chainOneParticle_transpose (n : ℕ) (w : Fin n → ℝ) :
    (chainOneParticle n w)ᵀ = chainOneParticle n w := by
  unfold chainOneParticle
  simp only [Matrix.transpose_sum, Matrix.transpose_smul, Matrix.transpose_add,
    Matrix.transpose_single, add_comm]

theorem chainPropagator_transpose (n : ℕ) (w : Fin n → ℝ) (t : ℝ) :
    (chainPropagator n w t)ᵀ = chainPropagator n w t := by
  unfold chainPropagator
  rw [← Matrix.exp_transpose, Matrix.transpose_smul, chainOneParticle_transpose]

theorem engineered_generator_scale (n : ℕ) (g t : ℝ) :
    (-((t : ℂ) * Complex.I)) • chainOneParticle n (engineeredWeight n g) =
      (g * t / (n : ℝ)) • ((-Complex.I) • PC3084.WeightedTransferODE.weightedPath n) := by
  rw [engineered_oneParticle, smul_smul]
  ext i j
  simp only [Matrix.smul_apply, smul_eq_mul, Complex.real_smul]
  push_cast
  ring

/-- Exact corner of the actual one-particle propagator, with the physical
coupling and time scales included. -/
theorem engineered_chain_endpoint (n : ℕ) (g t : ℝ) :
    chainPropagator n (engineeredWeight n g) t 0 (Fin.last n) =
      (-Complex.I) ^ n * (Real.sin (g * t / (n : ℝ)) : ℂ) ^ n := by
  have hsym := congrArg (fun M : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ =>
    M (Fin.last n) 0) (chainPropagator_transpose n (engineeredWeight n g) t)
  change chainPropagator n (engineeredWeight n g) t 0 (Fin.last n) =
    chainPropagator n (engineeredWeight n g) t (Fin.last n) 0 at hsym
  rw [hsym]
  unfold chainPropagator
  rw [engineered_generator_scale]
  exact PC3084.WeightedTransferODE.weighted_path_endpoint n (g * t / (n : ℝ))

theorem odd_phase_star (n : ℕ) (hn : Odd n) (s : ℝ) :
    star ((-Complex.I) ^ n * (s : ℂ) ^ n) =
      -((-Complex.I) ^ n * (s : ℂ) ^ n) := by
  simp only [star_mul, star_pow, star_neg, Complex.star_def, Complex.conj_I,
    neg_neg, Complex.conj_ofReal]
  rw [hn.neg_pow]
  ring

theorem odd_phase_channel (n : ℕ) (hn : Odd n) (s : ℝ) :
    Complex.normSq
      (star ((-Complex.I) ^ n * (s : ℂ) ^ n) - (-Complex.I) ^ n * (s : ℂ) ^ n) =
      4 * s ^ (2 * n) := by
  rw [odd_phase_star n hn]
  have hc : -((-Complex.I) ^ n * (s : ℂ) ^ n) - (-Complex.I) ^ n * (s : ℂ) ^ n =
      (-2 : ℂ) * ((-Complex.I) ^ n * (s : ℂ) ^ n) := by ring
  rw [hc]
  simp only [Complex.normSq_mul, map_pow, Complex.normSq_neg, Complex.normSq_I,
    one_pow, one_mul, Complex.normSq_ofReal]
  norm_num
  ring

/-- Unconditional exact normalized half-density Gibbs correlator for the
engineered XX chain, at every positive temperature.  Odd n selects the imaginary
endpoint channel measured by the two endpoint Pauli-X probes. -/
theorem engineered_chain_gibbs_exact (n : ℕ) (hn : Odd n) (g t T : ℝ) (hT : 0 < T) :
    PC3084.ParityGibbs.normalizedGibbsTrace (chainHamiltonian n (engineeredWeight n g))
      (comm (timeEvolution (chainHamiltonian n (engineeredWeight n g))
        (onSite (n + 1) 0 pauliX) t) (endpointX n)) T =
      4 * Real.sin (g * t / (n : ℝ)) ^ (2 * n) := by
  rw [chain_gibbs_correlator n (engineeredWeight n g) t T hT,
    engineered_chain_endpoint]
  exact odd_phase_channel n hn _

#print axioms engineeredWeight_eq_scaled_hopping
#print axioms engineered_oneParticle
#print axioms chainOneParticle_transpose
#print axioms chainPropagator_transpose
#print axioms engineered_generator_scale
#print axioms engineered_chain_endpoint
#print axioms odd_phase_star
#print axioms odd_phase_channel
#print axioms engineered_chain_gibbs_exact

end
end PC3084.EngineeredChain
