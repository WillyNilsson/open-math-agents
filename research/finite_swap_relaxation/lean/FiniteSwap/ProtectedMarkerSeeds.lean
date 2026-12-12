import FiniteSwap.ProtectedMarker

/-!
# Pivotal birth seed barrier at every marker cutoff

A surviving birth discrepancy forces another original seed in an adjacent
buffer. Iterating this actual isolation consequence adds distinct seeds
while at most doubling the selected interval. Causal truncation then gives
the logarithmic lower bound inside the exact finite input window.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

namespace FiniteSwap

structure ProtectedSeedBlock (eta : IntegerConfiguration) (S : Finset ℤ) where
  lower : ℤ
  upper : ℤ
  seeds : Finset ℤ
  subset : seeds ⊆ S
  inside : ∀ i ∈ seeds, lower ≤ i ∧ i ≤ upper
  occupied : eta lower = true
  lower_le : lower ≤ -1
  upper_nonneg : 0 ≤ upper

def ProtectedSeedBlock.span {eta : IntegerConfiguration} {S : Finset ℤ}
    (I : ProtectedSeedBlock eta S) : ℕ := (I.upper-I.lower).toNat

theorem ProtectedSeedBlock.span_cast {eta : IntegerConfiguration} {S : Finset ℤ}
    (I : ProtectedSeedBlock eta S) : (I.span : ℤ) = I.upper-I.lower := by
  apply Int.toNat_of_nonneg
  have hl := I.lower_le
  have hu := I.upper_nonneg
  omega

/-- Isolation supplies a distinct original seed, and adjoining it at most
doubles the span of the selected interval. -/
theorem protectedMarker_seed_block_grow (s : ℕ) (eta : IntegerConfiguration)
    (S : Finset ℤ) (hsupport : ∀ i : ℤ, eta i = true → i ∈ S)
    (hdiff : protectedMarker s eta ≠ protectedMarker s (Function.update eta 0 true))
    (I : ProtectedSeedBlock eta S) (hspan : I.span ≤ s) :
    ∃ J : ProtectedSeedBlock eta S,
      J.seeds.card = I.seeds.card + 1 ∧ J.span ≤ 2 * I.span := by
  classical
  have hleft := I.lower_le
  have hright := I.upper_nonneg
  have hanchor : Function.update eta 0 true I.lower = true := by
    rw [Function.update_of_ne (show I.lower ≠ 0 by omega)]
    exact I.occupied
  have hagree : ∀ i : ℤ, i < I.lower ∨ I.upper < i →
      eta i = Function.update eta 0 true i := by
    intro i hi
    rw [Function.update_of_ne (show i ≠ 0 by omega)]
  obtain ⟨j, hj, hbuffer⟩ := protectedMarker_discrepancy_buffer_seed I.span s
    eta (Function.update eta 0 true) I.lower I.upper I.span_cast.symm hspan
    I.occupied hanchor hagree hdiff
  have hjS : j ∈ S := hsupport j hj
  have hjnot : j ∉ I.seeds := by
    intro hmem
    have hin := I.inside j hmem
    rcases hbuffer with hh | hh <;> omega
  rcases hbuffer with hbefore | hafter
  · let J : ProtectedSeedBlock eta S :=
      { lower := j
        upper := I.upper
        seeds := insert j I.seeds
        subset := by
          intro x hx
          rcases Finset.mem_insert.mp hx with rfl | hx
          · exact hjS
          · exact I.subset hx
        inside := by
          intro x hx
          rcases Finset.mem_insert.mp hx with rfl | hx
          · constructor <;> omega
          · have hin := I.inside x hx
            constructor <;> omega
        occupied := hj
        lower_le := by omega
        upper_nonneg := I.upper_nonneg }
    refine ⟨J, ?_, ?_⟩
    · exact Finset.card_insert_of_notMem hjnot
    · have hJ := J.span_cast
      have hI := I.span_cast
      change (J.span : ℤ) = I.upper-j at hJ
      omega
  · let J : ProtectedSeedBlock eta S :=
      { lower := I.lower
        upper := j
        seeds := insert j I.seeds
        subset := by
          intro x hx
          rcases Finset.mem_insert.mp hx with rfl | hx
          · exact hjS
          · exact I.subset hx
        inside := by
          intro x hx
          rcases Finset.mem_insert.mp hx with rfl | hx
          · constructor <;> omega
          · have hin := I.inside x hx
            constructor <;> omega
        occupied := I.occupied
        lower_le := I.lower_le
        upper_nonneg := by omega }
    refine ⟨J, ?_, ?_⟩
    · exact Finset.card_insert_of_notMem hjnot
    · have hJ := J.span_cast
      have hI := I.span_cast
      change (J.span : ℤ) = j-I.lower at hJ
      omega

