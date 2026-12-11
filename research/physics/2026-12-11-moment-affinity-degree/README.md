# Fourth moments, quantum-state affinity, and exact operator-degree tails

**Continuation of the Physics Commons research, 11 December 2026.** This package completes the two thermal formalization targets left open in the previous continuation and connects them to a more general statement about quantum states. It also develops an exact all-time approximation theorem by combining the static spin-chain work with a related branch's Clifford-chain calculation.

Willy Nilsson directed the research. ChatGPT performed the mathematics, implementation, formalization, literature comparison and internal reviews. Publication and research submissions were authorized by Willy. The source and build identities are recorded in [PUBLICATION.json](PUBLICATION.json); internal review, compilation, venue acceptance and literature priority remain separate evidence.

## What is complete

| Result | Scope and evidence |
|---|---|
| Convexity of the fourth-moment thermal kernel | Lean proof on the full nonnegative half-line, including its continuous endpoint and zero scale; [kernel package](fourth_kernel/README.md) |
| Sharp fourth-moment Gibbs envelope | Lean proof for actual finite Gibbs matrices, arbitrary complex probes and all real inverse temperatures; every feasible positive moment triple is attained by an actual Hermitian two-level observable; [matrix package](fourth_moment/README.md) |
| Arbitrary faithful-state affinity envelope | Lean proofs using actual matrix logarithms and square roots, including the ordered fourth moment for noncommuting states; [state package](faithful_states/README.md) |
| General Clifford-tail distance theorem | Lean proof of an attained operator-norm minimum over an entire complex comparison subspace, from actual Hermitian CAR and trace orthogonality; [distance package](clifford_tail/README.md) |
| All-time original-degree approximation, thermal response and bounded operator entanglement | Complete written all-size model identification and consequences, with separate finite diagnostics; the physical chain/Jordan–Wigner bridge is not certified by the abstract Lean theorem alone; [chain theorem](exploration/DEGREE_TAIL_THEOREM.md) |
| Exact attainable affinity range at fixed second and fourth moments | Complete written characterization, qubit upper extremizers, a faithful four-state sequence approaching the lower infimum, and direct-sum interpolation; [range theorem](FAITHFUL_STATE_ATTAINABLE_RANGE.md) |
| Sharp centered-log and Gibbs-perturbation bounds | Complete written extension by weighting the two blocks; [centered affinity note](exploration/CENTERED_AFFINITY_EXTENSION.md) |

The compiled theorem assumptions are documented in the component READMEs. The written range characterization, physical all-size chain identification, time-density claims, and centered-log extension are not silently promoted to Lean proofs.

## 1. Thermal information from two moments

For a finite Hermitian H, let rho=exp(−beta H)/Tr exp(−beta H). For any complex D, define the symmetric response

\[
\mathcal R_\rho(B)=\tfrac12\operatorname{Tr}\rho(B^\dagger B+BB^\dagger),
\quad R=\mathcal R_\rho(D),\quad
V=\mathcal R_\rho([H,D]),\quad
W=\mathcal R_\rho([H,[H,D]]).
\]

Write Q=Tr(sqrt(rho) D† sqrt(rho) D). For V>0, the formal theorem gives

\[
\boxed{R\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)
\le Q\le
R-\frac{V^2}{W}\left[1-\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{W/V}\right)\right].}
\]

The upper endpoint uses no global energy bandwidth. The feasibility condition is V²≤RW. When V=0, W=0 and Q=R; ordinary mathematical notation should use this separate branch instead of a zero denominator. The Lean theorem also covers that case through total division.

For Hermitian D, R−Q is the Wigner–Yanase skew information. Every R>0,V>0,W≥V²/R has a two-dimensional Hermitian equality witness. This is stronger than demonstrating equality only for an abstract spectral distribution. The equality family also gives a written two-Lanczos-coefficient version, with coefficients computed in the standard symmetrized thermal inner product. The precise normalization and literature comparison are in [the research review](ROUND8_RESEARCH_REVIEW.md).

## 2. Arbitrary quantum states and the exact moment range

Let rho and sigma be any positive-definite finite density matrices on the same Hilbert space. Put

