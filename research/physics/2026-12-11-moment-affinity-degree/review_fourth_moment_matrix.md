# Independent mathematical review: fourth-moment matrix bound

Reviewer: the `formal_distance` collaborator, independently of the source author.

Reviewed draft: `work/round8/fourth_complete/FourthMomentMatrix.lean`.
Draft SHA-256: `41a0dfc60f04cad0c9db9d02af2ab4e6ba242b5f6ee94fda33d11d2828f58a9b`.

## Result

Semantic review passes. This review concerns mathematical statements, assumptions, normalizations, and the proof architecture. The package's own compilation and exhaustive dependency audit remain the authority for kernel verification; a draft review is not a substitute for their receipts.

## Checks

The scalar proof uses nonnegative original weights and the nonnegative variable y=gap². Size-biased weights are proportional to w*y. Their mean y is W/V, so convexity of the fourth-moment kernel yields the coefficient V²/W and the deficit factor 1-sech((|beta|/2)*sqrt(W/V)). The statement does not silently assume that the original total mass is one.

The feasibility inequality V²<=R*W is the weighted Cauchy inequality. The proof of positivity of W from V>0 is valid without an extra nonzero-weight assumption. In the V=0 branch, the totalized quotient term vanishes and the theorem reduces to the already established upper bound Q<=R. Thus the formulas include all real beta and vanishing second moment.

The matrix spectral bridge applies the actual commutator a second time. Its intensity acquires a second squared gap factor, giving gap^4 with the same Gibbs weights. The trace formulation uses the actual Gibbs density and its canonical square root. No independent transition-weight matching is introduced as a hypothesis.

For the explicit attaining model, r=V²/(R*W) lies in [0,1] under R>0, V>0, and V²<=R*W. The gap Omega=sqrt(W/V) then yields R*r*Omega²=V and R*r*Omega^4=W. The strengthened witness sqrt(R)*(sqrt(1-r)*Z+sqrt(r)*X) is Hermitian; its unscaled factor is an actual involutive unitary. Its diagonal and off-diagonal intensities produce the required zero-gap and absolute-gap-Omega mixture. The computed overlap is exactly the claimed upper boundary, including the feasibility equality r=1. The proof's use of cosh evenness handles negative beta correctly.

## Scope

The attaining-model theorem assumes positive R and V and the feasibility constraint. It does not claim an equality classification for all matrices. The universal upper bound itself includes V=0. No mathematical novelty assessment follows from this formal or semantic review.
