import Std
namespace Checkerboard

-- An element can have many successors, but each target has at most one source.
def InfiniteRel {T : Type} (k : T → Prop) : Prop :=
  ∃ (r : T → T → Prop) (m : T),
    (∀ x y v, r x v → r y v → x = y) ∧
    k m ∧ ∀ x, k x → ∃ y, r x y ∧ k y ∧ y ≠ m

theorem finiteInsert {T : Type} (k : T → Prop) (a : T) (hk : ¬ InfiniteRel k) :
    ¬ InfiniteRel (fun x => k x ∨ x = a) := by
  classical
  rintro ⟨r, m, unique, hm, next⟩
  apply hk
  by_cases ha : k a
  · have inside : ∀ x : T, k x ∨ x = a → k x := by
      rintro x (h | rfl) <;> assumption
    refine ⟨r, m, unique, inside m hm, ?_⟩
    intro x hx
    obtain ⟨y, hr, hy, hne⟩ := next x (Or.inl hx)
    exact ⟨y, hr, inside y hy, hne⟩
  · have inside : ∀ x : T, x ≠ a → k x ∨ x = a → k x := by
      intro x hne h
      exact h.resolve_right hne
    by_cases hma : m = a
    · subst m
      obtain ⟨b, hab, hb, hba⟩ := next a (Or.inr rfl)
      refine ⟨r, b, unique, inside b hba hb, ?_⟩
      intro x hx
      obtain ⟨y, hxy, hy, hya⟩ := next x (Or.inl hx)
      refine ⟨y, hxy, inside y hya hy, ?_⟩
      intro hyb
      subst y
      exact ha (unique x a b hxy hab ▸ hx)
    · obtain ⟨b, hab, hb, hbm⟩ := next a (Or.inr rfl)
      -- If a is isolated except for its loop, no remaining source can reach a.
      by_cases hba : b = a
      · subst b
        refine ⟨r, m, unique, inside m hma hm, ?_⟩
        intro x hx
        obtain ⟨y, hxy, hy, hym⟩ := next x (Or.inl hx)
        have hya : y ≠ a := by
          intro he; subst y
          exact ha (unique x a a hxy hab ▸ hx)
        exact ⟨y, hxy, inside y hya hy, hym⟩
      · let t := fun x y => x ≠ a ∧ y ≠ a ∧ (r x y ∨ (r x a ∧ y = b))
        refine ⟨t, m, ?_, inside m hma hm, ?_⟩
        · intro x y v ⟨hxa, _, hx⟩ ⟨hya, _, hy⟩
          rcases hx with hx | ⟨hx,rfl⟩
          · rcases hy with hy | ⟨_,rfl⟩
            · exact unique x y v hx hy
            · exact (hxa (unique x a _ hx hab)).elim
          · rcases hy with hy | ⟨hy,_⟩
            · exact (hya (unique y a _ hy hab)).elim
            · exact unique x y a hx hy
        · intro x hx
          have hxa : x ≠ a := fun he => ha (he ▸ hx)
          obtain ⟨y, hxy, hy, hym⟩ := next x (Or.inl hx)
          by_cases hya : y = a
          · subst y
            exact ⟨b, ⟨hxa, hba, Or.inr ⟨hxy,rfl⟩⟩, inside b hba hb, hbm⟩
          · exact ⟨y, ⟨hxa, hya, Or.inl hxy⟩, inside y hya hy, hym⟩

def ArchiveInfinite {I : Type} (k : I → I → Prop) :=
  ∃ (h : I → I → I → I → Prop) (m n : I),
    (∀ x1 y1 x2 y2 u v, h x1 y1 u v ∧ h x2 y2 u v → x1 = x2 ∧ y1 = y2) ∧
    k m n ∧ ∀ x y, k x y → ∃ u v, h x y u v ∧ k u v ∧ ¬ (u = m ∧ v = n)

