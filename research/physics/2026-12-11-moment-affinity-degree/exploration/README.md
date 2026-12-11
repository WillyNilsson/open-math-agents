# Degree tails and centered state affinity

This exploratory package joins two concrete extensions to the earlier static-chain and thermal-matrix work. Its universal physical-model conclusions are written proofs; deterministic matrix diagnostics and an abstract Lean theorem are identified separately.

## Results and scope

`DEGREE_TAIL_THEOREM.md` proves an exact operator-norm distance formula for the static nearest-neighbor alternating XX/ZZ chain. If `c(t)=exp(tK)e_0` are its invariant Clifford-chain coefficients and `d_r=2 floor(r/2)+2` their degrees in the fixed original Jordan–Wigner representation, then

\[
\operatorname{dist}_{\rm op}(A(t),\mathcal P_{N,d})
=\sqrt{\sum_{d_r>d}c_r(t)^2}.
\]

The comparison space is the full complex span of original Majorana monomials of degree at most d, including non-Hermitian approximants. Truncation attains the infimum. The note also proves exact distances to normalized even-degree orbits.

For nonzero reflection-symmetric bond weights, at least one third of the asymptotic time fraction has distance at least one half from degree at most `floor(N/2)`. At those times the same-Hamiltonian Gibbs response has an extensive lower bound, while the observable's operator Schmidt rank is at most two at every spatial cut. Arbitrarily weak endpoints can delay this behavior without a uniform time bound. Uniform positive weights admit the explicit sufficient horizon `2 sqrt(N)(N+1)^2/g`, with at least one sixth of that interval satisfying the distance threshold.

The chain remains free in an explicitly different CAR encoding. These are fixed-representation degree statements and observable-complexity statements; they do not prove chaos, representation-independent nonintegrability, or constant-memory implementation of the unitary channel on arbitrary inputs. Structured coefficient errors yield an improved sufficient per-bond scaling of order `1/N`; a single endpoint-bond cancellation rules out a guarantee against all fixed absolute bond errors in the engineered family.

`CENTERED_AFFINITY_EXTENSION.md` proves, for arbitrary faithful states and every real c,

\[
\operatorname{Tr}(\sqrt\rho\sqrt\sigma)
\ge \frac{\cosh(c/2)}{\cosh(\|\log\rho-\log\sigma-cI\|/2)}.
\]

Centering at the spectral midpoint gives a sharp endpoint-ratio formula and the sharp Gibbs consequences

\[
\operatorname{Tr}(\sqrt{\rho_H}\sqrt{\rho_K})
\ge\operatorname{sech}(|\beta|\operatorname{osc}(H-K)/4),
\quad
\tfrac12\|\rho_H-\rho_K\|_1
\le\tanh(|\beta|\operatorname{osc}(H-K)/4).
\]

The proof uses literal weighted block Gibbs matrices, not commutativity of the two states. Two-level examples attain both Gibbs bounds. These centered statements remain written results in this round.

## Verification and figure

The companion `CliffordTailDistance.lean` package formally proves the general finite Clifford-tail norm theorem from actual Hermitian CAR matrices and trace orthogonality to a full complex subspace. Its fresh-build/axiom audit passes for 10 declarations with zero warnings. The spin-chain/Jordan–Wigner bridge remains a written proof; the abstract audit alone does not certify it.

`verify_degree_tail.py` independently checks exact Pauli identities and the Jordan–Wigner support map, then the actual full matrices for 80 evolution cases, 320 thermal comparisons, and 24 perturbed actual-Gibbs cases, plus 24 larger-chain average cases. `verify_centered_affinity.py` checks 40 noncommuting state pairs, 240 weighted block reductions, 160 Gibbs comparisons, and 32 exact binary sharpness examples. Both saved diagnostics pass. Finite tests are supplementary evidence, not universal proofs.

`degree_tail_profile.png` and the matching PDF display a 64-site uniform chain: original-degree probabilities, exact distance to degree at most 32, infinite-temperature response, and midpoint operator entropy on a common time axis. `plot_degree_tail.py`, its CSV output, and its metadata make the figure reproducible.

With NumPy, SciPy, and Matplotlib installed, run:

```bash
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 verify_degree_tail.py
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 verify_centered_affinity.py
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 plot_degree_tail.py
```

`exploration_manifest.json` pins the written notes, review record, source scripts, diagnostic receipts, and figure artifacts. `INTERNAL_REVIEW.md` records independent internal reviews and their limitations. Primary literature and immutable cross-branch source links appear in the theorem notes. Existing results on transfer chains, operator size, MPOs, sequential state preparation, and fidelity perturbations are credited. No novelty or external-acceptance claim is made.
