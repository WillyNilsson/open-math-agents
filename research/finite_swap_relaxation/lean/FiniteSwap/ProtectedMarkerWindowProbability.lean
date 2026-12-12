import FiniteSwap.ProtectedMarkerProbability

/-!
# The canonical causal-window Bernoulli event

The map below enumerates every site in [-R,R] other than -1 and 0 exactly
once. Coordinate readout and causal agreement identify the probability
in `ProtectedMarkerProbability` with the actual protected-marker birth
event on the complete causal window. This is a finite cylinder event;
its value is invariant under every modification outside that window.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

/-- Enumerate [-R,-2], then [1,R]. The two distinguished sites -1 and 0
are reserved for separate product coordinates. -/
def protectedMarkerWindowSite (R : ℕ) (j : Fin (2 * R - 1)) : ℤ :=
  if j.val < R - 1 then (j.val : ℤ) - R else (j.val : ℤ) - R + 2

theorem protectedMarker_window_site_bounds (R : ℕ) (hR : 1 ≤ R)
    (j : Fin (2 * R - 1)) :
    -(R : ℤ) ≤ protectedMarkerWindowSite R j ∧
      protectedMarkerWindowSite R j ≤ (R : ℤ) ∧
      protectedMarkerWindowSite R j ≠ -1 ∧ protectedMarkerWindowSite R j ≠ 0 := by
  have hj := j.isLt
  unfold protectedMarkerWindowSite
  split_ifs <;> omega

theorem protectedMarker_window_site_injective (R : ℕ) (hR : 1 ≤ R) :
    Function.Injective (protectedMarkerWindowSite R) := by
  intro i j hij
  apply Fin.ext
  unfold protectedMarkerWindowSite at hij
  split_ifs at hij <;> omega

theorem protectedMarker_window_site_surjective (R : ℕ) (hR : 1 ≤ R)
    (i : ℤ) (hil : -(R : ℤ) ≤ i) (hir : i ≤ (R : ℤ))
    (hfac : i ≠ -1) (hzero : i ≠ 0) :
    ∃ j : Fin (2 * R - 1), protectedMarkerWindowSite R j = i := by
  by_cases hi : i < -1
  · have hnon : 0 ≤ i + (R : ℤ) := by omega
    have hcast := Int.toNat_of_nonneg hnon
    let j : Fin (2 * R - 1) := ⟨(i + (R : ℤ)).toNat, by omega⟩
    have hj : j.val < R - 1 := by dsimp [j]; omega
    refine ⟨j, ?_⟩
    simp only [protectedMarkerWindowSite, if_pos hj]
    dsimp [j]
    omega
  · have hnon : 0 ≤ i + (R : ℤ) - 2 := by omega
    have hcast := Int.toNat_of_nonneg hnon
    let j : Fin (2 * R - 1) := ⟨(i + (R : ℤ) - 2).toNat, by omega⟩
    have hj : ¬ j.val < R - 1 := by dsimp [j]; omega
    refine ⟨j, ?_⟩
    simp only [protectedMarkerWindowSite, if_neg hj]
    dsimp [j]
    omega

theorem protectedMarker_window_site_image (R : ℕ) (hR : 1 ≤ R) :
    Finset.univ.image (protectedMarkerWindowSite R) =
      ((Finset.Icc (-(R : ℤ)) (R : ℤ)).erase (-1)).erase 0 := by
  ext i
  simp only [Finset.mem_image, Finset.mem_univ, true_and,
    Finset.mem_erase, Finset.mem_Icc]
  constructor
  · rintro ⟨j, rfl⟩
    have h := protectedMarker_window_site_bounds R hR j
    exact ⟨h.2.2.2, h.2.2.1, h.1, h.2.1⟩
  · rintro ⟨hzero, hfac, hil, hir⟩
    exact protectedMarker_window_site_surjective R hR i hil hir hfac hzero

/-- Exact number of nonreserved causal-window sites; aliases are excluded
by the proved injectivity of the enumeration. -/
theorem protectedMarker_window_tail_card (R : ℕ) (hR : 1 ≤ R) :
    (((Finset.Icc (-(R : ℤ)) (R : ℤ)).erase (-1)).erase 0).card = 2 * R - 1 := by
  rw [← protectedMarker_window_site_image R hR,
    Finset.card_image_of_injective _ (protectedMarker_window_site_injective R hR)]
  simp

