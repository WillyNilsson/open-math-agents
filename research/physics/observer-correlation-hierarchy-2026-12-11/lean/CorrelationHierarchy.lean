import Mathlib
import Mathlib.Analysis.Normed.Algebra.MatrixExponential

/-! Exact finite matrix model of time-dependent single-spin flips in
commuting diagonal Ising Hamiltonians. Arbitrary ordered words are
allowed; the rightmost observable acts first. The gauge theorem proves
equality of actual normalized matrix traces, not just of formal signs. -/
namespace PhysicsResearch.Hierarchy
noncomputable section
open Matrix
open scoped BigOperators Matrix.Norms.L2Operator

variable {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]

abbrev Spin (V : Type*) := V → ZMod 2
abbrev Word (V : Type*) := List (V × ℝ)

def delta (v : V) : Spin V := fun j => if j=v then 1 else 0

def occ (w : Word V) (v : V) : ℕ :=
  match w with
  | [] => 0
  | a::ws => (if v=a.1 then 1 else 0)+occ ws v

def displacement (w : Word V) : Spin V := fun v => (occ w v : ZMod 2)

theorem displacement_nil : displacement ([] : Word V)=0 := by
  ext j
  simp [displacement,occ]

theorem displacement_cons (a : V × ℝ) (w : Word V) :
    displacement (a::w)=delta a.1 + displacement w := by
  funext j
  by_cases h : j=a.1 <;> simp [displacement,occ,delta,h,Nat.cast_add]

theorem occ_pos_of_mem (w : Word V) (a : V × ℝ) (ha : a ∈ w) : 0 < occ w a.1 := by
  induction w with
  | nil => simp at ha
  | cons b w ih =>
    rcases List.mem_cons.mp ha with h|h
    · subst b
      simp [occ]
    · have hpos := ih h
      simp only [occ]
      omega

