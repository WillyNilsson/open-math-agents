import Std

/-! Kernel-checked finite arithmetic for the FCC construction.
This module deliberately does not assert the continuous crystallization theorem. -/

set_option maxRecDepth 1000000
set_option maxHeartbeats 0

namespace PC6135

abbrev Triple := Int × Int × Int

def triples (s : List Int) : List Triple :=
  s.flatMap fun p => s.flatMap fun q => s.map fun r => (p, q, r)

def gramInputs : List Triple := triples [-1, 0, 1]
def innerInputs : List Triple := triples [-2, -1, 0, 1, 2]

def gramDet (t : Triple) : Int :=
  let (p, q, r) := t
  8 - 2 * (p*p + q*q + r*r) + 2*p*q*r

def adjQuadratic (t k : Triple) : Int :=
  let (p, q, r) := t
  let (x, y, z) := k
  (4-r*r)*x*x + (4-q*q)*y*y + (4-p*p)*z*z +
  2*(q*r-2*p)*x*y + 2*(p*r-2*q)*x*z + 2*(p*q-2*r)*y*z

def rootCount (t : Triple) : Nat :=
  (innerInputs.filter fun k => adjQuadratic t k == 2 * gramDet t).length

def positiveCases : List Triple := gramInputs.filter fun t => 0 < gramDet t

theorem input_count : gramInputs.length = 27 := by decide
theorem inner_input_count : innerInputs.length = 125 := by decide
theorem positive_case_count : positiveCases.length = 23 := by decide

theorem complete_gram_count_table :
    (positiveCases.all fun t =>
      (gramDet t == 4 && rootCount t == 12) ||
      (gramDet t == 6 && rootCount t == 8) ||
      (gramDet t == 8 && rootCount t == 6)) = true := by decide

theorem determinant_multiplicities :
    (positiveCases.filter fun t => gramDet t == 4).length = 16 ∧
    (positiveCases.filter fun t => gramDet t == 6).length = 6 ∧
    (positiveCases.filter fun t => gramDet t == 8).length = 1 := by decide

def normSq (t : Triple) : Int :=
  let (x, y, z) := t
  x*x + y*y + z*z

def sub (u v : Triple) : Triple :=
  (u.1-v.1, u.2.1-v.2.1, u.2.2-v.2.2)

def neg (u : Triple) : Triple := (-u.1, -u.2.1, -u.2.2)

def detRows (u v w : Triple) : Int :=
  u.1*(v.2.1*w.2.2-v.2.2*w.2.1) -
  u.2.1*(v.1*w.2.2-v.2.2*w.1) +
  u.2.2*(v.1*w.2.1-v.2.1*w.1)

def roots : List Triple := gramInputs.filter fun t => normSq t == 2
def common (v : Triple) : List Triple := roots.filter fun w => normSq (sub w v) == 2

theorem d3_root_count : roots.length = 12 := by decide

theorem d3_distance_set :
    (roots.all fun u => roots.all fun v =>
      u == v || [2, 4, 6, 8].contains (normSq (sub u v))) = true := by decide

theorem shared_neighbors :
    (roots.all fun v => (common v).length == 4) = true := by decide

theorem all_adjacent_star_generators :
    (roots.all fun v => (common v).any fun w => (common v).any fun u =>
      (detRows (neg v) (sub w v) (sub u v)).natAbs == 2) = true := by decide

theorem propagation_basis_det :
    (detRows (-1,-1,0) (0,-1,1) (-1,0,1)).natAbs = 2 := by decide

theorem two_d3_basis_determinants :
    (detRows (1,-1,0) (0,1,-1) (-1,-1,0)).natAbs = 2 ∧
    (detRows (1,1,0) (1,0,1) (0,1,1)).natAbs = 2 := by decide

def shell (n : Int) : Nat :=
  ((triples [-4,-3,-2,-1,0,1,2,3,4]).filter fun t =>
    (t.1+t.2.1+t.2.2) % 2 == 0 && normSq t == 2*n).length

theorem first_seven_shells :
    [shell 1, shell 2, shell 3, shell 4, shell 5, shell 6, shell 7] =
      [12, 6, 24, 12, 24, 8, 48] := by decide

end PC6135
