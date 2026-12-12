import FiniteSwap.BernoulliCountTail
import FiniteSwap.ProtectedMarkerSeeds

/-!
# Actual facilitated birth probability of protected markers

Two product coordinates are reserved for the facilitator at -1 and the
birth source at 0. Remaining coordinates are mapped to integer sites by
`sites`; unlisted integer sites are empty. The pivotal event is evaluated
by the actual protected-marker recursion. The deterministic seed theorem
then forces a Bernoulli count tail, whose probability is proved explicitly.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators Classical

/-- Embed a finite product sample into the integer line, with the two
distinguished coordinates reserved for the facilitating and birth sites. -/
def protectedMarkerSample {N : ℕ} (sites : Fin N → ℤ)
    (facilitator source : Bool) (eta : BinaryConfiguration N) : IntegerConfiguration :=
  fun i => if i = -1 then facilitator else if i = 0 then source
    else decide (i ∈ (bernoulliOccupiedCoordinates eta).image sites)

@[simp] theorem protectedMarker_sample_facilitator {N : ℕ}
    (sites : Fin N → ℤ) (facilitator source : Bool) (eta : BinaryConfiguration N) :
    protectedMarkerSample sites facilitator source eta (-1) = facilitator := by
  simp [protectedMarkerSample]

@[simp] theorem protectedMarker_sample_source {N : ℕ}
    (sites : Fin N → ℤ) (facilitator source : Bool) (eta : BinaryConfiguration N) :
    protectedMarkerSample sites facilitator source eta 0 = source := by
  simp [protectedMarkerSample]

theorem protectedMarker_sample_support {N : ℕ} (sites : Fin N → ℤ)
    (eta : BinaryConfiguration N) :
    ∀ i : ℤ, protectedMarkerSample sites true false eta i = true →
      i ∈ insert (-1) ((bernoulliOccupiedCoordinates eta).image sites) := by
  intro i hi
  by_cases hfac : i = -1
  · simp [hfac]
  by_cases hzero : i = 0
  · simp [protectedMarkerSample, hfac, hzero] at hi
  · simp only [protectedMarkerSample, if_neg hfac, if_neg hzero,
      decide_eq_true_eq] at hi
    exact Finset.mem_insert_of_mem hi

/-- A real pivotal birth requires this many occupied product coordinates,
after excluding the already occupied facilitator and the empty birth source. -/
theorem protectedMarker_sample_pivotal_count {N : ℕ} (s : ℕ) (hs : 1 ≤ s)
    (sites : Fin N → ℤ) (eta : BinaryConfiguration N)
    (hdiff : protectedMarker s (protectedMarkerSample sites true false eta) ≠
      protectedMarker s (Function.update (protectedMarkerSample sites true false eta) 0 true)) :
    Nat.log2 s + 1 ≤ bernoulliOccupiedCount eta := by
  have hseed := protectedMarker_finite_seed_bound s (Nat.log2 s)
    (protectedMarkerSample sites true false eta)
    (insert (-1) ((bernoulliOccupiedCoordinates eta).image sites))
    (protectedMarker_sample_facilitator sites true false eta)
    (protectedMarker_sample_support sites eta)
    (Nat.log2_self_le (by omega : s ≠ 0)) hdiff
  have hcard := Finset.card_insert_le (-1)
    ((bernoulliOccupiedCoordinates eta).image sites)
  have himage := Finset.card_image_le
    (s := bernoulliOccupiedCoordinates eta) (f := sites)
  rw [bernoulli_probability_occupied_card] at himage
  omega

/-- The actual recursion changes when the occupied birth is inserted at 0. -/
def protectedMarkerPivotalIndicator (s : ℕ) (xi : IntegerConfiguration) : ℝ := by
  classical
  exact if protectedMarker s xi ≠ protectedMarker s (Function.update xi 0 true) then 1 else 0

theorem protectedMarker_pivotal_indicator_count_le {N : ℕ} (s : ℕ) (hs : 1 ≤ s)
    (sites : Fin N → ℤ) (eta : BinaryConfiguration N) :
    protectedMarkerPivotalIndicator s (protectedMarkerSample sites true false eta) ≤
      bernoulliCountTailIndicator (Nat.log2 s + 1) eta := by
  classical
  unfold protectedMarkerPivotalIndicator bernoulliCountTailIndicator
  split_ifs with hdiff hcount hcount
  · norm_num
  · exact False.elim (hcount (protectedMarker_sample_pivotal_count s hs sites eta hdiff))
  · norm_num
  · norm_num

theorem protectedMarker_conditional_pivotal_probability_le {N : ℕ}
    (s : ℕ) (hs : 1 ≤ s) (sites : Fin N → ℤ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) :
    configurationExpectation N c (fun eta =>
        protectedMarkerPivotalIndicator s (protectedMarkerSample sites true false eta)) ≤
      (N.choose (Nat.log2 s + 1) : ℝ) * c ^ (Nat.log2 s + 1) := by
  exact (bernoulli_probability_expectation_mono N c hc hc1
    (fun eta => protectedMarkerPivotalIndicator s
      (protectedMarkerSample sites true false eta))
    (bernoulliCountTailIndicator (Nat.log2 s + 1))
    (protectedMarker_pivotal_indicator_count_le s hs sites)).trans
      (bernoulli_probability_count_tail_le N (Nat.log2 s + 1) c hc hc1)