theorem pairBridge {I : Type} (k : I → I → Prop) :
    ArchiveInfinite k ↔ InfiniteRel (fun p : I × I => k p.1 p.2) := by
  constructor
  · rintro ⟨h,m,n,uq,hm,go⟩
    refine ⟨fun x v => h x.1 x.2 v.1 v.2, (m,n), ?_, hm, ?_⟩
    · intro x y v h1 h2
      exact Prod.ext (uq _ _ _ _ _ _ ⟨h1,h2⟩).1 (uq _ _ _ _ _ _ ⟨h1,h2⟩).2
    · intro x hx
      obtain ⟨u,v,hr,hk,hmn⟩ := go x.1 x.2 hx
      exact ⟨(u,v), hr, hk, fun he => hmn ⟨congrArg Prod.fst he,congrArg Prod.snd he⟩⟩
  · rintro ⟨r,⟨m,n⟩,uq,hm,go⟩
    refine ⟨fun x y u v => r (x,y) (u,v), m,n,?_,hm,?_⟩
    · intro x y s t u v ⟨hr,hs⟩
      exact ⟨congrArg Prod.fst (uq _ _ _ hr hs),congrArg Prod.snd (uq _ _ _ hr hs)⟩
    · intro x y hxy
      obtain ⟨⟨u,v⟩,hr,hk,hmn⟩ := go (x,y) hxy
      exact ⟨u,v,hr,hk,fun he => hmn (Prod.ext he.1 he.2)⟩

theorem finiteInsertPair {I : Type} (k : I → I → Prop) (m n : I)
    (fin : ¬ ArchiveInfinite k) :
    ¬ ArchiveInfinite (fun u v => k u v ∨ (u = m ∧ v = n)) := by
  intro hinf
  apply finiteInsert (fun p : I × I => k p.1 p.2) (m,n) (fun h => fin ((pairBridge k).mpr h))
  have hp := (pairBridge _).mp hinf
  simpa only [Prod.ext_iff] using hp

theorem finiteList {T : Type} (l : List T) : ¬ InfiniteRel (fun p => p ∈ l) := by
  induction l with
  | nil => rintro ⟨_, _, _, hm, _⟩; exact List.not_mem_nil hm
  | cons a t ih =>
    simpa only [List.mem_cons, or_comm] using finiteInsert (fun p => p ∈ t) a ih

end Checkerboard

