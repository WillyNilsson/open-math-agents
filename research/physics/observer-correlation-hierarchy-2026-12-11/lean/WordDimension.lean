import Mathlib
/-! An upper bound for distinguishing finite-dimensional linear word
representations. It does not assume that the alphabet is finite. -/
namespace PhysicsResearch.WordDimension
noncomputable section

variable {V A : Type*} [AddCommGroup V] [Module ℂ V]

def runWord (T : A → V →ₗ[ℂ] V) (v : V) : List A → V
  | [] => v
  | a::w => T a (runWord T v w)

def reachable (T : A → V →ₗ[ℂ] V) (v : V) (n : ℕ) : Submodule ℂ V :=
  Submodule.span ℂ {x | ∃ w : List A, w.length≤n ∧ runWord T v w=x}

theorem reachable_mono (T : A → V →ₗ[ℂ] V) (v : V) :
    Monotone (reachable T v) := by
  intro n m h
  apply Submodule.span_mono
  rintro x ⟨w,hw,rfl⟩
  exact ⟨w,hw.trans h,rfl⟩

theorem reachable_contains_start (T : A → V →ₗ[ℂ] V) (v : V) (n : ℕ) :
    v∈reachable T v n := by
  apply Submodule.subset_span
  exact ⟨[],by simp, rfl⟩

theorem step_maps_reachable (T : A → V →ₗ[ℂ] V) (v : V) (n : ℕ) (a : A)
    (x : V) (hx : x∈reachable T v n) :
    T a x ∈ reachable T v (n+1) := by
  unfold reachable at hx
  induction hx using Submodule.span_induction with
  | mem y hy =>
    obtain ⟨w,hw,rfl⟩ := hy
    apply Submodule.subset_span
    exact ⟨a::w,by simpa using Nat.succ_le_succ hw,rfl⟩
  | zero => simp
  | add y z _ _ hy hz => simpa only [map_add] using Submodule.add_mem _ hy hz
  | smul c y _ hy => simpa only [map_smul] using Submodule.smul_mem _ c hy

theorem plateau_contains_all (T : A → V →ₗ[ℂ] V) (v : V) (n : ℕ)
    (h : reachable T v (n+1)=reachable T v n) :
    ∀ w, runWord T v w ∈ reachable T v n := by
  intro w
  induction w with
  | nil => exact reachable_contains_start T v n
  | cons a w ih =>
    rw [runWord,← h]
    exact step_maps_reachable T v n a _ ih

variable [FiniteDimensional ℂ V]

/-- There is a plateau at or before the ambient dimension, because a
strict chain of submodules strictly increases finite dimension. -/
theorem exists_plateau (T : A → V →ₗ[ℂ] V) (v : V) :
    ∃ n≤Module.finrank ℂ V, reachable T v (n+1)=reachable T v n := by
  by_contra! h
  have hstep (n : ℕ) (hn : n≤Module.finrank ℂ V) :
      Module.finrank ℂ (reachable T v n) <
        Module.finrank ℂ (reachable T v (n+1)) := by
    apply Submodule.finrank_lt_finrank_of_lt
    apply lt_of_le_of_ne (reachable_mono T v (Nat.le_succ n))
    exact Ne.symm (h n hn)
  have hb (n : ℕ) (hn : n≤Module.finrank ℂ V+1) :
      n≤Module.finrank ℂ (reachable T v n) := by
    induction n with
    | zero => omega
    | succ n ih =>
      have hi := ih (by omega)
      have hs := hstep n (by omega)
      omega
  have hb' := hb (Module.finrank ℂ V+1) le_rfl
  have htop := Submodule.finrank_le (reachable T v (Module.finrank ℂ V+1))
  omega

/-- Exact finite word distinguishability upper bound. Any linear
functional annihilating all words up through dimension d annihilates all
words, no matter how long. -/
theorem finite_word_equivalence (T : A → V →ₗ[ℂ] V) (v : V)
    (f : V →ₗ[ℂ] ℂ)
    (h : ∀ w : List A, w.length≤Module.finrank ℂ V → f (runWord T v w)=0) :
    ∀ w : List A, f (runWord T v w)=0 := by
  obtain ⟨n,hn,hp⟩ := exists_plateau T v
  have hzero : reachable T v n≤LinearMap.ker f := by
    apply Submodule.span_le.mpr
    rintro x ⟨w,hw,rfl⟩
    exact LinearMap.mem_ker.mpr (h w (hw.trans hn))
  intro w
  exact LinearMap.mem_ker.mp (hzero (plateau_contains_all T v n hp w))

end
end PhysicsResearch.WordDimension
