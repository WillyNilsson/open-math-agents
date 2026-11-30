% Problem  : ALG291^5, TPTP v10.0.0
% System   : OpenAI ChatGPT (GPT-6 Astra Pro)
% Output   : Infinite model represented by a standalone Lean development.
% Checking : Extract the commented source between the SZS markers and run Lean 4.33.1.
% Source   : Original TPS problem, contributed by Chad E. Brown (2009), CC BY-SA 3.0.
%            AI-generated certificate and translation, CC BY-SA 3.0.
% SZS status CounterSatisfiable for ALG291^5
% SZS output start Model for ALG291^5
% namespace TPS
% def ALG291_5 (a : Type) : Prop :=
%   (∀ (Z : a), (∀ (P : (a → (a → a))), (∀ (L : (a → a)), (∀ (R : (a → a)), (∀ (X : (a → Prop)), ((((L Z) = Z) ∧ (((R Z) = Z) ∧ ((∀ (Xx : a), (∀ (Xy : a), ((L ((P Xx) Xy)) = Xx))) ∧ ((∀ (Xx : a), (∀ (Xy : a), ((R ((P Xx) Xy)) = Xy))) ∧ ((∀ (Xt : a), ((Xt ≠ Z) ↔ (Xt = ((P (L Xt)) (R Xt))))) ∧ (∀ (X0 : (a → Prop)), ((∃ (Xt : a), ((X0 Xt) ∧ (∀ (Xu : a), ((X0 Xu) → (X0 (L Xu)))))) → (X0 Z)))))))) → (∀ (X_0 : (a → Prop)), (∀ (Xz : a), ((∃ (Xx : a), ((∀ (Xx_9 : a), ((∀ (X0 : (a → Prop)), (((X0 Xx) ∧ (∀ (Xz0 : a), ((X0 Xz0) → (X0 (L Xz0))))) → (∃ (Xv : a), ((X0 Xv) ∧ ((R Xv) = Xx_9))))) → (X Xx_9))) ∧ (X_0 ((P Xx) Xz)))) ↔ (∃ (Xx : a), ((∀ (Xx_10 : a), ((∀ (X0 : (a → Prop)), (((X0 Xx) ∧ (∀ (Xz0 : a), ((X0 Xz0) → (X0 (L Xz0))))) → (∃ (Xv : a), ((X0 Xv) ∧ ((R Xv) = Xx_10))))) → (X_0 Xx_10))) ∧ (∃ (Xx_12 : a), ((∀ (Xx_11 : a), ((∀ (X0 : (a → Prop)), (((X0 Xx_12) ∧ (∀ (Xz0 : a), ((X0 Xz0) → (X0 (L Xz0))))) → (∃ (Xv : a), ((X0 Xv) ∧ ((R Xv) = Xx_11))))) → (X Xx_11))) ∧ (∀ (X0 : (a → Prop)), (((X0 Xx) ∧ (∀ (Xz0 : a), ((X0 Xz0) → (X0 (L Xz0))))) → (∃ (Xv : a), ((X0 Xv) ∧ ((R Xv) = ((P Xx_12) Xz)))))))))))))))))))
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
% theorem counter291 : ¬ ALG291_5 Tree := by
%   intro h
%   have equiv := h zero pair left right (fun _ => True) assumptions nonzero zero
%   obtain ⟨x, subset, _⟩ := equiv.mp ⟨zero, fun _ _ => True.intro, pair_nonzero _ _⟩
%   exact subset zero (encoded_zero x) rfl
% 
% end Tree
% end TPS
% 
% #print axioms TPS.Tree.counter291
% SZS output end Model for ALG291^5
