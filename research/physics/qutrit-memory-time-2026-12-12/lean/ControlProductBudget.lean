import Mathlib

/-! Exact error accumulation for arbitrary noncommutative products,
recursive pulse counts, and the finite pigeonhole mechanism used by
constructive forward-only synthesis. Analytic approximation is written. -/
namespace PhysicsResearch.ControlBudget
noncomputable section

variable {R : Type*} [NormedRing R] [NormOneClass R]

theorem bounded_list_product (xs : List R) (h : ∀ x∈xs, ‖x‖≤1) :
    ‖xs.prod‖≤1 := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    rw [List.prod_cons]
    have hx := h x (by simp)
    have hxs : ∀ y∈xs, ‖y‖≤1 := fun y hy => h y (List.mem_cons_of_mem _ hy)
    exact (norm_mul_le _ _).trans (by
      calc
        ‖x‖*‖xs.prod‖ ≤ 1*1 :=
          mul_le_mul hx (ih hxs) (norm_nonneg _) (by norm_num)
        _ = 1 := by ring)

theorem product_error_budget (w : List (R × R))
    (h : ∀ p∈w, ‖p.1‖≤1 ∧ ‖p.2‖≤1) :
    ‖(w.map Prod.fst).prod-(w.map Prod.snd).prod‖ ≤
      (w.map (fun p=>‖p.1-p.2‖)).sum := by
  induction w with
  | nil => simp
  | cons p w ih =>
    have hp := h p (by simp)
    have ht : ∀ q∈w, ‖q.1‖≤1 ∧ ‖q.2‖≤1 := fun q hq => h q (List.mem_cons_of_mem _ hq)
    have hn : ‖(w.map Prod.fst).prod‖≤1 := by
      apply bounded_list_product
      intro x hx
      obtain ⟨q,hq,rfl⟩ := List.mem_map.mp hx
      exact (ht q hq).1
    simp only [List.map_cons,List.prod_cons,List.sum_cons]
    have he : p.1*(w.map Prod.fst).prod-p.2*(w.map Prod.snd).prod =
        (p.1-p.2)*(w.map Prod.fst).prod+
          p.2*((w.map Prod.fst).prod-(w.map Prod.snd).prod) := by
      rw [sub_mul,mul_sub]
      abel
    rw [he]
    calc
      _ ≤ ‖(p.1-p.2)*(w.map Prod.fst).prod‖+
          ‖p.2*((w.map Prod.fst).prod-(w.map Prod.snd).prod)‖ := norm_add_le _ _
      _ ≤ ‖p.1-p.2‖*‖(w.map Prod.fst).prod‖+
          ‖p.2‖*‖(w.map Prod.fst).prod-(w.map Prod.snd).prod‖ :=
        add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
      _ ≤ ‖p.1-p.2‖*1+1*‖(w.map Prod.fst).prod-(w.map Prod.snd).prod‖ :=
        add_le_add (mul_le_mul_of_nonneg_left hn (norm_nonneg _))
          (mul_le_mul_of_nonneg_right hp.2 (norm_nonneg _))
      _ ≤ _ := by simp only [mul_one,one_mul]; exact add_le_add_left (ih ht) _

/-- A nested commutator word uses at most four to the nesting depth
primitive pulses. This recurrence includes the inverse word. -/
def pulses : ℕ → ℕ
  | 0 => 1
  | n+1 => 2+2*pulses n

theorem pulse_bound (n : ℕ) : pulses n≤4^n := by
  induction n with
  | zero => decide
  | succ n ih =>
    rw [pulses,pow_succ]
    have hp : 0 < (4:ℕ)^n := by positivity
    omega

/-- More sample points than finite boxes force two samples to share
the same entire vector of box labels. -/
theorem finite_box_collision (q d : ℕ) (f : Fin (q^d+1) → (Fin d → Fin q)) :
    ∃ i j, i≠j ∧ f i=f j := by
  classical
  by_contra hn
  have hi : Function.Injective f := by
    intro i j h
    by_contra hne
    exact hn ⟨i,j,hne,h⟩
  have hc := Fintype.card_le_of_injective f hi
  simp [Fintype.card_fun] at hc

end
end PhysicsResearch.ControlBudget
