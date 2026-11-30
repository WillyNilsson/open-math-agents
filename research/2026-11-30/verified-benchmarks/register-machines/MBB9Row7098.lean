import BBfLean.FM
import Mathlib.Tactic.Convert
/-! The exact running time of register holdout 7098. The one-hot transition
function is obtained from the upstream register-to-Fractran compiler.
Numbering follows the November 21, 2026 sz9_18768 list. -/
set_option linter.unnecessarySeqFocus false
namespace MBB9Row7098
abbrev Q := ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ × ℕ
def fm : Q → Option Q
  | ⟨a+1, b, c, d, e, f, g, h, i, j, k, l⟩ => some ⟨a, b+1, c, d, e, f, g, h, i, j+1, k, l⟩
  | ⟨a, b+1, c, d, e, f, g, h, i, j, k, l⟩ => some ⟨a, b, c+1, d, e, f, g, h, i, j+1, k, l⟩
  | ⟨a, b, c+1, d, e, f, g, h, i, j, k+1, l⟩ => some ⟨a, b, c, d, e, f, g+1, h, i, j, k, l⟩
  | ⟨a, b, c+1, d, e, f, g, h, i, j, k, l⟩ => some ⟨a, b, c, d+1, e, f, g, h, i, j, k, l⟩
  | ⟨a, b, c, d+1, e, f, g, h, i, j, k, l⟩ => some ⟨a, b, c, d, e+1, f, g, h, i, j, k, l+1⟩
  | ⟨a, b, c, d, e+1, f, g, h, i, j, k, l⟩ => some ⟨a, b, c, d, e, f+1, g, h, i, j, k+1, l⟩
  | ⟨a, b, c, d, e, f+1, g, h, i, j+1, k, l⟩ => some ⟨a, b, c, d, e+1, f, g, h, i, j, k, l⟩
  | ⟨a, b, c, d, e, f+1, g, h, i, j, k, l⟩ => some ⟨a, b+1, c, d, e, f, g, h, i, j, k, l⟩
  | ⟨a, b, c, d, e, f, g+1, h, i, j, k+1, l⟩ => some ⟨a, b, c, d, e, f, g, h+1, i, j, k, l⟩
  | ⟨a, b, c, d, e, f, g+1, h, i, j, k, l⟩ => some ⟨a, b, c, d, e, f, g, h, i+1, j, k, l⟩
  | ⟨a, b, c, d, e, f, g, h+1, i, j, k, l⟩ => some ⟨a+1, b, c, d, e, f, g, h, i, j+1, k, l⟩
  | ⟨a, b, c, d, e, f, g, h, i+1, j, k, l+1⟩ => some ⟨a, b, c, d, e, f+1, g, h, i, j, k, l⟩
  | ⟨a, b, c, d, e, f, g, h, i+1, j, k, l⟩ => some ⟨a, b, c, d, e, f, g, h, i, j, k, l⟩
  | _ => none
def start (x y z : ℕ) : Q := ⟨1, 0, 0, 0, 0, 0, 0, 0, 0, x, y, z⟩
def C (x y z : ℕ) : Q := ⟨0, 0, 1, 0, 0, 0, 0, 0, 0, x, y, z⟩
def F (x y z : ℕ) : Q := ⟨0, 0, 0, 0, 0, 1, 0, 0, 0, x, y, z⟩
def stop (x y z : ℕ) : Q := ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, x, y, z⟩

abbrev Moves (c : Q) (n : ℕ) (d : Q) := stepNat fm n c = some d

private theorem pairs (k x r z : ℕ) :
    Moves (C x (r+2*k) z) (5*k) (C (x+3*k) r z) := by
  induction k generalizing x with
  | zero => simp only [Nat.mul_zero, Nat.add_zero]; rfl
  | succ k ih =>
    have one : Moves (C x ((r+2*k)+2) z) (5) (C (x+3) (r+2*k) z) := by rfl
    have h := stepNat_trans 5 (5*k) one (ih (x+3))
    convert h using 1 <;> first | omega | (congr 1 <;> omega)

