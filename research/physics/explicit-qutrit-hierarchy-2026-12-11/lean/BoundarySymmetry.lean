import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Matrix ingredients of the boundary-symmetry propagation obstruction.
The written proof uses these with the two-local Hamiltonian decomposition.
No product assumption on the full symmetry is required. -/
namespace PhysicsResearch.BoundarySymmetry
open Matrix
open scoped BigOperators
noncomputable section

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

theorem conjugation_trace (U V X : Matrix ι ι ℂ) (h : V*U=1) :
    (U*X*V).trace=X.trace := by
  calc
    _ = (V*(U*X)).trace := Matrix.trace_mul_comm _ _
    _ = ((V*U)*X).trace := by rw [mul_assoc]
    _ = _ := by rw [h,one_mul]

theorem eigenphase_trace_zero (U V X : Matrix ι ι ℂ) (z : ℂ)
    (h : V*U=1) (he : U*X*V=z • X) (hz : z≠1) : X.trace=0 := by
  have ht := conjugation_trace U V X h
  rw [he,Matrix.trace_smul,smul_eq_mul] at ht
  have hprod : (z-1)*X.trace=0 := by linear_combination ht
  exact (mul_eq_zero.mp hprod).resolve_left (sub_ne_zero.mpr hz)

theorem eigenphase_square (U V X : Matrix ι ι ℂ) (z : ℂ)
    (h : V*U=1) (he : U*X*V=z • X) :
    U*(X*X)*V=(z^2) • (X*X) := by
  calc
    _ = U*X*(V*U)*X*V := by rw [h,mul_one]; noncomm_ring
    _ = (U*X*V)*(U*X*V) := by noncomm_ring
    _ = _ := by rw [he,smul_mul_assoc,mul_smul_comm,smul_smul,pow_two]

theorem two_trace_nilpotent (X : Matrix (Fin 2) (Fin 2) ℂ)
    (h₁ : X.trace=0) (h₂ : (X*X).trace=0) : X*X=0 := by
  have htr : X 0 0+X 1 1=0 := by simpa [Matrix.trace,Fin.sum_univ_two] using h₁
  have hs : X 0 0*X 0 0+X 0 1*X 1 0+
      (X 1 0*X 0 1+X 1 1*X 1 1)=0 := by
    simpa [Matrix.trace,Matrix.mul_apply,Fin.sum_univ_two] using h₂
  ext i j
  fin_cases i <;> fin_cases j <;> simp only [Matrix.mul_apply,Fin.sum_univ_two,Matrix.zero_apply]
  · change X 0 0*X 0 0+X 0 1*X 1 0=0
    linear_combination (1/2:ℂ)*hs+(1/2:ℂ)*(X 0 0-X 1 1)*htr
  · change X 0 0*X 0 1+X 0 1*X 1 1=0
    linear_combination X 0 1*htr
  · change X 1 0*X 0 0+X 1 1*X 1 0=0
    linear_combination X 1 0*htr
  · change X 1 0*X 0 1+X 1 1*X 1 1=0
    linear_combination (1/2:ℂ)*hs-(1/2:ℂ)*(X 0 0-X 1 1)*htr

