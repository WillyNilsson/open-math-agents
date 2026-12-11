# Thermal envelopes, exact observable distances, and perturbed Gibbs dynamics

**11 December 2026.** This continuation completes three theorem families with
**11 new Lean proof modules and 115 distinct named declarations**, including
definitions and supporting lemmas. Every new source has passed a fresh local
build and exhaustive axiom audit with zero compiler warnings. The
[clean hosted rebuild](https://github.com/WillyNilsson/open-math-agents/actions/runs/48775119386)
of source commit `535777043559c9e93f3ce2130024245b2a3ff4c4` also passed:
all 11 build stages, all 89 frozen proof/build files, the three new declaration
audits (24/24, 43/43, and 48/48), and no source drift. The full hosted log
and machine-readable outcome are archived under `evidence/`.

The work resumes the source snapshot
[`1d8e71bf00ec`](https://github.com/WillyNilsson/open-math-agents/tree/1d8e71bf00ecafeca54b7cf68853c593a28329e6/research/physics/2026-12-11-rank-local-entropy).
That earlier round's 20 new modules and 279 named declarations also completed
their [hosted rebuild](https://github.com/WillyNilsson/open-math-agents/actions/runs/48764459537).
Its pending verification metadata has now been updated from the actual run.
The results below are further additions, rather than a recounting of those
earlier modules.

## The three completed formal results

| Result | Scope | New proof modules / declarations |
|---|---|---|
| [Thermal bandwidth envelope](thermal_envelope/README.md) | Arbitrary finite Hermitian Hamiltonian, actual Gibbs exponential, arbitrary complex probe; exact unitary equality family | 3 / 24 |
| [Perturbed Gibbs dynamics](perturbation/README.md) | Actual six-site evolution and Gibbs state of the same perturbed Hamiltonian; a nonzero certified perturbation window | 3 / 43 |
| [Exact observable distances](exact_distance/README.md) | Arbitrary-size lower-degree obstruction; actual six-site evolution; norm-controlled perturbed evolution | 5 / 48 |

The scientific reviews are separate internal reviews by collaborating
ChatGPT agents, not external refereeing. The thermal discussion also compares
the claims with existing primary literature and records two further written
theorems whose Lean formalizations remain open.

## 1. A sharp two-sided thermal bound

Let \(H=H^\dagger\) act on any finite nonzero-dimensional complex Hilbert
space. For real inverse temperature \(\beta\), define

\[
\rho=\frac{e^{-\beta H}}{\operatorname{Tr}e^{-\beta H}},\qquad
Q=\operatorname{Tr}(\sqrt\rho D^\dagger\sqrt\rho D),
\]

\[
R=\frac12\operatorname{Tr}\rho(D^\dagger D+DD^\dagger),\qquad
V=\frac12\operatorname{Tr}\rho(C^\dagger C+CC^\dagger),\quad C=[H,D].
\]

The probe \(D\) can be any complex matrix. If all energy gaps have absolute
value at most \(\Omega>0\), the completed formalization gives

\[
\boxed{
R\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)
\le Q\le
R-\frac{1-\operatorname{sech}(\beta\Omega/2)}{\Omega^2}V.
}
\tag{1}
\]

The displayed lower expression uses \(R>0\); when \(R=0\), all three
quantities vanish, and the formal matrix theorem covers that case too.
There is no locality, Gaussianity, integrability, or nondegeneracy assumption.
The lower bound was established in the previous thermal package. The new
upper bound uses the energy bandwidth to improve \(Q\le R\), and the new
package connects both bounds to the literal normalized matrix exponential
and canonical square root.

The upper bound is attained at every allowed normalized energy moment by
an actual two-level Gibbs state and unitary. Take
\(H=\operatorname{diag}(-\Omega/2,\Omega/2)\) and

\[
U_r=\begin{pmatrix}\sqrt{1-r}&i\sqrt r\\i\sqrt r&\sqrt{1-r}\end{pmatrix},
\qquad0\le r\le1.
\]

Lean proves unitarity, \(R=1\), \(V=r\Omega^2\), and
\(Q=1-r+r\operatorname{sech}(\beta\Omega/2)\). This proves the claimed
upper-envelope optimality with the actual physical matrices. The bounds
also give quantitative estimates for \(R-Q\), which for Hermitian probes
is the established Wigner–Yanase skew information.

The derivation uses the convex function \(y\mapsto\operatorname{sech}\sqrt y\).
Jensen gives the lower bound, while its chord on a bounded interval gives
the upper bound. These are established mathematical methods. The
[literature comparison](THERMAL_LITERATURE_AND_EXTENSIONS.md) identifies
closely related Falk–Bruch, Petz, and recent thermal moment-envelope work.
Literature priority for this exact inequality remains unestablished.

## 2. Exact approximation obstructions

Fix the original Jordan–Wigner Majoranas and original physical on-site
\(Z_j\) operators. Let \(A\) be any Hermitian unitary on \(N\) qubits
that anticommutes with every \(Z_j\). Let \(\mathcal P_{N,d}\) be the
complex linear span of all ordered Majorana monomials of degree at most
\(d\). Repeated coordinates, arbitrary complex coefficients, constants,
and linear terms are allowed. The new all-size theorem proves

\[
\boxed{\operatorname{dist}(A,\mathcal P_{N,d})=1\quad(d<N).}
\tag{2}
\]

The norm is the matrix operator norm. The exact minimum is attained by zero.
Thus no approximation from this entire space improves the worst-case error
below the error of using zero. The proof derives trace orthogonality using
an untouched density site for every lower-degree monomial, then converts
the Hilbert–Schmidt lower bound to operator norm.

For \(N\ge3\), the same package proves exact distance one from the full
even quadratic space \(\mathcal Q_N\), and exact distance \(\sqrt2\)
from the normalized real-orthogonal bilinear orbit \(\mathcal O_N\).
Here \(\mathcal Q_N\) contains constants and degree-two products;
\(\mathcal P_{N,2}\) also includes linear terms and has the same
distance-one result. Every original local \(Z_j\) attains the orbit
minimum \(\sqrt2\).

The theorem is connected to the existing six-site static Hamiltonian

\[
H=\frac{\sqrt5}{3}(X_0X_1+X_4X_5)
+\frac{2\sqrt2}{3}(Z_1Z_2+Z_3Z_4)+X_2X_3.
\]

At \(t_*=3\pi/4\), its actual Heisenberg evolution is
\(A_*=e^{it_*H}Z_5e^{-it_*H}=X_0Y_1Y_2Y_3Y_4Y_5\).
Consequently, its exact distances from \(\mathcal Q_6\),
\(\mathcal P_{6,d}\) for every \(d<6\), and \(\mathcal O_6\) are
\(1,1,\sqrt2\), respectively. This strengthens the earlier response-based
orbit lower bound of \(1-\sqrt5/3\).

The all-size geometry theorem is fully formalized. The prior arbitrary-even-
length static dynamics theorem remains a separately documented written
theorem. The six-site dynamical connection is formalized end to end.

## 3. Thermal separation survives an actual Hamiltonian perturbation

For an arbitrary Hermitian perturbation \(E\), set

\[
H'=H+E,\quad v=\|E\|,\quad
\rho'_\beta=\frac{e^{-\beta H'}}{\operatorname{Tr}e^{-\beta H'}},\quad
A'=e^{it_*H'}Z_5e^{-it_*H'}.
\]

Both the thermal state and evolution now use the same perturbed Hamiltonian.
For the literal collective response

\[
S_\rho(A)=\sum_{j=0}^5\operatorname{Re}\operatorname{Tr}
\bigl(\sqrt\rho[A,Z_j]^\dagger\sqrt\rho[A,Z_j]\bigr),
\]

Lean proves, for every real \(\beta\),

\[
S_{\rho'_\beta}(A')\ge
\left[\max\left\{0,
\sqrt{8\operatorname{sech}(|\beta|v)
+16\operatorname{sech}(|\beta|(2+v))}
-3\pi\sqrt6\,v\right\}\right]^2.
\tag{3}
\]

In particular,

\[
\boxed{
|\beta|\le\frac12,\quad v\le\frac1{100}
\quad\Longrightarrow\quad
S_{\rho'_\beta}(A')\ge\left(\frac{373}{100}\right)^2
=13.9129>\frac{40}{3}.
}
\tag{4}
\]

The comparison bound \(40/3\) holds for every density matrix on the
specified normalized bilinear orbit, including this exact perturbed Gibbs
state. The theorem therefore proves exclusion from that orbit throughout
the stated perturbation and temperature window. In the energy units where
the original bond norms are at most one, positive physical temperatures
\(T\ge2\) satisfy the inverse-temperature hypothesis.

The proof combines the earlier universal Gibbs overlap theorem, a new
finite-matrix formalization of the standard Duhamel norm estimate, and the
earlier response continuity theorem. The new code checks the full
matrix-exponential connection and the conservative rational constants.
Supporting deterministic matrix calculations cover 90 cases at sizes
\(N=4,6,8\); those calculations are explicitly distinguished from the proofs.

The same dynamical estimate also gives the stronger geometric statements

\[
\operatorname{dist}(A',\mathcal P_{6,d})
\ge1-\frac{3\pi}{2}v\quad(d<6),\qquad
\operatorname{dist}(A',\mathcal O_6)
\ge\sqrt2-\frac{3\pi}{2}v.
\tag{5}
\]

For \(v\le0.01\), the first bound is at least
\(1-3\pi/200\simeq0.952876\), independently of temperature.
The perturbation norm is the norm of the **total** perturbation. Fixed
per-bond disorder at arbitrarily large system sizes is a separate question.

All these comparison classes use the specified original Majorana coordinates.
A uniform spin rotation maps the unperturbed XX/ZZ chain to an XX/YY
description with transformed probes. The results prove precise observable
separation; they do not establish representation-independent nonintegrability
or chaos.

## Exploratory results with written proofs

The [thermal research note](THERMAL_LITERATURE_AND_EXTENSIONS.md) provides
complete written derivations of two further extensions. Their mathematical
status and remaining formalization obligations are recorded separately.

For arbitrary positive-definite finite density matrices \(\rho,\sigma\),
put \(L=\log\rho-\log\sigma\) and
\(M=\tfrac12\operatorname{Tr}[(\rho+\sigma)L^2]\). Then

\[
\operatorname{Tr}(\sqrt\rho\sqrt\sigma)
\ge\operatorname{sech}(\sqrt M/2)
\ge\operatorname{sech}(\|L\|/2).
\]

A block Hamiltonian and block-swap unitary reduce this directly to the
existing thermal theorem. The note also gives a second derivation using the
standard Nussbaum–Szkoła spectral construction.

A fourth energy moment can replace the global bandwidth in an upper bound
for \(Q\). With \(C_2=[H,[H,D]]\) and
\(W=\tfrac12\operatorname{Tr}\rho(C_2^\dagger C_2+C_2C_2^\dagger)\),
the written argument proves, when \(V>0\),

\[
R-Q\ge\frac{V^2}{W}
\left[1-\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{W/V}\right)\right].
\]

This is sharp for every feasible \((R,V,W)\). The proof uses a classical
Brownian exit-time Laplace transform to establish the required convexity.
The most useful next formalization target is that scalar convexity lemma;
it would replace the potentially extensive global bandwidth by moments of
the actual probe commutators. Neither written extension has a literature-
priority claim or a completed Lean proof in this package.

The [supporting diagnostics](written_diagnostics/README.md) passed 668
deterministic floating-point cases, including noncommuting faithful-state
pairs, complex probes, and prescribed equality parameters. Their recorded
scope and numerical tolerances are separate from mathematical proof.

A subsequent [elementary convexity appendix](ELEMENTARY_CONVEXITY.md)
gives two additional written proofs of the scalar lemma needed for the
fourth-moment extension. The shorter proof uses four differentiations,
elementary hyperbolic inequalities, and a polynomial factorization. It also
proves the quantitative estimate
\(h''(y)\ge(61/360)\operatorname{sech}^3\sqrt y\) for
\(h(y)=(1-\operatorname{sech}\sqrt y)/y\), \(y>0\).
This documentation-only addition provides a direct next Lean target; it is
not included in the eleven formally verified proof modules.

## Reproduction, records, and attribution

See [REPRODUCE.md](REPRODUCE.md) for the aggregate clean build. All packages
use Lean 4.35.0 and Mathlib
`56a005855ea17e0b0958f73ec801ae140b0a1679`. Every named declaration is
audited; only `propext`, `Classical.choice`, and `Quot.sound` are accepted.
[PUBLICATION.json](PUBLICATION.json) records the immutable source revision
and hosted outcome without conflating them with venue review.

The [unified theorem registry](../2026-12-11-rank-local-entropy/THEOREM_REGISTRY.md)
and [current handoff](../CURRENT_STATE.md) preserve the project state for
future continuations. The latest observed venue decisions are PC-252 and
PC-253 **accepted with status Checker-accepted**, while PC-3084 has passed
the registered checker and literature/reproduction stage and awaits the
maintainer decision. These new supplements are distinct from those original
registered-target checks.

A [consolidated supplement](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7619448651)
was posted to the existing PC-3084 issue after the hosted run passed. Its
exact text and posting receipt are archived in `evidence/`. It identifies
these results as supplements and preserves the primary registered submission.

Willy Nilsson directed the research and authorized publication. ChatGPT
(GPT-6 Astra Pro, with separate collaborating agents) performed the
mathematics, implementation, formalization, and internal reviews. Original
code is Apache-2.0; original explanatory text is CC BY 4.0; dependencies
retain their licenses.
