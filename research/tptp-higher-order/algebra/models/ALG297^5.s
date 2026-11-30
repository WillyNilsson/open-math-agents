% Problem  : ALG297^5, TPTP v10.0.0
% System   : OpenAI ChatGPT (GPT-6 Astra Pro)
% Output   : Infinite model represented by a standalone Lean development.
% Checking : Extract the commented source between the SZS markers and run Lean 4.33.1.
% Source   : Original TPS problem, contributed by Chad E. Brown (2009), CC BY-SA 3.0.
%            AI-generated certificate and translation, CC BY-SA 3.0.
% SZS status CounterSatisfiable for ALG297^5
% SZS output start Model for ALG297^5
% namespace TPS
% def ALG297_5 (a : Type) (cZ : a) (cP : (a → (a → a))) (cL : (a → a)) (cR : (a → a)) (t : a) : Prop :=
%   ((((cL cZ) = cZ) ∧ (((cR cZ) = cZ) ∧ ((∀ (Xx : a), (∀ (Xy : a), ((cL ((cP Xx) Xy)) = Xx))) ∧ ((∀ (Xx : a), (∀ (Xy : a), ((cR ((cP Xx) Xy)) = Xy))) ∧ (∀ (Xt0 : a), ((Xt0 ≠ cZ) ↔ (Xt0 = ((cP (cL Xt0)) (cR Xt0))))))))) → (∀ (Xs : a), ((∀ (X : (a → Prop)), (((X cZ) ∧ (∀ (Xx : a), (∀ (Xy : a), (((X Xx) ∧ (X Xy)) → (X ((cP Xx) Xy)))))) → (X Xs))) → (∀ (Xb : a), ((∀ (X : (a → Prop)), (((X cZ) ∧ (∀ (Xx : a), ((X Xx) → ((X ((cP Xx) cZ)) ∧ (X ((cP Xx) ((cP cZ) cZ))))))) → (X Xb))) → (∀ (Xu : a), ((∃ (Xb_9 : a), (∃ (Xu_13 : a), ((((cP Xb) Xu) = ((cP Xb_9) Xu_13)) ∧ (∀ (X : (a → Prop)), (((X ((cP cZ) t)) ∧ (∀ (Xc : a), (∀ (Xv : a), ((X ((cP Xc) Xv)) → ((X ((cP ((cP Xc) cZ)) (cL Xv))) ∧ (X ((cP ((cP Xc) ((cP cZ) cZ))) (cR Xv)))))))) → (X ((cP Xb_9) Xu_13))))))) → (∀ (X : (a → Prop)), (((X cZ) ∧ (∀ (Xx : a), (∀ (Xy : a), (((X Xx) ∧ (X Xy)) → (X ((cP Xx) Xy)))))) → (X Xu))))))))))
% end TPS
% 
% set_option autoImplicit false
% 
% namespace TPS.RootParameter
% 
% /-- Finite descriptions of trees, including a name for an infinite tree. -/
% inductive Code where
%   | leaf
%   | infinity
%   | node (left right : Code)
% deriving DecidableEq
% 
% def Code.normal : Code → Prop
%   | .leaf | .infinity => True
%   | .node a b => a.normal ∧ b.normal ∧ ¬ (a = .infinity ∧ b = .infinity)
% 
% abbrev Carrier := {s : Code // s.normal}
% def z : Carrier := ⟨.leaf, True.intro⟩
% def inf : Carrier := ⟨.infinity, True.intro⟩
% 
% /-- Pairing two copies of infinity returns infinity. Other pairs have ordinary node codes. -/
% def pair (a b : Carrier) : Carrier :=
%   if h : a.val = .infinity ∧ b.val = .infinity then inf
%   else ⟨.node a.val b.val, a.property, b.property, h⟩
% 
% def left : Carrier → Carrier
%   | ⟨.leaf, _⟩ => z
%   | ⟨.infinity, _⟩ => inf
%   | ⟨.node a _, h⟩ => ⟨a, h.1⟩
% 
% def right : Carrier → Carrier
%   | ⟨.leaf, _⟩ => z
%   | ⟨.infinity, _⟩ => inf
%   | ⟨.node _ b, h⟩ => ⟨b, h.2.1⟩
% 
% theorem projections (a b : Carrier) : left (pair a b) = a ∧ right (pair a b) = b := by
%   by_cases h : a.val = .infinity ∧ b.val = .infinity
%   · have ha : a = inf := Subtype.ext h.1
%     have hb : b = inf := Subtype.ext h.2
%     subst a; subst b
%     exact ⟨rfl, rfl⟩
%   · simp only [pair, dif_neg h]
%     exact ⟨rfl, rfl⟩
% 
% theorem reconstruct (x : Carrier) : x ≠ z ↔ x = pair (left x) (right x) := by
%   obtain ⟨k,h⟩ := x
%   cases k with
%   | leaf => change z ≠ z ↔ z = pair z z; decide
%   | infinity => change inf ≠ z ↔ inf = pair inf inf; decide
%   | node a b =>
%     have hn := h.2.2
%     constructor
%     · intro _
%       apply Subtype.ext
%       simp [left, right, pair, hn]
%     · intro _ hbad
%       cases hbad
% 
% theorem inf_not_generated :
%     ¬ (∀ X : Carrier → Prop,
%          (X z ∧ ∀ x y, X x ∧ X y → X (pair x y)) → X inf) := by
%   intro h
%   specialize h (fun x => x.val ≠ .infinity)
%   apply h _ rfl
%   refine ⟨by decide, ?_⟩
%   rintro a b ⟨ha, _⟩
%   have hn : ¬ (a.val = .infinity ∧ b.val = .infinity) := fun k => ha k.1
%   simp [pair, hn]
% 
% /-- Choose the quantified s to be zero, the separate declared constant t
%     to be infinity, and the path index b to be zero. -/
% theorem counter297 : ¬ TPS.ALG297_5 Carrier z pair left right inf := by
%   intro h
%   have base := h ⟨rfl, rfl, fun a b => (projections a b).1,
%     fun a b => (projections a b).2, reconstruct⟩
%   have result := base z (fun _ h => h.1) z (fun _ h => h.1) inf
%   apply inf_not_generated
%   apply result
%   exact ⟨z, inf, rfl, fun _ h => h.1⟩
% 
% end TPS.RootParameter
% 
% #print axioms TPS.RootParameter.counter297
% SZS output end Model for ALG297^5