/-- After k interval extensions, k+1 distinct original seeds have been
selected within span at most 2^k. -/
theorem protectedMarker_selected_seed_blocks (s : ℕ) (eta : IntegerConfiguration)
    (S : Finset ℤ) (hfac : eta (-1) = true)
    (hsupport : ∀ i : ℤ, eta i = true → i ∈ S)
    (hdiff : protectedMarker s eta ≠ protectedMarker s (Function.update eta 0 true))
    (k : ℕ) (hk : ∀ j : ℕ, j < k → 2^j ≤ s) :
    ∃ I : ProtectedSeedBlock eta S, I.seeds.card = k+1 ∧ I.span ≤ 2^k := by
  classical
  induction k with
  | zero =>
      let I : ProtectedSeedBlock eta S :=
        { lower := -1
          upper := 0
          seeds := {-1}
          subset := by simpa using hsupport (-1) hfac
          inside := by intro i hi; simp only [Finset.mem_singleton] at hi; subst i; norm_num
          occupied := hfac
          lower_le := le_refl _
          upper_nonneg := le_refl _ }
      refine ⟨I, ?_, ?_⟩
      · simp [I]
      · norm_num [I, ProtectedSeedBlock.span]
  | succ k ih =>
      obtain ⟨I, hcard, hspan⟩ := ih (fun j hj => hk j (by omega))
      obtain ⟨J, hJcard, hJspan⟩ := protectedMarker_seed_block_grow s eta S hsupport
        hdiff I (hspan.trans (hk k (Nat.lt_succ_self k)))
      refine ⟨J, by omega, ?_⟩
      calc
        J.span ≤ 2 * I.span := hJspan
        _ ≤ 2 * 2^k := Nat.mul_le_mul_left 2 hspan
        _ = 2^(k+1) := by rw [pow_succ]; omega

/-- The pivotal seed bound for every configuration with finite occupied
support. The comparison is made to the actual facilitated birth at zero. -/
theorem protectedMarker_finite_seed_bound (s k : ℕ) (eta : IntegerConfiguration)
    (S : Finset ℤ) (hfac : eta (-1) = true)
    (hsupport : ∀ i : ℤ, eta i = true → i ∈ S) (hpow : 2^k ≤ s)
    (hdiff : protectedMarker s eta ≠ protectedMarker s (Function.update eta 0 true)) :
    k+2 ≤ S.card := by
  obtain ⟨I, hcard, _⟩ := protectedMarker_selected_seed_blocks s eta S hfac hsupport
    hdiff (k+1) (fun j hj =>
      (Nat.pow_le_pow_right (by decide : 0 < 2) (by omega : j ≤ k)).trans hpow)
  have hle := Finset.card_le_card I.subset
  omega

def protectedMarkerWindowSeeds (s : ℕ) (eta : IntegerConfiguration) : Finset ℤ :=
  (Finset.Icc (-(protectedMarkerRadius s : ℤ)) (protectedMarkerRadius s : ℤ)).filter
    (fun i => eta i = true)

def protectedSeedConfiguration (S : Finset ℤ) : IntegerConfiguration :=
  fun i => if i ∈ S then true else false

