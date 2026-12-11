# Scope of the Lean certificates

The formal files prove finite arithmetic and conditional algebraic lemmas. They do not formalize the full crystallization theorem, the geometric embedding of every allowed star, the external spherical-code theorem, compactness, finite minimizer existence, or thermodynamic-limit convergence.

FCCFinite enumerates exactly all 27 triples of integer off-diagonal entries in {-1,0,1}; selects the 23 positive-determinant Gram matrices; and checks their integer inner-product solution counts. It independently checks the D3 root set and the determinants used to propagate adjacent stars.

FCCBounds proves the exact energy absorption implication, defect budget, bad-anchor count implication and occupancy exclusion. The geometric and analytic hypotheses remain explicit arguments of these theorems. No full theorem is encoded as an unproved axiom.

The audit rejects every axiom except propext, Classical.choice and Quot.sound, and rejects missing audited names. The finite computations use kernel reduction, not native_decide.