/-- Integer configuration associated to a complete finite product sample. -/
def protectedMarkerProductConfiguration {N : ℕ} (sites : Fin N → ℤ)
    (eta : BinaryConfiguration (N + 1 + 1)) : IntegerConfiguration :=
  protectedMarkerSample sites (eta 0) (eta (Fin.succ 0)) (Fin.tail (Fin.tail eta))

/-- Indicator of the actual facilitated empty-source pivotal birth event. -/
def protectedMarkerBirthIndicator {N : ℕ} (s : ℕ) (sites : Fin N → ℤ)
    (eta : BinaryConfiguration (N + 1 + 1)) : ℝ :=
  if eta 0 = true ∧ eta (Fin.succ 0) = false then
    protectedMarkerPivotalIndicator s (protectedMarkerProductConfiguration sites eta)
  else 0

theorem protectedMarker_birth_indicator_actual_event {N : ℕ}
    (s : ℕ) (sites : Fin N → ℤ) (eta : BinaryConfiguration (N + 1 + 1)) :
    protectedMarkerBirthIndicator s sites eta =
      if protectedMarkerProductConfiguration sites eta (-1) = true ∧
          protectedMarkerProductConfiguration sites eta 0 = false ∧
          protectedMarker s (protectedMarkerProductConfiguration sites eta) ≠
            protectedMarker s
              (Function.update (protectedMarkerProductConfiguration sites eta) 0 true)
        then 1 else 0 := by
  classical
  simp only [protectedMarkerProductConfiguration,
    protectedMarker_sample_facilitator, protectedMarker_sample_source]
  unfold protectedMarkerBirthIndicator protectedMarkerPivotalIndicator
  split_ifs <;> simp_all [protectedMarkerProductConfiguration]

/-- Actual product probability, not a surrogate expression for it. -/
def protectedMarkerBirthProbability {N : ℕ} (s : ℕ) (sites : Fin N → ℤ) (c : ℝ) : ℝ :=
  configurationExpectation (N + 1 + 1) c (protectedMarkerBirthIndicator s sites)

theorem protectedMarker_birth_probability_factorization {N : ℕ}
    (s : ℕ) (sites : Fin N → ℤ) (c : ℝ) :
    protectedMarkerBirthProbability s sites c =
      c * (1 - c) * configurationExpectation N c
        (fun eta => protectedMarkerPivotalIndicator s
          (protectedMarkerSample sites true false eta)) := by
  unfold protectedMarkerBirthProbability
  simp only [configurationExpectation, protectedMarkerBirthIndicator,
    protectedMarkerProductConfiguration, Fin.cons_zero, Fin.cons_succ,
    Fin.tail_cons, Bool.false_eq_true, false_and, if_false, true_and,
    Bool.true_eq_false, if_true, and_true, and_false,
    configuration_expectation_const, mul_zero, zero_add, add_zero]
  ring

/-- The birth-source factor `(1-c)` and the occupied-facilitator factor `c`
are both retained. All remaining rare factors follow from the seed theorem. -/
theorem protectedMarker_birth_probability_le {N : ℕ} (s : ℕ) (hs : 1 ≤ s)
    (sites : Fin N → ℤ) (c : ℝ) (hc : 0 ≤ c) (hc1 : c ≤ 1) :
    protectedMarkerBirthProbability s sites c ≤
      (1 - c) * (N.choose (Nat.log2 s + 1) : ℝ) * c ^ (Nat.log2 s + 2) := by
  rw [protectedMarker_birth_probability_factorization]
  calc
    _ ≤ c * (1 - c) *
        ((N.choose (Nat.log2 s + 1) : ℝ) * c ^ (Nat.log2 s + 1)) :=
      mul_le_mul_of_nonneg_left
        (protectedMarker_conditional_pivotal_probability_le s hs sites c hc hc1)
        (mul_nonneg hc (sub_nonneg.mpr hc1))
    _ = _ := by ring

theorem protectedMarker_birth_probability_le_without_vacancy {N : ℕ}
    (s : ℕ) (hs : 1 ≤ s) (sites : Fin N → ℤ) (c : ℝ)
    (hc : 0 ≤ c) (hc1 : c ≤ 1) :
    protectedMarkerBirthProbability s sites c ≤
      (N.choose (Nat.log2 s + 1) : ℝ) * c ^ (Nat.log2 s + 2) := by
  have h := protectedMarker_birth_probability_le s hs sites c hc hc1
  have hnon : 0 ≤ (N.choose (Nat.log2 s + 1) : ℝ) * c ^ (Nat.log2 s + 2) :=
    mul_nonneg (Nat.cast_nonneg _) (pow_nonneg hc _)
  have hdrop :
      (1 - c) * (N.choose (Nat.log2 s + 1) : ℝ) * c ^ (Nat.log2 s + 2) ≤
        (N.choose (Nat.log2 s + 1) : ℝ) * c ^ (Nat.log2 s + 2) := by
    nlinarith [mul_nonneg hc hnon]
  exact h.trans hdrop

end FiniteSwap