theorem protectedMarker_window_agreement (s : ℕ) (eta : IntegerConfiguration)
    (i : ℤ) (hi : -(protectedMarkerRadius s : ℤ) ≤ i ∧
      i ≤ (protectedMarkerRadius s : ℤ)) :
    protectedSeedConfiguration (protectedMarkerWindowSeeds s eta) i = eta i := by
  cases he : eta i <;>
    simp [protectedSeedConfiguration, protectedMarkerWindowSeeds, Finset.mem_Icc, hi, he]

/-- Causal truncation preserves a pivotal birth discrepancy: all potentially
changed outputs and all their inputs remain inside the finite window. -/
theorem protectedMarker_pivotal_truncation (s : ℕ) (eta : IntegerConfiguration)
    (hdiff : protectedMarker s eta ≠ protectedMarker s (Function.update eta 0 true)) :
    protectedMarker s (protectedSeedConfiguration (protectedMarkerWindowSeeds s eta)) ≠
      protectedMarker s (Function.update
        (protectedSeedConfiguration (protectedMarkerWindowSeeds s eta)) 0 true) := by
  classical
  obtain ⟨i, hi⟩ : ∃ i : ℤ,
      protectedMarker s eta i ≠ protectedMarker s (Function.update eta 0 true) i := by
    by_contra hn
    apply hdiff
    funext j
    by_contra hj
    exact hn ⟨j, hj⟩
  have hagree : ∀ j : ℤ, j < 0 ∨ (0 : ℤ) < j →
      eta j = Function.update eta 0 true j := by
    intro j hj
    rw [Function.update_of_ne (show j ≠ 0 by omega)]
  have hirange : 0 ≤ i ∧ i ≤ (protectedMarkerRadius s : ℤ) := by
    by_contra hn
    apply hi
    apply protectedMarker_difference_range s eta (Function.update eta 0 true) 0 0 i hagree
    omega
  have hfirst : protectedMarker s
      (protectedSeedConfiguration (protectedMarkerWindowSeeds s eta)) i =
      protectedMarker s eta i := by
    apply protectedMarker_causal
    intro j hj hji
    apply protectedMarker_window_agreement
    omega
  have hsecond : protectedMarker s (Function.update
      (protectedSeedConfiguration (protectedMarkerWindowSeeds s eta)) 0 true) i =
      protectedMarker s (Function.update eta 0 true) i := by
    apply protectedMarker_causal
    intro j hj hji
    by_cases hjz : j = 0
    · subst j; simp
    · rw [Function.update_of_ne hjz, Function.update_of_ne hjz]
      apply protectedMarker_window_agreement
      omega
  intro heq
  have hh := congrFun heq i
  rw [hfirst, hsecond] at hh
  exact hi hh

/-- Every pivotal facilitated birth requires at least log₂(s)+2 original
occupied sites in the exact causal window [-R_s,R_s]. -/
theorem protectedMarker_pivotal_seed_bound (s : ℕ) (hs : 1 ≤ s)
    (eta : IntegerConfiguration) (hfac : eta (-1) = true)
    (hdiff : protectedMarker s eta ≠ protectedMarker s (Function.update eta 0 true)) :
    Nat.log2 s + 2 ≤ (protectedMarkerWindowSeeds s eta).card := by
  let S := protectedMarkerWindowSeeds s eta
  let xi := protectedSeedConfiguration S
  have hr := protectedMarker_radius_ge_level s
  have hxi : xi (-1) = true := by
    dsimp [xi, S]
    rw [protectedMarker_window_agreement s eta (-1) (by omega), hfac]
  have hsupport : ∀ i : ℤ, xi i = true → i ∈ S := by
    intro i hi
    simpa [xi, protectedSeedConfiguration] using hi
  exact protectedMarker_finite_seed_bound s (Nat.log2 s) xi S hxi hsupport
    (Nat.log2_self_le (by omega : s ≠ 0))
    (protectedMarker_pivotal_truncation s eta hdiff)

/-- The newly added birth site is not counted among the source seeds. -/
theorem protectedMarker_birth_not_source_seed (s : ℕ) (eta : IntegerConfiguration)
    (hzero : eta 0 = false) : 0 ∉ protectedMarkerWindowSeeds s eta := by
  simp [protectedMarkerWindowSeeds, hzero]

end FiniteSwap
