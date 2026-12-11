# A general response continuity theorem and a quantitative interaction witness

**Completed Lean extension, 11 December 2026.** The source is
[ResponseStability.lean](ResponseStability.lean). It is independent of the
unformalized sharper rank-dependent response budget.

## General theorem

Let \(\rho\) be any positive semidefinite trace-one matrix on a finite
complex Hilbert space, and let \(B_1,\ldots,B_m\) be any finite family of
operator-norm contractions. Define

\[
S_\rho(X)=\sum_j\operatorname{Re}\operatorname{Tr}
  (\sqrt\rho[X,B_j]^\dagger\sqrt\rho[X,B_j]).
\]

For all matrices \(X,Y\), Lean proves

\[
\boxed{\left|\sqrt{S_\rho(X)}-\sqrt{S_\rho(Y)}\right|
\le 2\sqrt m\,\|X-Y\|.}
\]

The density may be singular, nonthermal or nonstationary. The source and
target matrices need not be Hermitian. The norm is the Euclidean matrix
operator norm throughout. This generality is explicit in the theorem;
Hermitian physical observables are a subclass. The coefficient is independent
of the Hilbert-space dimension at fixed target count; it grows as the square
root of the number of targets.

The proof constructs a finite Euclidean vector containing all matrix entries
of \(\rho^{1/4}[X,B_j]\rho^{1/4}\). It proves that the vector's squared norm
is exactly the displayed response. Thus positivity and the square-root
triangle inequality are derived for the literal half-density expression.
The bound on the resulting linear map follows from the prior checked trace
estimate and \(\|[X,B_j]\|\le2\|X\|\). No inverse density or
lower eigenvalue bound appears.

## Approximation and class-distance consequences

If \(S_\rho(Y)\le C\) and \(\|X-Y\|\le\epsilon\), then

\[
S_\rho(X)\le(\sqrt C+2\sqrt m\,\epsilon)^2.
\]

If a nonempty class \(\Omega\) obeys \(S_\rho(Y)\le C\) for every member,
and \(m>0\), then

\[
\inf_{Y\in\Omega}\|X-Y\|\ge
\frac{\max\{0,\sqrt{S_\rho(X)}-\sqrt C\}}{2\sqrt m}.
\]

Both the pointwise distance bound and its actual infimum over a nonempty
set are formalized. The budget of the comparison class is an explicit
hypothesis in this general result. The application below derives that
budget from the already checked Majorana theorem.

## Fully checked six-mode consequence

The accompanying [interacting witness](README.md) has
\(H=X^{\otimes5}\otimes Y\), \(\|H\|=1\), and at time \(\pi/4\)
maps its final-site density to \(X=-X^{\otimes6}\). Its response in the
actual Gibbs state of \(H\), for every positive temperature, is 24.

Every orthogonally rotated Majorana bilinear has response at most 16 in
that same state, by the earlier all-state formal theorem. Consequently,
for every such bilinear \(Y\),

\[
\boxed{\|X-Y\|\ge\frac{\sqrt{24}-4}{2\sqrt6}
=1-\sqrt{2/3}\approx0.1835.}
\]

The Lean theorem uses the first exact expression and separately proves its
strict positivity. The equality to the second expression and the decimal
are elementary explanatory simplifications, not additional compiler claims.
The quantitative theorem covers every real orthogonal Majorana rotation,
which contains every constant quadratic Hamiltonian evolution in the
earlier formal package. It does not merely compare one chosen free model.

## Verification and boundaries

The extension adds **22 named declarations**. The combined package has
**63 audited declarations**: 26 lemmas, 26 theorems, nine definitions and
two local decidability instances. All compile with zero warnings and only
`propext`, `Classical.choice`, and `Quot.sound` as axiomatic dependencies.

The [combined receipt](stability_verification.json),
[audit source](StabilityAxiomAudit.lean), and
[audit output](logs/StabilityAxiomAudit.log) identify every declaration.
The compiler and mathlib versions and prerequisite build are the same as
the core package. To rebuild both completions and audit their full union:

```bash
python3 verify_stability.py \
  --lean-binary /path/to/lean \
  --mathlib-root /path/to/mathlib \
  --prerequisite-build /path/to/compiled/public/prerequisites
```

This verifies a response continuity and distance theorem. It does not prove
a Duhamel estimate relating a perturbing Hamiltonian to operator distance,
nor a stability result uniform in system size for fixed local interaction
strength. Those would require additional dynamical estimates. The example
is a finite six-body Pauli interaction and does not establish chaos or
fixed-range many-body scrambling.

The written antecedent is section 4 of our
[rank-budget paper](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/rank_budget/PARITY_RESPONSE_THEOREM.md).
The Hilbert–Schmidt geometry and norm inequalities are standard. No
literature-priority claim is made for this formalization or its consequences.

**Attribution:** Willy Nilsson directed the research. ChatGPT performed the
mathematics, Lean implementation and internal checks. Original source code
is Apache-2.0; original explanatory text is CC BY 4.0. Dependencies retain
their existing licenses.
