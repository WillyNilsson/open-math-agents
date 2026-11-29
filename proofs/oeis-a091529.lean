import OMAStatements.S_oeis_a091529


/-! Leroy Quet's harmonic-factorial congruence, OEIS A091528 (January 2004).
The n-th harmonic number times n! is the integer sum of n!/j over 1 ≤ j ≤ n. -/
namespace Quet

def fact : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * fact n

def sumFrom (f : Nat → Nat) (start : Nat) : Nat → Nat
  | 0 => 0
  | count + 1 => f start + sumFrom f (start + 1) count

def raw (n : Nat) : Nat :=
  sumFrom (fun k => sumFrom (fun j => fact k / j * fact (n - k)) 1 k) 1 n

def paritySum (n : Nat) : Nat :=
  sumFrom (fun j => if (n - j) % 2 = 0 then fact n / j else 0) 1 n

theorem sum_add (f g : Nat → Nat) (s c : Nat) :
    sumFrom (fun i => f i + g i) s c = sumFrom f s c + sumFrom g s c := by
  induction c generalizing s with
  | zero => simp [sumFrom]
  | succ c ih => simp only [sumFrom, ih]; omega

theorem sum_zero (f : Nat → Nat) (s c : Nat)
    (h : ∀ i, s ≤ i → i < s + c → f i = 0) : sumFrom f s c = 0 := by
  induction c generalizing s with
  | zero => rfl
  | succ c ih =>
    rw [sumFrom, h s (by omega) (by omega), Nat.zero_add]
    apply ih; intro i hi hi'; apply h <;> omega

theorem sum_ext (f g : Nat → Nat) (s c : Nat)
    (h : ∀ i, s ≤ i → i < s + c → f i = g i) : sumFrom f s c = sumFrom g s c := by
  induction c generalizing s with
  | zero => rfl
  | succ c ih =>
    simp only [sumFrom, h s (by omega) (by omega)]
    congr 1
    apply ih; intro i hi hi'; apply h <;> omega

theorem sum_split (f : Nat → Nat) (s a b : Nat) :
    sumFrom f s (a+b) = sumFrom f s a + sumFrom f (s+a) b := by
  induction a generalizing s with
  | zero => simp [sumFrom]
  | succ a ih =>
    rw [show a+1+b = (a+b)+1 by omega]
    simp only [sumFrom, ih]
    rw [show s+1+a=s+(a+1) by omega]; omega

theorem sum_swap (f : Nat → Nat → Nat) (a b c d : Nat) :
    sumFrom (fun i => sumFrom (f i) c d) a b =
      sumFrom (fun j => sumFrom (fun i => f i j) a b) c d := by
  induction b generalizing a with
  | zero =>
    symm; apply sum_zero; intros; rfl
  | succ b ih =>
    simp only [sumFrom]
    rw [sum_add, ih]