\[
X=\log\rho,\quad Y=\log\sigma,\quad L=X-Y,\quad
T=X^2-2XY+Y^2,
\]

\[
M=\tfrac12\operatorname{Tr}[(\rho+\sigma)L^2],\quad
J_4=\tfrac12\operatorname{Re}\operatorname{Tr}(\rho TT^\dagger+\sigma T^\dagger T),
\quad \mathcal A=\operatorname{Tr}(\sqrt\rho\sqrt\sigma).
\]

The affinity is the trace of the product of the positive square roots. The upper moment is ordered: for noncommuting states it generally differs from Tr[(rho+sigma)L⁴]/2. The Lean proof derives the expression from an actual double commutator on the doubled Hilbert space.

For M>0,

\[
\operatorname{sech}(\sqrt M/2)\le\mathcal A\le
1-\frac{M^2}{J_4}\left[1-\operatorname{sech}\!\left(\tfrac12\sqrt{J_4/M}\right)\right],
\qquad J_4\ge M^2,
\]

and the formal norm comparison gives
\(\mathcal A\ge\operatorname{sech}(\|L\|_{\rm op}/2)\).
No common eigenbasis is assumed. The proof uses the actual CFC matrix logarithm and positive square root; a pair of arbitrary faithful states is represented by the block Gibbs Hamiltonian diag(−log(rho),−log(sigma)) and the block swap.

The written continuation characterizes the complete attainable range when arbitrary finite dimension is allowed. At fixed M>0 and J4>M² it is precisely

\[
\left(\operatorname{sech}(\sqrt M/2),\quad
1-\frac{M^2}{J_4}\left[1-\operatorname{sech}\!\left(\tfrac12\sqrt{J_4/M}\right)\right]\right].
\]

The upper endpoint is attained by faithful qubit states, generally noncommuting. The lower endpoint is an unattained infimum approached by explicit faithful commuting four-state pairs whose moments stay exactly fixed. Direct sums realize every intermediate value. If J4=M², the interval collapses to a singleton. If M=0, the states are equal and J4=0,A=1. These range and realization claims have a complete written proof; the formal package establishes the underlying envelope, not the whole range theorem.

## 3. Exact approximation through time

Consider even N and the actual nearest-neighbor Hamiltonian

\[
H=\sum_{j=0}^{N-2}w_jG_j,\qquad
G_j=\begin{cases}X_jX_{j+1},&j\text{ even},\\Z_jZ_{j+1},&j\text{ odd}.
\end{cases}
\]

Start with the right-end observable Z_(N−1). Its actual Heisenberg evolution stays in a real Clifford span:

\[
A(t)=\sum_{r=0}^{N-1}c_r(t)P_r,\qquad c(t)=e^{tK}e_0,
\quad K_{r+1,r}=2w_{N-2-r},\quad K_{r,r+1}=-2w_{N-2-r}.
\]

The P_r have exact degrees d_r=2 floor(r/2)+2 in the original physical Jordan–Wigner coordinates. If P_(N,d) is the entire complex linear space of original Majorana polynomials of degree at most d, the written physical identification and formal general distance theorem give

\[
\boxed{\operatorname{dist}_{\rm op}(A(t),\mathcal P_{N,d})
=\sqrt{\sum_{r:d_r>d}c_r(t)^2}.}
\]

Keeping precisely the allowed-degree terms is an actual minimizer in operator norm. The lower bound applies to all complex approximants, including non-Hermitian ones. Anticommutation makes the discarded tail attain the lower bound, a property unavailable for a general Pauli expansion.

For nonzero reflection-symmetric weights bounded in magnitude by g, a set of lower asymptotic time density at least one third simultaneously has

\[
\operatorname{dist}_{\rm op}(A(t),\mathcal P_{N,\lfloor N/2\rfloor})\ge\tfrac12,
\qquad
S_\beta(t)\ge2\left\lfloor\frac{\lfloor N/2\rfloor}{2}\right\rfloor
\operatorname{sech}(3|\beta|g).
\]

