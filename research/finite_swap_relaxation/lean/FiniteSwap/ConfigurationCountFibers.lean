import FiniteSwap.ConfigurationCountProjection

/-!
# Adjacent exchange invariance and actual count fibers

Equal-count Boolean configurations are related by a coordinate permutation.
Adjacent transpositions generate all such permutations. Thus every observable
fixed by the actual adjacent exchanges factors through the actual count.
Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped BigOperators

theorem configuration_true_fiber_card (N : ℕ) (eta : BinaryConfiguration N) :
    Fintype.card {i : Fin N // eta i = true} = configurationNatCount eta := by
  classical
  rw [Fintype.card_subtype]
  unfold configurationNatCount
  exact (Finset.sum_boole (fun i : Fin N => eta i = true) Finset.univ).symm

theorem configuration_bool_fiber_card_eq (N : ℕ)
    (eta xi : BinaryConfiguration N)
    (hcount : configurationNatCount eta = configurationNatCount xi) (b : Bool) :
    Fintype.card {i : Fin N // eta i = b} =
      Fintype.card {i : Fin N // xi i = b} := by
  cases b with
  | true => simpa only [configuration_true_fiber_card] using hcount
  | false =>
      have he := Fintype.card_subtype_compl (fun i : Fin N => eta i = true)
      have hx := Fintype.card_subtype_compl (fun i : Fin N => xi i = true)
      have hbool : ∀ x : Bool, (¬x = true) ↔ x = false := by decide
      simp_rw [hbool] at he hx
      rw [he, hx, configuration_true_fiber_card, configuration_true_fiber_card, hcount]

theorem configuration_equal_count_permutation (N : ℕ)
    (eta xi : BinaryConfiguration N)
    (hcount : configurationNatCount eta = configurationNatCount xi) :
    ∃ p : Equiv.Perm (Fin N), xi ∘ p = eta := by
  classical
  let e : ∀ b : Bool, {i : Fin N // eta i = b} ≃ {i : Fin N // xi i = b} :=
    fun b => Fintype.equivOfCardEq (configuration_bool_fiber_card_eq N eta xi hcount b)
  refine ⟨Equiv.ofFiberEquiv e, ?_⟩
  funext i
  exact Equiv.ofFiberEquiv_map e i

theorem configuration_swap_eq_comp_swap (N : ℕ) (eta : BinaryConfiguration N)
    (i j : Fin N) :
    configurationSwap eta i j = eta ∘ Equiv.swap i j := by
  classical
  funext k
  by_cases hk : k = i
  · subst k
    by_cases hij : i = j
    · subst j
      simp [configurationSwap]
    · simp [configurationSwap, Function.update_of_ne hij]
  · by_cases hkj : k = j
    · subst k
      simp [configurationSwap]
    · simp [configurationSwap, Function.update_of_ne hk,
        Function.update_of_ne hkj, Equiv.swap_apply_of_ne_of_ne hk hkj]

theorem configuration_adjacent_invariant_permutation (N : ℕ)
    (f : BinaryConfiguration (N + 1) → ℝ)
    (hf : ∀ (eta : BinaryConfiguration (N + 1)) (i : Fin N),
      f (configurationSwap eta i.castSucc i.succ) = f eta)
    (p : Equiv.Perm (Fin (N + 1))) (eta : BinaryConfiguration (N + 1)) :
    f (eta ∘ p) = f eta := by
  classical
  let S : Submonoid (Equiv.Perm (Fin (N + 1))) :=
    { carrier := {p | ∀ xi : BinaryConfiguration (N + 1), f (xi ∘ p) = f xi}
      one_mem' := by intro xi; rfl
      mul_mem' := by
        intro p q hp hq xi
        change f ((xi ∘ p) ∘ q) = f xi
        exact (hq (xi ∘ p)).trans (hp xi) }
  have hgen : Set.range (fun i : Fin N => Equiv.swap i.castSucc i.succ) ⊆ S := by
    rintro _ ⟨i, rfl⟩
    intro xi
    rw [← configuration_swap_eq_comp_swap]
    exact hf xi i
  have htop : (⊤ : Submonoid (Equiv.Perm (Fin (N + 1)))) ≤ S := by
    rw [← Equiv.Perm.mclosure_swap_castSucc_succ N]
    exact Submonoid.closure_le.mpr hgen
  exact htop (show p ∈ (⊤ : Submonoid (Equiv.Perm (Fin (N + 1)))) from trivial) eta

theorem configuration_adjacent_invariant_count_lift (N : ℕ)
    (f : BinaryConfiguration (N + 1) → ℝ)
    (hf : ∀ (eta : BinaryConfiguration (N + 1)) (i : Fin N),
      f (configurationSwap eta i.castSucc i.succ) = f eta) :
    ∃ h : ℕ → ℝ, f = configurationCountLift h := by
  have hfactor : Function.FactorsThrough f
      (configurationNatCount : BinaryConfiguration (N + 1) → ℕ) := by
    intro eta xi hcount
    obtain ⟨p, hp⟩ := configuration_equal_count_permutation (N + 1) eta xi hcount
    rw [← hp]
    exact configuration_adjacent_invariant_permutation N f hf p xi
  obtain ⟨h, hh⟩ := (Function.factorsThrough_iff f).mp hfactor
  exact ⟨h, hh⟩

end FiniteSwap