/-- Each nonreserved site reads exactly its own product bit. -/
theorem protectedMarker_sample_site_readout {N : ℕ} (sites : Fin N → ℤ)
    (hinj : Function.Injective sites) (hfac : ∀ j, sites j ≠ -1)
    (hzero : ∀ j, sites j ≠ 0) (facilitator source : Bool)
    (eta : BinaryConfiguration N) (j : Fin N) :
    protectedMarkerSample sites facilitator source eta (sites j) = eta j := by
  simp only [protectedMarkerSample, if_neg (hfac j), if_neg (hzero j)]
  cases he : eta j <;>
    simp [Finset.mem_image, hinj.eq_iff, bernoulliOccupiedCoordinates, he]

@[simp] theorem protectedMarker_product_cons {N : ℕ} (sites : Fin N → ℤ)
    (facilitator source : Bool) (eta : BinaryConfiguration N) :
    protectedMarkerProductConfiguration sites (Fin.cons facilitator (Fin.cons source eta)) =
      protectedMarkerSample sites facilitator source eta := by
  simp [protectedMarkerProductConfiguration]

theorem protectedMarker_window_product_readout (R : ℕ) (hR : 1 ≤ R)
    (eta : BinaryConfiguration ((2 * R - 1) + 1 + 1))
    (j : Fin (2 * R - 1)) :
    protectedMarkerProductConfiguration (protectedMarkerWindowSite R) eta
        (protectedMarkerWindowSite R j) = Fin.tail (Fin.tail eta) j := by
  apply protectedMarker_sample_site_readout _
    (protectedMarker_window_site_injective R hR)
  · exact fun j => (protectedMarker_window_site_bounds R hR j).2.2.1
  · exact fun j => (protectedMarker_window_site_bounds R hR j).2.2.2

theorem protectedMarker_window_product_zero_outside (R : ℕ) (hR : 1 ≤ R)
    (eta : BinaryConfiguration ((2 * R - 1) + 1 + 1)) (i : ℤ)
    (hi : i < -(R : ℤ) ∨ (R : ℤ) < i) :
    protectedMarkerProductConfiguration (protectedMarkerWindowSite R) eta i = false := by
  have hfac : i ≠ -1 := by omega
  have hzero : i ≠ 0 := by omega
  have hout : i ∉ (bernoulliOccupiedCoordinates (Fin.tail (Fin.tail eta))).image
      (protectedMarkerWindowSite R) := by
    intro hm
    obtain ⟨j, _, hj⟩ := Finset.mem_image.mp hm
    have hb := protectedMarker_window_site_bounds R hR j
    omega
  simp [protectedMarkerProductConfiguration, protectedMarkerSample, hfac, hzero, hout]

/-- Restriction of an arbitrary integer configuration to all window coordinates. -/
def protectedMarkerWindowCoordinates (R : ℕ) (xi : IntegerConfiguration) :
    BinaryConfiguration ((2 * R - 1) + 1 + 1) :=
  Fin.cons (xi (-1)) (Fin.cons (xi 0) (fun j => xi (protectedMarkerWindowSite R j)))

theorem protectedMarker_window_restriction_agreement (R : ℕ) (hR : 1 ≤ R)
    (xi : IntegerConfiguration) (i : ℤ) (hil : -(R : ℤ) ≤ i) (hir : i ≤ (R : ℤ)) :
    protectedMarkerProductConfiguration (protectedMarkerWindowSite R)
        (protectedMarkerWindowCoordinates R xi) i = xi i := by
  by_cases hfac : i = -1
  · subst i
    simp [protectedMarkerWindowCoordinates]
  by_cases hzero : i = 0
  · subst i
    simp [protectedMarkerWindowCoordinates]
  obtain ⟨j, rfl⟩ := protectedMarker_window_site_surjective R hR i hil hir hfac hzero
  rw [protectedMarker_window_product_readout R hR]
  simp [protectedMarkerWindowCoordinates]

