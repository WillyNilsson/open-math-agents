import EndGauge
import QutritPotential
import Mathlib.Tactic.NoncommRing

/-! A concrete full finite configuration matrix model for the unit
qutrit carry chain. The directed matrix entries are defined by the
actual inductive local moves, not by assumed charge grades.
The theorem gives the terminal-only transformed Hamiltonian and
positive parity-refocusing identity on these same matrices. -/
namespace PhysicsResearch.ActualTerminal
noncomputable section
open Matrix
open PhysicsResearch.QutritRoute PhysicsResearch.EndGauge

abbrev Config (L : ℕ) := Fin 2 × (Fin L → Fin 3)

def configState {L : ℕ} (x : Config L) : State :=
  (x.1.val,List.ofFn (fun j => (x.2 j).val))

@[simp] theorem config_length {L : ℕ} (x : Config L) :
    (configState x).2.length=L := by simp [configState]

theorem config_card (L : ℕ) : Fintype.card (Config L)=2*3^L := by
  simp [Config,Fintype.card_fun]

def boundaryCharge {L : ℕ} (x : Config L) : ℤ := x.1.val

def envCharge {L : ℕ} (x : Config L) : ℤ :=
  (chargeDigits (configState x).2:ℤ)

def totalCharge {L : ℕ} (x : Config L) : ℤ :=
  (rawCharge (configState x):ℤ)

def envOccupation {L : ℕ} (x : Config L) : ℤ :=
  ((configState x).2.sum:ℤ)

theorem charge_sum {L : ℕ} (x : Config L) :
    envCharge x+boundaryCharge x=totalCharge x := by
  simp [envCharge,boundaryCharge,totalCharge,rawCharge,configState]
  <;> push_cast <;> ring

/-- Raw-charge-preserving physical transfers and carries. -/
def crossing (L : ℕ) : Matrix (Config L) (Config L) ℂ := by
  classical
  exact Matrix.of (fun i j => if Move (configState j) (configState i) ∧
    rawCharge (configState j)=rawCharge (configState i) then 1 else 0)

/-- Raw-charge-changing physical top discharges. -/
def terminal (L : ℕ) : Matrix (Config L) (Config L) ℂ := by
  classical
  exact Matrix.of (fun i j => if Move (configState j) (configState i) ∧
    rawCharge (configState j)≠rawCharge (configState i) then 1 else 0)

theorem crossing_nonzero {L : ℕ} (i j : Config L) (h : crossing L i j≠0) :
    Move (configState j) (configState i) ∧
      rawCharge (configState j)=rawCharge (configState i) := by
  classical
  by_contra hn
  exact h (by simp [crossing,hn])

theorem terminal_nonzero {L : ℕ} (i j : Config L) (h : terminal L i j≠0) :
    Move (configState j) (configState i) ∧
      rawCharge (configState j)≠rawCharge (configState i) := by
  classical
  by_contra hn
  exact h (by simp [terminal,hn])

theorem crossing_charge {L : ℕ} (i j : Config L) (h : crossing L i j≠0) :
    totalCharge i-totalCharge j=0 := by
  have he := (crossing_nonzero i j h).2
  simp [totalCharge,he]

theorem terminal_charge {L : ℕ} (i j : Config L) (h : terminal L i j≠0) :
    totalCharge i-totalCharge j=-(2:ℤ)^L := by
  obtain ⟨hm,hne⟩ := terminal_nonzero i j h
  have he := (raw_move_charge hm).resolve_left hne
  rw [config_length] at he
  unfold totalCharge
  rw [he]
  push_cast
  ring

theorem physical_move_parity {s t : State} (h : Move s t) :
    (rawCharge s=rawCharge t ∧
      (((t.2.sum:ℤ)-(s.2.sum:ℤ)=1) ∨ ((t.2.sum:ℤ)-(s.2.sum:ℤ)= -1))) ∨
    (rawCharge s=rawCharge t+2^s.2.length ∧
      ((t.2.sum:ℤ)-(s.2.sum:ℤ)= -2)) := by
  cases h with
  | transfer a xs ha =>
    left
    constructor
    · simp [rawCharge,chargeDigits]; omega
    · left
      simp only [Prod.snd,List.sum_cons]
      push_cast
      ring
  | bulk u h =>
    rcases digit_move_balance h with ⟨hs,hc⟩|⟨hs,hc⟩
    · left
      constructor
      · simp [rawCharge,hc]
      · right
        simp only [Prod.snd]
        rw [hs]
        push_cast
        ring
    · right
      constructor
      · simp [rawCharge,hc,Nat.add_assoc]
      · simp only [Prod.snd]
        rw [hs]
        push_cast
        ring

