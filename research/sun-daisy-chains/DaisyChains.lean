import Mathlib.RingTheory.ZMod.UnitsCyclic
import Mathlib.Data.Nat.Factorization.Induction
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Data.Nat.PrimeFin

/-!
# Daisy chains for every odd modulus

D. A. Preece introduced daisy chains in 2008. Z.-W. Sun posed the general
existence conjecture on 4 October 2013 and recorded it as Remark 1.4 of
Some new problems in additive combinatorics, Nanjing Univ. J. Math.
Biquarterly 36 (2019), 134–155. The final theorem is reduced_residue_cycle.
-/

namespace Sun

def next {r : ℕ} (i : Fin r) : Fin r :=
  ⟨if i.val+1 < r then i.val+1 else 0, by split <;> omega⟩

structure Cycle (R : Type*) [CommRing R] where
  len : ℕ
  pos : 0 < len
  even : Even len
  vertices : Fin len ≃ Rˣ
  differences : Fin len ≃ Rˣ
  step : ∀ i, ↑(differences i) = (vertices i : R) - ↑(vertices (next i))

noncomputable def Cycle.map {R S : Type*} [CommRing R] [CommRing S]
    (C : Cycle R) (e : R ≃+* S) : Cycle S where
  len := C.len
  pos := C.pos
  even := C.even
  vertices := C.vertices.trans (Units.mapEquiv e.toMulEquiv).toEquiv
  differences := C.differences.trans (Units.mapEquiv e.toMulEquiv).toEquiv
  step i := by
    change e (C.differences i : R) = e (C.vertices i : R) - e (C.vertices (next i) : R)
    rw [C.step, map_sub]

noncomputable def powerEquiv {G : Type*} [CommGroup G] [Fintype G] (g : G)
    (hg : orderOf g = Fintype.card G) : Fin (orderOf g) ≃ G :=
  Equiv.ofBijective (fun i => g ^ (i:ℕ)) ((Fintype.bijective_iff_injective_and_card _).2
    ⟨fun a b h => Fin.ext (pow_injOn_Iio_orderOf a.isLt b.isLt h), by simpa using hg⟩)

theorem power_next {G : Type*} [CommGroup G] (g : G) (i : Fin (orderOf g)) :
    g ^ (next i).val = g ^ i.val * g := by
  change g ^ (if i.val+1 < orderOf g then i.val+1 else 0) = _
  split
  · exact pow_succ _ _
  · rename_i h
    have he : i.val+1 = orderOf g := by have := i.isLt; omega
    rw [←pow_succ, he, pow_orderOf_eq_one, pow_zero]

noncomputable def base {R : Type*} [CommRing R] [Fintype Rˣ] (g : Rˣ)
    (hg : orderOf g = Fintype.card Rˣ) (he : Even (orderOf g))
    (hu : IsUnit (1 - (g:R))) : Cycle R where
  len := orderOf g
  pos := orderOf_pos _
  even := he
  vertices := powerEquiv g hg
  differences := (powerEquiv g hg).trans (Equiv.mulLeft hu.unit)
  step i := by
    change ↑(hu.unit * g^i.val) = (↑(g^i.val):R) - ↑(g^(next i).val)
    rw [power_next, Units.val_mul, Units.val_mul, hu.unit_spec]
    ring

private theorem pack_val {s r : ℕ} (j : Fin s) (i : Fin r) :
    (finProdFinEquiv (j,i)).val = i.val + r * j.val := rfl

private theorem pack_next_inner {s r : ℕ} (j : Fin s) (i : Fin r) (hi : i.val+1 < r) :
    next (finProdFinEquiv (j,i)) = finProdFinEquiv (j,next i) := by
  apply Fin.ext
  have h := j.isLt
  have h' : r * (j.val+1) ≤ r * s := Nat.mul_le_mul_left r (by omega)
  rw [Nat.mul_add, Nat.mul_one] at h'
  change (if i.val+r*j.val+1 < s*r then i.val+r*j.val+1 else 0) = (if i.val+1 < r then i.val+1 else 0)+r*j.val
  rw [Nat.mul_comm s r, if_pos (by omega), if_pos hi]
  omega

