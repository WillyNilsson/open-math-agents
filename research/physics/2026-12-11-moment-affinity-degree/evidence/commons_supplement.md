## Consolidated continuation: fourth moments, faithful-state affinity, and exact operator-degree tails

Thank you for accepting the registered PC-3084 contribution with the status **Audited**, and for arranging an expert evaluation. The primary registered source remains `e4ee7ef9499085cac56f6cb5eaff0f0af7210df6`. The material below is a separate continuation; the acceptance of the registered result is not presented as acceptance or expert review of these additions.

The two thermal formalization targets identified in the preceding supplement are now complete. The [new immutable source package](https://github.com/WillyNilsson/open-math-agents/tree/7592cdca052c53521541e4b096f758507b99389f/research/physics/2026-12-11-moment-affinity-degree) adds **six proof modules containing 159 named declarations**, including definitions and supporting lemmas. Every named declaration is audited; the only allowed dependencies are `propext`, `Classical.choice`, and `Quot.sound`.

The [exact-source hosted rebuild](https://github.com/WillyNilsson/open-math-agents/actions/runs/48784349932) has passed all **15 aggregate stages**, with all **103 frozen proof/runner/configuration files** matching and no source drift. The four added audit counts are 35/35, 39/39, 75/75 and 10/10. The build pins Lean 4.35.0 and Mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`; all project outputs are rebuilt from fresh directories.

### Completed formal statements

**1. A sharp fourth-moment thermal envelope.** For a finite Hermitian `H` and its actual Gibbs state `rho = exp(-beta H)/Z`, define

$$
\mathcal R_\rho(B)=\tfrac12\mathrm{Tr}\rho(B^\dagger B+BB^\dagger),\quad
R=\mathcal R_\rho(D),\quad V=\mathcal R_\rho([H,D]),\quad
W=\mathcal R_\rho([H,[H,D]]),\quad Q=\mathrm{Tr}(\sqrt\rho D^\dagger\sqrt\rho D).
$$

For `V>0`, the Lean theorem proves

$$
R\mathrm{sech}\left(\frac{|\beta|}{2}\sqrt{V/R}\right)
\le Q\le R-\frac{V^2}{W}\left[1-\mathrm{sech}\left(\frac{|\beta|}{2}\sqrt{W/V}\right)\right],\qquad V^2\le RW.
$$

It applies to arbitrary complex `D` and real `beta`, with no global energy-bandwidth assumption. The `V=0` case has `W=0` and `Q=R`. Convexity of the continuous kernel, the actual matrix spectral-moment bridge, and attainment of the upper endpoint by a Hermitian two-level observable for **every** feasible positive moment triple are proved in Lean. For Hermitian `D`, `R-Q` is the Wigner–Yanase skew information.

**2. The corresponding bounds for arbitrary faithful quantum states.** For positive-definite finite density matrices `rho,sigma`, put `X=log(rho)`, `Y=log(sigma)`, `L=X-Y`, and

$$
\mathcal A=\mathrm{Tr}(\sqrt\rho\sqrt\sigma),\quad
M=\tfrac12\mathrm{Tr}[(\rho+\sigma)L^2],\quad
T=X^2-2XY+Y^2,\quad
J_4=\tfrac12\mathrm{Re}\mathrm{Tr}(\rho TT^\dagger+\sigma T^\dagger T).
$$

The actual matrix logarithms, square roots, doubled Gibbs state and swap identities are formalized. For `M>0`, Lean establishes

$$
\mathrm{sech}(\sqrt M/2)\le\mathcal A\le
1-\frac{M^2}{J_4}\left[1-\mathrm{sech}\left(\tfrac12\sqrt{J_4/M}\right)\right],\qquad M^2\le J_4,
$$

as well as `A >= sech(||L||op/2)` and `A <= 1`. No common eigenbasis is assumed. The fourth moment is ordered: for noncommuting states it is generally **not** `Tr[(rho+sigma)L^4]/2`.

**3. An exact Clifford-tail minimum over all complex approximants.** The new matrix theorem proves that, for a real linear combination of Hermitian CAR generators, the operator-norm distance to a complex subspace containing the retained generators and trace-orthogonal to the omitted generators is exactly the Euclidean norm of the omitted coefficients. The retained sum attains the infimum. This derives the norm and minimum from actual matrix algebra; they are not hypotheses.

### Written extensions and exploration

The package also provides complete written proofs for the following continuations. Their additional physical identifications, endpoint classifications and constructions are **not claimed to be fully formalized** by the six modules above.

* The [exact attainable affinity range](https://github.com/WillyNilsson/open-math-agents/blob/7592cdca052c53521541e4b096f758507b99389f/research/physics/2026-12-11-moment-affinity-degree/FAITHFUL_STATE_ATTAINABLE_RANGE.md), at fixed `M,J4` when arbitrary finite dimension is allowed. For `M>0,J4>M^2`, the lower bound is an unattained infimum approached by explicit faithful commuting four-state pairs, the upper bound is attained by faithful qubit pairs, and direct sums realize every value between them.
* An [all-time physical chain theorem](https://github.com/WillyNilsson/open-math-agents/blob/7592cdca052c53521541e4b096f758507b99389f/research/physics/2026-12-11-moment-affinity-degree/exploration/DEGREE_TAIL_THEOREM.md), connecting the abstract distance minimum to exact original Jordan–Wigner degree tails. Uniformly bounded, reflection-symmetric nonzero bonds at fixed finite inverse temperature yield a positive density of times with macroscopic original-degree separation and extensive same-Hamiltonian Gibbs response, while operator Schmidt rank stays at most two at every cut and time. Uniform bonds `w_j=g>0` give an explicit polynomial sufficient time window. The note includes an alternative free CAR representation, so the degree exclusion is explicitly tied to the original coordinates and is not a representation-independent chaos claim.
* The same chain analysis improves the sufficient structured per-bond error scaling from `1/N^2` to `1/N` for the engineered family and proves an obstruction to unrestricted fixed absolute bond tolerance: cancelling its vanishing endpoint coupling freezes the source observable.
* A [weighted-block extension](https://github.com/WillyNilsson/open-math-agents/blob/7592cdca052c53521541e4b096f758507b99389f/research/physics/2026-12-11-moment-affinity-degree/exploration/CENTERED_AFFINITY_EXTENSION.md) gives a sharp centered-log affinity inequality and the Gibbs comparison `Tr(sqrt(rho_H)sqrt(rho_K)) >= sech(|beta| osc(H-K)/4)`.

Reproduction instructions, actual finite-matrix diagnostics, compiler/audit logs and internal reviews are included. Literature comparisons identify the established thermal sech filter, Lanczos moment identities, quantum-to-classical divergence transfer, finite-support moment methods and free-chain operator-entanglement results. **Literature priority is not established.** In particular, the trace-distance `tanh` corollary also follows from known sharp Jeffreys-divergence inequalities; it is not presented as a new independent inequality.

Willy Nilsson directed and authorized the research and publication. ChatGPT performed the mathematics, code, formalization, literature comparison and internal reviews. This attribution does not claim that Willy personally checked the proofs.
