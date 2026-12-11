# Independent semantic review: faithful-state affinity

**11 December 2026. Verdict: PASS on the mathematical semantics of the reviewed source draft.**

I independently read all five source modules in `work/round8/faithful_states` (`FaithfulLog`, `FaithfulBlock`, `FaithfulMoment`, `FaithfulGibbs`, `FaithfulAffinity`) and the accompanying README. This review concerns those definitions, theorem statements, and proof constructions. The final consolidated source, fresh-build receipt, exhaustive declaration audit, and hosted CI evidence were still being produced; this record does not certify those later artifacts or their hashes.

The statements concern actual finite complex matrices, `Matrix.PosDef`, trace-one normalization, Mathlib's CFC logarithm and canonical positive square root. No common eigenbasis, commutativity, assumed spectral weights, or supplied moment-matching equation is present. The final theorem correctly handles an arbitrary finite index type: the empty case contradicts trace one.

The two-block reduction has the correct constants. With H = diag(−log rho,−log sigma) and the literal swap permutation U, inverse temperature one gives partition function two, Gibbs density diag(rho,sigma)/2, and half-Gibbs matrix diag(sqrt rho,sqrt sigma)/sqrt(2). Writing L=log rho−log sigma, the commutator is diag(−L,L)U, and both squared moduli are diag(L²,L²). Its symmetric Gibbs moment is exactly M=Tr((rho+sigma)L²)/2. The regularized swap overlap is exactly Tr(sqrt rho sqrt sigma), and the symmetric response of a unitary is one. These identities give the advertised sech(sqrt(M)/2) bound with no missing factor.

The moment positivity and M≤||L||² follow from actual PSD trace-response estimates applied separately to rho and sigma. The monotonicity step has the correct direction. The public norm claims use the Hilbert-space L2 operator norm. A scoped alternative matrix-norm instance is used only to elaborate a matrix exponential functoriality identity; it does not replace the norm in the final bound.

The real-part convention is explicit, and separate trace-reality lemmas justify writing the quantities as real traces in ordinary mathematics. Affinity is correctly distinguished from Uhlmann root fidelity. The theorem requires faithful states; no singular-state extension is asserted.

No mathematical or semantic defect was found. If publication adopts the consolidated `FaithfulAffinityAll.lean` source rather than the five draft modules, its README source map, build description, declaration count, and final manifest must reflect that choice.

This is an internal independent review by another ChatGPT research agent, not external refereeing or a novelty assessment.

## Fourth-moment extension review

I independently read all 17 declarations in the draft `FaithfulFourth.lean`. **Verdict: PASS on the mathematical semantics.** This supplementary review is again a source review, not certification of the later two-module fresh-build receipt, exhaustive audit, or hosted CI.

Writing A=log rho, B=log sigma and L=A−B, the ordered second difference is T=A L−L B=A²−2AB+B². Its adjoint is L A−B L. The actual double commutator of diag(−A,−B) with the swap is diag(T,T†) times the swap. This matrix is Hermitian, and both squared moduli are diag(TT†,T†T), in exactly that order. Consequently the fourth symmetric Gibbs moment is W=[Tr(rho TT†)+Tr(sigma T†T)]/2. The factors of two in the block density and symmetric response correctly reduce to this expression.

The final upper bound is A_aff≤1−(M²/W)[1−sech(sqrt(W/M)/2)], paired with the previously proved lower bound sech(sqrt(M)/2). The unitary response is one, so the feasibility inequality M²≤W is correctly normalized. The source explicitly uses totalized real division: if W=0, feasibility gives M=0 and the upper expression reduces to one; if M=0, the displayed expression likewise reduces to one. The lower bound then fixes the actual affinity at one. No division by a positive moment is silently assumed. Faithfulness and trace-one normalization are retained throughout, and the empty-index case is discharged from trace one.

The noncommuting expression is not replaced by Tr((rho+sigma)L⁴)/2. The source and comments correctly preserve the ordered products, and separate trace-reality lemmas justify the real-trace notation. No mathematical or semantic defect was found.
