import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Exact local degree-doubling identity and homogeneous noncommutative
word recursion. Physical Pauli instantiation is in the written report. -/
namespace PhysicsResearch.BinaryCarry
open scoped BigOperators
variable {R : Type*} [Ring R]

def comm (H A : R) : R := H*A-A*H

def carryPoly (H A : R) : ℕ → R
  | 0 => A
  | n+1 => comm H (carryPoly H A n) * comm H (carryPoly H A n)

theorem ladder_sum_square (P Q N : R) (hp : P*P=0) (hq : Q*Q=0)
    (hPQ : P*Q+Q*P=1) (hNP : N*P=P*N) (hNQ : N*Q=Q*N) :
    (P+Q*N)*(P+Q*N)=N := by
  calc
    _ = P*P + (P*Q)*N + Q*(N*P) + Q*(N*Q)*N := by noncomm_ring
    _ = (P*Q+Q*P)*N + (Q*Q)*(N*N) := by
      rw [hp,hNP,hNQ]
      noncomm_ring
    _ = _ := by rw [hPQ,hq,zero_mul,add_zero,one_mul]

theorem local_carry_square (Z P Q N : R) (hz : Z*Z=1)
    (hp : P*P=0) (hq : Q*Q=0) (hPQ : P*Q+Q*P=1)
    (hNP : N*P=P*N) (hNQ : N*Q=Q*N)
    (hPZ : P*Z=Z*P) (hQZ : Q*Z=Z*Q) (hNZ : N*Z=Z*N) :
    (Z*(P+Q*N))*(Z*(P+Q*N))=N := by
  have hc : (P+Q*N)*Z=Z*(P+Q*N) := by
    calc
      _ = P*Z+Q*(N*Z) := by noncomm_ring
      _ = Z*P+(Z*Q)*N := by rw [hPZ,hNZ,← mul_assoc Q Z N,hQZ]
      _ = _ := by noncomm_ring
  calc
    _ = Z*((P+Q*N)*Z)*(P+Q*N) := by noncomm_ring
    _ = (Z*Z)*((P+Q*N)*(P+Q*N)) := by rw [hc]; noncomm_ring
    _ = _ := by rw [hz,one_mul,ladder_sum_square P Q N hp hq hPQ hNP hNQ]

/-- Every local squared commutator advances the carry word by one cell. -/
theorem directed_carry_iter (B : R) (F : ℕ → R)
    (hF : ∀ i, comm B (F i)*comm B (F i)=F (i+1)) (n : ℕ) :
    carryPoly B (F 0) n=F n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [carryPoly,ih,hF]

def sourceDegree : ℕ → ℕ
  | 0 => 1
  | n+1 => 2*sourceDegree n

def hamiltonianDegree : ℕ → ℕ
  | 0 => 0
  | n+1 => 2*(hamiltonianDegree n+1)

theorem source_degree_eq (n : ℕ) : sourceDegree n=2^n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [sourceDegree,ih,pow_succ,Nat.mul_comm]

theorem hamiltonian_degree_eq (n : ℕ) : hamiltonianDegree n+2=2^(n+1) := by
  induction n with
  | zero => decide
  | succ n ih =>
    rw [hamiltonianDegree,pow_succ]
    omega

section Algebra
variable {K : Type*} [CommRing K] [Algebra K R]

theorem carry_poly_map {S : Type*} [Ring S] [Algebra K S]
    (f : R →ₐ[K] S) (H A : R) (n : ℕ) :
    f (carryPoly H A n)=carryPoly (f H) (f A) n := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [carryPoly,comm,map_mul,map_sub,ih]

theorem carry_poly_homogeneous (s t : K) (H A : R) (n : ℕ) :
    carryPoly (s • H) (t • A) n =
      (s^hamiltonianDegree n*t^sourceDegree n) • carryPoly H A n := by
  induction n with
  | zero => simp [carryPoly,sourceDegree,hamiltonianDegree]
  | succ n ih =>
    rw [carryPoly,ih,carryPoly,sourceDegree,hamiltonianDegree]
    unfold comm
    simp only [smul_mul_assoc,mul_smul_comm,smul_smul]
    rw [show s ^ hamiltonianDegree n * t ^ sourceDegree n * s =
      s * (s ^ hamiltonianDegree n * t ^ sourceDegree n) by ring]
    simp only [← smul_sub,smul_mul_assoc,mul_smul_comm,smul_smul]
    congr 1
    rw [show 2*(hamiltonianDegree n+1)=(hamiltonianDegree n+1)*2 by omega,
      show 2*sourceDegree n=sourceDegree n*2 by omega, pow_mul,pow_mul,pow_succ]
    ring

end Algebra
end PhysicsResearch.BinaryCarry
