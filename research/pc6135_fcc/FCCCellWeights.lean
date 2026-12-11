import Mathlib
import FCCGramBridge

/-!
Exact certificates for the weighted thirteen-particle FCC cell.

Coordinates are the integer D3 roots. Physical coordinates are these
coordinates divided by sqrt(2), so integer squared distance 2*k is the
physical shell of radius sqrt(k). All geometric weights are scaled by 8:
spoke weight 2, and rim-shell weights 1,2,4,8.

These are finite cell and incidence certificates. They do not prove global
coercivity, global cell decomposition for distorted configurations, or an
open-class crystallization theorem.
-/

set_option maxRecDepth 1000000
set_option maxHeartbeats 0

namespace PC6135

def addTriple (u v : Triple) : Triple :=
  (u.1+v.1,u.2.1+v.2.1,u.2.2+v.2.2)

def scaleTriple (n : ℤ) (v : Triple) : Triple :=
  (n*v.1,n*v.2.1,n*v.2.2)

def sumTriples (vs : List Triple) : Triple :=
  vs.foldr addTriple (0,0,0)

def tripleLexLT (u v : Triple) : Bool :=
  decide (u.1 < v.1) ||
  (u.1 == v.1 && decide (u.2.1 < v.2.1)) ||
  (u.1 == v.1 && u.2.1 == v.2.1 && decide (u.2.2 < v.2.2))

def cellRimPairs (k : ℤ) : List (Triple × Triple) :=
  roots.flatMap fun u =>
    (roots.filter fun v => tripleLexLT u v && normSq (sub u v) == 2*k).map
      fun v => (u,v)

def cellRimNeighbors (v : Triple) (k : ℤ) : List Triple :=
  roots.filter fun u => normSq (sub v u) == 2*k

def cellRimDifferenceSum (v : Triple) (k : ℤ) : Triple :=
  sumTriples ((cellRimNeighbors v k).map fun u => sub v u)

def cellRimWeight8 (k : ℤ) : ℤ :=
  if k = 1 then 1 else if k = 2 then 2 else if k = 3 then 4 else if k = 4 then 8 else 0

def cellForceShell8 (v : Triple) (k : ℤ) : Triple :=
  addTriple (scaleTriple (cellRimWeight8 k) (cellRimDifferenceSum v k))
    (if k = 1 then scaleTriple 2 v else (0,0,0))

def cellFourShellDisplacements : List Triple :=
  innerInputs.filter fun p =>
    (p.1+p.2.1+p.2.2) % 2 == 0 && [2,4,6,8].contains (normSq p)

def cellPairCoverage8 (p : Triple) : ℤ :=
  (if normSq p = 2 then 4 else 0) +
    ((common p).length : ℤ)*cellRimWeight8 (normSq p / 2)

theorem cell_roots_nodup : roots.Nodup := by decide

theorem cell_rim_shell_pair_counts :
    [(cellRimPairs 1).length,(cellRimPairs 2).length,
     (cellRimPairs 3).length,(cellRimPairs 4).length] = [24,12,24,6] := by decide

theorem cell_rim_vertex_shell_counts :
    (roots.all fun v =>
      (cellRimNeighbors v 1).length == 4 &&
      (cellRimNeighbors v 2).length == 2 &&
      (cellRimNeighbors v 3).length == 4 &&
      (cellRimNeighbors v 4).length == 1) = true := by decide

theorem cell_rim_difference_sum_table :
    (roots.all fun v =>
      cellRimDifferenceSum v 1 == scaleTriple 2 v &&
      cellRimDifferenceSum v 2 == scaleTriple 2 v &&
      cellRimDifferenceSum v 3 == scaleTriple 6 v &&
      cellRimDifferenceSum v 4 == scaleTriple 2 v) = true := by decide

theorem cell_weighted_force_table :
    (roots.all fun v =>
      cellForceShell8 v 1 == scaleTriple 4 v &&
      cellForceShell8 v 2 == scaleTriple 4 v &&
      cellForceShell8 v 3 == scaleTriple 24 v &&
      cellForceShell8 v 4 == scaleTriple 16 v) = true := by decide

theorem cell_each_weighted_force (v : Triple) (hv : v ∈ roots) :
    cellForceShell8 v 1 = scaleTriple 4 v ∧
    cellForceShell8 v 2 = scaleTriple 4 v ∧
    cellForceShell8 v 3 = scaleTriple 24 v ∧
    cellForceShell8 v 4 = scaleTriple 16 v := by
  have h := List.all_eq_true.mp cell_weighted_force_table v hv
  simpa only [Bool.and_eq_true,beq_iff_eq,and_assoc] using h