/-- Pivotality depends only on the exact causal window [-R_s,R_s]. -/
theorem protectedMarker_pivotal_of_window_agreement (s : ℕ)
    (eta xi : IntegerConfiguration)
    (hagree : ∀ j : ℤ, -(protectedMarkerRadius s : ℤ) ≤ j →
      j ≤ (protectedMarkerRadius s : ℤ) → eta j = xi j)
    (hdiff : protectedMarker s eta ≠ protectedMarker s (Function.update eta 0 true)) :
    protectedMarker s xi ≠ protectedMarker s (Function.update xi 0 true) := by
  classical
  obtain ⟨i, hi⟩ : ∃ i : ℤ,
      protectedMarker s eta i ≠ protectedMarker s (Function.update eta 0 true) i := by
    by_contra hn
    apply hdiff
    funext j
    by_contra hj
    exact hn ⟨j, hj⟩
  have hupdate : ∀ j : ℤ, j < 0 ∨ (0 : ℤ) < j →
      eta j = Function.update eta 0 true j := by
    intro j hj
    rw [Function.update_of_ne (show j ≠ 0 by omega)]
  have hirange : 0 ≤ i ∧ i ≤ (protectedMarkerRadius s : ℤ) := by
    by_contra hn
    apply hi
    apply protectedMarker_difference_range s eta (Function.update eta 0 true) 0 0 i hupdate
    omega
  have hfirst : protectedMarker s eta i = protectedMarker s xi i := by
    apply protectedMarker_causal
    intro j hj hji
    exact hagree j (by omega) (by omega)
  have hsecond : protectedMarker s (Function.update eta 0 true) i =
      protectedMarker s (Function.update xi 0 true) i := by
    apply protectedMarker_causal
    intro j hj hji
    by_cases hjz : j = 0
    · subst j; simp
    · rw [Function.update_of_ne hjz, Function.update_of_ne hjz]
      exact hagree j (by omega) (by omega)
  intro heq
  exact hi (hfirst.trans ((congrFun heq i).trans hsecond.symm))

theorem protectedMarker_pivotal_window_iff (s : ℕ) (eta xi : IntegerConfiguration)
    (hagree : ∀ j : ℤ, -(protectedMarkerRadius s : ℤ) ≤ j →
      j ≤ (protectedMarkerRadius s : ℤ) → eta j = xi j) :
    (protectedMarker s eta ≠ protectedMarker s (Function.update eta 0 true)) ↔
      (protectedMarker s xi ≠ protectedMarker s (Function.update xi 0 true)) := by
  exact ⟨protectedMarker_pivotal_of_window_agreement s eta xi hagree,
    protectedMarker_pivotal_of_window_agreement s xi eta
      (fun j hjl hjr => (hagree j hjl hjr).symm)⟩

theorem protectedMarker_restriction_pivotal_iff (s : ℕ) (hs : 1 ≤ s)
    (xi : IntegerConfiguration) :
    (protectedMarker s xi ≠ protectedMarker s (Function.update xi 0 true)) ↔
      (protectedMarker s (protectedMarkerProductConfiguration
          (protectedMarkerWindowSite (protectedMarkerRadius s))
          (protectedMarkerWindowCoordinates (protectedMarkerRadius s) xi)) ≠
        protectedMarker s (Function.update (protectedMarkerProductConfiguration
          (protectedMarkerWindowSite (protectedMarkerRadius s))
          (protectedMarkerWindowCoordinates (protectedMarkerRadius s) xi)) 0 true)) := by
  apply protectedMarker_pivotal_window_iff
  intro j hjl hjr
  exact (protectedMarker_window_restriction_agreement (protectedMarkerRadius s)
    (hs.trans (protectedMarker_radius_ge_level s)) xi j hjl hjr).symm

/-- The exact causal-window probability of a facilitated pivotal birth. -/
def protectedMarkerWindowBirthProbability (s : ℕ) (c : ℝ) : ℝ :=
  protectedMarkerBirthProbability s
    (protectedMarkerWindowSite (protectedMarkerRadius s)) c

theorem protectedMarker_window_birth_probability_le (s : ℕ) (hs : 1 ≤ s)
    (c : ℝ) (hc : 0 ≤ c) (hc1 : c ≤ 1) :
    protectedMarkerWindowBirthProbability s c ≤
      (1 - c) * ((2 * protectedMarkerRadius s - 1).choose (Nat.log2 s + 1) : ℝ) *
        c ^ (Nat.log2 s + 2) := by
  exact protectedMarker_birth_probability_le s hs _ c hc hc1

theorem protectedMarker_window_birth_probability_le_without_vacancy (s : ℕ) (hs : 1 ≤ s)
    (c : ℝ) (hc : 0 ≤ c) (hc1 : c ≤ 1) :
    protectedMarkerWindowBirthProbability s c ≤
      ((2 * protectedMarkerRadius s - 1).choose (Nat.log2 s + 1) : ℝ) *
        c ^ (Nat.log2 s + 2) := by
  exact protectedMarker_birth_probability_le_without_vacancy s hs _ c hc hc1

end FiniteSwap