theorem crossing_parity_grade {L : ℕ} (i j : Config L) (h : crossing L i j≠0) :
    envOccupation i-envOccupation j=1 ∨ envOccupation i-envOccupation j= -1 := by
  obtain ⟨hm,hc⟩ := crossing_nonzero i j h
  rcases physical_move_parity hm with ⟨_,hp⟩|⟨he,_⟩
  · exact hp
  · rw [hc] at he
    have hh : 0<2^(configState j).2.length := by positivity
    omega

theorem terminal_parity_grade {L : ℕ} (i j : Config L) (h : terminal L i j≠0) :
    envOccupation i-envOccupation j= -2 := by
  obtain ⟨hm,hn⟩ := terminal_nonzero i j h
  rcases physical_move_parity hm with ⟨he,_⟩|⟨_,hp⟩
  · exact (hn he).elim
  · exact hp

section MatrixConjugation
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def transform (q : ι → ℤ) (z : ℂ) (A : Matrix ι ι ℂ) : Matrix ι ι ℂ :=
  phaseGauge q z * A * phaseGauge (fun i=>-q i) z

theorem transform_entry (q : ι → ℤ) (z : ℂ) (hz : z≠0)
    (A : Matrix ι ι ℂ) (i j : ι) :
    transform q z A i j=z^(q i-q j)*A i j := by
  unfold transform phaseGauge
  rw [Matrix.mul_diagonal,Matrix.diagonal_mul]
  calc
    _ = (z^(q i)*z^(-q j))*A i j := by ring
    _ = _ := by rw [← zpow_add₀ hz,← sub_eq_add_neg]

theorem transform_sub (q : ι → ℤ) (z : ℂ) (A B : Matrix ι ι ℂ) :
    transform q z (A-B)=transform q z A-transform q z B := by
  simp only [transform,mul_sub,sub_mul]

theorem transform_smul (q : ι → ℤ) (z c : ℂ) (A : Matrix ι ι ℂ) :
    transform q z (c • A)=c • transform q z A := by
  simp only [transform,mul_smul_comm,smul_mul_assoc]

theorem transform_diagonal (q : ι → ℤ) (z : ℂ) (hz : z≠0)
    (d : ι → ℂ) : transform q z (Matrix.diagonal d)=Matrix.diagonal d := by
  ext i j
  rw [transform_entry q z hz]
  by_cases h : i=j
  · subst j; simp
  · simp [Matrix.diagonal_apply,h]

theorem phaseGauge_mul (q r : ι → ℤ) (z : ℂ) (hz : z≠0) :
    phaseGauge q z * phaseGauge r z=phaseGauge (fun i=>q i+r i) z := by
  unfold phaseGauge
  rw [Matrix.diagonal_mul_diagonal]
  ext i j
  by_cases h : i=j
  · subst j
    simp only [Matrix.diagonal_apply_eq,Pi.mul_apply]
    rw [zpow_add₀ hz]
  · simp [Matrix.diagonal_apply,h]

theorem transform_comp (q r : ι → ℤ) (z : ℂ) (hz : z≠0) (A : Matrix ι ι ℂ) :
    transform q z (transform r z A)=transform (fun i=>q i+r i) z A := by
  unfold transform
  calc
    _ = (phaseGauge q z*phaseGauge r z)*A*
          (phaseGauge (fun i=>-r i) z*phaseGauge (fun i=>-q i) z) := by noncomm_ring
    _ = _ := by
      rw [phaseGauge_mul q r z hz,phaseGauge_mul _ _ z hz]
      have he : (fun i=>-r i + -q i)=(fun i=>-(q i+r i)) := by
        funext i; ring
      rw [he]

theorem adjoint_grade (q : ι → ℤ) (A : Matrix ι ι ℂ) (k : ℤ)
    (h : ∀ i j,A i j≠0 → q i-q j=k) :
    ∀ i j,Aᴴ i j≠0 → q i-q j= -k := by
  intro i j hn
  have ha : A j i≠0 := by
    intro he; exact hn (by simp [Matrix.conjTranspose_apply,he])
  have he := h j i ha
  omega

