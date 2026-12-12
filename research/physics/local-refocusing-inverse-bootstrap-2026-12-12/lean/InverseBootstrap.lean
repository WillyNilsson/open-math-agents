import Mathlib

/-! A finite noncommutative product estimate. Exact cancellation of
the linear errors leaves a quadratic bound. The Weyl Eulerian
sequence and matrix-logarithm step are written in the report. -/
namespace PhysicsResearch.InverseBootstrap
noncomputable section

variable {R : Type*} [NormedRing R] [NormOneClass R]

def nearProd (w : List R) : R := (w.map (fun x => 1+x)).prod

theorem nearProd_bound (w : List R) (e : ℝ) (he : 0 ≤ e)
    (hw : ∀ x∈w, ‖x‖≤e) :
    ‖nearProd w‖≤(1+e)^w.length := by
  induction w with
  | nil => simp [nearProd]
  | cons x w ih =>
    have hx := hw x (by simp)
    have ht : ∀ y∈w, ‖y‖≤e := fun y hy => hw y (List.mem_cons_of_mem _ hy)
    have hn : ‖(1:R)+x‖≤1+e := by
      calc
        _ ≤ ‖(1:R)‖+‖x‖ := norm_add_le _ _
        _ = 1+‖x‖ := by rw [norm_one]
        _ ≤ _ := add_le_add le_rfl hx
    simp only [nearProd,List.map_cons,List.prod_cons,List.length_cons]
    calc
      _ ≤ ‖1+x‖*‖nearProd w‖ := norm_mul_le _ _
      _ ≤ (1+e)*(1+e)^w.length := mul_le_mul hn (ih ht) (norm_nonneg _) (by positivity)
      _ = _ := by rw [pow_succ]; ring

theorem nearProd_delta (w : List R) (e : ℝ) (he : 0 ≤ e)
    (hw : ∀ x∈w, ‖x‖≤e) :
    ‖nearProd w-1‖≤(w.length:ℝ)*e*(1+e)^w.length := by
  induction w with
  | nil => simp [nearProd]
  | cons x w ih =>
    have hx := hw x (by simp)
    have ht : ∀ y∈w, ‖y‖≤e := fun y hy => hw y (List.mem_cons_of_mem _ hy)
    have hn := nearProd_bound w e he ht
    have hi := ih ht
    have hp : (1:ℝ)≤1+e := by linarith
    have heq : nearProd (x::w)-1=(nearProd w-1)+x*nearProd w := by
      simp only [nearProd,List.map_cons,List.prod_cons,add_mul,one_mul]
      abel
    rw [heq,List.length_cons,Nat.cast_succ]
    calc
      _ ≤ ‖nearProd w-1‖+‖x*nearProd w‖ := norm_add_le _ _
      _ ≤ (w.length:ℝ)*e*(1+e)^w.length+e*(1+e)^w.length :=
        add_le_add hi ((norm_mul_le _ _).trans (mul_le_mul hx hn (norm_nonneg _) he))
      _ = ((w.length:ℝ)+1)*e*(1+e)^w.length := by ring
      _ ≤ _ := by
        rw [pow_succ (1+e) w.length]
        have hnn : 0≤((w.length:ℝ)+1)*e*(1+e)^w.length := by positivity
        calc
          _ ≤ (((w.length:ℝ)+1)*e*(1+e)^w.length)*(1+e) := by
            simpa using mul_le_mul_of_nonneg_left hp hnn
          _ = _ := by ring

/-- Actual list-product quadratic remainder, uniform in the ring
dimension. No commutation of the error matrices is used. -/
theorem nearProd_quadratic (w : List R) (e : ℝ) (he : 0 ≤ e)
    (hw : ∀ x∈w, ‖x‖≤e) :
    ‖nearProd w-1-w.sum‖≤(w.length:ℝ)^2*e^2*(1+e)^w.length := by
  induction w with
  | nil => simp [nearProd]
  | cons x w ih =>
    have hx := hw x (by simp)
    have ht : ∀ y∈w, ‖y‖≤e := fun y hy => hw y (List.mem_cons_of_mem _ hy)
    have hd := nearProd_delta w e he ht
    have hi := ih ht
    have heq : nearProd (x::w)-1-(x::w).sum =
        (nearProd w-1-w.sum)+x*(nearProd w-1) := by
      simp only [nearProd,List.map_cons,List.prod_cons,List.sum_cons,add_mul,one_mul,mul_sub,mul_one]
      abel
    rw [heq,List.length_cons,Nat.cast_succ]
    calc
      _ ≤ ‖nearProd w-1-w.sum‖+‖x*(nearProd w-1)‖ := norm_add_le _ _
      _ ≤ (w.length:ℝ)^2*e^2*(1+e)^w.length+e*((w.length:ℝ)*e*(1+e)^w.length) :=
        add_le_add hi ((norm_mul_le _ _).trans (mul_le_mul hx hd (norm_nonneg _) he))
      _ = ((w.length:ℝ)^2+(w.length:ℝ))*e^2*(1+e)^w.length := by ring
      _ ≤ ((w.length:ℝ)+1)^2*e^2*(1+e)^w.length := by
        have h : (w.length:ℝ)^2+(w.length:ℝ) ≤ ((w.length:ℝ)+1)^2 := by nlinarith
        exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right h (sq_nonneg _)) (by positivity)
      _ ≤ _ := by
        rw [pow_succ (1+e) w.length]
        have hnn : 0≤((w.length:ℝ)+1)^2*e^2*(1+e)^w.length := by positivity
        have hp : (1:ℝ)≤1+e := by linarith
        calc
          _ ≤ (((w.length:ℝ)+1)^2*e^2*(1+e)^w.length)*(1+e) := by
            simpa using mul_le_mul_of_nonneg_left hp hnn
          _ = _ := by ring

theorem zero_linear_product (w : List R) (e : ℝ) (he : 0≤e)
    (hw : ∀ x∈w, ‖x‖≤e) (hz : w.sum=0) :
    ‖nearProd w-1‖≤(w.length:ℝ)^2*e^2*(1+e)^w.length := by
  simpa only [hz,sub_zero] using nearProd_quadratic w e he hw

/-- The precision recursion: a quadratic correction with a bounded
overhead can tolerate synthesis error amplification. -/
theorem bootstrap_error (e C P : ℝ) (he : 0≤e) (hC : 0≤C)
    (hP : 0≤P) (h : P*C*e^2≤e*Real.sqrt e/2) :
    e*Real.sqrt e/2+P*C*e^2≤e*Real.sqrt e := by linarith

end
end PhysicsResearch.InverseBootstrap
