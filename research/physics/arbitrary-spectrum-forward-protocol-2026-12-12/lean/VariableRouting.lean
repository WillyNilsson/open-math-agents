import Mathlib

/-! Integer-slot version of the preemptive cyclic interval schedule.
Distinct positions in a concatenated schedule are assigned to a
time slot and a capacity lane. -/
namespace PhysicsResearch.VariableRouting

theorem within_job_injective (T start length : ℕ) (hl : length ≤ T) :
    Function.Injective (fun i : Fin length => (start+i.val)%T) := by
  intro i j h
  have he : start+i.val ≡ start+j.val [MOD T] := h
  have hc := Nat.ModEq.add_left_cancel' start he
  change i.val%T=j.val%T at hc
  rw [Nat.mod_eq_of_lt (i.isLt.trans_le hl),
    Nat.mod_eq_of_lt (j.isLt.trans_le hl)] at hc
  exact Fin.ext hc

theorem slot_lane_injective (a T : ℕ) :
    Function.Injective (fun p : Fin (a*T) => (p.val%T,p.val/T)) := by
  intro p q h
  have h1 := congrArg Prod.fst h
  have h2 := congrArg Prod.snd h
  change p.val%T=q.val%T at h1
  change p.val/T=q.val/T at h2
  apply Fin.ext
  calc
    p.val = p.val%T+T*(p.val/T) := (Nat.mod_add_div _ _).symm
    _ = q.val%T+T*(q.val/T) := by rw [h1,h2]
    _ = q.val := Nat.mod_add_div _ _

theorem slot_lane_bound (a T : ℕ) (hT : 0 < T) (p : Fin (a*T)) :
    p.val/T < a := by
  apply (Nat.div_lt_iff_lt_mul hT).mpr
  simpa only [mul_comm] using p.isLt

/-- Every slot's occurrences inject into the finite capacity lanes. -/
theorem slot_capacity (a T : ℕ) (hT : 0 < T) (s : ℕ) :
    ((Finset.univ : Finset (Fin (a*T))).filter (fun p => p.val%T=s)).card ≤ a := by
  classical
  let S := (Finset.univ : Finset (Fin (a*T))).filter (fun p => p.val%T=s)
  let f (p : Fin (a*T)) : Fin a := ⟨p.val/T,slot_lane_bound a T hT p⟩
  have hcard : S.card ≤ (Finset.univ : Finset (Fin a)).card := by
    apply Finset.card_le_card_of_injOn f
    · intro p _; simp
    · intro p hp q hq he
      apply slot_lane_injective a T
      apply Prod.ext
      · exact (Finset.mem_filter.mp hp).2.trans (Finset.mem_filter.mp hq).2.symm
      · exact congrArg Fin.val he
  simpa [S] using hcard

/-- An unused part of the oracle spectrum can be sign-refocused without
altering the intended commuting active rotation. -/
theorem refocus_product {G : Type*} [Group G] (U V : G)
    (h : Commute U V) : (U*V)*(U*V⁻¹)=U*U := by
  calc
    _ = U*(V*U)*V⁻¹ := by simp only [mul_assoc]
    _ = U*(U*V)*V⁻¹ := by rw [← h.eq]
    _ = U*U := by simp [mul_assoc]

end PhysicsResearch.VariableRouting
