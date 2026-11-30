import Std
namespace TSTPSYO240_5
theorem fixed_lower (a : Type) (b : Type) (cK : ((a → (b → Prop)) → (a → (b → Prop)))) : (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), ((((cK V) A) B) → ((V A) B)))) → (∀ (A : a), (∀ (B : b), ((((fun (X : a) => (fun (Y : b) => (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), ((((cK V) A) B) → ((V A) B)))) → ((V X) Y))))) A) B) → ((V A) B)))))) := by
  intro v hv x y hx; exact hx v hv
#print axioms fixed_lower
theorem fixed_closed (a : Type) (b : Type) (cK : ((a → (b → Prop)) → (a → (b → Prop)))) : ((∀ (U : (a → (b → Prop))), (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), (((U A) B) → ((V A) B)))) → (∀ (A : a), (∀ (B : b), ((((cK U) A) B) → (((cK V) A) B))))))) → (∀ (A : a), (∀ (B : b), ((((cK (fun (X : a) => (fun (Y : b) => (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), ((((cK V) A) B) → ((V A) B)))) → ((V X) Y)))))) A) B) → (((fun (X : a) => (fun (Y : b) => (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), ((((cK V) A) B) → ((V A) B)))) → ((V X) Y))))) A) B))))) := by
  have fixed_lower := TSTPSYO240_5.fixed_lower a b cK
  intro mono x y hx v hv; exact hv x y (mono _ v (fixed_lower v hv) x y hx)
#print axioms fixed_closed
theorem fixed_reverse (a : Type) (b : Type) (cK : ((a → (b → Prop)) → (a → (b → Prop)))) : ((∀ (U : (a → (b → Prop))), (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), (((U A) B) → ((V A) B)))) → (∀ (A : a), (∀ (B : b), ((((cK U) A) B) → (((cK V) A) B))))))) → (∀ (A : a), (∀ (B : b), ((((fun (X : a) => (fun (Y : b) => (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), ((((cK V) A) B) → ((V A) B)))) → ((V X) Y))))) A) B) → (((cK (fun (X : a) => (fun (Y : b) => (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), ((((cK V) A) B) → ((V A) B)))) → ((V X) Y)))))) A) B))))) := by
  have fixed_lower := TSTPSYO240_5.fixed_lower a b cK
  have fixed_closed := TSTPSYO240_5.fixed_closed a b cK
  intro mono; exact fixed_lower _ (mono _ _ (fixed_closed mono))
#print axioms fixed_reverse
theorem fixed_equality (a : Type) (b : Type) (cK : ((a → (b → Prop)) → (a → (b → Prop)))) : ((∀ (U : (a → (b → Prop))), (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), (((U A) B) → ((V A) B)))) → (∀ (A : a), (∀ (B : b), ((((cK U) A) B) → (((cK V) A) B))))))) → ((cK (fun (X : a) => (fun (Y : b) => (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), ((((cK V) A) B) → ((V A) B)))) → ((V X) Y)))))) = (fun (X : a) => (fun (Y : b) => (∀ (V : (a → (b → Prop))), ((∀ (A : a), (∀ (B : b), ((((cK V) A) B) → ((V A) B)))) → ((V X) Y))))))) := by
  have fixed_closed := TSTPSYO240_5.fixed_closed a b cK
  have fixed_reverse := TSTPSYO240_5.fixed_reverse a b cK
  intro mono; exact funext fun x => funext fun y => propext ⟨fixed_closed mono x y, fixed_reverse mono x y⟩
#print axioms fixed_equality
theorem fixed_point (a : Type) (b : Type) (cK : ((a → (b → Prop)) → (a → (b → Prop)))) : ((∀ (Xu : (a → (b → Prop))), (∀ (Xv : (a → (b → Prop))), ((∀ (Xx : a), (∀ (Xy : b), (((Xu Xx) Xy) → ((Xv Xx) Xy)))) → (∀ (Xx : a), (∀ (Xy : b), ((((cK Xu) Xx) Xy) → (((cK Xv) Xx) Xy))))))) → (∃ (Xu : (a → (b → Prop))), ((cK Xu) = Xu))) := by
  have fixed_equality := TSTPSYO240_5.fixed_equality a b cK
  intro mono; exact ⟨_, fixed_equality mono⟩
#print axioms fixed_point
end TSTPSYO240_5
namespace TSTPSYO336_5
theorem half_zero (Individual : Type) (cS : (Individual → Individual)) (cDOUBLE : (Individual → (Individual → Prop))) (cHALF : (Individual → (Individual → Prop))) (c0 : Individual) : ((((cDOUBLE c0) c0) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ (∀ (Xp : (Individual → (Individual → Prop))), (∀ (Xq : (Individual → (Individual → Prop))), (∀ (Xu : Individual), (∀ (Xv : Individual), ((((cHALF Xu) Xv) ∧ (((Xp c0) c0) ∧ (((Xq c0) c0) ∧ (((Xp (cS c0)) c0) ∧ (((Xq (cS c0)) c0) ∧ (∀ (Xx : Individual), (∀ (Xy : Individual), ((((Xp Xx) Xy) ∧ ((Xq Xx) Xy)) → (((Xp (cS (cS Xx))) (cS Xy)) ∧ ((Xq (cS (cS Xx))) (cS Xy))))))))))) → (((Xp Xu) Xv) ∧ ((Xq Xu) Xv))))))))))) → (((fun (X : Individual) => (fun (Y : Individual) => (((cDOUBLE Y) X) ∨ ((cDOUBLE (cS Y)) (cS X))))) c0) c0)) := by
  intro h; exact Or.inl h.1