theorem sum_occ (w : Word V) : (∑ v, occ w v)=w.length := by
  induction w with
  | nil => simp [occ]
  | cons a w ih =>
    simp only [occ,Finset.sum_add_distrib,ih,List.length_cons]
    rw [Finset.sum_ite_eq']
    simp [Nat.add_comm]

def support (w : Word V) : Finset V :=
  Finset.univ.filter (fun v => 0 < occ w v)

theorem support_bound (w : Word V) (h : displacement w=0) :
    2*(support w).card ≤ w.length := by
  have he (v : V) : 2 ∣ occ w v := by
    apply (ZMod.natCast_eq_zero_iff _ _).mp
    have hh := congrFun h v
    exact hh
  have hv (v : V) : (if 0<occ w v then 2 else 0) ≤ occ w v := by
    split_ifs with hp
    · obtain ⟨k,hk⟩ := he v
      omega
    · omega
  calc
    _ = ∑ v : V, if 0<occ w v then 2 else 0 := by
      rw [← Finset.sum_filter]
      simp [support,Nat.mul_comm]
    _ ≤ ∑ v, occ w v := Finset.sum_le_sum (fun v _ => hv v)
    _ = _ := sum_occ w

def spinSign (a : ZMod 2) : ℝ := if a=0 then 1 else -1

theorem spinSign_add (a b : ZMod 2) :
    spinSign (a+b)=spinSign a*spinSign b := by
  have h10 : (1:ZMod 2)≠0 := by decide
  have h11 : (1:ZMod 2)+1=0 := by decide
  have hall : ∀ a : ZMod 2, a=0 ∨ a=1 := by decide
  rcases hall a with rfl|rfl <;> rcases hall b with rfl|rfl <;> simp [spinSign,h10,h11]

def edgeBit (l r : E → V) (s : E → ZMod 2) (x : Spin V) (e : E) : ZMod 2 :=
  s e+x (l e)+x (r e)

def energy (l r : E → V) (J : E → ℝ) (s : E → ZMod 2) (x : Spin V) : ℝ :=
  ∑ e, J e * spinSign (edgeBit l r s x e)

def localPhase (l r : E → V) (J : E → ℝ) (s : E → ZMod 2)
    (v : V) (t : ℝ) (x : Spin V) : ℂ :=
  Complex.exp (Complex.I * (t:ℂ) *
    ((energy l r J s (x+delta v)-energy l r J s x : ℝ):ℂ))

def wordPhase (l r : E → V) (J : E → ℝ) (s : E → ZMod 2) :
    Word V → Spin V → ℂ
  | [], _ => 1
  | a::w,x => localPhase l r J s a.1 a.2 (x+displacement w) *
      wordPhase l r J s w x

def kernel {C : Type*} [DecidableEq C] (f : C → C) (a : C → ℂ) : Matrix C C ℂ :=
  Matrix.of (fun i j => if i=f j then a j else 0)

theorem kernel_mul {C : Type*} [Fintype C] [DecidableEq C]
    (f g : C → C) (a b : C → ℂ) :
    kernel f a * kernel g b = kernel (f ∘ g) (fun x => a (g x)*b x) := by
  ext i j
  change (∑ k, (if i=f k then a k else 0)*(if k=g j then b j else 0)) =
    if i=f (g j) then a (g j)*b j else 0
  rw [Finset.sum_eq_single (g j)]
  · by_cases h : i=f (g j) <;> simp [h]
  · intro k _ h
    simp [h]
  · simp

theorem kernel_id : kernel (id : Spin V → Spin V) (fun _ => 1) = 1 := by
  ext i j
  simp [kernel,Matrix.one_apply]

def physicalH (l r : E → V) (J : E → ℝ) (s : E → ZMod 2) :
    Matrix (Spin V) (Spin V) ℂ :=
  Matrix.diagonal (fun x => (energy l r J s x : ℂ))

def physicalX (v : V) : Matrix (Spin V) (Spin V) ℂ :=
  kernel (fun x => x+delta v) (fun _ => 1)

def probe (l r : E → V) (J : E → ℝ) (s : E → ZMod 2)
    (v : V) (t : ℝ) : Matrix (Spin V) (Spin V) ℂ :=
  kernel (fun x => x+delta v) (localPhase l r J s v t)

/-- The kernel is exactly the Heisenberg conjugation of the physical
spin-flip by the actual finite diagonal matrix exponential. -/
theorem probe_evolution (l r : E → V) (J : E → ℝ) (s : E → ZMod 2)
    (v : V) (t : ℝ) :
    probe l r J s v t =
      NormedSpace.exp ((Complex.I*(t:ℂ)) • physicalH l r J s) *
      physicalX v *
      NormedSpace.exp ((-(Complex.I*(t:ℂ))) • physicalH l r J s) := by
  unfold physicalH physicalX
  rw [← Matrix.diagonal_smul, Matrix.exp_diagonal, ← Matrix.diagonal_smul, Matrix.exp_diagonal]
  ext i j
  rw [Matrix.mul_diagonal,Matrix.diagonal_mul]
  simp only [Pi.coe_exp, Pi.smul_apply, smul_eq_mul]
  change (if i=j+delta v then localPhase l r J s v t j else 0) =
    NormedSpace.exp ((Complex.I*(t:ℂ))* (energy l r J s i:ℂ)) *
    (if i=j+delta v then (1:ℂ) else 0) *
    NormedSpace.exp (-(Complex.I*(t:ℂ))* (energy l r J s j:ℂ))
  simp only [← Complex.exp_eq_exp_ℂ]
  by_cases h : i=j+delta v
  · subst i
    simp only [localPhase,if_pos rfl,mul_one,← Complex.exp_add]
    congr 1
    push_cast
    simp only [mul_one]
    rw [← Complex.exp_add]
    congr 1
    ring
  · simp [h]

def matrixWord (l r : E → V) (J : E → ℝ) (s : E → ZMod 2) :
    Word V → Matrix (Spin V) (Spin V) ℂ
  | [] => 1
  | a::w => probe l r J s a.1 a.2 * matrixWord l r J s w

theorem matrixWord_kernel (l r : E → V) (J : E → ℝ) (s : E → ZMod 2)
    (w : Word V) :
    matrixWord l r J s w =
      kernel (fun x => x+displacement w) (wordPhase l r J s w) := by
  induction w with
  | nil =>
    rw [matrixWord,displacement_nil]
    rw [show (fun x : Spin V => x+0)=id by funext x; simp]
    exact (kernel_id (V:=V)).symm
  | cons a w ih =>
    rw [matrixWord,ih,probe,kernel_mul,displacement_cons]
    have hfun : (fun x : Spin V => x+delta a.1) ∘ (fun x => x+displacement w) =
        (fun x => x+(delta a.1+displacement w)) := by
      funext x
      simp [Function.comp_def,add_assoc,add_comm,add_left_comm]
    rw [hfun]
    rfl

theorem word_trace (l r : E → V) (J : E → ℝ) (s : E → ZMod 2)
    (w : Word V) :
    (matrixWord l r J s w).trace =
      if displacement w=0 then ∑ x, wordPhase l r J s w x else 0 := by
  rw [matrixWord_kernel]
  unfold Matrix.trace Matrix.diag kernel
  by_cases h : displacement w=0
  · simp [h]
  · have hn (x : Spin V) : x ≠ x+displacement w := by
      intro hx
      apply h
      exact add_left_cancel (show x+displacement w=x+0 by simpa using hx.symm)
    simp [h,hn]

theorem edge_gauge (l r : E → V) (s u : E → ZMod 2) (g x : Spin V)
    (e : E) (h : u e+g (l e)+g (r e)=s e) :
    edgeBit l r u (x+g) e=edgeBit l r s x e := by
  unfold edgeBit
  change u e+(x (l e)+g (l e))+(x (r e)+g (r e))=_
  calc
    _ = (u e+g (l e)+g (r e))+x (l e)+x (r e) := by abel
    _ = _ := by rw [h]

theorem local_energy_gauge (l r : E → V) (J : E → ℝ) (s u : E → ZMod 2)
    (g x : Spin V) (v : V)
    (h : ∀ e, l e=v ∨ r e=v → u e+g (l e)+g (r e)=s e) :
    energy l r J u (x+g+delta v)-energy l r J u (x+g) =
      energy l r J s (x+delta v)-energy l r J s x := by
  unfold energy
  rw [← Finset.sum_sub_distrib,← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro e _
  by_cases he : l e=v ∨ r e=v
  · have he1 := edge_gauge l r s u g x e (h e he)
    have he2 := edge_gauge l r s u g (x+delta v) e (h e he)
    rw [show x+g+delta v=x+delta v+g by abel,he1,he2]
  · have hl : l e≠v := fun hh => he (Or.inl hh)
    have hr : r e≠v := fun hh => he (Or.inr hh)
    simp [edgeBit,delta,hl,hr]

theorem local_phase_gauge (l r : E → V) (J : E → ℝ) (s u : E → ZMod 2)
    (g x : Spin V) (v : V) (t : ℝ)
    (h : ∀ e, l e=v ∨ r e=v → u e+g (l e)+g (r e)=s e) :
    localPhase l r J u v t (x+g)=localPhase l r J s v t x := by
  unfold localPhase
  rw [local_energy_gauge l r J s u g x v h]

theorem word_phase_gauge (l r : E → V) (J : E → ℝ) (s u : E → ZMod 2)
    (g : Spin V) (w : Word V)
    (h : ∀ a∈w, ∀ e, l e=a.1 ∨ r e=a.1 → u e+g (l e)+g (r e)=s e) :
    ∀ x, wordPhase l r J u w (x+g)=wordPhase l r J s w x := by
  induction w with
  | nil => intro x; rfl
  | cons a w ih =>
    intro x
    have hh : ∀ b∈w, ∀ e, l e=b.1 ∨ r e=b.1 → u e+g (l e)+g (r e)=s e :=
      fun b hb => h b (List.mem_cons_of_mem _ hb)
    simp only [wordPhase]
    rw [ih hh x,show x+g+displacement w=x+displacement w+g by abel]
    rw [local_phase_gauge l r J s u g (x+displacement w) a.1 a.2
      (h a (by simp))]

def shiftEquiv (g : Spin V) : Spin V ≃ Spin V where
  toFun x := x+g
  invFun x := x-g
  left_inv x := add_sub_cancel_right x g
  right_inv x := sub_add_cancel x g

/-- All arbitrary-time word traces agree if the two signs are gauge
equivalent on the edges incident to the probed vertices. -/
theorem gauge_word_trace_eq (l r : E → V) (J : E → ℝ) (s u : E → ZMod 2)
    (g : Spin V) (w : Word V)
    (h : ∀ a∈w, ∀ e, l e=a.1 ∨ r e=a.1 → u e+g (l e)+g (r e)=s e) :
    (matrixWord l r J s w).trace=(matrixWord l r J u w).trace := by
  rw [word_trace,word_trace]
  by_cases hz : displacement w=0
  · simp only [if_pos hz]
    calc
      _ = ∑ x, wordPhase l r J u w (x+g) := by
        apply Finset.sum_congr rfl
        intro x _
        exact (word_phase_gauge l r J s u g w h x).symm
      _ = _ := Equiv.sum_comp (shiftEquiv g) (wordPhase l r J u w)
  · simp [hz]

/-! Ring specialization with explicit cut gauge and an uncovered
matching edge for every word shorter than the ring. -/
def next {n : ℕ} (i : Fin n) : Fin n :=
  if h : i.val+1<n then ⟨i.val+1,h⟩ else ⟨0,by omega⟩

def wrapDefect {n : ℕ} (i : Fin n) : ZMod 2 :=
  if i.val+1=n then 1 else 0

def cutGauge {n : ℕ} (r : Fin n) : Spin (Fin n) :=
  fun i => if i.val≤r.val then 1 else 0

theorem cut_moves_defect {n : ℕ} (e r : Fin n) (he : e≠r) :
    wrapDefect e+cutGauge r e+cutGauge r (next e)=0 := by
  have hne : e.val≠r.val := fun hh => he (Fin.ext hh)
  by_cases hw : e.val+1=n
  · have hn : ¬e.val+1<n := by omega
    have hgt : ¬e.val≤r.val := by omega
    simp [wrapDefect,cutGauge,next,hw,hn,hgt]
    decide
  · have hn : e.val+1<n := by omega
    by_cases hle : e.val≤r.val
    · have hnext : e.val+1≤r.val := by omega
      simp [wrapDefect,cutGauge,next,hw,hn,hle,hnext]
      decide
    · have hnext : ¬e.val+1≤r.val := by omega
      simp [wrapDefect,cutGauge,next,hw,hn,hle,hnext]

def pairIndex {k : ℕ} (v : Fin (2*k)) : Fin k :=
  ⟨v.val/2,by omega⟩

def pairLeft {k : ℕ} (j : Fin k) : Fin (2*k) :=
  ⟨2*j.val,by omega⟩

theorem pair_left_index {k : ℕ} (j : Fin k) : pairIndex (pairLeft j)=j := by
  apply Fin.ext
  change (2*j.val)/2=j.val
  omega

theorem pair_right_index {k : ℕ} (j : Fin k) : pairIndex (next (pairLeft j))=j := by
  have h : (pairLeft j).val+1<2*k := by
    change 2*j.val+1<2*k
    omega
  apply Fin.ext
  change ((next (pairLeft j)).val)/2=j.val
  rw [next,dif_pos h]
  change (2*j.val+1)/2=j.val
  omega

theorem uncovered_matching_edge {k : ℕ} (w : Word (Fin (2*k)))
    (hw : w.length<2*k) (hz : displacement w=0) :
    ∃ r : Fin (2*k), ∀ a∈w, r≠a.1 ∧ next r≠a.1 := by
  classical
  let S := (support w).image pairIndex
  have hc : S.card<k := by
    have hcard : S.card≤(support w).card := Finset.card_image_le
    have hb := support_bound w hz
    omega
  have he : ∃ j : Fin k, j∉S := by
    by_contra! h
    have huniv : S=Finset.univ := Finset.eq_univ_of_forall h
    rw [huniv,Finset.card_univ,Fintype.card_fin] at hc
    omega
  obtain ⟨j,hj⟩ := he
  refine ⟨pairLeft j,?_⟩
  intro a ha
  have hm : a.1∈support w := Finset.mem_filter.mpr
    ⟨Finset.mem_univ _,occ_pos_of_mem w a ha⟩
  constructor
  · intro hh
    apply hj
    exact Finset.mem_image.mpr ⟨a.1,hm,by rw [← hh,pair_left_index]⟩
  · intro hh
    apply hj
    exact Finset.mem_image.mpr ⟨a.1,hm,by rw [← hh,pair_right_index]⟩

/-- Main lower-order conclusion for the even ring, with arbitrary real
times and repeated sites. This compares the actual finite matrix words. -/
theorem ring_lower_order_equal (k : ℕ) (J : Fin (2*k) → ℝ)
    (w : Word (Fin (2*k))) (hw : w.length<2*k) :
    (matrixWord id next J (fun _ => 0) w).trace =
      (matrixWord id next J wrapDefect w).trace := by
  by_cases hz : displacement w=0
  · obtain ⟨r,hr⟩ := uncovered_matching_edge w hw hz
    apply gauge_word_trace_eq id next J (fun _ => 0) wrapDefect (cutGauge r) w
    intro a ha e he
    apply cut_moves_defect e r
    intro hh
    subst e
    rcases he with h|h
    · exact (hr a ha).1 h
    · exact (hr a ha).2 h
  · rw [word_trace,word_trace]
    simp [hz]

end
end PhysicsResearch.Hierarchy