theorem res_sum (f g : Nat → Nat) (m s c : Nat)
    (h : ∀ i, s ≤ i → i < s+c → f i % m = g i % m) :
    sumFrom f s c % m = sumFrom g s c % m := by
  induction c generalizing s with
  | zero => rfl
  | succ c ih =>
    simp only [sumFrom]
    rw [Nat.add_mod, Nat.add_mod (g s), h s (by omega) (by omega), ih (s+1) (by intro i hi hi'; apply h <;> omega)]

theorem factor_dvd (j k : Nat) (hj : 0 < j) (hk : j ≤ k) : j ∣ fact k := by
  induction k with
  | zero => omega
  | succ k ih =>
    rw [fact]
    by_cases h : j = k+1
    · subst j; exact Nat.dvd_mul_right _ _
    · exact Nat.dvd_mul_left_of_dvd (ih (by omega)) _

theorem ratio_step (j k : Nat) (hj : 0 < j) (hk : j ≤ k) :
    fact (k+1) / j = (k+1)*(fact k / j) := by
  have h := Nat.div_mul_cancel (factor_dvd j k hj hk)
  calc
    _ = ((k+1) * (fact k/j) * j) / j := by rw [Nat.mul_assoc, h, fact]
    _ = _ := Nat.mul_div_cancel _ hj

def term (n j k : Nat) : Nat := fact k / j * fact (n-k)

theorem adjacent (j k d : Nat) (hj : 0 < j) (hk : j ≤ k) :
    term (k+d+1) j k + term (k+d+1) j (k+1)
      = (k+d+2) * (fact k / j * fact d) := by
  simp only [term, show k+d+1-k = d+1 by omega, show k+d+1-(k+1)=d by omega,
    ratio_step j k hj hk]
  rw [show fact (d+1)=(d+1)*fact d by rfl]
  grind

private theorem stepTwo {P : Nat → Prop} (zero : P 0) (one : P 1)
    (more : ∀ k, P k → P (k+1) → P (k+2)) : ∀ k, P k := by
  suffices h : ∀ k, P k ∧ P (k+1) from fun k => (h k).1
  intro k; induction k with
  | zero => exact ⟨zero, one⟩
  | succ k ih => exact ⟨ih.2, more k ih.1 ih.2⟩

theorem tail (n j k r : Nat) (hj : 0 < j) (hk : j ≤ k) (hn : n=k+r) :
    sumFrom (term n j) k (r+1) % (n+1) =
      (if r%2=0 then fact n / j else 0) % (n+1) := by
  induction r using stepTwo generalizing k with
  | zero => subst n; simp [sumFrom, term, fact]
  | one =>
    subst n
    have h := adjacent j k 0 hj hk
    simpa [sumFrom, Nat.mul_comm] using congrArg (fun x : Nat => x % (k+2)) h
  | more r ih _ =>
    have h := adjacent j k (r+1) hj hk
    have eqn : k+(r+1)+1 = n := by omega
    have eqm : k+(r+1)+2 = n+1 := by omega
    rw [eqn, eqm] at h
    have hh := ih (k+2) (by omega) (by omega)
    simp only [sumFrom] at ⊢
    rw [← Nat.add_assoc, h, Nat.mul_add_mod_self_left]
    rw [show (r+1+1)%2 = r%2 by omega]
    exact hh

def masked (n k j : Nat) : Nat := if j ≤ k then term n j k else 0

theorem row (n k : Nat) (hk : k ≤ n) :
    sumFrom (masked n k) 1 n = sumFrom (fun j => term n j k) 1 k := by
  have hsplit := sum_split (masked n k) 1 k (n-k)
  rw [show k+(n-k)=n by omega] at hsplit
  rw [hsplit]
  have z : sumFrom (masked n k) (1+k) (n-k) = 0 := by
    apply sum_zero; intro i hi _; simp [masked, show ¬i≤k by omega]
  rw [z, Nat.add_zero]
  apply sum_ext; intro i _ hi; simp [masked, show i≤k by omega]

theorem column (n j : Nat) (hj : 0 < j) (hjn : j ≤ n) :
    sumFrom (fun k => masked n k j) 1 n % (n+1) =
    (if (n-j)%2=0 then fact n/j else 0) % (n+1) := by
  have split := sum_split (fun k => masked n k j) 1 (j-1) (n-j+1)
  rw [show j-1+(n-j+1)=n by omega, show 1+(j-1)=j by omega] at split
  rw [split, sum_zero _ 1 (j-1) (by
    intro i _ hi; simp [masked, show ¬ (j ≤ i) by omega]), Nat.zero_add]
  rw [sum_ext _ (term n j) j (n-j+1) (by
    intro k hk _; simp [masked, hk])]
  apply tail <;> omega

theorem congruence (n : Nat) : raw n % (n+1) = paritySum n % (n+1) := by
  unfold raw paritySum
  rw [sum_ext _ (fun k => sumFrom (masked n k) 1 n) 1 n (by
    intro k _ hk; exact (row n k (by omega)).symm), sum_swap]
  apply res_sum; intro j hj hjn; apply column <;> omega

end Quet

namespace Quet

private theorem prod_erase_factor {L : List Nat} {j : Nat} (hj : j ∈ L) :
    L.prod = j * (L.erase j).prod := by
  induction L with
  | nil => simp at hj
  | cons x xs ih =>
    by_cases h : x = j
    · subst x; simp
    · have h' : j ∈ xs := by simpa [h, Ne.symm h] using hj
      simp [h, ih h', Nat.mul_left_comm]

private theorem fact_list (n : Nat) : fact n = (List.range' 1 n).prod := by
  induction n with
  | zero => rfl
  | succ n ih => simp [fact, ih, List.range'_concat, Nat.mul_comm, Nat.add_comm]

private theorem in_factorList {j n : Nat} (hj : 1 ≤ j) (hn : j ≤ n) :
    j ∈ List.range' 1 n := by
  exact List.mem_range'.2 ⟨j-1, by omega, by omega⟩

private theorem mul_dvd_deleted {n j a b x y : Nat}
    (hj : 0 < j) (hjn : j ≤ n)
    (hx : 0 < x) (hxn : x ≤ n) (hy : 0 < y) (hyn : y ≤ n)
    (hxj : x ≠ j) (hyj : y ≠ j) (hxy : x ≠ y) (ha : a ∣ x) (hb : b ∣ y) :
    a*b ∣ fact n / j := by
  let L := List.range' 1 n
  have hJ : j ∈ L := in_factorList hj hjn
  have hX : x ∈ L.erase j := (List.mem_erase_of_ne hxj).2 (in_factorList hx hxn)
  have hY : y ∈ (L.erase j).erase x :=
    (List.mem_erase_of_ne (Ne.symm hxy)).2 ((List.mem_erase_of_ne hyj).2 (in_factorList hy hyn))
  rw [fact_list, show (List.range' 1 n).prod = j * (L.erase j).prod from prod_erase_factor hJ,
    Nat.mul_div_cancel_left _ hj, prod_erase_factor hX, prod_erase_factor hY, ← Nat.mul_assoc]
  exact Nat.dvd_trans (Nat.mul_dvd_mul ha hb) (Nat.dvd_mul_right _ _)

private theorem divided_factorial_vanishes {a b j : Nat} (ha : 3 ≤ a) (hb : 4 ≤ b)
    (hj : 1 ≤ j) (hjm : j < a*b) : a*b ∣ fact (a*b-1) / j := by
  have h3a : 3*a < a*b := calc
    3*a = a*3 := Nat.mul_comm _ _
    _ < a*b := Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
  have h2b : 2*b < a*b := Nat.mul_lt_mul_of_pos_right (by omega) (by omega)
  have chooseY : ∃ y, (y = b ∨ y = 2*b) ∧ y ≠ j := by
    by_cases hjb : j = b
    · exact ⟨2*b, Or.inr rfl, by omega⟩
    · exact ⟨b, Or.inl rfl, Ne.symm hjb⟩
  obtain ⟨y, hy, hyj⟩ := chooseY
  have chooseX : ∃ x, (x = a ∨ x = 2*a ∨ x = 3*a) ∧ x ≠ y ∧ x ≠ j := by
    by_cases c1 : a = y ∨ a = j
    · by_cases c2 : 2*a = y ∨ 2*a = j
      · exact ⟨3*a, Or.inr (Or.inr rfl), by omega, by omega⟩
      · exact ⟨2*a, Or.inr (Or.inl rfl), by omega, by omega⟩
    · exact ⟨a, Or.inl rfl, by omega, by omega⟩
  obtain ⟨x, hx, hxy, hxj⟩ := chooseX
  apply mul_dvd_deleted hj (by omega) (by omega) (by omega) (by omega) (by omega) hxj hyj hxy
  · rcases hx with rfl | rfl | rfl <;> first | exact Nat.dvd_refl _ | exact Nat.dvd_mul_left _ _
  · rcases hy with rfl | rfl <;> first | exact Nat.dvd_refl _ | exact Nat.dvd_mul_left _ _

/-- A definition of primality by the absence of nontrivial factorizations. -/
def primeNumber (m : Nat) : Prop :=
  2 ≤ m ∧ ∀ a b : Nat, 2 ≤ a → 2 ≤ b → m ≠ a*b

private theorem factor_of_nonprime {m : Nat} (hm : 2 ≤ m) (h : ¬primeNumber m) :
    ∃ a b : Nat, 2 ≤ a ∧ 2 ≤ b ∧ m = a*b := by
  classical
  apply Classical.byContradiction
  intro hn
  apply h
  exact ⟨hm, fun a b ha hb hab => hn ⟨a,b,ha,hb,hab⟩⟩

private theorem support_factors {m : Nat} (hm : 9 < m)
    (h : ¬primeNumber m) (ht : ¬∃ p, primeNumber p ∧ m = 2*p) :
    ∃ a b, 3 ≤ a ∧ 4 ≤ b ∧ m = a*b := by
  have evenCase {q : Nat} (hq : m = 2*q) : ∃ a b, 3 ≤ a ∧ 4 ≤ b ∧ m = a*b := by
    obtain ⟨c,d,hc,hd,hqd⟩ := factor_of_nonprime (m:=q) (by omega)
      (fun hp => ht ⟨q,hp,hq⟩)
    by_cases hc3 : 3 ≤ c
    · exact ⟨c,2*d,hc3,by omega,by simp [hq, hqd, Nat.mul_left_comm]⟩
    · have hc2 : c = 2 := by omega
      subst c
      exact ⟨d,4,by omega,by decide,by simp [hq,hqd]; omega⟩
  obtain ⟨c,d,hc,hd,hcd⟩ := factor_of_nonprime (m:=m) (by omega) h
  by_cases c2 : c = 2
  · exact evenCase (by simpa [c2] using hcd)
  by_cases d2 : d = 2
  · exact evenCase (by simpa [d2, Nat.mul_comm] using hcd)
  by_cases d4 : 4 ≤ d
  · exact ⟨c,d,by omega,d4,hcd⟩
  · have hd3 : d = 3 := by omega
    subst d
    exact ⟨3,c,by decide,by omega,by simpa [Nat.mul_comm] using hcd⟩

private theorem sum_dvd_each (f : Nat → Nat) (m s c : Nat)
    (h : ∀ j, s ≤ j → j < s+c → m ∣ f j) : m ∣ sumFrom f s c := by
  induction c generalizing s with
  | zero => simp [sumFrom]
  | succ c ih =>
    apply Nat.dvd_add (h s (by omega) (by omega))
    apply ih; intro j hj hj'; apply h <;> omega

/-- For n ≥ 9, the harmonic-factorial sum vanishes unless n+1 is a prime or twice a prime. -/
theorem support {n : Nat} (hn : 9 ≤ n) (hvalue : raw n % (n+1) ≠ 0) :
    primeNumber (n+1) ∨ ∃ p, primeNumber p ∧ n+1 = 2*p := by
  classical
  apply Classical.byContradiction; intro h
  obtain ⟨a,b,ha,hb,hab⟩ := support_factors (m := n+1) (by omega)
    (fun hp => h (Or.inl hp)) (fun hq => h (Or.inr hq))
  apply hvalue
  rw [congruence]
  apply Nat.mod_eq_zero_of_dvd
  unfold paritySum
  apply sum_dvd_each
  intro j hj hjn
  split
  · have h' := divided_factorial_vanishes (a:=a) (b:=b) (j:=j) ha hb hj (by omega)
    rwa [← hab, show n+1-1 = n by omega] at h'
  · simp

end Quet


namespace Quet

open Filter Finset
open scoped Topology

private theorem prime_of_primeNumber {p : ℕ} (hp : primeNumber p) : p.Prime := by
  refine Nat.prime_def_lt'.2 ⟨hp.1, ?_⟩
  intro a ha hap hd
  obtain ⟨b,hb⟩ := hd
  apply hp.2 a b ha _ hb
  by_contra! h
  interval_cases b <;> simp_all

/-- Number of positive indices n < N at which the harmonic-factorial residue is nonzero.
The zero index contributes nothing, so including it in the finite range is harmless. -/
def exceptionCount (N : ℕ) : ℕ :=
  ((range N).filter fun n => raw n % (n+1) ≠ 0).card

private theorem count_le (N : ℕ) : exceptionCount N ≤ 9 + 2*N.primeCounting := by
  let P := Nat.primesLE N
  have incl : ((range N).filter fun n => raw n % (n+1) ≠ 0) ⊆
      range 9 ∪ P.image (fun p => p-1) ∪ P.image (fun p => 2*p-1) := by
    intro n hn
    obtain ⟨hnN,hval⟩ := mem_filter.1 hn
    have hnN' := mem_range.1 hnN
    by_cases h9 : n < 9
    · exact mem_union_left _ (mem_union_left _ (mem_range.2 h9))
    · rcases support (by omega) hval with h | ⟨p,hp,heq⟩
      · apply mem_union_left
        apply mem_union_right
        exact mem_image.2 ⟨n+1,Nat.mem_primesLE.2 ⟨by omega, prime_of_primeNumber h⟩,by omega⟩
      · apply mem_union_right
        exact mem_image.2 ⟨p,Nat.mem_primesLE.2 ⟨by omega, prime_of_primeNumber hp⟩,by omega⟩
  have h1 := card_le_card incl
  have h2 := card_union_le (range 9 ∪ P.image (fun p => p-1)) (P.image (fun p => 2*p-1))
  have h3 := card_union_le (range 9) (P.image (fun p => p-1))
  have h4 : (P.image (fun p => p-1)).card ≤ P.card := card_image_le
  have h5 : (P.image (fun p => 2*p-1)).card ≤ P.card := card_image_le
  have h6 : P.card = N.primeCounting := Nat.primesLE_card_eq_primeCounting N
  unfold exceptionCount
  simp only [card_range] at h3
  omega

/-- Quet's harmonic-factorial support has natural density zero. -/
theorem density_zero :
    Tendsto (fun N : ℕ => (exceptionCount N : ℝ) / N) atTop (𝓝 0) := by
  have hbound := (tendsto_natCast_atTop_atTop (R := ℝ)).eventually
    (Chebyshev.eventually_primeCounting_le (ε := 1) (by norm_num))
  have hlo := Real.tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop (R := ℝ))
  have hlim : Tendsto (fun N : ℕ => 9/(N : ℝ) + (2*(Real.log 4+1))/Real.log (N : ℝ))
        atTop (𝓝 0) := by
    simpa using (tendsto_const_div_atTop_nhds_zero_nat (9 : ℝ)).add
      (hlo.const_div_atTop (2*(Real.log 4+1)))
  apply squeeze_zero' (Eventually.of_forall (fun _ => by positivity)) _ hlim
  filter_upwards [hbound, eventually_ge_atTop (2 : ℕ)] with N h hn
  have hn' : (0 : ℝ) < N := by exact_mod_cast (show 0 < N by omega)
  have hlog : 0 < Real.log (N : ℝ) := Real.log_pos (by exact_mod_cast (show 1 < N by omega))
  simp only [Nat.floor_natCast] at h
  have hcount : (exceptionCount N : ℝ) ≤ 9 + 2*(N.primeCounting : ℝ) := by exact_mod_cast count_le N
  have hc : (exceptionCount N : ℝ) ≤ 9 + 2*((Real.log 4+1)*(N : ℝ)/Real.log N) := by linarith
  calc
    _ ≤ (9 + 2*((Real.log 4+1)*(N : ℝ)/Real.log N)) / N := div_le_div_of_nonneg_right hc hn'.le
    _ = _ := by field_simp

end Quet

namespace Quet

private theorem fact_eq_factorial (n : ℕ) : fact n = n.factorial := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [fact, Nat.factorial_succ, ih]

private theorem sumFrom_eq_finset (f : ℕ → ℕ) (s c : ℕ) :
    sumFrom f s c = ∑ i ∈ Finset.range c, f (i+s) := by
  induction c generalizing s with
  | zero => simp [sumFrom]
  | succ c ih =>
    rw [sumFrom, ih, Finset.sum_range_succ']
    simp [Nat.add_left_comm, Nat.add_comm]

private theorem raw_eq_harmonicFactorialSum (n : ℕ) :
    raw n = OMA.S_oeis_a091529.harmonicFactorialSum n := by
  simp only [raw, sumFrom_eq_finset, fact_eq_factorial, OMA.S_oeis_a091529.harmonicFactorialSum]

end Quet

theorem OMA.solution : type_of% @OMA.S_oeis_a091529.main := by
  simpa only [Quet.exceptionCount, Quet.raw_eq_harmonicFactorialSum] using Quet.density_zero
