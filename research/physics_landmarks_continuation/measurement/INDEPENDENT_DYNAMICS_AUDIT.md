# Independent audit of the source and full-dynamics theorems

**Date:** 11 December 2026. **Reviewer:** the separate vacuum-completion research agent. **Object:** LOCAL_SOURCES_AND_FULL_DYNAMICS.md and its two verification scripts. **Result:** the written finite-dimensional proofs pass this independent algebraic review. No substantive correction was identified. This is a mathematical review, not formal proof-assistant verification or a solution of PC-308.

## Spectral bound

For a nonzero eigenvalue, its eigenvector has zero trace. Decomposing a normalized eigenvector into diagonal and off-diagonal parts \(R=p+q\) therefore leaves a trace-zero diagonal \(p\). The Walsh basis gives exactly

\[
\|Q\mathcal KPp\|_2^2
=\sum_{z,i}h_i^2|p(z^i)-p(z)|^2
\ge4h_*^2\|p\|_2^2.
\]

There is no missing factor from counting the two orientations of each hypercube edge: both are present in the Hilbert–Schmidt norm and in this formula. The off-diagonal eigenvalue equation and the spectral-radius bound give

\[
2h_*\|p\|_2
\le2(\kappa g_{\max}+k)\|q\|_2.
\]

Together with \(\|p\|_2^2+\|q\|_2^2=1\) and dissipativity, this reproduces

\[
\operatorname{Re}\lambda\le
-\frac{\kappa\delta h_*^2}
{(\kappa g_{\max}+k)^2+h_*^2}.
\]

The distinction in the note between a spectral-abscissa bound and a norm-decay estimate with prefactor one is necessary and correct. The uniqueness/convergence argument also passes: on the trace-zero invariant space there is no peripheral eigenvector, because a diagonal matrix commuting with every nonzero hypercube hopping amplitude is scalar.

## Effective generator and error constants

The adjoint relation is \(J=-B^*\), with \(D_Q\) self-adjoint and strictly negative. Consequently

\[
\mathcal A=-BD_Q^{-1}J=BD_Q^{-1}B^*
\]

is self-adjoint and nonpositive. A single-flip coherence decays at rate \(2C_{ii}\) under the unscaled dissipator. The two Hamiltonian matrix elements yield population rate \(2h_i^2/(2C_{ii})=h_i^2/C_{ii}\) in slow time, as stated.

I independently differentiated

\[
r=q+\kappa^{-1}D_Q^{-1}Jp
\]

and recovered both displayed equations, including the potentially sign-sensitive terms:

\[
p'=\mathcal Ap+\kappa Br,\qquad
r'=(\kappa^2D_Q+\kappa F+D_Q^{-1}JB)r
+(-FD_Q^{-1}J+\kappa^{-1}D_Q^{-1}J\mathcal A)p.
\]

With \(e=k/(\kappa\delta)\le1/2\), the proof uses valid bounds

\[
\alpha=\kappa^2\delta-k^2/\delta\ge\kappa^2\delta/2,\qquad
\|G\|\le(k^2/\delta)(1+e),\qquad
\|r(0)\|\le(1+e)\|\rho_0\|.
\]

Contractivity of the full semigroup supplies the needed bound on \(p\). Integrating the fast-variable estimate in the population Duhamel formula gives

\[
\kappa k\alpha^{-1}(1+e)
\left(1+\frac{Tk^2}{\delta}\right)\|\rho_0\|
\le
\frac{3k}{\kappa\delta}
\left(1+\frac{Tk^2}{\delta}\right)\|\rho_0\|.
\]

This verifies the coefficient 3 in Eq. (11). The separate variation-of-constants estimate for \(q\) adds the initial fast transient and \(k/(\kappa\delta)\|\rho_0\|\), producing exactly the coefficient \(4+3Tk^2/\delta\) in Eq. (12). The hypotheses and time scaling \(t=\kappa s\) are used consistently.

### Independent one-qubit factor check

For \(H=-hX\), covariance \(C=(c)\), and \(c>0\), the three nonzero Bloch-sector eigenvalues are

\[
-2\kappa c,\qquad
-\kappa c\pm\sqrt{\kappa^2c^2-4h^2}.
\]

The slow eigenvalue is

\[
-\frac{2h^2}{\kappa c}+O(\kappa^{-3}).
\]

A symmetric two-state chain with physical flip rate \(h^2/(\kappa c)\) has gap \(2h^2/(\kappa c)\). This independently confirms the stated generator normalization. It is an exact solvable case, not an extrapolation proving the all-size theorem.

## Source optimization and outcome scope

The odd-cycle lemma and the covariance normalization are consistent: each nonzero ternary restriction contributes at least two edge squares, giving \(d(C)=2\min_i c_i\), while every plus-edge factor saturates the selected-coherence bound \(\Gamma=4\operatorname{Tr}C\). Balanced positive coverage attains the claimed worst-pair optimum. For unequal transverse fields, selected-coherence optimality is correctly restricted to designs retaining that worst-pair optimum; it is not asserted without that constraint.

The bow-tie upper certificate correctly uses concavity of the minimum of linear functions under symmetry averaging. Its crossing occurs at \(a=b=1/12\), giving \(d=1/3\), and the explicit cycle construction attains it.

For the state-update unraveling at \(H=0\), the probabilities obey \(dp_z=2p_z(l_z-\bar l)\cdot dW\). Applying Itô's formula to entropy gives exactly the stated drift, including its factor \(2\delta\). Bounded martingale convergence plus finite integrated impurity proves a pure record limit for that chosen unraveling. The note properly distinguishes this from selecting a physical outcome law or from the nonzero-Hamiltonian problem.

## Minor presentation clarification

The Hamiltonian hypothesis can explicitly say that the nonzero \(h_i\) are real. This is already implicit in the stated Hermitian Hamiltonian; it does not change any conclusion.

The numerical checks are correctly described as exact finite identities plus floating diagnostics. They do not replace the written all-size proofs, establish a relativistic theory, or supply an outcome-selection principle.
