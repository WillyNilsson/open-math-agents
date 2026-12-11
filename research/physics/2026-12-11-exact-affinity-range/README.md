# Exact quantum affinity range and spectral-width bounds

**Continuation, 11 December 2026.** The two state-affinity formalization targets from the preceding research package are now complete. Fifteen new proof modules contribute **180 named declarations**, all freshly compiled and exhaustively audited with zero warnings. Every allowed affinity/second-moment/fourth-moment triple is realized by commuting faithful states in a fixed four-dimensional system. The centered-log extension now includes actual Gibbs states and their actual spectral endpoints.

Willy Nilsson directed the research. ChatGPT performed the mathematics, implementation, formalization, literature comparison and internal reviews. Repository publication and related research submissions were authorized by Willy. [PUBLICATION.json](PUBLICATION.json) records the source identity and hosted verification status. Independent scientific review and literature priority remain separate from compilation. The [completed continuation was submitted to Physics Commons](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7623230623) on 11 December 2026; no venue decision on this supplement is recorded.

## The completed result

Let rho and sigma be positive-definite finite density matrices on the same Hilbert space, with no commutation assumption. Set

\[
X=\log\rho,\quad Y=\log\sigma,\quad L=X-Y,\quad T=X^2-2XY+Y^2,
\]

\[
M=\tfrac12\operatorname{Tr}[(\rho+\sigma)L^2],\quad
J_4=\tfrac12\operatorname{Re}\operatorname{Tr}(\rho TT^\dagger+\sigma T^\dagger T),
\quad A=\operatorname{Tr}(\sqrt\rho\sqrt\sigma).
\]

The ordered expression J4 is the fourth modular moment used throughout this project. Replacing it by an ordinary fourth power of L changes the problem for noncommuting states.

For M>0 and J4>M², the exact attainable affinity interval is

\[
\boxed{\operatorname{sech}(\sqrt M/2)<A\le
1-\frac{M^2}{J_4}\left[1-\operatorname{sech}\left(\frac12\sqrt{J_4/M}\right)\right].}
\]

The lower endpoint is an unattained infimum; the upper endpoint is attained. If J4=M² and M>0, the interval collapses to A=sech(sqrt(M)/2). If M=0, exactly J4=0,A=1 is possible. Every other real triple is excluded.

The new formal theorem proves both necessity and sufficiency, including these boundary cases. Its stronger realization conclusion is that **every feasible triple already occurs for commuting faithful four-dimensional states**. Consequently, any pair of faithful quantum states in any finite dimension has the same three recorded quantities as a commuting four-dimensional pair. This matches the three statistics; it does not preserve the entire quantum statistical model.

The main declaration is `FaithfulRange.fourDimensional_exact_range`. The arbitrary-dimension consequence is `FaithfulRange.faithful_pair_has_fourDimensional_realization`. Both use actual matrices, positive definiteness, trace one, canonical CFC logarithms and square roots. The proof does not assume an unverified correspondence between an abstract scalar law and physical states. See the [joined range package](faithful_range/README.md).

## Why four dimensions suffice

Put delta=J4−M²>0. For t≥delta/M define

\[
a=M-\delta/t,\quad b=M+t,\qquad
p=\frac{t^2}{t^2+\delta},\quad q=\frac{\delta}{t^2+\delta}.
\]

The two squared-gap atoms have exactly pa+qb=M and pa²+qb²=J4. Their sech average equals the upper endpoint at t=delta/M and converges to the lower endpoint as t tends to infinity. Continuity and the intermediate value theorem give every intervening value. Strict convexity excludes equality at the lower endpoint whenever J4>M². All these statements are formalized in the [scalar package](scalar_range/README.md).

Each atom gives a pair of positive diagonal probabilities. For an atom y with weight w, rho contains w exp(±sqrt(y)/2)/(2 cosh(sqrt(y)/2)); sigma swaps the two signs. Two atoms therefore require exactly four entries. Their positivity, normalization, actual logarithms, actual positive square roots, affinity, second moment and ordered fourth moment are proved in the [realization package](faithful_realization/README.md). Zero atoms remain faithful, so the upper endpoint and degenerate cases need no singular limit.

## Centered logarithms and actual Gibbs states

For every real c, the new formal theorem establishes

\[
\boxed{A(\rho,\sigma)\ge
\cosh(c/2)\operatorname{sech}(\|\log\rho-\log\sigma-cI\|_{\mathrm{op}}/2).}
\]

The proof uses the literal weighted block Hamiltonian diag(−log(rho)+cI/2,−log(sigma)−cI/2) and the swap unitary. Its exponential, partition function, overlap, and exact commutator operator norm are derived in Lean. In particular, the norm identity is proved rather than supplied as an assumption.