theorem odd_grade_negation (q : ι → ℤ) (A : Matrix ι ι ℂ)
    (h : ∀ i j,A i j≠0 → q i-q j=1 ∨ q i-q j= -1) :
    transform q (-1) A= -A := by
  ext i j
  rw [transform_entry q (-1) (by norm_num),Matrix.neg_apply]
  by_cases he : A i j=0
  · simp [he]
  · rcases h i j he with he'|he' <;> rw [he'] <;> norm_num

theorem even_grade_fix (q : ι → ℤ) (A : Matrix ι ι ℂ) (k : ℤ)
    (hk : (-1:ℂ)^k=1) (h : ∀ i j,A i j≠0 → q i-q j=k) :
    transform q (-1) A=A := by
  simpa only [transform,hk,one_smul] using graded_gauge q (-1) (by norm_num) k A h

end MatrixConjugation

def physicalH (L : ℕ) (d : Config L → ℂ) : Matrix (Config L) (Config L) ℂ :=
  Matrix.diagonal d-crossing L-(crossing L)ᴴ-terminal L-(terminal L)ᴴ

def endH (L : ℕ) (d : Config L → ℂ) (z : ℂ) : Matrix (Config L) (Config L) ℂ :=
  Matrix.diagonal d-crossing L-(crossing L)ᴴ-
    z^(-(2:ℤ)^L) • terminal L-z^((2:ℤ)^L) • (terminal L)ᴴ

def terminalH (L : ℕ) (d : Config L → ℂ) (z : ℂ) : Matrix (Config L) (Config L) ℂ :=
  Matrix.diagonal d-z^(-(2:ℤ)^L) • terminal L-z^((2:ℤ)^L) • (terminal L)ᴴ

/-- Actual full configuration matrix: the boundary phase followed by
the unobserved qutrit phase leaves precisely the terminal discharge
with a nontrivial phase. -/
theorem actual_terminal_gauge (L : ℕ) (d : Config L → ℂ)
    (z : ℂ) (hz : z≠0) :
    transform envCharge z (transform boundaryCharge z (physicalH L d))=endH L d z := by
  rw [transform_comp _ _ z hz]
  have hq : (fun i : Config L=>envCharge i+boundaryCharge i)=totalCharge := by
    funext i; exact charge_sum i
  rw [hq]
  have hc : transform totalCharge z (crossing L)=crossing L := by
    simpa [transform] using graded_gauge totalCharge z hz 0 (crossing L) crossing_charge
  have hc' : transform totalCharge z (crossing L)ᴴ=(crossing L)ᴴ := by
    simpa [transform] using graded_gauge totalCharge z hz (-0) (crossing L)ᴴ
      (adjoint_grade totalCharge (crossing L) 0 crossing_charge)
  have ht : transform totalCharge z (terminal L) =
      z^(-(2:ℤ)^L) • terminal L :=
    graded_gauge totalCharge z hz _ (terminal L) terminal_charge
  have ht' : transform totalCharge z (terminal L)ᴴ =
      z^((2:ℤ)^L) • (terminal L)ᴴ := by
    simpa only [neg_neg] using graded_gauge totalCharge z hz (-(-(2:ℤ)^L)) (terminal L)ᴴ
      (adjoint_grade totalCharge (terminal L) (-(2:ℤ)^L) terminal_charge)
  simp only [physicalH,endH,transform_sub,transform_diagonal _ _ hz,hc,hc',ht,ht']

/-- Actual full configuration parity average. All charge-preserving
crossings, including their adjoints, cancel; the terminal term remains. -/
theorem actual_parity_refocusing (L : ℕ) (d : Config L → ℂ) (z : ℂ) :
    (1/2:ℂ) • (endH L d z+transform envOccupation (-1) (endH L d z)) =
      terminalH L d z := by
  have hc : transform envOccupation (-1) (crossing L)= -(crossing L) :=
    odd_grade_negation envOccupation (crossing L) crossing_parity_grade
  have hc' : transform envOccupation (-1) (crossing L)ᴴ= -(crossing L)ᴴ := by
    apply odd_grade_negation
    intro i j hn
    have he : crossing L j i≠0 := by
      intro he; exact hn (by simp [Matrix.conjTranspose_apply,he])
    rcases crossing_parity_grade j i he with he'|he'
    · right; omega
    · left; omega
  have ht : transform envOccupation (-1) (terminal L)=terminal L :=
    even_grade_fix envOccupation (terminal L) (-2) (by norm_num) terminal_parity_grade
  have ht' : transform envOccupation (-1) (terminal L)ᴴ=(terminal L)ᴴ := by
    apply even_grade_fix envOccupation _ 2 (by norm_num)
    simpa only [neg_neg] using adjoint_grade envOccupation (terminal L) (-2) terminal_parity_grade
  simp only [endH,terminalH,transform_sub,transform_smul,transform_diagonal _ _ (by norm_num : (-1:ℂ)≠0),
    hc,hc',ht,ht']
  module

end
end PhysicsResearch.ActualTerminal
