import CorrelationHierarchy

/-! The matching all-size upper witness is an actual scalar matrix
identity for an ordered word of exactly 2k Heisenberg spin flips. -/
namespace PhysicsResearch.Hierarchy
noncomputable section
open Matrix
open scoped BigOperators Matrix.Norms.L2Operator

variable {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]

theorem bit_twice (a : ZMod 2) : a+a=0 := by
  fin_cases a <;> decide

theorem delta_twice (v : V) : delta v+delta v=0 := by
  funext j
  exact bit_twice (delta v j)

theorem spinSign_zero : spinSign 0=1 := by simp [spinSign]

theorem spinSign_one : spinSign 1 = -1 := by
  simp [spinSign,show (1:ZMod 2)≠0 by decide]

theorem matrixWord_append (l r : E → V) (J : E → ℝ) (s : E → ZMod 2)
    (w u : Word V) :
    matrixWord l r J s (w++u)=matrixWord l r J s w * matrixWord l r J s u := by
  induction w with
  | nil => simp [matrixWord]
  | cons a w ih => simp [matrixWord,ih,mul_assoc]

theorem pair_word_diagonal (l r : E → V) (J : E → ℝ) (s : E → ZMod 2)
    (v : V) (t : ℝ) :
    matrixWord l r J s [(v,t),(v,0)] =
      Matrix.diagonal (fun x => Complex.exp (Complex.I*(t:ℂ)*
        ((energy l r J s x-energy l r J s (x+delta v):ℝ):ℂ))) := by
  have hd : displacement ([(v,t),(v,0)] : Word V)=0 := by
    simp [displacement_cons,displacement_nil,delta_twice]
  rw [matrixWord_kernel,hd]
  ext i j
  by_cases h : i=j
  · subst i
    have hh : j+delta v+delta v=j := by
      rw [add_assoc,delta_twice,add_zero]
    simp [kernel,wordPhase,displacement_cons,displacement_nil,localPhase,hh]
  · simp [kernel,Matrix.diagonal_apply,h]

def pairedWord (vs : List V) (t : ℝ) : Word V :=
  match vs with
  | [] => []
  | v::rest => (v,t)::(v,0)::pairedWord rest t

theorem pairedWord_length (vs : List V) (t : ℝ) :
    (pairedWord vs t).length=2*vs.length := by
  induction vs with
  | nil => simp [pairedWord]
  | cons v vs ih => simp [pairedWord,ih]; omega

theorem pairedWord_diagonal (l r : E → V) (J : E → ℝ) (s : E → ZMod 2)
    (vs : List V) (t : ℝ) :
    matrixWord l r J s (pairedWord vs t) =
      Matrix.diagonal (fun x => Complex.exp (Complex.I*(t:ℂ)*
        ((((vs.map fun v => energy l r J s x-energy l r J s (x+delta v)).sum):ℝ):ℂ))) := by
  induction vs with
  | nil => simp [pairedWord,matrixWord]
  | cons v vs ih =>
    rw [show pairedWord (v::vs) t=[(v,t),(v,0)]++pairedWord vs t by rfl,
      matrixWord_append,pair_word_diagonal,ih,Matrix.diagonal_mul_diagonal]
    congr 1
    funext x
    simp only [Pi.mul_apply,List.map_cons,List.sum_cons,Complex.ofReal_add,mul_add,Complex.exp_add]

