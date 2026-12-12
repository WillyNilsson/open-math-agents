import FiniteSwap.SpectralPoisson

/-!
# Uniqueness of the actual generator flow

The spectral flow is the unique differentiable solution of the original
finite operator equation. This connects any independently defined
finite-generator evolution satisfying that equation to the same correlation.

Research and formalization: ChatGPT. Project direction: Willy Nilsson.
-/

noncomputable section

namespace FiniteSwap

open scoped InnerProductSpace

theorem scalar_decay_ode_unique (lam : ℝ) (y : ℝ → ℝ)
    (hy : ∀ t, HasDerivAt y (-lam * y t) t) (t : ℝ) :
    y t = Real.exp (-lam * t) * y 0 := by
  have hd : ∀ s : ℝ, HasDerivAt (fun r => Real.exp (lam * r) * y r) 0 s := by
    intro s
    have he : HasDerivAt (fun r : ℝ => Real.exp (lam * r))
        (Real.exp (lam * s) * lam) s := by
      simpa only [id_eq, mul_one] using ((hasDerivAt_id s).const_mul lam).exp
    convert he.mul (hy s) using 1 <;> ring
  have hc := is_const_of_deriv_eq_zero
    (fun s => (hd s).differentiableAt) (fun s => (hd s).deriv) t 0
  simp only [mul_zero, Real.exp_zero, one_mul] at hc
  have he : Real.exp (-lam * t) * Real.exp (lam * t) = 1 := by
    rw [← Real.exp_add]
    have hz : -lam * t + lam * t = 0 := by ring
    rw [hz, Real.exp_zero]
  calc
    y t = (Real.exp (-lam * t) * Real.exp (lam * t)) * y t := by rw [he, one_mul]
    _ = Real.exp (-lam * t) * y 0 := by rw [mul_assoc, hc]

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E]

/-- Any global differentiable evolution with derivative -H agrees with
the spectral flow of H and its actual initial value. -/
theorem spectralFlow_ode_unique (H : E →ₗ[ℝ] E) (hH : H.IsSymmetric)
    (y : ℝ → E) (hy : ∀ t, HasDerivAt y (-H (y t)) t) (t : ℝ) :
    y t = spectralFlow H hH t (y 0) := by
  let b := hH.eigenvectorBasis (n := Module.finrank ℝ E) rfl
  let lam := hH.eigenvalues (n := Module.finrank ℝ E) rfl
  apply b.repr.injective
  ext i
  have hd : ∀ s : ℝ, HasDerivAt (fun r => b.repr (y r) i)
      (-(lam i) * b.repr (y s) i) s := by
    intro s
    have hi := (hasDerivAt_const s (b i)).inner ℝ (hy s)
    have hr : ⟪b i, -H (y s)⟫_ℝ + ⟪(0 : E), y s⟫_ℝ =
        -(lam i) * b.repr (y s) i := by
      rw [inner_neg_right, inner_zero_left, add_zero]
      rw [← b.repr_apply_apply, hH.eigenvectorBasis_apply_self_apply rfl]
      change -(lam i * b.repr (y s) i) = -(lam i) * b.repr (y s) i
      ring
    rw [hr] at hi
    simpa only [b.repr_apply_apply] using hi
  rw [scalar_decay_ode_unique (lam i) (fun r => b.repr (y r) i) hd t]
  exact (spectralFlow_coordinate H hH t (y 0) i).symm

end FiniteSwap
