import FaithfulNecessaryRange
import AtomicMoments
import AffinityRange

/-! Complete affinity/second/fourth-moment range for actual faithful states.
All feasible triples already occur among commuting states in four dimensions.
Direction: Willy Nilsson. Mathematics and formalization: ChatGPT.
-/

noncomputable section
open Matrix
open scoped BigOperators Matrix.Norms.L2Operator MatrixOrder ComplexOrder

namespace FaithfulRange
open FaithfulAffinity ThermalAffinityRange FaithfulRealization

/-- Four-dimensional faithful commuting realization of prescribed data. -/
def FourDimensionalRealizable (M J4 A : ℝ) : Prop :=
  ∃ ρ σ : Matrix (Fin 2 × Bool) (Fin 2 × Bool) ℂ,
    ρ.PosDef ∧ σ.PosDef ∧ ρ.trace = 1 ∧ σ.trace = 1 ∧ Commute ρ σ ∧
    logMoment ρ σ = M ∧ logFourthMoment ρ σ = J4 ∧ affinity ρ σ = A

/-- The complete set of feasible real triples, including both degenerate cases. -/
def FeasibleData (M J4 A : ℝ) : Prop :=
  (M = 0 ∧ J4 = 0 ∧ A = 1) ∨
  (0 < M ∧ J4 = M^2 ∧ A = affinityFactor M) ∨
  (0 < M ∧ M^2 < J4 ∧ affinityFactor M < A ∧ A ≤ upperAffinity M J4)

theorem fourDimensional_of_two_atoms {M J4 A p q a b : ℝ}
    (hp : 0 < p) (hq : 0 < q) (hpq : p + q = 1)
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hM : p*a + q*b = M) (hJ : p*a^2 + q*b^2 = J4)
    (hA : p*affinityFactor a + q*affinityFactor b = A) :
    FourDimensionalRealizable M J4 A := by
  let w : Fin 2 → ℝ := ![p,q]
  let y : Fin 2 → ℝ := ![a,b]
  have hw : ∀ i, 0 < w i := by
    intro i
    fin_cases i
    · exact hp
    · exact hq
  have hy : ∀ i, 0 ≤ y i := by
    intro i
    fin_cases i
    · exact ha
    · exact hb
  have hs : ∑ i, w i = 1 := by simpa [w,Fin.sum_univ_two] using hpq
  obtain ⟨ρ,σ,hρ,hσ,htρ,htσ,hc,hAr,hMr,hJr⟩ :=
    exists_atomic_squared_realization w y hw hs hy
  refine ⟨ρ,σ,hρ,hσ,htρ,htσ,hc,?_,?_,?_⟩
  · rw [hMr]
    simpa [w,y,Fin.sum_univ_two] using hM
  · rw [hJr]
    simpa [w,y,Fin.sum_univ_two] using hJ
  · rw [hAr]
    simpa [w,y,Fin.sum_univ_two,affinityFactor,div_eq_mul_inv] using hA

theorem fourDimensional_of_zero_variance {M : ℝ} (hM : 0 ≤ M) :
    FourDimensionalRealizable M (M^2) (affinityFactor M) := by
  obtain ⟨p,q,a,b,hp,hq,hpq,ha,hb,hM',hJ,hA⟩ :=
    exists_twoAtom_affinity_of_zero_variance hM
  exact fourDimensional_of_two_atoms hp hq hpq ha hb hM' hJ hA

theorem fourDimensional_of_between {M J4 A : ℝ}
    (hM : 0 < M) (hJ : M^2 < J4)
    (hAl : affinityFactor M < A) (hAu : A ≤ upperAffinity M J4) :
    FourDimensionalRealizable M J4 A := by
  obtain ⟨p,q,a,b,hp,hq,hpq,ha,_,hb,hM',hJ',hA⟩ :=
    exists_twoAtom_affinity_of_between hM hJ hAl hAu
  exact fourDimensional_of_two_atoms hp hq hpq ha (hM.le.trans hb.le) hM' hJ' hA

/-- Every allowed triple, and only an allowed triple, has an actual commuting
four-dimensional faithful realization. -/
theorem fourDimensional_exact_range (M J4 A : ℝ) :
    FourDimensionalRealizable M J4 A ↔ FeasibleData M J4 A := by
  constructor
  · rintro ⟨ρ,σ,hρ,hσ,htρ,htσ,_,hM,hJ,hA⟩
    have h := faithful_affinity_data_cases ρ σ hρ hσ htρ htσ
    simpa only [hM,hJ,hA,FeasibleData] using h
  · rintro (⟨rfl,rfl,rfl⟩ | ⟨hM,rfl,rfl⟩ | ⟨hM,hJ,hAl,hAu⟩)
    · simpa only [zero_pow (by decide : (2 : ℕ) ≠ 0),affinityFactor_zero] using
        fourDimensional_of_zero_variance (le_refl (0 : ℝ))
    · exact fourDimensional_of_zero_variance hM.le
    · exact fourDimensional_of_between hM hJ hAl hAu

/-- Any faithful finite quantum pair, even a noncommuting pair of arbitrary size,
has exactly the same three data as some commuting four-dimensional pair. -/
theorem faithful_pair_has_fourDimensional_realization
    {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]
    (ρ σ : Matrix ι ι ℂ)
    (hρ : ρ.PosDef) (hσ : σ.PosDef) (htρ : ρ.trace = 1) (htσ : σ.trace = 1) :
    FourDimensionalRealizable (logMoment ρ σ) (logFourthMoment ρ σ) (affinity ρ σ) :=
  (fourDimensional_exact_range _ _ _).mpr
    (faithful_affinity_data_cases ρ σ hρ hσ htρ htσ)

end FaithfulRange
