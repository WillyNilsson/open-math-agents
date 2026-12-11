import Mathlib
import FCCFinite

/-!
Bridges between the integer polynomials in FCCFinite and genuine 3 by 3 matrices.
Also proves that the finite root list exhausts all integer triples of norm-squared 2.
No assertion about real-vector embeddings, compactness, or crystallization is made.

Mathlib APIs checked at pinned revision
56a005855ea17e0b0958f73ec801ae140b0a1679:
Matrix.det_fin_three, Matrix.adjugate_fin_three,
Matrix.mul_adjugate, Matrix.adjugate_mul.
-/

namespace PC6135

def gramMatrix (t : Triple) : Matrix (Fin 3) (Fin 3) ℤ :=
  let (p, q, r) := t
  !![2, p, q; p, 2, r; q, r, 2]

def explicitAdjugate (t : Triple) : Matrix (Fin 3) (Fin 3) ℤ :=
  let (p, q, r) := t
  !![4-r*r, q*r-2*p, p*r-2*q;
     q*r-2*p, 4-q*q, p*q-2*r;
     p*r-2*q, p*q-2*r, 4-p*p]

def tripleVector (k : Triple) : Fin 3 → ℤ :=
  let (x, y, z) := k
  ![x, y, z]

theorem gram_det_eq_gramDet (t : Triple) :
    (gramMatrix t).det = gramDet t := by
  rcases t with ⟨p, q, r⟩
  simp [gramMatrix, gramDet, Matrix.det_fin_three] <;> ring

theorem gram_adjugate_eq (t : Triple) :
    (gramMatrix t).adjugate = explicitAdjugate t := by
  rcases t with ⟨p, q, r⟩
  rw [Matrix.adjugate_fin_three]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [gramMatrix, explicitAdjugate] <;> ring

theorem adjQuadratic_eq_adjugate_form (t k : Triple) :
    adjQuadratic t k =
      dotProduct (tripleVector k)
        (Matrix.mulVec (gramMatrix t).adjugate (tripleVector k)) := by
  rw [gram_adjugate_eq]
  rcases t with ⟨p, q, r⟩
  rcases k with ⟨x, y, z⟩
  simp [adjQuadratic, tripleVector, explicitAdjugate, Matrix.mulVec,
    dotProduct, Fin.sum_univ_succ] <;> ring

theorem gram_mul_explicit_adjugate (t : Triple) :
    gramMatrix t * explicitAdjugate t =
      gramDet t • (1 : Matrix (Fin 3) (Fin 3) ℤ) := by
  rw [← gram_adjugate_eq]
  simpa only [gram_det_eq_gramDet] using Matrix.mul_adjugate (gramMatrix t)

theorem explicit_adjugate_mul_gram (t : Triple) :
    explicitAdjugate t * gramMatrix t =
      gramDet t • (1 : Matrix (Fin 3) (Fin 3) ℤ) := by
  rw [← gram_adjugate_eq]
  simpa only [gram_det_eq_gramDet] using Matrix.adjugate_mul (gramMatrix t)

theorem integer_square_two_coordinate_bound (z : ℤ) (h : z*z ≤ 2) :
    z ∈ ([-1, 0, 1] : List ℤ) := by
  have hlo : -1 ≤ z := by
    by_contra hn
    have hz : z ≤ -2 := by omega
    nlinarith [sq_nonneg (z+2)]
  have hhi : z ≤ 1 := by
    by_contra hn
    have hz : 2 ≤ z := by omega
    nlinarith [sq_nonneg (z-2)]
  simp only [List.mem_cons, List.mem_singleton]
  omega

theorem normSq_two_mem_roots (t : Triple) (h : normSq t = 2) :
    t ∈ roots := by
  rcases t with ⟨x, y, z⟩
  have hsum : x*x+y*y+z*z = 2 := h
  have hx : x*x ≤ 2 := by nlinarith [sq_nonneg y, sq_nonneg z]
  have hy : y*y ≤ 2 := by nlinarith [sq_nonneg x, sq_nonneg z]
  have hz : z*z ≤ 2 := by nlinarith [sq_nonneg x, sq_nonneg y]
  have hxmem := integer_square_two_coordinate_bound x hx
  have hymem := integer_square_two_coordinate_bound y hy
  have hzmem := integer_square_two_coordinate_bound z hz
  have hin : (x, y, z) ∈ gramInputs := by
    simp only [gramInputs, triples, List.mem_flatMap, List.mem_map]
    exact ⟨x, hxmem, y, hymem, z, hzmem, rfl⟩
  apply List.mem_filter.mpr
  exact ⟨hin, by simp [h]⟩

theorem mem_roots_iff_normSq_two (t : Triple) :
    t ∈ roots ↔ normSq t = 2 := by
  constructor
  · intro h
    have hp := (List.mem_filter.mp h).2
    simpa using hp
  · exact normSq_two_mem_roots t

end PC6135
