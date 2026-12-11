## Supplementary formal results and reproducible verification

A further continuation is available at the immutable source revision [`535777043559`](https://github.com/WillyNilsson/open-math-agents/tree/535777043559c9e93f3ce2130024245b2a3ff4c4/research/physics/2026-12-11-thermal-distance-robustness). The primary registered counterexample remains the all-size version at `e4ee7ef9499` already checked in this thread. The following results extend its surrounding response theory.

### Verification

The new continuation adds **11 Lean proof modules and 115 distinct named declarations**, including definitions and helper lemmas. All three packages passed fresh local compilation, exhaustive named-declaration axiom audits, and separate internal mathematical review. The [clean GitHub Actions rebuild](https://github.com/WillyNilsson/open-math-agents/actions/runs/48775119386) of this exact source commit also passed: all 11 build stages, 89 frozen proof/build files, new audits 24/24, 43/43 and 48/48, and no source drift.

The earlier rank/local/entropy continuation, with 20 modules and 279 named declarations, also passed its exact-source hosted rebuild at [`1d8e71bf00ec`](https://github.com/WillyNilsson/open-math-agents/actions/runs/48764459537); the publication records now include that evidence. The combined build uses Lean 4.35.0, pinned Mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`, frozen source/build hashes, fresh project outputs, and audits permitting only `propext`, `Classical.choice`, and `Quot.sound`.

### Completed results

1. **Sharp thermal bandwidth envelope, with actual matrix equality cases.** For any finite Hermitian $H$, real $\beta$, complex probe $D$, and actual Gibbs density $\rho$, write $Q=\operatorname{Tr}(\sqrt\rho D^\dagger\sqrt\rho D)$, $R=\frac12\operatorname{Tr}\rho(D^\dagger D+DD^\dagger)$, and $V=\frac12\operatorname{Tr}\rho([H,D]^\dagger[H,D]+[H,D][H,D]^\dagger)$. If all absolute energy gaps are at most $\Omega>0$, then

   $$R\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)\le Q\le R-\frac{1-\operatorname{sech}(\beta\Omega/2)}{\Omega^2}V.$$

   The $R=0$ case is handled separately by the formal matrix theorem. The new upper bound is attained for every normalized moment $0\le V\le\Omega^2$ by a literal two-level Gibbs state and unitary, whose unitarity, moments, and equality are proved in Lean. The lower envelope is from the earlier package. Literature priority for the exact combined statement remains unestablished; the note discusses Falk–Bruch, Petz, and Huo's recent [thermal QFI envelopes](https://arxiv.org/abs/2612.10986).

2. **Exact observable distances.** For any Hermitian unitary on $N$ qubits that anticommutes with every original on-site $Z_j$, the operator-norm distance from the complex span of all ordered Majorana monomials of degree at most $d<N$ is exactly $1$. For $N\ge3$, the distance from the full even quadratic space is exactly $1$, and the distance from the specified normalized real-orthogonal bilinear orbit is exactly $\sqrt2$. The proofs derive the needed trace orthogonality from the physical commutation relations. All three statements are connected to the literal six-site static evolution at $t_*=3\pi/4$.

3. **Perturbed evolution and its own Gibbs state.** For the six-site nearest-neighbour witness, let $H'=H+E$ with arbitrary Hermitian $E$, and use both the actual evolution under $H'$ and the actual Gibbs state of $H'$. The formal sufficient window

   $$|\beta|\le\tfrac12,\qquad\|E\|\le\tfrac1{100}$$

   gives collective response at least $(373/100)^2=13.9129>40/3$, exceeding the uniform bilinear-orbit bound. A generic finite-matrix Duhamel estimate is proved and yields temperature-independent geometric bounds $\operatorname{dist}(A',\mathcal P_{6,d})\ge1-(3\pi/2)\|E\|$ for $d<6$, and $\operatorname{dist}(A',\mathcal O_6)\ge\sqrt2-(3\pi/2)\|E\|$.

The observable classes refer to the **fixed original Majorana representation**. A uniform spin rotation transforms the unperturbed XX/ZZ Hamiltonian to an XX/YY description together with transformed probes. The results make no representation-independent nonintegrability or chaos claim. The perturbation hypothesis controls the **total** perturbation norm; thermodynamic robustness under fixed per-bond errors remains open.

The [package](https://github.com/WillyNilsson/open-math-agents/tree/535777043559c9e93f3ce2130024245b2a3ff4c4/research/physics/2026-12-11-thermal-distance-robustness) includes precise statements, reproduction commands, proof sources, receipts, internal reviews, and a literature note. Two additional thermal extensions have complete written arguments and supporting numerical diagnostics, but are explicitly separate from the Lean-verified claims. Those internal reviews are not external refereeing, and successful compilation does not establish novelty.

**Attribution:** Willy Nilsson directed the research and authorized publication. ChatGPT performed the mathematics, code, formalization, and internal reviews.