/-- Every incident bond changes sign when exactly one endpoint flips. -/
theorem incident_energy_diff (l r : E → V) (J : E → ℝ) (s : E → ZMod 2)
    (hnoloop : ∀ e, l e≠r e) (x : Spin V) (v : V) :
    energy l r J s x-energy l r J s (x+delta v) =
      ∑ e, if l e=v ∨ r e=v then 2*J e*spinSign (edgeBit l r s x e) else 0 := by
  unfold energy
  rw [← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro e _
  by_cases hl : l e=v
  · have hr : r e≠v := fun h => hnoloop e (hl.trans h.symm)
    have hbit : edgeBit l r s (x+delta v) e=edgeBit l r s x e+1 := by
      unfold edgeBit
      change s e+(x (l e)+delta v (l e))+(x (r e)+delta v (r e))=_
      simp only [delta,if_pos hl,if_neg hr,add_zero]
      abel
    rw [if_pos (Or.inl hl),hbit,spinSign_add,spinSign_one]
    ring
  · by_cases hr : r e=v
    · have hbit : edgeBit l r s (x+delta v) e=edgeBit l r s x e+1 := by
        unfold edgeBit
        change s e+(x (l e)+delta v (l e))+(x (r e)+delta v (r e))=_
        simp [delta,hl,hr,add_assoc]
      rw [if_pos (Or.inr hr),hbit,spinSign_add,spinSign_one]
      ring
    · have hbit : edgeBit l r s (x+delta v) e=edgeBit l r s x e := by
        simp [edgeBit,delta,hl,hr]
      rw [hbit,if_neg (by simp [hl,hr])]
      ring

theorem next_ne_self {k : ℕ} (e : Fin (2*k)) : next e≠e := by
  intro h
  have hv := congrArg Fin.val h
  by_cases hn : e.val+1<2*k
  · rw [next,dif_pos hn] at hv
    change e.val+1=e.val at hv
    omega
  · rw [next,dif_neg hn] at hv
    change 0=e.val at hv
    omega

theorem pairLeft_injective (k : ℕ) : Function.Injective (@pairLeft k) := by
  intro a b h
  have hh := congrArg pairIndex h
  simpa only [pair_left_index] using hh

theorem even_endpoint_unique {k : ℕ} (e : Fin (2*k)) :
    ∃ j : Fin k, ∀ i : Fin k, (e=pairLeft i ∨ next e=pairLeft i) ↔ i=j := by
  by_cases hp : e.val%2=0
  · have he : pairLeft (pairIndex e)=e := by
      apply Fin.ext
      change 2*(e.val/2)=e.val
      omega
    have hn : e.val+1<2*k := by omega
    have hnval : (next e).val=e.val+1 := by rw [next,dif_pos hn]
    have hnne (i : Fin k) : next e≠pairLeft i := by
      intro h
      have hh := congrArg Fin.val h
      change (next e).val=2*i.val at hh
      omega
    refine ⟨pairIndex e,fun i => ?_⟩
    constructor
    · rintro (h|h)
      · exact pairLeft_injective k (h.symm.trans he.symm)
      · exact (hnne i h).elim
    · intro h
      subst i
      exact Or.inl he.symm
  · have hnpar : (next e).val%2=0 := by
      by_cases hn : e.val+1<2*k
      · rw [next,dif_pos hn]
        change (e.val+1)%2=0
        omega
      · rw [next,dif_neg hn]
        rfl
    have he : pairLeft (pairIndex (next e))=next e := by
      apply Fin.ext
      change 2*((next e).val/2)=(next e).val
      omega
    have hne (i : Fin k) : e≠pairLeft i := by
      intro h
      have hh := congrArg Fin.val h
      change e.val=2*i.val at hh
      omega
    refine ⟨pairIndex (next e),fun i => ?_⟩
    constructor
    · rintro (h|h)
      · exact (hne i h).elim
      · exact pairLeft_injective k (h.symm.trans he.symm)
    · intro h
      subst i
      exact Or.inr he.symm

theorem ring_sum_pair_diffs {k : ℕ} (J : Fin (2*k) → ℝ)
    (s : Fin (2*k) → ZMod 2) (x : Spin (Fin (2*k))) :
    (∑ j : Fin k, (energy id next J s x-
      energy id next J s (x+delta (pairLeft j))))=2*energy id next J s x := by
  simp_rw [incident_energy_diff id next J s (fun e => (next_ne_self e).symm)]
  rw [Finset.sum_comm]
  unfold energy
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro e _
  obtain ⟨j,hj⟩ := even_endpoint_unique e
  simp only [id_eq]
  simp_rw [hj]
  rw [Finset.sum_ite_eq']
  simp
  <;> ring

theorem next_injective (n : ℕ) : Function.Injective (@next n) := by
  intro a b h
  have hv := congrArg Fin.val h
  by_cases ha : a.val+1<n
  · by_cases hb : b.val+1<n
    · rw [next,dif_pos ha,next,dif_pos hb] at hv
      change a.val+1=b.val+1 at hv
      exact Fin.ext (by omega)
    · rw [next,dif_pos ha,next,dif_neg hb] at hv
      change a.val+1=0 at hv
      omega
  · by_cases hb : b.val+1<n
    · rw [next,dif_neg ha,next,dif_pos hb] at hv
      change 0=b.val+1 at hv
      omega
    · exact Fin.ext (by omega)

def nextEquiv (n : ℕ) : Fin n ≃ Fin n :=
  Equiv.ofBijective next ⟨next_injective n,Finite.surjective_of_injective (next_injective n)⟩

theorem ring_edge_sum {n : ℕ} (s : Fin n → ZMod 2) (x : Spin (Fin n)) :
    (∑ e, edgeBit id next s x e)=∑ e,s e := by
  unfold edgeBit
  simp only [id_eq,Finset.sum_add_distrib]
  have h := Equiv.sum_comp (nextEquiv n) x
  change (∑ e : Fin n,x (next e))=∑ e,x e at h
  rw [h,add_assoc,bit_twice,add_zero]

theorem spinSign_sum {ι : Type*} (S : Finset ι) (f : ι → ZMod 2) :
    spinSign (∑ i∈S,f i)=∏ i∈S,spinSign (f i) := by
  classical
  induction S using Finset.induction_on with
  | empty => simp [spinSign_zero]
  | insert a S ha ih => simp [Finset.sum_insert,Finset.prod_insert,ha,spinSign_add,ih]

theorem edge_exp (b : ZMod 2) :
    Complex.exp (Complex.I*((Real.pi/2:ℝ):ℂ)*(spinSign b:ℂ)) =
      Complex.I*(spinSign b:ℂ) := by
  have hall : ∀ b : ZMod 2, b=0 ∨ b=1 := by decide
  rcases hall b with rfl|rfl
  · have he : spinSign (0:ZMod 2)=1 := spinSign_zero
    simp only [he,Complex.ofReal_one,mul_one,Complex.ofReal_div,Complex.ofReal_ofNat]
    rw [mul_comm]
    exact Complex.exp_pi_div_two_mul_I
  · have he : spinSign (1:ZMod 2)= -1 := spinSign_one
    simp only [he,Complex.ofReal_neg,Complex.ofReal_one,mul_neg,mul_one,Complex.ofReal_div,
      Complex.ofReal_ofNat]
    rw [show -(Complex.I*(Real.pi/2:ℂ))=-(Real.pi:ℂ)/2*Complex.I by ring]
    exact Complex.exp_neg_pi_div_two_mul_I

theorem ring_phase_scalar {k : ℕ} (s : Fin (2*k) → ZMod 2)
    (x : Spin (Fin (2*k))) :
    Complex.exp (Complex.I*((Real.pi/2:ℝ):ℂ)*
      (((∑ e,spinSign (edgeBit id next s x e)):ℝ):ℂ)) =
        (-1:ℂ)^k*(spinSign (∑ e,s e):ℂ) := by
  rw [Complex.ofReal_sum,Finset.mul_sum,Complex.exp_sum]
  simp_rw [edge_exp]
  rw [Finset.prod_mul_distrib,Finset.prod_const,Finset.card_univ,Fintype.card_fin,
    pow_mul,Complex.I_sq]
  have h := spinSign_sum (Finset.univ : Finset (Fin (2*k))) (edgeBit id next s x)
  rw [ring_edge_sum] at h
  rw [← Complex.ofReal_prod,← h]

def witnessWord (k : ℕ) (t : ℝ) : Word (Fin (2*k)) :=
  pairedWord (List.ofFn (@pairLeft k)) t

theorem witnessWord_length (k : ℕ) (t : ℝ) :
    (witnessWord k t).length=2*k := by
  simp [witnessWord,pairedWord_length]

/-- Exact matching upper witness on the same physical matrices as the
lower-order theorem, at a constant time independent of ring size. -/
theorem ring_witness_operator (k : ℕ) (g : ℝ) (hg : g≠0)
    (s : Fin (2*k) → ZMod 2) :
    matrixWord id next (fun _=>g) s (witnessWord k (Real.pi/(4*g))) =
      (((-1:ℂ)^k*(spinSign (∑ e,s e):ℂ))) •
        (1 : Matrix (Spin (Fin (2*k))) (Spin (Fin (2*k))) ℂ) := by
  unfold witnessWord
  rw [pairedWord_diagonal]
  have he (x : Spin (Fin (2*k))) :
      ((List.ofFn (@pairLeft k)).map (fun v =>
        energy id next (fun _=>g) s x-
          energy id next (fun _=>g) s (x+delta v))).sum =
            2*energy id next (fun _=>g) s x := by
    rw [List.map_ofFn,List.sum_ofFn]
    exact ring_sum_pair_diffs _ _ _
  have harg (x : Spin (Fin (2*k))) :
      Complex.I*((Real.pi/(4*g):ℝ):ℂ)*
        ((2*energy id next (fun _=>g) s x:ℝ):ℂ) =
      Complex.I*((Real.pi/2:ℝ):ℂ)*
        (((∑ e,spinSign (edgeBit id next s x e)):ℝ):ℂ) := by
    unfold energy
    rw [← Finset.mul_sum]
    push_cast
    have hg' : (g:ℂ)≠0 := by exact_mod_cast hg
    field_simp [hg'] <;> ring
  simp_rw [he,harg,ring_phase_scalar]
  ext i j
  by_cases h : i=j <;> simp [Matrix.diagonal_apply,Matrix.one_apply,h]

theorem sum_wrapDefect (k : ℕ) (hk : 0<k) :
    (∑ e : Fin (2*k),wrapDefect e)=1 := by
  let last : Fin (2*k) := ⟨2*k-1,by omega⟩
  have he (e : Fin (2*k)) : e.val+1=2*k ↔ e=last := by
    constructor
    · intro h
      apply Fin.ext
      change e.val=2*k-1
      omega
    · intro h
      subst e
      change 2*k-1+1=2*k
      omega
  unfold wrapDefect
  simp_rw [he]
  simp

/-- Both directions of the exact ring hierarchy, expressed in unnormalized
trace and actual matrix words. The common Hilbert dimension cancels in
normalization. In the high word, both matrices are opposite scalar
involutions, hence their normalized traces differ in modulus by 2. -/
theorem exact_ring_hierarchy (k : ℕ) (hk : 2≤k) (g : ℝ) (hg : 0<g) :
    (∀ w : Word (Fin (2*k)), w.length<2*k →
      (matrixWord id next (fun _=>g) (fun _=>0) w).trace =
        (matrixWord id next (fun _=>g) wrapDefect w).trace) ∧
    ∃ w : Word (Fin (2*k)), w.length=2*k ∧
      matrixWord id next (fun _=>g) (fun _=>0) w =
        ((-1:ℂ)^k) • (1 : Matrix (Spin (Fin (2*k))) (Spin (Fin (2*k))) ℂ) ∧
      matrixWord id next (fun _=>g) wrapDefect w =
        (-((-1:ℂ)^k)) • (1 : Matrix (Spin (Fin (2*k))) (Spin (Fin (2*k))) ℂ) := by
  refine ⟨fun w hw=>ring_lower_order_equal k _ w hw, witnessWord k (Real.pi/(4*g)),
    witnessWord_length k _,?_,?_⟩
  · rw [ring_witness_operator k g hg.ne']
    simp [spinSign_zero]
  · rw [ring_witness_operator k g hg.ne',sum_wrapDefect k (by omega),spinSign_one]
    simp

end
end PhysicsResearch.Hierarchy
