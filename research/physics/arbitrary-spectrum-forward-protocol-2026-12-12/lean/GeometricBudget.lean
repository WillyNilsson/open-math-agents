import Mathlib

/-! Finite principal-angle inequalities. The identification with the
spectrum of the product of two reflections and the length bound for
unitary paths are established in the written research note. -/
namespace PhysicsResearch.GeometricBudget
noncomputable section
open scoped BigOperators

def average {d : ℕ} (f : Fin d → ℝ) : ℝ :=
  (∑ i, f i)/(d:ℝ)

theorem average_sin_le {d : ℕ} (hd : 0 < d) (x : Fin d → ℝ)
    (hx : ∀ i, 0 ≤ x i ∧ x i ≤ Real.pi/2) :
    average (fun i => Real.sin (x i)) ≤ Real.sin (average x) := by
  have hd0 : 0 < (d:ℝ) := by exact_mod_cast hd
  let w : Fin d → ℝ := fun _ => 1/(d:ℝ)
  have hw : ∀ i ∈ (Finset.univ : Finset (Fin d)), 0 ≤ w i := by
    intro i _
    dsimp [w]
    positivity
  have hs : ∑ i : Fin d, w i = 1 := by
    simp [w,nsmul_eq_mul,hd0.ne'] <;> field_simp
  have hm : ∀ i ∈ (Finset.univ : Finset (Fin d)), x i ∈ Set.Icc (0:ℝ) Real.pi := by
    intro i _
    exact ⟨(hx i).1,(hx i).2.trans (by linarith [Real.pi_pos])⟩
  have hc : ConcaveOn ℝ (Set.Icc (0:ℝ) Real.pi) Real.sin :=
    StrictConcaveOn.concaveOn strictConcaveOn_sin_Icc
  have h := ConcaveOn.le_map_sum hc
    (t:=Finset.univ) (w:=w) (p:=x) hw hs hm
  have he (f : Fin d → ℝ) : (∑ i, w i • f i) = average f := by
    simp only [w,smul_eq_mul,average,← Finset.mul_sum]
    ring
  rw [he (fun i=>Real.sin (x i)),he x] at h
  exact h

theorem average_nonneg {d : ℕ} (x : Fin d → ℝ) (hx : ∀ i, 0 ≤ x i) :
    0 ≤ average x := by
  unfold average
  exact div_nonneg (Finset.sum_nonneg (fun i _ => hx i)) (by positivity)

theorem average_le {d : ℕ} (hd : 0 < d) (x : Fin d → ℝ) (c : ℝ)
    (hx : ∀ i, x i ≤ c) : average x ≤ c := by
  have hd0 : 0 < (d:ℝ) := by exact_mod_cast hd
  apply (div_le_iff₀ hd0).mpr
  calc
    _ ≤ ∑ _i : Fin d, c := Finset.sum_le_sum (fun i _ => hx i)
    _ = _ := by simp [nsmul_eq_mul] <;> ring

/-- Jensen on the principal-angle list gives a nonlinear lower bound
on its sum for any required normalized trace-distance contrast. -/
theorem sum_angle_lower {d : ℕ} (hd : 0 < d) (x : Fin d → ℝ)
    (hx : ∀ i, 0 ≤ x i ∧ x i ≤ Real.pi/2)
    (δ : ℝ) (hδ : 0 ≤ δ) (hδ1 : δ ≤ 1)
    (hcontrast : δ ≤ average (fun i => Real.sin (x i))) :
    (d:ℝ)*Real.arcsin δ ≤ ∑ i, x i := by
  have hd0 : 0 < (d:ℝ) := by exact_mod_cast hd
  have ha0 := average_nonneg x (fun i => (hx i).1)
  have ha1 := average_le hd x (Real.pi/2) (fun i => (hx i).2)
  have ha : Real.arcsin δ ≤ average x := by
    apply (Real.arcsin_le_iff_le_sin
      ⟨by linarith, hδ1⟩ ⟨by linarith [Real.pi_pos],ha1⟩).2
    exact hcontrast.trans (average_sin_le hd x hx)
  unfold average at ha
  have hh := (le_div_iff₀ hd0).mp ha
  simpa only [mul_comm] using hh

/-- The trace-norm angular budget and the largest-angle budget combine
into two independent necessary time inequalities. -/
theorem geometric_time_budget {d : ℕ} (hd : 0 < d) (x : Fin d → ℝ)
    (hx : ∀ i, 0 ≤ x i ∧ x i ≤ Real.pi/2)
    (a rate T δ : ℝ) (ha : 0 < a) (hrate : 0 < rate)
    (hδ : 0 ≤ δ) (hδ1 : δ ≤ 1)
    (hc : δ ≤ average (fun i => Real.sin (x i)))
    (hs : (∑ i, x i) ≤ a*rate*T) (hm : ∀ i, x i ≤ rate*T) :
    max ((d:ℝ)*Real.arcsin δ/(a*rate)) (Real.arcsin δ/rate) ≤ T := by
  have hd0 : 0 < (d:ℝ) := by exact_mod_cast hd
  have hsum := sum_angle_lower hd x hx δ hδ hδ1 hc
  apply max_le
  · apply (div_le_iff₀ (mul_pos ha hrate)).mpr
    exact (hsum.trans hs).trans_eq (by ring)
  · apply (div_le_iff₀ hrate).mpr
    have hh : Real.arcsin δ ≤ average x := by
      unfold average
      apply (le_div_iff₀ hd0).mpr
      simpa only [mul_comm] using hsum
    exact (hh.trans (average_le hd x (rate*T) hm)).trans_eq (by ring)

/-- Perfect output orthogonality has an angle cost pi/2 per initial
support dimension. -/
theorem perfect_geometric_time_budget {d : ℕ} (hd : 0 < d) (x : Fin d → ℝ)
    (hx : ∀ i, 0 ≤ x i ∧ x i ≤ Real.pi/2)
    (a rate T : ℝ) (ha : 0 < a) (hrate : 0 < rate)
    (hc : 1 ≤ average (fun i => Real.sin (x i)))
    (hs : (∑ i, x i) ≤ a*rate*T) (hm : ∀ i, x i ≤ rate*T) :
    max ((d:ℝ)*(Real.pi/2)/(a*rate)) ((Real.pi/2)/rate) ≤ T := by
  simpa only [Real.arcsin_one] using
    geometric_time_budget hd x hx a rate T 1 ha hrate zero_le_one le_rfl hc hs hm

end
end PhysicsResearch.GeometricBudget