private theorem transfer (x y z : ℕ) :
    Moves (F x y z) (2*x) (F 0 (y+x) z) := by
  induction x generalizing y with
  | zero => simp only [Nat.mul_zero,Nat.add_zero]; rfl
  | succ x ih =>
    have one : Moves (F (x+1) y z) (2) (F x (y+1) z) := by rfl
    have h := stepNat_trans 2 (2*x) one (ih (y+1))
    convert h using 1 <;> first | omega | (congr 1 <;> omega)

theorem even_round (k z : ℕ) :
    Moves (C 1 (2*k) z) (11*k+7) (C 1 (3*k+2) (z+1)) := by
  have h1 := pairs k 1 0 z
  rw [Nat.zero_add] at h1
  have h2 : Moves (C (1+3*k) 0 z) (3) (F (1+3*k) 1 (z+1)) := by rfl
  have h3 := transfer (1+3*k) 1 (z+1)
  have h4 : Moves (F 0 (1+(1+3*k)) (z+1)) (2) (C 1 (1+(1+3*k)) (z+1)) := by rfl
  have h := stepNat_trans _ _ h1 (stepNat_trans _ _ h2 (stepNat_trans _ _ h3 h4))
  convert h using 1 <;> first | omega | (congr 1 <;> omega)

theorem odd_round (k z : ℕ) :
    Moves (C 1 (2*k+1) (z+1)) (11*k+7) (C 1 (3*k+1) z) := by
  have h1 := pairs k 1 1 (z+1)
  have h2 : Moves (C (1+3*k) 1 (z+1)) (3) (F (1+3*k) 0 z) := by rfl
  have h3 := transfer (1+3*k) 0 z
  have h4 : Moves (F 0 (0+(1+3*k)) z) (2) (C 1 (0+(1+3*k)) z) := by rfl
  have h := stepNat_trans _ _ h1 (stepNat_trans _ _ h2 (stepNat_trans _ _ h3 h4))
  convert h using 1 <;> first | omega | (congr 1 <;> omega)

theorem last_round (k : ℕ) :
    haltsIn fm (C 1 (2*k+1) 0) (5*k+3) := by
  have h1 := pairs k 1 1 0
  have h2 : Moves (C (1+3*k) 1 0) (3) (stop (1+3*k) 0 0) := by rfl
  have h3 : halted fm (stop (1+3*k) 0 0) := by rfl
  have h := stepNat_trans _ _ h1 h2
  rw [Nat.add_comm 1 (2*k)] at h
  exact ⟨_, h, h3⟩
