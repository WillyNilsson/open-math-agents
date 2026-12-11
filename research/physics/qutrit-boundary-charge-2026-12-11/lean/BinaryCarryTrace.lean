import BinaryCarryAlgebra
import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Forward extraction from a similarity grading. This supplies a second,
analytic all-size certificate for the tracial carry witness, avoiding
enumeration of noncommutative expansion terms. -/
namespace PhysicsResearch.BinaryCarry
noncomputable section
open scoped BigOperators

variable {R : Type*} [NormedRing R] [NormedAlgebra ℝ R]

theorem carry_poly_continuous (A : R) (n : ℕ) :
    Continuous (fun H : R => carryPoly H A n) := by
  induction n with
  | zero => exact continuous_const
  | succ n ih =>
    change Continuous (fun H : R => comm H (carryPoly H A n)*comm H (carryPoly H A n))
    unfold comm
    exact ((continuous_id.mul ih).sub (ih.mul continuous_id)).mul
      ((continuous_id.mul ih).sub (ih.mul continuous_id))

/-- The trace of the homogeneous word is unchanged when backward
contributions are removed, if a similarity scales them oppositely and
the grading matches the word's two degrees. -/
theorem graded_forward_extraction (tr : R →L[ℝ] ℝ)
    (B C A : R) (n M D : ℕ) (hM : 0 < M)
    (hdegree : M*hamiltonianDegree n=D*sourceDegree n)
    (hscale : ∀ t : ℝ, 0<t → ∃ f : R →ₐ[ℝ] R,
       (∀ X, tr (f X)=tr X) ∧
       f B=(t^M)⁻¹ • B ∧ f C=t^M • C ∧ f A=t^D • A) :
    tr (carryPoly (B+C) A n)=tr (carryPoly B A n) := by
  have hpos (t : ℝ) (ht : 0<t) :
      tr (carryPoly (B+t^(2*M) • C) A n)=tr (carryPoly (B+C) A n) := by
    obtain ⟨f,htr,hB,hC,hA⟩ := hscale t ht
    have ht0 : t≠0 := ht.ne'
    have hsum : f (B+C)=(t^M)⁻¹ • (B+t^(2*M) • C) := by
      rw [map_add,hB,hC,smul_add,smul_smul]
      have hcoef : (t^M)⁻¹*t^(2*M)=t^M := by
        rw [show 2*M=M+M by omega,pow_add]
        field_simp [ht0]
      rw [hcoef]
    have hcoef : ((t^M)⁻¹)^hamiltonianDegree n * (t^D)^sourceDegree n=1 := by
      rw [inv_pow,← pow_mul,← pow_mul,hdegree,inv_mul_cancel₀ (pow_ne_zero _ ht0)]
    have h := htr (carryPoly (B+C) A n)
    rw [carry_poly_map f,hsum,hA,carry_poly_homogeneous,hcoef,one_smul] at h
    exact h
  have hc : Continuous (fun t : ℝ => tr (carryPoly (B+t^(2*M) • C) A n)) := by
    have hh : Continuous (fun t : ℝ => B+t^(2*M) • C) :=
      continuous_const.add ((continuous_id.pow _).smul continuous_const)
    exact tr.continuous.comp ((carry_poly_continuous A n).comp hh)
  let S : Set ℝ := {t | tr (carryPoly (B+t^(2*M) • C) A n)=tr (carryPoly (B+C) A n)}
  have hs : IsClosed S := isClosed_eq hc continuous_const
  have hsub : Set.Ioi (0:ℝ) ⊆ S := fun t ht => hpos t ht
  have hz : (0:ℝ)∈closure (Set.Ioi (0:ℝ)) := by
    rw [closure_Ioi]
    exact Set.mem_Ici.mpr (le_refl (0:ℝ))
  have he := closure_minimal hsub hs hz
  change tr (carryPoly (B+(0:ℝ)^(2*M) • C) A n)=tr (carryPoly (B+C) A n) at he
  rw [zero_pow (by omega : 2*M≠0),zero_smul,add_zero] at he
  exact he.symm

end
end PhysicsResearch.BinaryCarry
