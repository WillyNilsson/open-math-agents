# Scope of the Lean certificates

The formal files prove finite geometry certificates, matrix bridges, integer root exhaustion and conditional algebraic lemmas. They do not formalize the full crystallization theorem, the embedding of every real perfect star, the external spherical-code theorem, compactness, finite minimizer existence, or thermodynamic-limit convergence.

FCCFinite enumerates exactly all 27 triples of integer off-diagonal entries in {-1,0,1}; selects the 23 positive-determinant Gram matrices; and checks their integer inner-product solution counts. It checks the finite D3 root set, distances, shared neighbors, propagation determinants and first seven shell counts.

FCCGramBridge identifies the enumeration's determinant and adjugate polynomials with actual 3 by 3 matrix operations. It also proves that the finite root list exhausts all integer triples of squared norm two. The real-vector classification, positive-definite criterion, general inner-product range, and exhaustion of larger integer shell boxes still rely on the written proof.

FCCBounds proves the energy absorption implication, defect budget, bad-anchor count implication, occupancy exclusion, width comparison and constants. It also proves three algebraic consequences of the deletion energy hypotheses: the combined energy budget, a bound on the number of removed particles, and a bound on the retained defect. The geometric and analytic energy hypotheses remain explicit arguments of these theorems. In particular these lemmas do not themselves construct the separated remainder or prove the continuous compactness argument. No full theorem is encoded as an unproved axiom.

The audit covers every declared theorem in all three modules and rejects missing names or axioms outside propext, Classical.choice and Quot.sound. Finite computations use kernel reduction, not native_decide. Only a successful commit-specific workflow run establishes that the listed formal sources compile.

The first successful run, 48785941910 at commit ef6daed12ea0afdce3d80b94a8a71e171f16bd96, compiled and audited 27 theorems. The final code run, 48787457952 at commit a44c019a04e0baa3f2fc650af68061ec8a00770f, compiled and audited all 30 theorems, including the three deletion lemmas. The receipt is evidence/lean-verification.json; source hashes identify exactly which files it covers. Later documentation-only commits preserve those same formal sources. Non-fatal module/tactic style warnings remain visible in evidence/build.log.
