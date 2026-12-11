import Mathlib
import Mathlib.Tactic.NoncommRing

/-! Clifford endpoint swap gives an exact high-order scalar word. The
identity holds in an arbitrary complex algebra and hence in actual
finite spin matrices. The transfer and spatial gauge realization are
separate physical statements, proved in the written report. -/
namespace PhysicsResearch.LocalHierarchy
noncomputable section
variable {R : Type*} [Ring R] [Algebra ℂ R]

def mix (A B : R) (x : ℝ) : R :=
  (Real.cos x : ℂ) • A + (Real.sin x : ℂ) • B

def turn (J : R) (x : ℝ) : R :=
  (Real.cos x : ℂ) • (1:R) + (Real.sin x : ℂ) • J

theorem car_product_square (A B : R) (ha : A*A=1) (hb : B*B=1)
    (hc : B*A=-(A*B)) : (A*B)*(A*B) = -1 := by
  calc
    _ = A*(B*A)*B := by noncomm_ring
    _ = A*(-(A*B))*B := by rw [hc]
    _ = -((A*A)*(B*B)) := by noncomm_ring
    _ = -1 := by rw [ha,hb,one_mul]

theorem turn_add (J : R) (hJ : J*J = -1) (x y : ℝ) :
    turn J x * turn J y = turn J (x+y) := by
  unfold turn
  simp only [add_mul,mul_add,smul_mul_assoc,mul_smul_comm,smul_smul,
    one_mul,mul_one,hJ,smul_neg,Real.cos_add,Real.sin_add,
    Complex.ofReal_add,Complex.ofReal_sub,Complex.ofReal_mul]
  module

theorem turn_pow (J : R) (hJ : J*J = -1) (x : ℝ) (m : ℕ) :
    (turn J x)^m = turn J ((m:ℝ)*x) := by
  induction m with
  | zero => simp [turn]
  | succ m ih =>
    rw [pow_succ,ih,turn_add J hJ]
    congr 1
    push_cast
    ring

theorem swapped_mix_product (A B : R) (ha : A*A=1) (hb : B*B=1)
    (hc : B*A=-(A*B)) (x : ℝ) :
    mix B A x * mix A B x = turn (A*B) (2*x-Real.pi/2) := by
  unfold mix turn
  simp only [add_mul,mul_add,smul_mul_assoc,mul_smul_comm,smul_smul,
    ha,hb,hc,smul_neg,Real.cos_sub,Real.sin_sub,Real.cos_pi_div_two,
    Real.sin_pi_div_two,mul_zero,zero_mul,zero_add,add_zero,sub_zero,
    zero_sub,mul_one,one_mul,Real.sin_two_mul,Real.cos_two_mul',
    Complex.ofReal_add,Complex.ofReal_sub,Complex.ofReal_mul,Complex.ofReal_neg,
    Complex.ofReal_ofNat]
  module

theorem swapped_mix_word (A B : R) (ha : A*A=1) (hb : B*B=1)
    (hc : B*A=-(A*B)) (x : ℝ) (m : ℕ) :
    (mix B A x * mix A B x)^m =
      turn (A*B) ((m:ℝ)*(2*x-Real.pi/2)) := by
  rw [swapped_mix_product A B ha hb hc,turn_pow _ (car_product_square A B ha hb hc)]

/-- Use m=2k, M=4k. The shifted angle grids then produce opposite
scalar matrices, regardless of j. In the application M is a power of 2. -/
theorem exact_shifted_swap_witness (A B : R) (ha : A*A=1) (hb : B*B=1)
    (hc : B*A=-(A*B)) (k : ℕ) (hk : 0 < k) (j a : ℕ) :
    (mix B A (Real.pi*(2*(j:ℝ)+(a:ℝ))/(4*(k:ℝ))) *
      mix A B (Real.pi*(2*(j:ℝ)+(a:ℝ))/(4*(k:ℝ))))^(2*k) =
      ((-1:ℂ)^(a+k)) • (1:R) := by
  rw [swapped_mix_word A B ha hb hc]
  have hk0 : (k:ℝ)≠0 := by exact_mod_cast (Nat.ne_of_gt hk)
  have he : ((2*k:ℕ):ℝ)*(2*(Real.pi*(2*(j:ℝ)+(a:ℝ))/(4*(k:ℝ)))-Real.pi/2) =
      ((2*(j:ℝ)+(a:ℝ))-(k:ℝ))*Real.pi := by
    push_cast
    field_simp [hk0] <;> ring
  rw [he]
  have harg : ((2*(j:ℝ)+(a:ℝ))-(k:ℝ))*Real.pi =
      (((2*j+a:ℕ):ℝ) - (k:ℝ))*Real.pi := by push_cast; ring
  rw [harg,sub_mul]
  unfold turn
  rw [Real.cos_sub,Real.sin_sub,Real.cos_nat_mul_pi,Real.cos_nat_mul_pi,
    Real.sin_nat_mul_pi,Real.sin_nat_mul_pi]
  simp only [mul_zero,zero_mul,add_zero,sub_self,Complex.ofReal_zero,zero_smul,add_zero,
    Complex.ofReal_mul,Complex.ofReal_pow,Complex.ofReal_neg,Complex.ofReal_one]
  rw [show 2*j+a= a+2*j by omega,pow_add,pow_mul]
  norm_num
  rw [← pow_add]

/-- Explicit pair of scalar words, with the two grid offsets 0 and 1. -/
theorem shifted_swap_opposites (A B : R) (ha : A*A=1) (hb : B*B=1)
    (hc : B*A=-(A*B)) (k : ℕ) (hk : 0 < k) (j : ℕ) :
    (mix B A (Real.pi*(2*(j:ℝ)+1)/(4*(k:ℝ))) *
      mix A B (Real.pi*(2*(j:ℝ)+1)/(4*(k:ℝ))))^(2*k) =
      -((mix B A (Real.pi*(2*(j:ℝ)+0)/(4*(k:ℝ))) *
      mix A B (Real.pi*(2*(j:ℝ)+0)/(4*(k:ℝ))))^(2*k)) := by
  have h0 := exact_shifted_swap_witness A B ha hb hc k hk j 0
  have h1 := exact_shifted_swap_witness A B ha hb hc k hk j 1
  push_cast at h0 h1
  rw [h1,h0,zero_add,Nat.add_comm 1 k,pow_succ]
  simp

/-- Scalar recurrence that certifies the locally accumulated alternating
gauge. It uses no numerical trigonometry. -/
def accumGauge (angles : List ℝ) : ℝ :=
  angles.sum

theorem accumulated_step (s x : ℝ) (p : ℝ) (hp : p=1 ∨ p = -1) :
    -(-p*s)+p*x = p*(s+x) := by ring

end
end PhysicsResearch.LocalHierarchy