theorem cell_root_vector_sum_zero : sumTriples roots = (0,0,0) := by decide

theorem cell_first_four_shell_cardinalities :
    [(cellFourShellDisplacements.filter fun p => normSq p == 2).length,
     (cellFourShellDisplacements.filter fun p => normSq p == 4).length,
     (cellFourShellDisplacements.filter fun p => normSq p == 6).length,
     (cellFourShellDisplacements.filter fun p => normSq p == 8).length] =
    [12,6,24,12] := by decide

theorem cell_common_neighbor_count_table :
    (cellFourShellDisplacements.all fun p =>
      (normSq p == 2 && (common p).length == 4) ||
      (normSq p == 4 && (common p).length == 4) ||
      (normSq p == 6 && (common p).length == 2) ||
      (normSq p == 8 && (common p).length == 1)) = true := by decide

theorem cell_pair_coverage_table :
    (cellFourShellDisplacements.all fun p => cellPairCoverage8 p == 8) = true := by decide

theorem cell_pair_coverage (p : Triple) (hp : p ∈ cellFourShellDisplacements) :
    cellPairCoverage8 p = 8 := by
  have h := List.all_eq_true.mp cell_pair_coverage_table p hp
  simpa using h

theorem cell_energy_equals_bulk (V₁ V₂ V₃ V₄ : ℝ) :
    12*(1/4:ℝ)*V₁ + 24*(1/8:ℝ)*V₁ + 12*(1/4:ℝ)*V₂ +
      24*(1/2:ℝ)*V₃ + 6*V₄ =
    6*V₁ + 3*V₂ + 12*V₃ + 6*V₄ := by ring

def cellPressure (h₁ h₂ h₃ h₄ : ℝ) : ℝ :=
  6*h₁ + 6*h₂ + 36*h₃ + 24*h₄

noncomputable def cellForceProxy (v : Triple) (h₁ h₂ h₃ h₄ : ℝ) : ℝ × ℝ × ℝ :=
  ((((cellForceShell8 v 1).1 : ℝ)*h₁ + ((cellForceShell8 v 2).1 : ℝ)*h₂ +
      ((cellForceShell8 v 3).1 : ℝ)*h₃ + ((cellForceShell8 v 4).1 : ℝ)*h₄)/8,
   (((cellForceShell8 v 1).2.1 : ℝ)*h₁ + ((cellForceShell8 v 2).2.1 : ℝ)*h₂ +
      ((cellForceShell8 v 3).2.1 : ℝ)*h₃ + ((cellForceShell8 v 4).2.1 : ℝ)*h₄)/8,
   (((cellForceShell8 v 1).2.2 : ℝ)*h₁ + ((cellForceShell8 v 2).2.2 : ℝ)*h₂ +
      ((cellForceShell8 v 3).2.2 : ℝ)*h₃ + ((cellForceShell8 v 4).2.2 : ℝ)*h₄)/8)

theorem cell_force_coefficient_is_pressure (h₁ h₂ h₃ h₄ : ℝ) :
    (1/2:ℝ)*h₁ + (1/2:ℝ)*h₂ + 3*h₃ + 2*h₄ =
      cellPressure h₁ h₂ h₃ h₄ / 12 := by
  simp only [cellPressure]
  ring

theorem cell_force_proxy_is_pressure (v : Triple) (hv : v ∈ roots)
    (h₁ h₂ h₃ h₄ : ℝ) :
    cellForceProxy v h₁ h₂ h₃ h₄ =
      ((cellPressure h₁ h₂ h₃ h₄ / 12)*(v.1 : ℝ),
       (cellPressure h₁ h₂ h₃ h₄ / 12)*(v.2.1 : ℝ),
       (cellPressure h₁ h₂ h₃ h₄ / 12)*(v.2.2 : ℝ)) := by
  obtain ⟨hs₁,hs₂,hs₃,hs₄⟩ := cell_each_weighted_force v hv
  simp only [cellForceProxy,hs₁,hs₂,hs₃,hs₄,scaleTriple,cellPressure]
  apply Prod.ext
  · push_cast
    ring
  apply Prod.ext
  · push_cast
    ring
  · push_cast
    ring

theorem zero_pressure_cell_force (v : Triple) (hv : v ∈ roots)
    (h₁ h₂ h₃ h₄ : ℝ) (hp : cellPressure h₁ h₂ h₃ h₄ = 0) :
    cellForceProxy v h₁ h₂ h₃ h₄ = (0,0,0) := by
  rw [cell_force_proxy_is_pressure v hv,hp]
  norm_num

end PC6135