#print axioms half_zero
theorem half_one (Individual : Type) (cS : (Individual → Individual)) (cDOUBLE : (Individual → (Individual → Prop))) (cHALF : (Individual → (Individual → Prop))) (c0 : Individual) : ((((cDOUBLE c0) c0) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ (∀ (Xp : (Individual → (Individual → Prop))), (∀ (Xq : (Individual → (Individual → Prop))), (∀ (Xu : Individual), (∀ (Xv : Individual), ((((cHALF Xu) Xv) ∧ (((Xp c0) c0) ∧ (((Xq c0) c0) ∧ (((Xp (cS c0)) c0) ∧ (((Xq (cS c0)) c0) ∧ (∀ (Xx : Individual), (∀ (Xy : Individual), ((((Xp Xx) Xy) ∧ ((Xq Xx) Xy)) → (((Xp (cS (cS Xx))) (cS Xy)) ∧ ((Xq (cS (cS Xx))) (cS Xy))))))))))) → (((Xp Xu) Xv) ∧ ((Xq Xu) Xv))))))))))) → (((fun (X : Individual) => (fun (Y : Individual) => (((cDOUBLE Y) X) ∨ ((cDOUBLE (cS Y)) (cS X))))) (cS c0)) c0)) := by
  intro h; exact Or.inr (h.2.1 _ _ h.1)
#print axioms half_one
theorem half_step (Individual : Type) (cS : (Individual → Individual)) (cDOUBLE : (Individual → (Individual → Prop))) (cHALF : (Individual → (Individual → Prop))) (c0 : Individual) : ((((cDOUBLE c0) c0) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ (∀ (Xp : (Individual → (Individual → Prop))), (∀ (Xq : (Individual → (Individual → Prop))), (∀ (Xu : Individual), (∀ (Xv : Individual), ((((cHALF Xu) Xv) ∧ (((Xp c0) c0) ∧ (((Xq c0) c0) ∧ (((Xp (cS c0)) c0) ∧ (((Xq (cS c0)) c0) ∧ (∀ (Xx : Individual), (∀ (Xy : Individual), ((((Xp Xx) Xy) ∧ ((Xq Xx) Xy)) → (((Xp (cS (cS Xx))) (cS Xy)) ∧ ((Xq (cS (cS Xx))) (cS Xy))))))))))) → (((Xp Xu) Xv) ∧ ((Xq Xu) Xv))))))))))) → (∀ (X : Individual), (∀ (Y : Individual), ((((fun (X : Individual) => (fun (Y : Individual) => (((cDOUBLE Y) X) ∨ ((cDOUBLE (cS Y)) (cS X))))) X) Y) → (((fun (X : Individual) => (fun (Y : Individual) => (((cDOUBLE Y) X) ∨ ((cDOUBLE (cS Y)) (cS X))))) (cS (cS X))) (cS Y)))))) := by
  intro h x y hr
  rcases hr with hr | hr
  · exact Or.inl (h.2.1 _ _ hr)
  · exact Or.inr (h.2.1 _ _ hr)
#print axioms half_step
theorem half_complete (Individual : Type) (cS : (Individual → Individual)) (cDOUBLE : (Individual → (Individual → Prop))) (cHALF : (Individual → (Individual → Prop))) (c0 : Individual) : ((((cDOUBLE c0) c0) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ ((∀ (Xx : Individual), (∀ (Xy : Individual), (((cDOUBLE Xx) Xy) → ((cDOUBLE (cS Xx)) (cS (cS Xy)))))) ∧ (∀ (Xp : (Individual → (Individual → Prop))), (∀ (Xq : (Individual → (Individual → Prop))), (∀ (Xu : Individual), (∀ (Xv : Individual), ((((cHALF Xu) Xv) ∧ (((Xp c0) c0) ∧ (((Xq c0) c0) ∧ (((Xp (cS c0)) c0) ∧ (((Xq (cS c0)) c0) ∧ (∀ (Xx : Individual), (∀ (Xy : Individual), ((((Xp Xx) Xy) ∧ ((Xq Xx) Xy)) → (((Xp (cS (cS Xx))) (cS Xy)) ∧ ((Xq (cS (cS Xx))) (cS Xy))))))))))) → (((Xp Xu) Xv) ∧ ((Xq Xu) Xv))))))))))) → (∀ (Xu : Individual), (∀ (Xv : Individual), (((cHALF Xu) Xv) → (((cDOUBLE Xv) Xu) ∨ ((cDOUBLE (cS Xv)) (cS Xu))))))) := by
  have half_zero := TSTPSYO336_5.half_zero Individual cS cDOUBLE cHALF c0
  have half_one := TSTPSYO336_5.half_one Individual cS cDOUBLE cHALF c0
  have half_step := TSTPSYO336_5.half_step Individual cS cDOUBLE cHALF c0
  intro h u v huv
  let R := fun x y => cDOUBLE y x ∨ cDOUBLE (cS y) (cS x)
  exact (h.2.2.2.2 R R u v ⟨huv,half_zero h,half_zero h,half_one h,half_one h,
    fun x y hp => ⟨half_step h x y hp.1,half_step h x y hp.2⟩⟩).1
#print axioms half_complete
end TSTPSYO336_5
