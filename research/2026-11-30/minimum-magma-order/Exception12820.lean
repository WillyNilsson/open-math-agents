import Uniform12820
import E19Potential

namespace Minimum12820
namespace Certificate19

private abbrev C := Option (Fin 3 × ZMod 6)
private def decode (i : Fin 19) : C := if i=0 then none else
  some (Fin.ofNat 3 ((i.val-1)/6), ((i.val-1)%6 : Nat))
private def encode : C → Fin 19
  | none => 0
  | some (i,t) => Fin.ofNat 19 (1+6*i.val+t.val)

private def coords : Fin 19 ≃ C where
  toFun := decode
  invFun := encode
  left_inv := by decide
  right_inv := by decide

private def shift : C → C
  | none => none
  | some (i,t) => some (i,t+1)

private theorem equivB : ∀ x, coords (E19Potential.b x) = shift (coords x) := by decide

theorem exception19 (W : Data C) (he : W.e=none)
    (hB : ∀ i t, W.B (some (i,t)) = some (i,t+1)) : False := by
  let T := W.transport coords
  have zero : T.e = 0 := by change encode W.e = 0; rw [he]; rfl
  have hb0 : W.B none = none := by rw [← he]; exact W.fixedE
  have hb1 : ∀ c : C, W.B c = shift c := by
    intro c; cases c with
    | none => exact hb0
    | some p => exact hB p.1 p.2
  have hb (x : Fin 19) : T.B x = E19Potential.b x := by
    apply coords.injective
    change coords (coords.symm (W.B (coords x))) = _
    rw [coords.apply_symm_apply,hb1,equivB]
  apply E19Potential.noModel T.op T.rightInj
  · intro x y; rw [T.cyc,hb]
  · intro x y
    constructor
    · intro h; subst y; exact (T.sq x).trans zero
    constructor
    · intro h; rw [h,←zero,T.leftE]
    constructor
    · intro h; rw [h,←zero,T.rightE,hb]
    · intro h; rw [h,←hb,←hb,T.diag]

end Certificate19
end Minimum12820