def liftTwo (B : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix (Fin 2 × ι) (Fin 2 × ι) ℂ :=
  fun i j => if i.2=j.2 then B i.1 j.1 else 0

theorem liftTwo_trace (B : Matrix (Fin 2) (Fin 2) ℂ) :
    (liftTwo (ι:=ι) B).trace=(Fintype.card ι:ℂ)*B.trace := by
  simp [Matrix.trace,liftTwo,Fintype.sum_prod_type,Finset.mul_sum,mul_comm] <;> ring

theorem liftTwo_mul (B C : Matrix (Fin 2) (Fin 2) ℂ) :
    liftTwo (ι:=ι) B*liftTwo C=liftTwo (B*C) := by
  ext i j
  rcases i with ⟨i,x⟩
  rcases j with ⟨j,y⟩
  by_cases h : x=y
  · subst y
    simp [Matrix.mul_apply,liftTwo,Fintype.sum_prod_type]
  · simp [Matrix.mul_apply,liftTwo,Fintype.sum_prod_type,h]

/-- Even a global entangling symmetry carrying a single-site two-level
operator with phase of order >2 forces the local operator to be nilpotent. -/
theorem global_eigenphase_local_nilpotent [Nonempty ι]
    (U V : Matrix (Fin 2 × ι) (Fin 2 × ι) ℂ)
    (B : Matrix (Fin 2) (Fin 2) ℂ) (z : ℂ)
    (h : V*U=1) (he : U*liftTwo B*V=z • liftTwo B)
    (hz : z≠1) (hz₂ : z^2≠1) :
    B*B=0 := by
  have hcard : (Fintype.card ι:ℂ)≠0 := by
    exact_mod_cast Fintype.card_ne_zero
  have h₁ := eigenphase_trace_zero U V (liftTwo B) z h he hz
  rw [liftTwo_trace] at h₁
  have he₂ := eigenphase_square U V (liftTwo B) z h he
  have h₂ := eigenphase_trace_zero U V (liftTwo B*liftTwo B) (z^2) h he₂ hz₂
  rw [liftTwo_mul,liftTwo_trace] at h₂
  exact two_trace_nilpotent B ((mul_eq_zero.mp h₁).resolve_left hcard)
    ((mul_eq_zero.mp h₂).resolve_left hcard)

def raise : Matrix (Fin 2) (Fin 2) ℂ := !![0,0;1,0]
def lower : Matrix (Fin 2) (Fin 2) ℂ := !![0,1;0,0]

/-- Actual block form: an arbitrary linear operator intertwining the
boundary raising/lowering with opposite phase factors must factorize
across the boundary qubit. The tail matrix is its 00 block. -/
theorem boundary_intertwiner_factorization
    (U : Matrix (Fin 2 × ι) (Fin 2 × ι) ℂ) (z w : ℂ)
    (hR : U*liftTwo raise=z • (liftTwo raise*U))
    (hL : U*liftTwo lower=w • (liftTwo lower*U)) :
    ∀ i j x y, U (i,x) (j,y) =
      if i=j then (if i=0 then 1 else z)*U (0,x) (0,y) else 0 := by
  intro i j x y
  have h01 := congrArg (fun A : Matrix (Fin 2 × ι) (Fin 2 × ι) ℂ => A (0,x) (0,y)) hR
  have h11 := congrArg (fun A : Matrix (Fin 2 × ι) (Fin 2 × ι) ℂ => A (1,x) (0,y)) hR
  have h10 := congrArg (fun A : Matrix (Fin 2 × ι) (Fin 2 × ι) ℂ => A (1,x) (1,y)) hL
  simp [Matrix.mul_apply,liftTwo,raise,lower,Fintype.sum_prod_type,
    Fin.sum_univ_two,Matrix.smul_apply,smul_eq_mul] at h01 h11 h10
  fin_cases i <;> fin_cases j <;> simp [h01,h11,h10]

end

/-- If every coordinate of the reference sequence changes at least once,
a common shift of all its one-hot vectors must be zero. -/
theorem onehot_shift_rigidity {T S : Type*} [DecidableEq S]
    (x y : T → S) (c : S → ℤ)
    (hx : ∀ a : S, ∃ t : T, x t≠a)
    (he : ∀ t a, (if y t=a then (1:ℤ) else 0)-
      (if x t=a then (1:ℤ) else 0)=c a) :
    y=x := by
  funext t
  by_contra ht
  have hc : c (x t) = -1 := by
    have hh := he t (x t)
    simpa [ht] using hh.symm
  obtain ⟨u,hu⟩ := hx (x t)
  have hh := he u (x t)
  rw [hc,if_neg hu,sub_zero] at hh
  split_ifs at hh <;> omega

end PhysicsResearch.BoundarySymmetry