theorem PUZ098_5
    (Individual : Type)
    (c1 : Individual)
    (s : (Individual → Individual))
    (cCKB_BLACK : (Individual → (Individual → Prop)))
    (cCKB_EVEN : (Individual → Prop))
    (cCKB_FIN : ((Individual → (Individual → Prop)) → Prop))
    (cCKB_INF : ((Individual → (Individual → Prop)) → Prop))
    (cCKB_INJ : ((Individual → (Individual → (Individual → (Individual → Prop)))) → Prop))
    (cCKB_ODD : (Individual → Prop))
    (cCKB_XPL : ((Individual → (Individual → (Individual → (Individual → Prop)))) → ((Individual → (Individual → Prop)) → (Individual → (Individual → Prop)))))
    : (cCKB_INJ = (fun (Xh : (Individual → (Individual → (Individual → (Individual → Prop))))) => (∀ (Xx1 : Individual), (∀ (Xy1 : Individual), (∀ (Xx2 : Individual), (∀ (Xy2 : Individual), (∀ (Xu : Individual), (∀ (Xv : Individual), ((((((Xh Xx1) Xy1) Xu) Xv) ∧ ((((Xh Xx2) Xy2) Xu) Xv)) → ((Xx1 = Xx2) ∧ (Xy1 = Xy2))))))))))) →
    (cCKB_XPL = (fun (Xh : (Individual → (Individual → (Individual → (Individual → Prop))))) => (fun (Xk : (Individual → (Individual → Prop))) => (fun (Xm : Individual) => (fun (Xn : Individual) => (((Xk Xm) Xn) ∧ (∀ (Xx : Individual), (∀ (Xy : Individual), (((Xk Xx) Xy) → (∃ (Xu : Individual), (∃ (Xv : Individual), (((((Xh Xx) Xy) Xu) Xv) ∧ (((Xk Xu) Xv) ∧ (¬ ((Xu = Xm) ∧ (Xv = Xn)))))))))))))))) →
    (cCKB_INF = (fun (Xk : (Individual → (Individual → Prop))) => (∃ (Xh : (Individual → (Individual → (Individual → (Individual → Prop))))), (∃ (Xm : Individual), (∃ (Xn : Individual), ((cCKB_INJ Xh) ∧ ((((cCKB_XPL Xh) Xk) Xm) Xn))))))) →
    (cCKB_FIN = (fun (Xk : (Individual → (Individual → Prop))) => (¬ (cCKB_INF Xk)))) →
    (cCKB_ODD = (fun (Xx : Individual) => ((Xx = c1) ∨ ((Xx = (s (s c1))) ∨ ((Xx = (s (s (s (s c1))))) ∨ (Xx = (s (s (s (s (s (s c1)))))))))))) →
    (cCKB_EVEN = (fun (Xx : Individual) => ((Xx = (s c1)) ∨ ((Xx = (s (s (s c1)))) ∨ ((Xx = (s (s (s (s (s c1)))))) ∨ (Xx = (s (s (s (s (s (s (s c1))))))))))))) →
    (cCKB_BLACK = (fun (Xu : Individual) => (fun (Xv : Individual) => (((cCKB_ODD Xu) ∧ (cCKB_ODD Xv)) ∨ ((cCKB_EVEN Xu) ∧ (cCKB_EVEN Xv)))))) →
    (cCKB_FIN cCKB_BLACK) := by
  intro hi hx hn hf ho he hb
  subst cCKB_INJ; subst cCKB_XPL; subst cCKB_INF; subst cCKB_FIN
  subst cCKB_ODD; subst cCKB_EVEN; subst cCKB_BLACK
  let o := [c1, s (s (c1)), s (s (s (s (c1)))), s (s (s (s (s (s (c1))))))]
  let e := [s (c1), s (s (s (c1))), s (s (s (s (s (c1))))), s (s (s (s (s (s (s (c1)))))))]
  let isBlack := fun u v => (u ∈ o ∧ v ∈ o) ∨ (u ∈ e ∧ v ∈ e)
  let pairs := fun (l : List Individual) => l.flatMap (fun u => l.map (fun v => (u,v)))
  let bb := pairs o ++ pairs e
  have membership (u v : Individual) (l : List Individual) :
      (u,v) ∈ pairs l ↔ u ∈ l ∧ v ∈ l := by
    simp [pairs,List.mem_flatMap,List.mem_map,Prod.mk.injEq]
  have eqsets : (fun p : Individual × Individual => p ∈ bb) =
      (fun p => isBlack p.1 p.2) := by
    funext ⟨u,v⟩
    exact propext (by simp only [bb,List.mem_append,membership,isBlack])
  have fin := Checkerboard.finiteList bb
  rw [eqsets] at fin
  have result : ¬ Checkerboard.ArchiveInfinite isBlack :=
    fun h => fin ((Checkerboard.pairBridge _).mp h)
  simpa only [Checkerboard.ArchiveInfinite,isBlack,o,e,List.mem_cons,List.not_mem_nil,or_false] using result

#print axioms PUZ098_5

theorem PUZ122_5
    (Individual : Type)
    (cCKB_FIN : ((Individual → (Individual → Prop)) → Prop))
    (cCKB_INF : ((Individual → (Individual → Prop)) → Prop))
    (cCKB_INJ : ((Individual → (Individual → (Individual → (Individual → Prop)))) → Prop))
    (cCKB_XPL : ((Individual → (Individual → (Individual → (Individual → Prop)))) → ((Individual → (Individual → Prop)) → (Individual → (Individual → Prop)))))
    : (cCKB_INJ = (fun (Xh : (Individual → (Individual → (Individual → (Individual → Prop))))) => (∀ (Xx1 : Individual), (∀ (Xy1 : Individual), (∀ (Xx2 : Individual), (∀ (Xy2 : Individual), (∀ (Xu : Individual), (∀ (Xv : Individual), ((((((Xh Xx1) Xy1) Xu) Xv) ∧ ((((Xh Xx2) Xy2) Xu) Xv)) → ((Xx1 = Xx2) ∧ (Xy1 = Xy2))))))))))) →
    (cCKB_XPL = (fun (Xh : (Individual → (Individual → (Individual → (Individual → Prop))))) => (fun (Xk : (Individual → (Individual → Prop))) => (fun (Xm : Individual) => (fun (Xn : Individual) => (((Xk Xm) Xn) ∧ (∀ (Xx : Individual), (∀ (Xy : Individual), (((Xk Xx) Xy) → (∃ (Xu : Individual), (∃ (Xv : Individual), (((((Xh Xx) Xy) Xu) Xv) ∧ (((Xk Xu) Xv) ∧ (¬ ((Xu = Xm) ∧ (Xv = Xn)))))))))))))))) →
    (cCKB_INF = (fun (Xk : (Individual → (Individual → Prop))) => (∃ (Xh : (Individual → (Individual → (Individual → (Individual → Prop))))), (∃ (Xm : Individual), (∃ (Xn : Individual), ((cCKB_INJ Xh) ∧ ((((cCKB_XPL Xh) Xk) Xm) Xn))))))) →
    (cCKB_FIN = (fun (Xk : (Individual → (Individual → Prop))) => (¬ (cCKB_INF Xk)))) →
    (∀ (Xk : (Individual → (Individual → Prop))), (∀ (Xz : Individual), (∀ (Xw : Individual), ((cCKB_FIN Xk) → (cCKB_FIN (fun (Xu : Individual) => (fun (Xv : Individual) => (((Xk Xu) Xv) ∨ ((Xu = Xz) ∧ (Xv = Xw)))))))))) := by
  intro hi hx hn hf
  subst cCKB_INJ; subst cCKB_XPL; subst cCKB_INF; subst cCKB_FIN
  exact Checkerboard.finiteInsertPair