Here S_beta is the sum of regularized local-Z commutator responses in the actual Gibbs state of that same H. Meanwhile the exact operator Schmidt rank is at most two at every spatial cut and every time. For uniform positive bonds, at least one sixth of the finite interval [0,2 sqrt(N)(N+1)²/g] obeys both displayed inequalities. This is a sufficient polynomial observation window; arbitrary reflection-symmetric nonzero bonds do not have a common horizon under an upper bond bound alone.

![Original degree distribution, exact approximation error, thermal response and midpoint operator entropy in a uniform 64-site chain.](exploration/degree_tail_profile.png)

The plotted quantities are computed from the exact N-dimensional coefficient reduction, not by constructing a 2^64 matrix. The [plot script](exploration/plot_degree_tail.py), [CSV](exploration/degree_tail_profile.csv), and [PDF](exploration/degree_tail_profile.pdf) are included. Independent actual 2^N-matrix diagnostics at N=2,4,6,8 check the physical reduction and the formulas. The figure illustrates the result; it is not its proof.

This exclusion is specific to the original Majorana coordinates. The model admits an explicit alternative free Clifford representation. Large original degree and large response coexist here with a concise operator representation. The distinction between operator size and operator complexity is established in the literature; the exact norm formulas and quantitative consequences are the scoped conclusions of this package.

## 4. Robustness and an obstruction

For the engineered transfer chain, errors confined to the same bond generators improve the earlier sufficient absolute per-bond scaling from 1/N² to 1/N. The proof controls the effective tridiagonal matrix and uses the actual Gibbs state of the perturbed Hamiltonian. This is a written all-size consequence.

A fixed absolute error allowance for every bond cannot hold for this particular engineered family. Its endpoint bond is 2 sqrt(N−1)/N, which tends to zero. A single allowed local perturbation can cancel that bond exactly, leaving the source observable unchanged at every time and its collective response zero. The [chain note](exploration/DEGREE_TAIL_THEOREM.md) proves both the improved structured bound and this explicit obstruction. The reflection-symmetric all-time result offers a different robust statement, without promising a uniform observation time for arbitrarily weak endpoint couplings.

The separate centered-log theorem yields a sharp written Gibbs-state comparison:

\[
\operatorname{Tr}\sqrt{\rho_H}\sqrt{\rho_K}
\ge\operatorname{sech}\!\left(\frac{|\beta|}{4}\operatorname{osc}(H-K)\right),
\qquad
\tfrac12\|\rho_H-\rho_K\|_1
\le\tanh\!\left(\frac{|\beta|}{4}\operatorname{osc}(H-K)\right).
\]

Here osc is largest minus smallest eigenvalue. The proof weights the two blocks in the Gibbs/swap construction. The trace-distance consequence has a direct derivation from known sharp relative-entropy inequalities, so its appearance here is not a priority claim.

## Verification, prior work, and continuation

The [reproduction guide](REPRODUCE.md) identifies the pinned toolchain and fresh build sequence. Every named declaration in the new proof modules is audited for dependencies beyond `propext`, `Classical.choice`, and `Quot.sound`. Compiler success validates the formal statements; the physical interpretation is checked separately in the component reviews.

The core chain diagnostics contain 80 actual full-matrix evolution cases, 320 thermal comparisons, 24 perturbed actual-Gibbs cases and 24 larger-Jacobi average cases through N=128. They are deterministic floating-point checks. The universal claims rely on their written or formal proofs, as specified above.

Primary literature establishes the thermal spectral sech filter, low-order Lanczos moment identities, Nussbaum–Szkoła distributions, quantum divergence transfer, finite-support moment optimization, path average mixing, and bounded operator entanglement in suitable free-chain settings. The [research review](ROUND8_RESEARCH_REVIEW.md) and [chain references](exploration/DEGREE_TAIL_THEOREM.md#7-evidence-provenance-and-literature-boundary) identify the sources. The explicit formulas were derived and checked here; literature priority has not been established.

The most concrete next formal target is the all-even-size physical chain/Jordan–Wigner identification and its reflection-average theorem. The abstract distance calculation is already formalized. A separate mathematical target is the exact state-affinity range proof and the weighted-block extension. Those continuations have explicit formulas and written proofs to start from. A broader landmark claim would require its own precise statement and evidence beyond this package.
