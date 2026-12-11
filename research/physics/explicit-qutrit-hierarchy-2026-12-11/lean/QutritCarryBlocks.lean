import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Exact noncommutative block computation for the explicit qutrit chain.
The base ring can itself be the full complex matrix algebra on a prefix.
The physical identification of successive prefix rings is written. -/
namespace PhysicsResearch.QutritBlocks
open Matrix
open scoped BigOperators
variable {R : Type*} [Ring R]

def ladderBlock (U V : R) : Matrix (Fin 3) (Fin 3) R :=
  !![U,0,0; V,U,0; 0,V,U]

def topLower : Matrix (Fin 3) (Fin 3) R :=
  !![0,0,1;0,0,0;0,0,0]

def topProjector : Matrix (Fin 3) (Fin 3) R :=
  !![0,0,0;0,0,0;0,0,1]

def comm (A B : Matrix (Fin 3) (Fin 3) R) := A*B-B*A

def triangularCarry (V W : R) : Matrix (Fin 3) (Fin 3) R :=
  !![V*V,W,0;0,0,-W;0,0,-(V*V)]

/-- The nonzero diagonal blocks are exactly plus and minus V squared;
no assumption that the earlier prefix operator U commutes with V. -/
theorem carry_block_identity (U V : R) :
    comm topLower (ladderBlock U V * ladderBlock U V) =
      triangularCarry V (U*V+V*U) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [comm,topLower,ladderBlock,triangularCarry,Matrix.mul_apply,Fin.sum_univ_three] <;>
    (first | abel | noncomm_ring)

section Upper
variable {ι : Type*} [Fintype ι] [LinearOrder ι]

def upper (A : Matrix ι ι R) : Prop := ∀ (i j : ι), j < i → A i j = 0

theorem upper_one : upper (1:Matrix ι ι R) := by
  intro i j h
  simp [Matrix.one_apply,ne_of_gt h]

theorem upper_mul (A B : Matrix ι ι R) (ha : upper A) (hb : upper B) :
    upper (A*B) := by
  intro i j h
  rw [Matrix.mul_apply]
  apply Finset.sum_eq_zero
  intro k _
  by_cases hk : k < i
  · rw [ha i k hk,zero_mul]
  · have hjk : j < k := lt_of_lt_of_le h (le_of_not_gt hk)
    rw [hb k j hjk,mul_zero]

theorem upper_mul_diag (A B : Matrix ι ι R) (ha : upper A) (hb : upper B) (i : ι) :
    (A*B) i i=A i i*B i i := by
  rw [Matrix.mul_apply,Finset.sum_eq_single i]
  · intro j _ hj
    rcases lt_or_gt_of_ne hj with h|h
    · rw [ha i j h,zero_mul]
    · rw [hb j i h,mul_zero]
  · simp

theorem upper_pow (A : Matrix ι ι R) (ha : upper A) (p : ℕ) :
    upper (A^p) := by
  induction p with
  | zero => simpa using (upper_one (ι:=ι) (R:=R))
  | succ p ih => rw [pow_succ]; exact upper_mul _ _ ih ha

theorem upper_pow_diag (A : Matrix ι ι R) (ha : upper A) (p : ℕ) (i : ι) :
    (A^p) i i=(A i i)^p := by
  induction p with
  | zero => simp [Matrix.one_apply]
  | succ p ih =>
    rw [pow_succ,upper_mul_diag _ _ (upper_pow A ha p) ha i,ih,pow_succ]

end Upper

theorem triangularCarry_upper (V W : R) : upper (triangularCarry V W) := by
  intro i j h
  fin_cases i <;> fin_cases j <;> (first | rfl | omega | simp_all [triangularCarry])

/-- Block trace of an even positive power, with values in the prefix
ring. Applying any additive scalar prefix trace preserves this equality. -/
theorem even_triangular_trace (V W : R) (p : ℕ) (hp : 0<p) :
    ((triangularCarry V W)^(2*p)).trace =
      (V*V)^(2*p)+(V*V)^(2*p) := by
  unfold Matrix.trace
  simp_rw [Matrix.diag_apply,upper_pow_diag _ (triangularCarry_upper V W)]
  rw [Fin.sum_univ_three]
  change (V*V)^(2*p)+(0:R)^(2*p)+(-(V*V))^(2*p) =
    (V*V)^(2*p)+(V*V)^(2*p)
  have hz : (2*p:ℕ)≠0 := by omega
  rw [zero_pow hz,add_zero]
  have hneg : (-(V*V))^(2*p)=(V*V)^(2*p) := by
    calc
      _ = ((-(V*V))^2)^p := by rw [pow_mul]
      _ = ((V*V)^2)^p := by simp [pow_two]
      _ = _ := by rw [pow_mul]
  rw [hneg]

theorem even_carry_block_trace (U V : R) (p : ℕ) (hp : 0<p) :
    ((comm topLower (ladderBlock U V * ladderBlock U V))^(2*p)).trace =
      (V*V)^(2*p)+(V*V)^(2*p) := by
  rw [carry_block_identity,even_triangular_trace V _ p hp]

def forwardTop (B C : R) : Matrix (Fin 3) (Fin 3) R :=
  !![B,0,1; C,B,0;0,C,B]

/-- At the far end, the mixed term of the squared second commutator
has block trace exactly -2 V squared. The other prefix blocks are
arbitrary, and the proof is a finite actual noncommutative matrix identity. -/
theorem mixed_top_trace (B C U V : R) :
    ((comm (forwardTop B C) (ladderBlock U V)) *
       (comm topProjector (ladderBlock U V)) +
     (comm topProjector (ladderBlock U V)) *
       (comm (forwardTop B C) (ladderBlock U V))).trace =
      -(V*V+V*V) := by
  simp [Matrix.trace,comm,forwardTop,ladderBlock,topProjector,
    Matrix.mul_apply,Fin.sum_univ_three] <;> noncomm_ring

/-- Abstract scalar recursion of the unweighted prefix even traces. -/
theorem prefix_even_trace_recursion (f : ℕ → ℕ → ℤ)
    (h0 : ∀ p>0, f 0 p=2)
    (hstep : ∀ n p, 0<p → f (n+1) p=2*f n (2*p)) :
    ∀ n p, 0<p → f n p=(2:ℤ)^(n+1) := by
  intro n
  induction n with
  | zero => intro p hp; simpa using h0 p hp
  | succ n ih =>
    intro p hp
    rw [hstep n p hp,ih (2*p) (by omega),pow_succ]
    ring

end PhysicsResearch.QutritBlocks
