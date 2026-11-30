% Problem  : ALG289^5, TPTP v10.0.0
% System   : OpenAI ChatGPT (GPT-6 Astra Pro)
% Output   : Infinite model represented by a standalone Lean development.
% Checking : Extract the commented source between the SZS markers and run Lean 4.33.1.
% Source   : Original TPS problem, contributed by Chad E. Brown (2009), CC BY-SA 3.0.
%            AI-generated certificate and translation, CC BY-SA 3.0.
% SZS status CounterSatisfiable for ALG289^5
% SZS output start Model for ALG289^5
% namespace TPS
% def ALG289_5 (a : Type) (cZ : a) (cP : (a → (a → a))) (cL : (a → a)) (cR : (a → a)) : Prop :=
%   ((((cL cZ) = cZ) ∧ (((cR cZ) = cZ) ∧ ((∀ (Xx : a), (∀ (Xy : a), ((cL ((cP Xx) Xy)) = Xx))) ∧ ((∀ (Xx : a), (∀ (Xy : a), ((cR ((cP Xx) Xy)) = Xy))) ∧ ((∀ (Xt : a), ((Xt ≠ cZ) ↔ (Xt = ((cP (cL Xt)) (cR Xt))))) ∧ (∀ (X : (a → Prop)), ((∃ (Xt : a), ((X Xt) ∧ (∀ (Xu : a), ((X Xu) → (X (cL Xu)))))) → (X cZ)))))))) → (∀ (X : (a → Prop)), (∀ (Xz : a), ((∃ (Xz_0 : a), (X ((cP Xz) Xz_0))) ↔ (∃ (Xx : a), ((∀ (Xx_13 : a), ((∀ (X0 : (a → Prop)), (((X0 Xx) ∧ (∀ (Xz0 : a), ((X0 Xz0) → (X0 (cL Xz0))))) → (∃ (Xv : a), ((X0 Xv) ∧ ((cR Xv) = Xx_13))))) → (X Xx_13))) ∧ (∃ (Xz_1 : a), (∀ (X0 : (a → Prop)), (((X0 Xx) ∧ (∀ (Xz0 : a), ((X0 Xz0) → (X0 (cL Xz0))))) → (∃ (Xv : a), ((X0 Xv) ∧ ((cR Xv) = ((cP Xz) Xz_1)))))))))))))
% end TPS
% 
% set_option autoImplicit false
% 
% namespace TPS
% 
% /-- Finite ordered binary trees, including a distinguished leaf. -/
% inductive Tree where
%   | zero
%   | pair (left right : Tree)
% deriving DecidableEq
% 
% namespace Tree
% 
% def left : Tree → Tree
%   | zero => zero
%   | pair x _ => x
% 
% def right : Tree → Tree
%   | zero => zero
%   | pair _ y => y
% 
% theorem reconstruct (x : Tree) : x ≠ zero ↔ x = pair (left x) (right x) := by
%   cases x <;> simp [left, right]
% 
% theorem closed_hits_zero (p : Tree → Prop) (x : Tree) :
%     p x → (∀ u, p u → p (left u)) → p zero := by
%   induction x with
%   | zero => exact fun h _ => h
%   | pair a b ih _ => exact fun h closed => ih (closed _ h) closed
% 
% theorem assumptions :
%     left zero = zero ∧ right zero = zero ∧
%     (∀ a b, left (pair a b) = a) ∧ (∀ a b, right (pair a b) = b) ∧
%     (∀ x, x ≠ zero ↔ x = pair (left x) (right x)) ∧
%     (∀ p : Tree → Prop, (∃ t, p t ∧ ∀ u, p u → p (left u)) → p zero) := by
%   refine ⟨rfl, rfl, fun _ _ => rfl, fun _ _ => rfl, reconstruct, ?_⟩
%   rintro p ⟨x, hx, hc⟩
%   exact closed_hits_zero p x hx hc
% 
% /-- Every set encoded by the original left-closure formula contains zero. -/
% theorem encoded_zero (x : Tree) :
%     ∀ p : Tree → Prop, (p x ∧ ∀ u, p u → p (left u)) →
%       ∃ v, p v ∧ right v = zero := by
%   rintro p ⟨hx, hc⟩
%   exact ⟨zero, closed_hits_zero p x hx hc, rfl⟩
% 
% def nonzero (x : Tree) : Prop := x ≠ zero
% 
% theorem pair_nonzero (a b : Tree) : nonzero (pair a b) := by
%   intro h
%   cases h
% 
% theorem counter289 : ¬ ALG289_5 Tree zero pair left right := by
%   intro h
%   obtain ⟨x, subset, _⟩ := (h assumptions nonzero zero).mp ⟨zero, pair_nonzero _ _⟩
%   exact subset zero (encoded_zero x) rfl
% 
% end Tree
% end TPS
% 
% #print axioms TPS.Tree.counter289
% SZS output end Model for ALG289^5
