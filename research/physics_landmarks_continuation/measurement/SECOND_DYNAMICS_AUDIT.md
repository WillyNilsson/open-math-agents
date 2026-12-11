# Second independent review of the full measurement dynamics

**Date:** 11 December 2026. **Reviewer:** the Yang–Mills / fast-swap research
agent. **Object:** `LOCAL_SOURCES_AND_FULL_DYNAMICS.md` and
`verify_full_dynamics.py`. **Verdict:** no substantive gap found in this
independent algebraic review. The restricted results do not solve PC-308.

## Checks of the all-size arguments

I independently followed the diagonal/off-diagonal decomposition, including
the factors of two from oriented hypercube edges. For a trace-zero diagonal
matrix, the Walsh-basis quadratic form is
\(\|Q\mathcal KPp\|_2^2\geq4h_*^2\|p\|_2^2\). The dissipation identity
and the off-diagonal eigenvalue equation therefore give exactly the stated
spectral-abscissa bound. It is correctly distinguished from a prefactor-one
norm-decay estimate for a potentially nonnormal operator.

The uniqueness proof uses all of its needed hypotheses: strictly positive
record-pair dephasing removes off-diagonal peripheral eigenvectors, and
nonzero transverse fields connect the full hypercube. The trace-zero
restriction then has strictly negative spectral abscissa, proving convergence
of every density matrix to the maximally mixed ensemble in finite dimension.

For the strong-noise limit I recovered
\(J=-B^*\), \(\mathcal A=-BD_Q^{-1}J\), and the corrected fast variable
\(r=q+\kappa^{-1}D_Q^{-1}Jp\). Direct differentiation gives precisely the
displayed operators \(M\) and \(G\). The norm bounds on their extra terms,
the initial layer, and the factor \(k/(\kappa\delta)\leq1/2\) recover the
constants 3 and \(4+3Tk^2/\delta\) in the two error estimates. There is no
commutativity assumption between the dissipator and Hamiltonian hidden in
this argument.

The single-spin coherence rate is \(2C_{ii}\), so the effective classical
flip rate is \(h_i^2/C_{ii}\) in slow time, and
\(h_i^2/(\kappa C_{ii})\) in physical time. The independence from
off-diagonal covariance entries is a leading-order assertion; the note
correctly leaves room for finite-noise corrections.

## Additional exact one-qubit check with a diagonal interaction

As a check independent of the three-qubit verifier, take
\(H=vZ-hX\), covariance \(C=(c)\), with \(c>0\). In the Bloch-vector
basis the trace-zero generator is

\[
M=\begin{pmatrix}
-2\kappa c&-2v&0\\
2v&-2\kappa c&2h\\
0&-2h&0
\end{pmatrix}.
\]

Its characteristic polynomial is exactly

\[
\lambda\bigl[(\lambda+2\kappa c)^2+4v^2\bigr]
+4h^2(\lambda+2\kappa c).
\]

For fixed \(h,v,c\), its slow eigenvalue has expansion

\[
\lambda_{\rm slow}
=-\frac{2h^2}{\kappa c}
+\frac{2h^2(v^2-h^2)}{\kappa^3c^3}
+O(\kappa^{-5}).
\]

I verified the determinant and cancellation of the first two expansion
orders by exact SymPy algebra. The leading gap is twice the classical
two-state flip rate, as it must be, and the longitudinal Hamiltonian first
appears in a higher-order correction. This is a finite solvable check, not
an extrapolation establishing the general theorem.

## Source design and outcome statements

The odd-cycle lower bound, singleton attaining vector, and normalization
of \(d(C)\), \(\Gamma(C)\) and the energy disturbance agree. The
conditional optimum for unequal transverse fields is stated with the
necessary restriction. The bow-tie symmetry average uses the correct
concavity direction, and its upper witness meets the proposed construction.

For the chosen real diffusive unraveling at zero Hamiltonian, the entropy
drift has the stated factor \(2\delta\). Finite expected integrated impurity
implies finite integrated impurity almost surely; bounded martingale
convergence makes the limiting impurity zero. This proves Born weights for
that selected state-update law, while the alternative stochastic-unitary
unraveling keeps the record weights unchanged. The resulting ensemble
ambiguity is correctly retained in the scope statement.

No additional broad numerical sweep was needed: the analytic derivations
and the independent exact one-qubit check address the normalization and
singular-limit risks directly. This review is not formal proof-assistant
verification or external expert acceptance.
