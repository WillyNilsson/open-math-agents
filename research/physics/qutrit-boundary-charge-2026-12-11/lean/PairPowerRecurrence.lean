import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Exact arbitrary-algebra pair-power recurrence. This supplies the
Chebyshev connection for a pair of Hermitian Clifford involutions. -/
namespace PhysicsResearch.FixedAlphabet
noncomputable section
variable {R : Type*} [Ring R] [Algebra ℂ R]

theorem involution_pair_inverse (A B : R) (ha : A*A=1) (hb : B*B=1) :
    (A*B)*(B*A)=1 ∧ (B*A)*(A*B)=1 := by
  constructor
  · calc
      _ = A*(B*B)*A := by noncomm_ring
      _ = _ := by rw [hb,mul_one,ha]
  · calc
      _ = B*(A*A)*B := by noncomm_ring
      _ = _ := by rw [ha,mul_one,hb]

theorem pair_power_recurrence (U V : R) (x : ℂ)
    (huv : U*V=1) (hvu : V*U=1)
    (hs : U+V=x • (1:R)) (m : ℕ) :
    U^(m+2)+V^(m+2) = x • (U^(m+1)+V^(m+1))-(U^m+V^m) := by
  have h1 : U^(m+1)*V=U^m := by rw [pow_succ,mul_assoc,huv,mul_one]
  have h2 : V^(m+1)*U=V^m := by rw [pow_succ,mul_assoc,hvu,mul_one]
  have hh : (U^(m+1)+V^(m+1))*(U+V) =
      (U^(m+2)+V^(m+2))+(U^m+V^m) := by
    calc
      _ = U^(m+1)*U + V^(m+1)*V + U^(m+1)*V + V^(m+1)*U := by noncomm_ring
      _ = _ := by rw [h1,h2,← pow_succ,← pow_succ]; abel
  rw [hs,mul_smul_comm,mul_one] at hh
  exact (eq_sub_of_add_eq (Eq.symm hh))

def doubledCheb (x : ℂ) : ℕ → ℂ
  | 0 => 2
  | 1 => x
  | m+2 => x*doubledCheb x (m+1)-doubledCheb x m

theorem pair_power_polynomial (U V : R) (x : ℂ)
    (huv : U*V=1) (hvu : V*U=1) (hs : U+V=x • (1:R)) (m : ℕ) :
    U^m+V^m=(doubledCheb x m) • (1:R) := by
  have hpair (n : ℕ) :
      U^n+V^n=(doubledCheb x n) • (1:R) ∧
        U^(n+1)+V^(n+1)=(doubledCheb x (n+1)) • (1:R) := by
    induction n with
    | zero =>
      constructor
      · simp [doubledCheb,two_smul]
      · simpa [doubledCheb] using hs
    | succ n ih =>
      refine ⟨ih.2,?_⟩
      change U^(n+2)+V^(n+2)=(doubledCheb x (n+2)) • (1:R)
      rw [pair_power_recurrence U V x huv hvu hs n,ih.1,ih.2,smul_smul,doubledCheb,sub_smul]
  exact (hpair m).1

/-- For actual involutions with scalar anticommutator, the entire
symmetric power sequence is determined by that scalar. -/
theorem involution_chebyshev_identity (A B : R) (x : ℂ)
    (ha : A*A=1) (hb : B*B=1) (hs : A*B+B*A=x • (1:R)) (m : ℕ) :
    (A*B)^m+(B*A)^m=(doubledCheb x m) • (1:R) := by
  have h := involution_pair_inverse A B ha hb
  exact pair_power_polynomial _ _ x h.1 h.2 hs m

end
end PhysicsResearch.FixedAlphabet