Let a and b be the actual largest and smallest eigenvalues of L. The source defines those extrema, proves the midpoint norm identity, and obtains

\[
A(\rho,\sigma)\ge\frac{\cosh((a+b)/4)}{\cosh((a-b)/4)}
\ge\operatorname{sech}(\operatorname{osc}(L)/4).
\]

For arbitrary finite Hermitian H,K and every real inverse temperature beta, let rho_H=exp(−beta H)/Z_H and rho_K=exp(−beta K)/Z_K. The actual Gibbs logarithm is proved, including the partition-function shift. It yields

\[
\boxed{A(\rho_H,\rho_K)\ge
\operatorname{sech}(|\beta|\operatorname{osc}(H-K)/4).}
\]

Scalar energy shifts leave this bound unchanged, as the normalized states require. Negative beta and beta=0 are included. The [centered package](centered_affinity/README.md) contains the exact assumptions and declaration names. Its written sharpness examples and trace-distance consequence are preserved in the preceding note; they are not counted among the new Lean results.

## Verification and provenance

| Component | Proof modules | Audited named declarations |
|---|---:|---:|
| Exact scalar range | 4 | 57 |
| Actual atomic faithful-state realization | 2 | 39 |
| Joined exact quantum-state range | 3 | 13 |
| Centered and spectral Gibbs affinity | 4 | 51 |
| Sharp scalar Chernoff endpoint inequality | 2 | 20 |
| **Total** | **15** | **180** |

Each component has a source manifest, portable fresh-build verifier, exhaustive axiom audit, local receipt and compiler logs. All declarations use only Lean's standard `propext`, `Classical.choice`, and `Quot.sound`, or subsets of them. The 180 declarations include definitions and supporting lemmas, so this number is not a count of independent research theorems.

The aggregate verification now has 20 stages and 133 frozen proof, runner and configuration files. [Hosted run 48797896112](https://github.com/WillyNilsson/open-math-agents/actions/runs/48797896112) passed all stages at source `218e918a72199090028be41cbbe7aad8a7308823`. The [downloaded and checked receipt](evidence/hosted_validation.json), [aggregate summary](evidence/hosted_summary.json), [full logs](evidence/hosted_job.log) and [artifact archive](evidence/hosted_artifact.zip) are retained. The 15 new proof modules have zero Lean compiler warnings, and every new declaration has only the allowed standard axioms. It rebuilds dependencies before the new components and checks for source drift. The pinned toolchain and exact reproduction commands are in [REPRODUCE.md](REPRODUCE.md). The [independent internal review](FAITHFUL_RANGE_REVIEW.md) checked ordering, normalization, zero cases, strictness and actual four-dimensional attainment. Its flagged development-import issue was resolved by rebuilding against the final manifest-locked scalar outputs before publication.

These are continuations of the registered PC-3084 work. The venue's earlier **Audited** acceptance applies to the registered result; it does not automatically confer external acceptance on this new package. The [research registry](../2026-12-11-rank-local-entropy/THEOREM_REGISTRY.md) preserves those distinctions and the preceding chain and finite-memory results.

## All-orders Chernoff continuation

The exploration also produced a [complete written proof](chernoff/CHERNOFF_THEOREM.md) of the inequality stated as a conjecture in the remark after Proposition 20 of Reeb–Kastoryano–Wolf (2011): min_s Tr(rho^s sigma^(1−s)) ≥ sech(h/4). A second route through Stahl and Golden–Thompson strengthens h to osc(log(rho)−log(sigma)). Both have explicit commuting qubit equality examples, and the Gibbs consequence bounds the optimal binary-discrimination exponent by log cosh(|beta|osc(H−K)/4).

The [scalar endpoint step](chernoff_scalar/README.md) is now Lean-verified for every s in [0,1], with sharpness, in two modules and 20 audited declarations. The quantum reductions use cited established theorems and remain complete written proofs. Independent internal reviews checked both routes and the original conjecture constants. The scalar bound is already a consequence of Furuta’s 2004 generalized Kantorovich theorems; the manuscript gives the exact correspondence. The quantum bounds follow by combining prior results. Priority for the quantum formulations remains unresolved, and this is not a claim that the 2011 conjecture had remained open until now.

![Exact affinity region and sharp Chernoff exponent bound](figures/affinity_chernoff_bounds.png)

The figure shows the exact formulas. Its [script](figures/plot_bounds.py), [PDF](figures/affinity_chernoff_bounds.pdf), and numerical data are included. Figures and finite diagnostics do not replace the proofs.
