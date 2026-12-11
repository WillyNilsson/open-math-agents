## Continuation status

This report records an earlier audit snapshot. The final manuscript adds the deletion-and-remainder extension proved in DELETION_EXTENSION.md, which removes the earlier separation restriction for o(N)-excess configurations. Formal-verification outcomes are recorded separately by commit; any earlier pending-build statement below is historical.

# FCC Lean scope review

No incorrect finite count, sign, or mathematical implication was found in the two modules. The conditional energy and defect inequalities have the correct factors of two. The widened spherical-code expression is algebraically correct and the cell/covering constants remain valid for a = 0.99.

Two scope clarifications should be explicit:

1. `gramDet` and `adjQuadratic` are defined integer polynomials. The module checks those polynomials on finite lists; it does not prove that they equal the determinant and adjugate quadratic form of a formal 3 by 3 matrix. That identification is in the written proof. Likewise, positivity of the determinant implies positive definiteness here because the first two leading principal minors are 2 and 4-p^2 >= 3, but this Sylvester-criterion bridge is not in this Lean file.
2. `roots` and `shell` are finite-box enumerations. The module does not prove their equivalence to every integer D3 root or to the unrestricted lattice shells. The elementary bounding arguments, |coordinate| <= 1 for norm-squared 2 and |coordinate| < 4 for norm-squared <= 14, remain informal. The present `LEAN_SCOPE.md` should describe these as finite-list certificates and explicitly list these bridges among the unformalized parts.

Potential compilation issue, not a mathematical defect: `tail_absorption` asks `nlinarith` to use e = -6-T/2 inside the product N*e. If CI cannot derive that substitution, rewrite with `he` and `hE` first, then use `nlinarith`. No further numerical tests are needed for this review.

The fixed-radius local-defect-gap argument was checked again. The cutoff vanishes at radius R+1, so weighted bounded-Lipschitz distance is continuous under local weak convergence with the uniform local mass bound. Infimum over rotations does not introduce a discontinuity: its variation is at most the bounded-Lipschitz distance between the two weighted configuration measures. Every comparison is rooted at an actual particle, and Q Lambda includes that root. The chosen S = 4(R+2)+4 gives Lemma 4 exactly the needed radius R+1. Neither a shell boundary nor an orientation change creates a gap in that proof.
