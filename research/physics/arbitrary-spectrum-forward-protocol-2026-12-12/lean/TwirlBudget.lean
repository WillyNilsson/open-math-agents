import ControlProductBudget

/-! Elementary norm and recurrence estimates for the physical
commutant-propagation and random-unitary averaging argument. -/
namespace PhysicsResearch.TwirlBudget
noncomputable section

theorem rigidity_recurrence (L : ℕ) (B d : ℝ) (e : ℕ → ℝ)
    (hB : 0 ≤ B) (hd : 0 ≤ d)
    (h0 : e 0 ≤ d)
    (hstep : ∀ j, e (j+1) ≤ (1+96*B)*e j+48*d) :
    e L ≤ (49+96*B)^L*d := by
  induction L with
  | zero => simpa using h0
  | succ n ih =>
    have hbase : 1 ≤ 49+96*B := by linarith
    have hp : (1:ℝ) ≤ (49+96*B)^n := one_le_pow₀ hbase
    have hpd : d ≤ (49+96*B)^n*d := by
      simpa using mul_le_mul_of_nonneg_right hp hd
    calc
      _ ≤ (1+96*B)*e n+48*d := hstep n
      _ ≤ (1+96*B)*((49+96*B)^n*d)+48*((49+96*B)^n*d) :=
        add_le_add (mul_le_mul_of_nonneg_left ih (by positivity))
          (mul_le_mul_of_nonneg_left hpd (by norm_num))
      _ = _ := by rw [pow_succ]; ring

/-- Pairwise variance identity used in the random-unitary contraction. -/
theorem equal_norm_pair_variance {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] (u v : E) (r : ℝ)
    (hu : ‖u‖=r) (hv : ‖v‖=r) :
    ‖u+v‖^2+‖u-v‖^2=4*r^2 := by
  rw [norm_add_sq_real,norm_sub_sq_real,hu,hv]
  ring

/-- The noncommutative Leibniz rule, with contraction factors. -/
theorem commutator_product_norm {R : Type*} [NormedRing R]
    (X A B : R) (hA : ‖A‖≤1) (hB : ‖B‖≤1) :
    ‖X*(A*B)-(A*B)*X‖ ≤ ‖X*A-A*X‖+‖X*B-B*X‖ := by
  have he : X*(A*B)-(A*B)*X=(X*A-A*X)*B+A*(X*B-B*X) := by
    rw [sub_mul,mul_sub]
    simp only [mul_assoc]
    abel
  rw [he]
  calc
    _ ≤ ‖(X*A-A*X)*B‖+‖A*(X*B-B*X)‖ := norm_add_le _ _
    _ ≤ ‖X*A-A*X‖*‖B‖+‖A‖*‖X*B-B*X‖ :=
      add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
    _ ≤ _ := by
      simpa only [mul_one,one_mul] using add_le_add
        (mul_le_mul_of_nonneg_left hB (norm_nonneg _))
        (mul_le_mul_of_nonneg_right hA (norm_nonneg _))

/-- Products of local contractions have a commutator bound linear
in their word length. -/
theorem commutator_word_norm {R : Type*} [NormedRing R] [NormOneClass R]
    (X : R) (w : List R) (d : ℝ)
    (hw : ∀ A∈w, ‖A‖≤1 ∧ ‖X*A-A*X‖≤d) :
    ‖X*w.prod-w.prod*X‖≤(w.length:ℝ)*d := by
  induction w with
  | nil => simp
  | cons A w ih =>
    have hA := hw A (by simp)
    have ht : ∀ B∈w, ‖B‖≤1 ∧ ‖X*B-B*X‖≤d :=
      fun B hb => hw B (List.mem_cons_of_mem _ hb)
    have hn := PhysicsResearch.ControlBudget.bounded_list_product w
      (fun B hb => (ht B hb).1)
    rw [List.prod_cons,List.length_cons,Nat.cast_succ]
    calc
      _ ≤ ‖X*A-A*X‖+‖X*w.prod-w.prod*X‖ :=
        commutator_product_norm X A w.prod hA.1 hn
      _ ≤ d+(w.length:ℝ)*d := add_le_add hA.2 (ih ht)
      _ = _ := by ring

/-- Finite squared-norm loss from one separated pair in a five-point
average, given the Hilbert-space variance expansion. -/
theorem five_point_loss (r d y : ℝ) (hr : 0≤r) (hd : 0≤d)
    (h : y^2≤r^2-d^2/25) (K B : ℝ) (hK : 0<K) (hB : 0<B)
    (hsep : r/(2*B*K)≤d) :
    y^2≤(1-1/(100*B^2*K^2))*r^2 := by
  have hp : 0<2*B*K := by positivity
  have hsq := (sq_le_sq₀ (div_nonneg hr hp.le) hd).2 hsep
  have he : (r/(2*B*K))^2/25 = r^2/(100*B^2*K^2) := by
    field_simp [hB.ne',hK.ne'] <;> ring
  have hh := div_le_div_of_nonneg_right hsq (by norm_num : (0:ℝ)≤25)
  rw [he] at hh
  calc
    _ ≤ r^2-d^2/25 := h
    _ ≤ r^2-r^2/(100*B^2*K^2) := sub_le_sub_left hh _
    _ = _ := by ring

end
end PhysicsResearch.TwirlBudget
