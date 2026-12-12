# Independent audit of the empty-interval witness and dilute limit

**Date:** 11 December 2026. **Reviewer:** the separate uniform-gap research
agent. **Objects:** `FINITE_RATE_WITNESS_AND_NUMERICS.md` and the exact witness
verifier. **Verdict:** the finite-volume formulas, variational bounds,
large-system limits, explicit size threshold and fixed-size dilute limit
pass this independent algebraic review. No substantive correction was needed.

This review checks the analytic results. It does not turn the separately
reported floating eigenvalues into interval-certified spectral gaps, and
it does not establish a molecular glass theory.

## 1. Exact moments and Dirichlet energies

I independently derived the zero-run representation. The conditional
expectation recursion gives
\(\operatorname{Cov}(W_i,W_j)=q^{j-i}\operatorname{Var}(W_i)\), so the
variance formula counts the diagonal terms once and the off-diagonal terms
twice, correctly. Differentiating the product-measure expectation gives
\(\operatorname{Cov}(K,S)=-cD_N\), with the correct factor of q already
absorbed into the geometric sum.

An enabled East creation removes the first zero of a run of length z and
changes the interval count by \(-z\). The boundary contribution has a
unit facilitator; interior contributions have facilitator probability c.
This produces exactly \(cT_N+c^2\sum_{m=1}^{N-1}T_m\).

For a swap \(10\to01\), the zero run on the left grows by one and the
run on the right shrinks by one. The total change is the left adjacent run
length minus the right adjacent run length. Their independence and
truncation lengths give the displayed swap energy. Summing one orientation
of each reversible edge accounts for the complete Dirichlet contribution;
there is no missing factor two.

The Rayleigh bound and the count-correlation lower bound follow with the
normalization \(\operatorname{Var}K=Ncq\). They are valid for the actual
finite-rate generator, not only an effective or averaged count process.

## 2. Large-system limits

The geometric limits give

\[
\frac{\operatorname{Var}S}{N}\to\frac{q(1+q)}{c^3},\qquad
\frac{E_N}{N}\to q(1+q)+\frac{2\epsilon q^2}{c},\qquad
\frac{\operatorname{Cov}(K,S)}{N}\to-\frac q c.
\]

Substitution reproduces both stated thermodynamic witness coefficients:

\[
\limsup_N\gamma_N\leq c^3+\frac{2\epsilon q c^2}{1+q},
\qquad
\liminf_N\tau_K\geq
\frac1{c^2[c(1+q)+2\epsilon q]}.
\]

These are limsup and liminf statements, as the note says; existence of a
thermodynamic limit is not assumed. The finite-N witness quotient is a
separate exact bound and should remain distinct from these limiting
coefficients when displaying finite-size numerical data.

## 3. The explicit condition Nc at least four

Extending \(D_N\) to the infinite geometric sum adds only zero or
negative terms. Direct summation gives the valid lower bound
\(D_N\geq Nq/c^2-2q^2/c^3\).

The unequal-truncation bound on the swap second moment also checks. Its
increment in one truncation length is a positive geometric factor times
\(2a+1-2\mu_b\), whose sign changes at most once from negative to
positive. The supremum is consequently at an endpoint, and the four
endpoint values give the claimed bound \(2q/c^2\).

For \(Nc\geq4\), the squared numerator factor is at least 1/4,
\((1+q)(1+q/(Nc))\leq2(5/4)=5/2\), and
\(1-1/N\leq1\). Hence the exact finite-size bound becomes

\[
\tau_K\geq\frac1{c^2(10c+8\epsilon q)}
\geq\frac1{10c^2(c+\epsilon)}.
\]

No hidden large-N approximation is used in this simplification. Combining
it with the independent gap lower bound gives the stated joint-regime
constants 12 and 20 whenever \(c\leq\epsilon\leq1\) and \(Nc\geq4\).
The gap upper bound inferred from the count integral uses the correct
inequality \(\tau_K\leq1/\gamma\).

## 4. Fixed-size low-density continuity

This is the most delicate limiting argument in the witness note, and its
stated restriction \(\epsilon>0\) is essential. At c=0, swaps can bring
any remaining particle to the reservoir, where it can be removed. Thus
every nonempty state is transient and the empty state is the sole closed
class. The finite nonempty-state generator block is therefore invertible.

For fixed N, that block and the Poisson right-hand side depend continuously
on c. Setting the Poisson solution to zero at the empty state makes the
nonempty-state solution bounded and continuous at c=0. This justifies
discarding the O(c²) stationary mass of multiparticle states after dividing
the correlation quadratic form by \(Nc+O(c^2)\). It avoids an unjustified
exchange of an infinite-time integral with the singular stationary limit.

Starting from one particle, the limiting process is the killed reflected
random walk described in the note. For

\[
t_i=N+\frac{(i-1)(2N-i)}{2\epsilon},
\]

the successive differences are \(t_{i+1}-t_i=(N-i)/\epsilon\).
These give unit Poisson forcing at every interior site and at the reflected
right endpoint. At the left endpoint, the killing term yields
\(t_1+\epsilon(t_1-t_2)=N-(N-1)=1\). Averaging over the equally weighted
one-particle starting states gives exactly

\[
\lim_{c\downarrow0}\tau_K
=N+\frac{(N-1)(2N-1)}{6\epsilon}.
\]

The proof would not extend unchanged to zero swap rate, but the note does
not make that claim.

## 5. Scope and verification distinction

The exact checker constructs the same generator and compares the stated
expectations and energies against complete configuration sums. Its
64 configurational cases and 18 killed-walk cases are consistent with the
analytic conventions. No additional large numerical run was required for
this review.

The note correctly separates a fixed-size diffusion plateau from a bulk
low-density exponent; it also distinguishes a necessary large swap-rate
scale from a sufficient one. Its precise joint-regime corollary determines
the powers under its explicit hypotheses. It makes no unproved assertion
about smaller swap rates, exact prefactors, or three-dimensional glass
formation.