private theorem pack_next_wrap {s r : ℕ} (j : Fin s) (i : Fin r) (hi : ¬ i.val+1 < r) :
    next (finProdFinEquiv (j,i)) = finProdFinEquiv (next j,next i) := by
  apply Fin.ext
  have h := i.isLt
  have hj := j.isLt
  have hi' : i.val+1=r := by omega
  change (if i.val+r*j.val+1 < s*r then i.val+r*j.val+1 else 0) =
    (if i.val+1 < r then i.val+1 else 0)+r*(if j.val+1 < s then j.val+1 else 0)
  rw [if_neg hi, zero_add, Nat.mul_comm s r]
  have form : i.val+r*j.val+1 = r*(j.val+1) := by rw [Nat.mul_add,Nat.mul_one]; omega
  rw [form]
  by_cases H : j.val+1 < s
  · rw [if_pos H, if_pos (Nat.mul_lt_mul_of_pos_left H (by omega))]
  · have K : j.val+1=s := by omega
    rw [if_neg H, K, if_neg (by omega), Nat.mul_zero]

noncomputable def paired {R S : Type*} [CommRing R] [CommRing S] {r s : ℕ}
    (e : Fin r ≃ Rˣ) (f : Fin s ≃ Sˣ) (c : Fin r → Sˣ) : Fin (s*r) ≃ (R × S)ˣ :=
  finProdFinEquiv.symm.trans <| (Equiv.prodComm _ _).trans <|
    (e.prodShear (fun i => f.trans (Equiv.mulLeft (c i)))).trans MulEquiv.prodUnits.symm.toEquiv

theorem paired_pack {R S : Type*} [CommRing R] [CommRing S] {r s : ℕ}
    (e : Fin r ≃ Rˣ) (f : Fin s ≃ Sˣ) (c : Fin r → Sˣ) (j : Fin s) (i : Fin r) :
    (↑(paired e f c (finProdFinEquiv (j,i))) : R × S) = (↑(e i), ↑(c i * f j)) := by
  simp [paired, Equiv.prodShear, Equiv.mulLeft]
  rfl

noncomputable def productLift {R S : Type*} [CommRing R] [CommRing S] [Fintype Sˣ]
    (C : Cycle R) (g : Sˣ) (hg : orderOf g = Fintype.card Sˣ)
    (h2 : IsUnit (2:S)) (hplus : IsUnit (1 + (g:S))) : Cycle (R × S) := by
  let s := orderOf g
  let P := powerEquiv g hg
  let sign (i : Fin C.len) : Sˣ := (-1)^i.val
  let wt (i : Fin C.len) : Sˣ := if i.val+1<C.len then (sign i)*h2.unit else -hplus.unit
  refine ⟨s*C.len, Nat.mul_pos (orderOf_pos _) C.pos, C.even.mul_left s,
    paired C.vertices P sign, paired C.differences P wt, ?_⟩
  intro k
  obtain ⟨⟨j,i⟩,rfl⟩ := finProdFinEquiv.surjective k
  by_cases H : i.val+1<C.len
  · rw [pack_next_inner j i H, paired_pack, paired_pack, paired_pack]
    apply Prod.ext
    · exact C.step i
    · have hn : (next i).val = i.val+1 := if_pos H
      change (((wt i * g^j.val : Sˣ) : S)) =
        ((sign i*g^j.val:Sˣ):S)-((sign (next i)*g^j.val:Sˣ):S)
      simp only [wt, if_pos H, sign, hn, pow_succ, Units.val_mul, Units.val_pow_eq_pow_val,
        Units.val_neg, Units.val_one, h2.unit_spec]
      ring
  · rw [pack_next_wrap j i H, paired_pack, paired_pack, paired_pack]
    apply Prod.ext
    · exact C.step i
    · have hn : (next i).val = 0 := if_neg H
      obtain ⟨t,ht⟩ := C.even
      have hi := i.isLt
      have hodd : Odd i.val := ⟨t-1, by omega⟩
      change (((wt i * g^j.val : Sˣ) : S)) =
        ((sign i*g^j.val:Sˣ):S)-((sign (next i)*g^(next j).val:Sˣ):S)
      simp only [wt, if_neg H, sign, hodd.neg_one_pow, hn, pow_zero, one_mul, power_next,
        Units.val_neg, Units.val_one, Units.val_mul, hplus.unit_spec]
      ring

end Sun

namespace Sun