#print axioms PUZ122_5

theorem SYO240_5
    (a : Type)
    (b : Type)
    (cK : ((a → (b → Prop)) → (a → (b → Prop))))
    : ((∀ (Xu : (a → (b → Prop))), (∀ (Xv : (a → (b → Prop))), ((∀ (Xx : a), (∀ (Xy : b), (((Xu Xx) Xy) → ((Xv Xx) Xy)))) → (∀ (Xx : a), (∀ (Xy : b), ((((cK Xu) Xx) Xy) → (((cK Xv) Xx) Xy))))))) → (∃ (Xu : (a → (b → Prop))), ((cK Xu) = Xu))) := by
  intro monotone
  let F : a → b → Prop := fun x y =>
    ∀ V : a → b → Prop, (∀ i j, cK V i j → V i j) → V x y
  have closed : ∀ x y, cK F x y → F x y := by
    intro x y kf V hv
    exact hv x y (monotone F V (fun i j hij => hij V hv) x y kf)
  have reverseInclusion : ∀ x y, F x y → cK F x y := by
    intro x y h
    exact h (cK F) (monotone (cK F) F closed)
  exact ⟨F, funext fun x => funext fun y => propext ⟨closed x y, reverseInclusion x y⟩⟩

#print axioms SYO240_5

theorem SYO336_5
    (Individual : Type)
    (cS : (Individual → Individual))
    (cDOUBLE : (Individual → (Individual → Prop)))
    (cHALF : (Individual → (Individual → Prop)))
    (c0 : Individual)
    : ((((cDOUBLE c0) c0) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ (∀ (Xp : (Individual → (Individual → Prop))), (∀ (Xq : (Individual → (Individual → Prop))), (∀ (Xu : Individual), (∀ (Xv : Individual), ((((cHALF Xu) Xv) ∧ (((Xp c0) c0) ∧ (((Xq c0) c0) ∧ (((Xp (cS c0)) c0) ∧ (((Xq (cS c0)) c0) ∧ (∀ (Xx : Individual), (∀ (Xy : Individual), ((((Xp Xx) Xy) ∧ ((Xq Xx) Xy)) → (((Xp (cS (cS Xx))) (cS Xy)) ∧ ((Xq (cS (cS Xx))) (cS Xy))))))))))) → (((Xp Xu) Xv) ∧ ((Xq Xu) Xv))))))))))) → (∀ (Xu : Individual), (∀ (Xv : Individual), (((cHALF Xu) Xv) → (((cDOUBLE Xv) Xu) ∨ ((cDOUBLE (cS Xv)) (cS Xu))))))) := by
  rintro ⟨base, advance, _, _, induction⟩ u v half
  let R := fun x y => cDOUBLE y x ∨ cDOUBLE (cS y) (cS x)
  have zero : R c0 c0 := Or.inl base
  have one : R (cS c0) c0 := Or.inr (advance c0 c0 base)
  have step : ∀ x y, R x y → R (cS (cS x)) (cS y) := by
    intro x y h
    rcases h with h | h
    · exact Or.inl (advance y x h)
    · exact Or.inr (advance (cS y) (cS x) h)
  exact (induction R R u v ⟨half, zero, zero, one, one, fun x y h =>
    ⟨step x y h.1, step x y h.2⟩⟩).1

#print axioms SYO336_5
