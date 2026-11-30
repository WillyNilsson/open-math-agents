import Uniform12820
import OrbitCount
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Tactic.NormNum

namespace Minimum12820

private theorem sizeDichotomy {r m n : ℕ} (hr : 5 ≤ r) (hm : 0 < m)
    (hsize : 1+m*r ≤ n) (hdvd : r ∣ 2*m) :
    26 ≤ n ∨ (r=6 ∧ m=3) := by
  by_cases h : 26 ≤ n
  · exact Or.inl h
  right
  have hle := Nat.le_of_dvd (by omega : 0 < 2 * m) hdvd
  have hr' : r ≤ 6 := by
    by_contra! hn
    have hm' : 4 ≤ m := by omega
    have hprod := Nat.mul_le_mul hm' hn
    omega
  interval_cases r <;> omega

/-- Separate the general argument from the single finite calculation. -/
theorem lowerBound_from_19
    (exception19 : ∀ (W : Data (Option (Fin 3 × ZMod 6))),
      W.e = none → (∀ i t, W.B (some (i,t)) = some (i,t+1)) → False)
    {A : Type*} [Fintype A] [Nontrivial A] (op : A → A → A)
    (law : ∀ x y z, x = op y (op (op x (op x (op z z))) y)) : 26 ≤ Fintype.card A := by
  classical
  let D := fromLaw op (Classical.arbitrary A) law
  obtain ⟨r,hr,I,fi,ni,W,hr5,hsize,he,hs⟩ := uniformModel D
  have b (x) : W.B x = orbitStep 1 x := by
    cases x with
    | none => rw [← he,W.fixedE,he]; rfl
    | some p => exact hs p.1 p.2
  have dvd := uniformOrbitCount W.op W.leftInj W.rightInj
    (fun x => (W.sq x).trans he)
    (by intro x; rw [← he,W.leftE])
    (by intro x; rw [← he,W.rightE,b])
    (by intro x y; rw [← b,← b,← W.aut,b])
  rcases sizeDichotomy hr5 (Fintype.card_pos (α := I)) hsize dvd with h | ⟨rfl,hm⟩
  · exact h
  · let f : Fin 3 ≃ I := Fintype.equivOfCardEq (by simpa using hm.symm)
    let g : Option (Fin 3 × ZMod 6) ≃ Option (I × ZMod 6) :=
      Equiv.optionCongr (Equiv.prodCongr f (Equiv.refl _))
    let T := W.transport g
    exfalso
    apply exception19 T
    · change g.symm W.e = none
      rw [he]; rfl
    · intro i t
      apply g.injective
      change g (g.symm (W.B _)) = _
      rw [g.apply_symm_apply]
      exact hs (f i) t

end Minimum12820