private theorem primitive_reduction {p e : ℕ} (hp : p.Prime) (he : 0 < e) (hp2 : p ≠ 2)
    [NeZero (p^e)] : ∃ g : (ZMod (p^e))ˣ,
      orderOf g = Fintype.card (ZMod (p^e))ˣ ∧
      orderOf (ZMod.unitsMap (dvd_pow_self p he.ne') g) = p-1 := by
  let : Fact p.Prime := ⟨hp⟩
  obtain ⟨g,hg⟩ := isCyclic_iff_exists_orderOf_eq_natCard.mp
    (ZMod.isCyclic_units_of_prime_pow p hp hp2 e)
  rw [Nat.card_eq_fintype_card] at hg
  use g, hg
  let h := dvd_pow_self p he.ne'
  obtain ⟨v,hv⟩ := isCyclic_iff_exists_orderOf_eq_natCard.mp (ZMod.isCyclic_units_prime hp)
  rw [Nat.card_eq_fintype_card, ZMod.card_units] at hv
  obtain ⟨u,hu⟩ := ZMod.unitsMap_surjective h v
  obtain ⟨i,hi⟩ := (powerEquiv g hg).surjective u
  change g^i.val = u at hi
  have hmap : (ZMod.unitsMap h g)^i.val = v := by rw [← map_pow, hi, hu]
  apply Nat.le_antisymm
  · simpa only [ZMod.card_units] using orderOf_le_card_univ (x := ZMod.unitsMap h g)
  · exact Nat.le_of_dvd (orderOf_pos _) (by rw [← hv, ← hmap]; exact orderOf_pow_dvd _)

private theorem unit_of_reduction_ne_zero {p e : ℕ} (hp : p.Prime) (he : 0 < e)
    [NeZero (p^e)] (x : ZMod (p^e))
    (hx : ZMod.castHom (dvd_pow_self p he.ne') (ZMod p) x ≠ 0) : IsUnit x := by
  rw [←ZMod.natCast_zmod_val x]
  apply (ZMod.isUnit_natCast_iff_not_dvd_pow hp he).2
  intro h
  apply hx
  rw [←ZMod.natCast_zmod_val x, map_natCast, ZMod.natCast_eq_zero_iff]
  exact h

theorem prime_base (p e : ℕ) (hp : p.Prime) (he : 0<e) (hp2 : p ≠ 2) :
    Nonempty (Cycle (ZMod (p^e))) := by
  let : NeZero (p^e) := ⟨pow_ne_zero _ hp.ne_zero⟩
  obtain ⟨g,hg,hred⟩ := primitive_reduction hp he hp2
  refine ⟨base g hg ?_ (unit_of_reduction_ne_zero hp he _ ?_)⟩
  · rw [hg, ZMod.card_units_eq_totient]
    exact Nat.totient_even (lt_of_lt_of_le (by have := hp.two_le; omega : 2<p)
      (Nat.le_self_pow he.ne' _))
  · rw [map_sub, map_one, sub_ne_zero]
    intro h
    have hu : ZMod.unitsMap (dvd_pow_self p he.ne') g = 1 := Units.ext h.symm
    rw [hu, orderOf_one] at hred
    have := hp.two_le
    omega

theorem prime_lift {m p e : ℕ} (hp : p.Prime) (he : 0<e) (hp5 : 5≤p)
    (hm : m.Coprime (p^e)) (base : Nonempty (Cycle (ZMod m))) :
    Nonempty (Cycle (ZMod (m*p^e))) := by
  let : NeZero (p^e) := ⟨pow_ne_zero _ hp.ne_zero⟩
  obtain ⟨g,hg,hred⟩ := primitive_reduction hp he (by omega)
  obtain ⟨C⟩ := base
  refine ⟨(productLift C g hg ?_ (unit_of_reduction_ne_zero hp he _ ?_)).map
      (ZMod.chineseRemainder hm).symm⟩
  · change IsUnit ((2:ℕ) : ZMod (p^e))
    exact (ZMod.isUnit_natCast_iff_not_dvd_pow hp he).2
      (fun H => (show ¬p≤2 by omega) (Nat.le_of_dvd (by decide) H))
  · rw [map_add, map_one]
    intro h
    have hz : (ZMod.unitsMap (dvd_pow_self p he.ne') g : (ZMod p)ˣ) = -1 := by
      apply Units.ext
      change ZMod.castHom (dvd_pow_self p he.ne') (ZMod p) (g : ZMod (p^e)) = -1
      exact eq_neg_of_add_eq_zero_right h
    have hs : (ZMod.unitsMap (dvd_pow_self p he.ne') g)^2 = 1 := by simp [hz]
    have hd := orderOf_dvd_of_pow_eq_one hs
    rw [hred] at hd
    have := Nat.le_of_dvd (by decide : 0<2) hd
    omega

end Sun

namespace Sun

theorem assemble
    (prime_base : ∀ (p e : ℕ), p.Prime → 0 < e → p ≠ 2 →
      Nonempty (Cycle (ZMod (p ^ e))))
    (prime_lift : ∀ {m p e : ℕ}, p.Prime → 0 < e → 5 ≤ p → m.Coprime (p ^ e) →
      Nonempty (Cycle (ZMod m)) → Nonempty (Cycle (ZMod (m * p ^ e))))
    (n : ℕ) (hn : Odd n) (hgt : 1 < n) : Nonempty (Cycle (ZMod n)) := by
  let C (k : ℕ) : Prop := Nonempty (Cycle (ZMod k))
  let P (k : ℕ) : Prop :=
    (Odd k → 1 < k → Nonempty (Cycle (ZMod k))) ∧
    ((¬ 2 ∣ k) → (¬ 3 ∣ k) → ∀ m : ℕ, m.Coprime k →
      Nonempty (Cycle (ZMod m)) → Nonempty (Cycle (ZMod (m * k))))
  have hP : ∀ k, P k := by
    apply Nat.recOnPosPrimePosCoprime (motive := P)
    · intro p e hp he
      have hd : p ∣ p ^ e := dvd_pow_self p he.ne'
      constructor
      · intro ho _
        apply prime_base p e hp he
        rintro rfl
        exact ho.not_two_dvd_nat hd
      · intro h2 h3 m hm hC
        have hp2 : p ≠ 2 := by
          rintro rfl
          exact h2 hd
        have hp3 : p ≠ 3 := by
          rintro rfl
          exact h3 hd
        have hpar := hp.eq_two_or_odd
        have hmin := hp.two_le
        have h5 : 5 ≤ p := by omega
        exact prime_lift hp he h5 hm hC
    · constructor
      · intro _ h
        omega
      · intro h2
        exact (h2 (dvd_zero 2)).elim
    · constructor
      · intro _ h
        omega
      · intro _ _ m _ h
        exact (congrArg C (Nat.mul_one m)).mpr h
    · intro a b ha hb hab ia ib
      obtain ⟨iA, eA⟩ := ia
      obtain ⟨iB, eB⟩ := ib
      constructor
      · intro oddAB _
        obtain ⟨oa, ob⟩ := Nat.odd_mul.mp oddAB
        by_cases hd3 : 3 ∣ b
        · have na3 : ¬ 3 ∣ a := by
            intro hd
            have hfalse := Nat.dvd_gcd hd hd3
            rw [show Nat.gcd a b = 1 from hab] at hfalse
            omega
          exact (congrArg C (Nat.mul_comm b a)).mp (eA oa.not_two_dvd_nat na3 b hab.symm (iB ob hb))
        · exact eB ob.not_two_dvd_nat hd3 a hab (iA oa ha)
      · intro h2 h3 m hmc hC
        obtain ⟨hma, hmb⟩ := Nat.coprime_mul_iff_right.mp hmc
        have a2 : ¬ 2 ∣ a := fun h => h2 (dvd_mul_of_dvd_left h b)
        have b2 : ¬ 2 ∣ b := fun h => h2 (dvd_mul_of_dvd_right h a)
        have a3 : ¬ 3 ∣ a := fun h => h3 (dvd_mul_of_dvd_left h b)
        have b3 : ¬ 3 ∣ b := fun h => h3 (dvd_mul_of_dvd_right h a)
        exact (congrArg C (Nat.mul_assoc m a b)).mp
          (eB b2 b3 (m * a) (hmb.mul_left hab) (eA a2 a3 m hma hC))
  exact (hP n).1 hn hgt

end Sun

namespace Sun

theorem statement_of_cycle (n : ℕ) (hn : 1 < n) (H : Nonempty (Cycle (ZMod n))) :
    ∃ a d : Fin n.totient ≃ (ZMod n)ˣ,
      ∀ i, (d i : ZMod n) = ↑(a i) - ↑(a (next i)) := by
  have : NeZero n := ⟨by omega⟩
  obtain ⟨⟨r, _, _, a, d, h⟩⟩ := H
  have hr : r = n.totient := by
    have := Fintype.card_congr a
    simpa only [Fintype.card_fin, ZMod.card_units_eq_totient] using this
  subst r
  exact ⟨a, d, h⟩

end Sun

namespace Sun

/-- Sun's Remark 1.4. Both the vertices and the successive differences are
permutations of all units, with the last edge returning to index zero. -/
theorem reduced_residue_cycle (n : ℕ) (hn : Odd n) (hgt : 1 < n) :
    ∃ a d : Fin n.totient ≃ (ZMod n)ˣ,
      ∀ i, (d i : ZMod n) = ↑(a i) - ↑(a (next i)) :=
  statement_of_cycle n hgt (assemble prime_base prime_lift n hn hgt)

end Sun

#print axioms Sun.reduced_residue_cycle
