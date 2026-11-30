import BBfLean.FM
set_option maxRecDepth 10000
set_option maxHeartbeats 3000000
set_option linter.unnecessarySeqFocus false
namespace MBB9TwoRegisters
-- 0+B_0+C_0+D_1-IE_1+F_1+G_1+H_0-EC_1-A*
abbrev Q := ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ
def fm : Q → Option Q
  | ⟨a+1,b,c,d,e,f,g,h,i,j,k⟩ => some ⟨a,b+1,c,d,e,f,g,h,i,j+1,k⟩
  | ⟨a,b+1,c,d,e,f,g,h,i,j,k⟩ => some ⟨a,b,c+1,d,e,f,g,h,i,j+1,k⟩
  | ⟨a,b,c+1,d,e,f,g,h,i,j,k⟩ => some ⟨a,b,c,d+1,e,f,g,h,i,j+1,k⟩
  | ⟨a,b,c,d+1,e,f,g,h,i,j,k+1⟩ => some ⟨a,b,c,d,e,f,g,h,i+1,j,k⟩
  | ⟨a,b,c,d+1,e,f,g,h,i,j,k⟩ => some ⟨a,b,c,d,e+1,f,g,h,i,j,k⟩
  | ⟨a,b,c,d,e+1,f,g,h,i,j,k⟩ => some ⟨a,b,c,d,e,f+1,g,h,i,j,k+1⟩
  | ⟨a,b,c,d,e,f+1,g,h,i,j,k⟩ => some ⟨a,b,c,d,e,f,g+1,h,i,j,k+1⟩
  | ⟨a,b,c,d,e,f,g+1,h,i,j,k⟩ => some ⟨a,b,c,d,e,f,g,h+1,i,j,k+1⟩
  | ⟨a,b,c,d,e,f,g,h+1,i,j+1,k⟩ => some ⟨a,b,c,d,e+1,f,g,h,i,j,k⟩
  | ⟨a,b,c,d,e,f,g,h+1,i,j,k⟩ => some ⟨a,b,c+1,d,e,f,g,h,i,j,k⟩
  | ⟨a,b,c,d,e,f,g,h,i+1,j,k+1⟩ => some ⟨a+1,b,c,d,e,f,g,h,i,j,k⟩
  | ⟨a,b,c,d,e,f,g,h,i+1,j,k⟩ => some ⟨a,b,c,d,e,f,g,h,i,j,k⟩
  | _ => none
def A (x y : ℕ) : Q := ⟨1, 0, 0, 0, 0, 0, 0, 0, 0, x, y⟩
def D (x y : ℕ) : Q := ⟨0, 0, 0, 1, 0, 0, 0, 0, 0, x, y⟩
def E (x y : ℕ) : Q := ⟨0, 0, 0, 0, 1, 0, 0, 0, 0, x, y⟩
def endState (x y : ℕ) : Q := ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, x, y⟩

abbrev Moves (c : Q) (n : ℕ) (d : Q) := stepNat fm n c = some d

private theorem pairs (k x r : ℕ) :
    Moves (D x (r + 2*k)) (5*k) (D (x+3*k) r) := by
  induction k generalizing x with
  | zero => simp only [Nat.mul_zero, Nat.add_zero]; rfl
  | succ k ih =>
    have one : Moves (D x ((r+2*k)+2)) 5 (D (x+3) (r+2*k)) := by rfl
    have h := stepNat_trans 5 (5*k) one (ih (x+3))
    convert h using 1 <;> first | omega | (congr 1 <;> omega)

private theorem transfer (x y : ℕ) :
    Moves (E x y) (4*x) (E 0 (y+3*x)) := by
  induction x generalizing y with
  | zero => simp only [Nat.mul_zero,Nat.add_zero]; rfl
  | succ x ih =>
    have one : Moves (E (x+1) y) 4 (E x (y+3)) := by rfl
    have h := stepNat_trans 4 (4*x) one (ih (y+3))
    convert h using 1 <;> first | omega | (congr 1 <;> omega)

theorem even_round (k : ℕ) : Moves (D 1 (2*k)) (17*k+10) (D 1 (9*k+6)) := by
  have h1 := pairs k 1 0
  rw [Nat.zero_add] at h1
  have h2 : Moves (D (1+3*k) 0) 1 (E (1+3*k) 0) := by rfl
  have h3 := transfer (1+3*k) 0
  have h4 : Moves (E 0 (0+3*(1+3*k))) 5 (D 1 ((0+3*(1+3*k))+3)) := by rfl
  have h := stepNat_trans _ _ h1 (stepNat_trans _ _ h2 (stepNat_trans _ _ h3 h4))
  convert h using 1 <;> first | omega | (congr 1 <;> omega)

theorem odd_end (k : ℕ) :
    Moves (D 1 (2*k+1)) (5*k+2) (endState (1+3*k) 0) := by
  have h1 := pairs k 1 1
  rw [Nat.add_comm 1 (2*k)] at h1
  have h2 : Moves (D (1+3*k) 1) 2 (endState (1+3*k) 0) := by rfl
  exact stepNat_trans _ _ h1 h2

/-- At step 124686 the machine reaches the halt label, with 37957 in
register zero and an empty second register. -/
theorem execution : Moves (A 0 0) 124686 (endState 37957 0) := by
  have boot : Moves (A 0 0) 21 (D 1 12) := by rfl
  exact stepNat_trans 21 124665 boot (stepNat_trans 112 124553 (even_round 6)
    (stepNat_trans 520 124033 (even_round 30)
    (stepNat_trans 2356 121677 (even_round 138)
    (stepNat_trans 10618 111059 (even_round 624)
    (stepNat_trans 47797 63262 (even_round 2811) (odd_end 12652))))))

theorem exact_halting_time : haltsIn fm (A 0 0) 124686 :=
  ⟨endState 37957 0, execution, rfl⟩

#print axioms execution
#print axioms exact_halting_time
end MBB9TwoRegisters
