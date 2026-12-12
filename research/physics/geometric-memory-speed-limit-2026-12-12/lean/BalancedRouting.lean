import Mathlib

/-! A cyclic routing schedule for any integer number of state pairs
and any finite oracle capacity. Each batch uses distinct pairs, and
each pair occurs exactly b times in the full cycle of J starts. -/
namespace PhysicsResearch.BalancedRouting
noncomputable section
open scoped BigOperators

def route {J b : ℕ} (s : ZMod J) (i : Fin b) : ZMod J :=
  s + (i.val : ZMod J)

theorem route_injective {J b : ℕ} (hb : b ≤ J) (s : ZMod J) :
    Function.Injective (route (b:=b) s) := by
  intro i j h
  have he : (i.val : ZMod J) = (j.val : ZMod J) := add_left_cancel h
  have hval := congrArg ZMod.val he
  rw [ZMod.val_natCast_of_lt (i.isLt.trans_le hb),
      ZMod.val_natCast_of_lt (j.isLt.trans_le hb)] at hval
  exact Fin.ext hval

theorem shift_count (J : ℕ) [NeZero J] (x t : ZMod J) :
    (∑ s : ZMod J, if s+t=x then (1:ℕ) else 0) = 1 := by
  classical
  have he (s : ZMod J) : s+t=x ↔ s=x-t := by
    constructor
    · intro h
      rw [← h,add_sub_cancel_right]
    · intro h
      rw [h,sub_add_cancel]
  simp_rw [he]
  simp

/-- The actual finite integer count: each pair receives the same
number of interactions, without a divisibility assumption. -/
theorem balanced_cycle_count (J b : ℕ) [NeZero J] (x : ZMod J) :
    (∑ s : ZMod J, ∑ i : Fin b, if route s i=x then (1:ℕ) else 0) = b := by
  classical
  rw [Finset.sum_comm]
  calc
    _ = ∑ _i : Fin b, (1:ℕ) := by
      apply Finset.sum_congr rfl
      intro i _
      exact shift_count J x (i.val : ZMod J)
    _ = b := by simp

theorem balanced_cycle_time (J b : ℕ) (hb : 0 < b) (rate θ : ℝ) (hrate : 0 < rate) :
    (J:ℝ)*(θ/((b:ℝ)*rate)) = ((J:ℝ)/(b:ℝ))*(θ/rate) := by
  have hb0 : (b:ℝ)≠0 := by exact_mod_cast (Nat.ne_of_gt hb)
  field_simp [hb0,hrate.ne'] <;> ring

/-- Matching allocation time with a capacity of a pairs per interval. -/
theorem min_capacity_time (J a : ℕ) (hJ : 0 < J) (ha : 0 < a)
    (rate θ : ℝ) (hrate : 0 < rate) :
    (J:ℝ)*(θ/((min J a:ℕ):ℝ)/rate) =
      max 1 ((J:ℝ)/(a:ℝ))*(θ/rate) := by
  have hJ0 : 0 < (J:ℝ) := by exact_mod_cast hJ
  have ha0 : 0 < (a:ℝ) := by exact_mod_cast ha
  rcases le_total J a with h|h
  · have h' : (J:ℝ)/(a:ℝ) ≤ 1 := by
      apply (div_le_iff₀ ha0).mpr
      simpa using (show (J:ℝ) ≤ (a:ℝ) by exact_mod_cast h)
    rw [min_eq_left h,max_eq_left h']
    field_simp [hJ0.ne',hrate.ne'] <;> ring
  · have h' : 1 ≤ (J:ℝ)/(a:ℝ) := by
      apply (le_div_iff₀ ha0).mpr
      simpa using (show (a:ℝ) ≤ (J:ℝ) by exact_mod_cast h)
    rw [min_eq_right h,max_eq_right h']
    field_simp [ha0.ne',hrate.ne'] <;> ring

end
end PhysicsResearch.BalancedRouting