theorem exact_halting_time : haltsIn fm (start 0 0 0) 1556875528750 := by
  have boot : Moves (start 0 0 0) (11) (C 1 3 1) := by rfl
  apply stepNat_haltsIn_add 1556875528739 11 boot
  apply stepNat_haltsIn_add 1556875528721 18 (odd_round 1 0)
  apply stepNat_haltsIn_add 1556875528692 29 (even_round 2 0)
  apply stepNat_haltsIn_add 1556875528641 51 (even_round 4 1)
  apply stepNat_haltsIn_add 1556875528557 84 (even_round 7 2)
  apply stepNat_haltsIn_add 1556875528429 128 (odd_round 11 2)
  apply stepNat_haltsIn_add 1556875528235 194 (even_round 17 2)
  apply stepNat_haltsIn_add 1556875527942 293 (odd_round 26 2)
  apply stepNat_haltsIn_add 1556875527506 436 (odd_round 39 1)
  apply stepNat_haltsIn_add 1556875526850 656 (even_round 59 1)
  apply stepNat_haltsIn_add 1556875525864 986 (odd_round 89 1)
  apply stepNat_haltsIn_add 1556875524383 1481 (even_round 134 1)
  apply stepNat_haltsIn_add 1556875522154 2229 (even_round 202 2)
  apply stepNat_haltsIn_add 1556875518803 3351 (even_round 304 3)
  apply stepNat_haltsIn_add 1556875513769 5034 (even_round 457 4)
  apply stepNat_haltsIn_add 1556875506216 7553 (odd_round 686 4)
  apply stepNat_haltsIn_add 1556875494890 11326 (odd_round 1029 3)
  apply stepNat_haltsIn_add 1556875477899 16991 (even_round 1544 3)
  apply stepNat_haltsIn_add 1556875452405 25494 (even_round 2317 4)
  apply stepNat_haltsIn_add 1556875414162 38243 (odd_round 3476 4)
  apply stepNat_haltsIn_add 1556875356801 57361 (odd_round 5214 3)
  apply stepNat_haltsIn_add 1556875270763 86038 (odd_round 7821 2)
  apply stepNat_haltsIn_add 1556875141704 129059 (even_round 11732 2)
  apply stepNat_haltsIn_add 1556874948108 193596 (even_round 17599 3)
  apply stepNat_haltsIn_add 1556874657712 290396 (odd_round 26399 3)
  apply stepNat_haltsIn_add 1556874222116 435596 (even_round 39599 3)
  apply stepNat_haltsIn_add 1556873568720 653396 (odd_round 59399 3)
  apply stepNat_haltsIn_add 1556872588624 980096 (even_round 89099 3)
  apply stepNat_haltsIn_add 1556871118478 1470146 (odd_round 133649 3)
  apply stepNat_haltsIn_add 1556868913257 2205221 (even_round 200474 3)
  apply stepNat_haltsIn_add 1556865605418 3307839 (even_round 300712 4)
  apply stepNat_haltsIn_add 1556860643652 4961766 (even_round 451069 5)
  apply stepNat_haltsIn_add 1556853201001 7442651 (odd_round 676604 5)
  apply stepNat_haltsIn_add 1556842037028 11163973 (odd_round 1014906 4)
  apply stepNat_haltsIn_add 1556825291072 16745956 (odd_round 1522359 3)
  apply stepNat_haltsIn_add 1556800172136 25118936 (even_round 2283539 3)
  apply stepNat_haltsIn_add 1556762493730 37678406 (odd_round 3425309 3)
  apply stepNat_haltsIn_add 1556705976119 56517611 (even_round 5137964 3)
  apply stepNat_haltsIn_add 1556621199695 84776424 (even_round 7706947 4)
  apply stepNat_haltsIn_add 1556494035057 127164638 (odd_round 11560421 4)
  apply stepNat_haltsIn_add 1556303288098 190746959 (even_round 17340632 4)
  apply stepNat_haltsIn_add 1556017167652 286120446 (even_round 26010949 5)
  apply stepNat_haltsIn_add 1555587986981 429180671 (odd_round 39016424 5)
  apply stepNat_haltsIn_add 1554944215978 643771003 (odd_round 58524636 4)
  apply stepNat_haltsIn_add 1553978559477 965656501 (odd_round 87786954 3)
  apply stepNat_haltsIn_add 1552530074729 1448484748 (odd_round 131680431 2)
  apply stepNat_haltsIn_add 1550357347605 2172727124 (even_round 197520647 2)
  apply stepNat_haltsIn_add 1547098256917 3259090688 (odd_round 296280971 2)
  apply stepNat_haltsIn_add 1542209620883 4888636034 (even_round 444421457 2)
  apply stepNat_haltsIn_add 1534876666830 7332954053 (odd_round 666632186 2)
  apply stepNat_haltsIn_add 1523877235754 10999431076 (odd_round 999948279 1)
  apply stepNat_haltsIn_add 1507378089138 16499146616 (even_round 1499922419 1)
  apply stepNat_haltsIn_add 1482629369212 24748719926 (odd_round 2249883629 1)
  apply stepNat_haltsIn_add 1445506289321 37123079891 (even_round 3374825444 1)
  apply stepNat_haltsIn_add 1389821669477 55684619844 (even_round 5062238167 2)
  apply stepNat_haltsIn_add 1306294739709 83526929768 (odd_round 7593357251 2)
  apply stepNat_haltsIn_add 1181004345055 125290394654 (even_round 11390035877 2)
  apply stepNat_haltsIn_add 993068753072 187935591983 (odd_round 17085053816 2)
  apply stepNat_haltsIn_add 711165365101 281903387971 (odd_round 25627580724 1)
  apply stepNat_haltsIn_add 288310283148 422855081953 (odd_round 38441371086 0)
  exact last_round 57662056629

#print axioms exact_halting_time
end MBB9Row7098
