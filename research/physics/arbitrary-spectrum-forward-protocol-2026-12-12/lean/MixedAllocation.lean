import GeometricBudget

/-! Exact finite grouping of the principal-angle budget for arbitrary
memory spectra, and a separable optimization certificate. -/
namespace PhysicsResearch.MixedAllocation
noncomputable section
open scoped BigOperators
open PhysicsResearch.GeometricBudget

theorem weighted_group_angles {d m : ℕ} (hd : 0 < d)
    (x : Fin m → Fin d → ℝ) (w : Fin m → ℝ)
    (hw : ∀ j, 0 ≤ w j)
    (hx : ∀ j i, 0 ≤ x j i ∧ x j i ≤ Real.pi/2) :
    (∑ j, w j * average (fun i => Real.sin (x j i))) ≤
      ∑ j, w j * Real.sin (average (x j)) := by
  apply Finset.sum_le_sum
  intro j _
  exact mul_le_mul_of_nonneg_left (average_sin_le hd (x j) (hx j)) (hw j)

theorem grouped_angle_total {d m : ℕ} (x : Fin m → Fin d → ℝ) :
    (∑ j, average (x j)) = (∑ j, ∑ i,x j i)/(d:ℝ) := by
  simp only [average,Finset.sum_div]

theorem grouped_feasibility {d m : ℕ} (hd : 0 < d)
    (x : Fin m → Fin d → ℝ) (c B : ℝ)
    (hx : ∀ j i, 0 ≤ x j i ∧ x j i ≤ c)
    (hB : (∑ j, ∑ i,x j i) ≤ (d:ℝ)*B) :
    (∀ j, 0 ≤ average (x j) ∧ average (x j) ≤ c) ∧
      (∑ j, average (x j)) ≤ B := by
  constructor
  · intro j
    exact ⟨average_nonneg _ (fun i => (hx j i).1),
      average_le hd _ _ (fun i => (hx j i).2)⟩
  · rw [grouped_angle_total]
    have hd0 : 0 < (d:ℝ) := by exact_mod_cast hd
    apply (div_le_iff₀ hd0).mpr
    simpa only [mul_comm] using hB

/-- Componentwise optimality with a nonnegative common price and
complementary slackness certifies the global optimum. -/
theorem penalty_certificate {m : ℕ} (w x y : Fin m → ℝ) (price B : ℝ)
    (hp : 0 ≤ price) (hx : ∑ i,x i ≤ B)
    (hslack : price=0 ∨ ∑ i,y i=B)
    (hlocal : ∀ i, w i*Real.sin (x i)-price*x i ≤
      w i*Real.sin (y i)-price*y i) :
    (∑ i,w i*Real.sin (x i)) ≤ ∑ i,w i*Real.sin (y i) := by
  have hh := Finset.sum_le_sum (fun i (_ : i ∈ (Finset.univ : Finset (Fin m))) => hlocal i)
  simp only [Finset.sum_sub_distrib,← Finset.mul_sum] at hh
  rcases hslack with h|h
  · simpa [h] using hh
  · have hb := mul_le_mul_of_nonneg_left hx hp
    rw [← h] at hb
    linarith

end
end PhysicsResearch.MixedAllocation
