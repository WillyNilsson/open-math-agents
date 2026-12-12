import Mathlib

/-! Elementary exact algebra and finite interpolation certificate
underlying the quantitative chronological-word experiment. The
physical derivative and Lagrange assembly are proved in writing. -/
namespace PhysicsResearch.ForwardSignal
noncomputable section
open scoped BigOperators

theorem hexagonal_norm_integer (x y : ℤ) (h : x≠0 ∨ y≠0) :
    1 ≤ x^2+x*y+y^2 := by
  have he : 4*(x^2+x*y+y^2)=(2*x+y)^2+3*y^2 := by ring
  have hp : 0 < x^2+x*y+y^2 := by
    by_cases hy : y=0
    · have hx : x≠0 := h.resolve_right (not_not.mpr hy)
      have hs : 0 < x*x := mul_self_pos.mpr hx
      simp [hy,pow_two,hs]
    · have hs : 0 < y*y := mul_self_pos.mpr hy
      nlinarith only [he,sq_nonneg (2*x+y),hs]
  omega

/-- Actual ordered sample intervals, each containing s+1 integer nodes. -/
def orderedNode (m s : ℕ) (j : Fin m) (k : Fin (s+1)) : ℕ :=
  (m-1-j.val)*(s+1)+k.val+1

theorem orderedNode_strict {m s : ℕ} {i j : Fin m} (h : i.val<j.val)
    (a b : Fin (s+1)) : orderedNode m s j b < orderedNode m s i a := by
  have hi := i.isLt
  have hj := j.isLt
  have ha := a.isLt
  have hb := b.isLt
  have hd : m-1-j.val+1 ≤ m-1-i.val := by omega
  have hh := Nat.mul_le_mul_right (s+1) hd
  rw [Nat.add_mul,one_mul] at hh
  unfold orderedNode
  omega

theorem orderedNode_bound {m s : ℕ} (j : Fin m) (k : Fin (s+1)) :
    orderedNode m s j k ≤ m*(s+1) := by
  have hj := j.isLt
  have hk := k.isLt
  have h0 : m-1-j.val+1 ≤ m := by omega
  have hh := Nat.mul_le_mul_right (s+1) h0
  rw [Nat.add_mul,one_mul] at hh
  unfold orderedNode
  omega

/-- A nonzero Taylor coefficient with a controlled interpolation
functional and a uniform remainder implies a nonzero sampled value. -/
theorem finite_interpolation_signal {ι : Type*} [Fintype ι]
    (c p f : ι → ℂ) (z : ℂ) (A B err : ℝ)
    (hA : 0 < A) (hB : 0 < B) (herr : 0 ≤ err)
    (hz : z=∑ i,c i*p i) (hmag : A ≤ ‖z‖)
    (hcoef : (∑ i,‖c i‖) ≤ B)
    (hrem : ∀ i, ‖p i-f i‖ ≤ err)
    (hsmall : B*err ≤ A/4) :
    ∃ i, A/(2*B) ≤ ‖f i‖ := by
  by_contra! h
  have hterm (i : ι) : ‖p i‖ ≤ A/(2*B)+err := by
    have he : p i = (p i-f i)+f i := by ring
    rw [he]
    exact (norm_add_le _ _).trans (by linarith [hrem i,h i])
  have hnon : 0 ≤ A/(2*B)+err := by positivity
  have hb : ‖z‖ ≤ B*(A/(2*B)+err) := by
    rw [hz]
    calc
      _ ≤ ∑ i,‖c i*p i‖ := norm_sum_le _ _
      _ ≤ ∑ i,‖c i‖*(A/(2*B)+err) := by
        apply Finset.sum_le_sum
        intro i _
        rw [norm_mul]
        exact mul_le_mul_of_nonneg_left (hterm i) (norm_nonneg _)
      _ = (∑ i,‖c i‖)*(A/(2*B)+err) := (Finset.sum_mul _ _ _).symm
      _ ≤ _ := mul_le_mul_of_nonneg_right hcoef hnon
  have he : B*(A/(2*B)+err)=A/2+B*err := by field_simp [hB.ne'] <;> ring
  rw [he] at hb
  linarith

end
end PhysicsResearch.ForwardSignal
