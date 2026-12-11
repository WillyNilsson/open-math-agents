import Mathlib.Data.Nat.Basic

/-! A finite-walk first-exit cut certificate. The state space need not be finite;
the conclusion quantifies over every finite walk, including repeated vertices. -/

namespace PC253

theorem finite_walk_first_exit {α : Type*} (inside : α → Prop)
    (p : ℕ → α) (length : ℕ) (hstart : inside (p 0))
    (hend : ¬ inside (p length)) :
    ∃ k, k < length ∧ inside (p k) ∧ ¬ inside (p (k + 1)) := by
  classical
  induction length with
  | zero => exact False.elim (hend hstart)
  | succ length ih =>
      by_cases hlast : inside (p length)
      · exact ⟨length, Nat.lt_succ_self length, hlast, hend⟩
      · obtain ⟨k, hk, hkin, hkout⟩ := ih hlast
        exact ⟨k, Nat.lt_trans hk (Nat.lt_succ_self length), hkin, hkout⟩

/-- Every finite path from inside a cut to outside encounters the certified
boundary height, with no restriction on its length or repeated vertices. -/
theorem finite_walk_cut_bound {α : Type*} (inside : α → Prop)
    (step : α → α → Prop) (height : α → ℕ) (bound : ℕ)
    (hboundary : ∀ x y, inside x → step x y → ¬ inside y → bound ≤ height y)
    (p : ℕ → α) (length : ℕ) (hstart : inside (p 0))
    (hend : ¬ inside (p length))
    (hstep : ∀ k, k < length → step (p k) (p (k + 1))) :
    ∃ k, k ≤ length ∧ bound ≤ height (p k) := by
  obtain ⟨k, hk, hkin, hkout⟩ := finite_walk_first_exit inside p length hstart hend
  exact ⟨k + 1, Nat.succ_le_of_lt hk,
    hboundary (p k) (p (k + 1)) hkin (hstep k hk) hkout⟩

end PC253
