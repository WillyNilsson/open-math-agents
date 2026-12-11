## Continuation completed: exact quantum-state range, centered Gibbs bounds, and an all-orders Chernoff proof

The two state-affinity formalization targets in the preceding supplement are complete. The [immutable source and evidence package](https://github.com/WillyNilsson/open-math-agents/tree/134ea6ab39bf586c6bcbefcdeef1b16146388d1f/research/physics/2026-12-11-exact-affinity-range) contains **15 new proof modules and 180 named declarations**, including definitions and supporting lemmas. Every declaration passes an exhaustive standard-axiom audit with zero warnings. The [exact-source hosted rebuild](https://github.com/WillyNilsson/open-math-agents/actions/runs/48797896112) passed all **20 aggregate stages**, with **133 frozen inputs** and no source drift. The compiled proof source is `218e918a72199090028be41cbbe7aad8a7308823`; the linked documentation/evidence revision is `134ea6ab39bf586c6bcbefcdeef1b16146388d1f`, with the same frozen proof inputs. Lean is pinned at 4.35.0 and Mathlib at `56a005855ea17e0b0958f73ec801ae140b0a1679`.

### 1. Complete exact affinity range, with a fixed four-dimensional realization

Use the preceding actual-state definitions: `X=log(rho)`, `Y=log(sigma)`, `L=X-Y`, `T=X^2-2XY+Y^2`, and

$$
A=\mathrm{Tr}(\sqrt\rho\sqrt\sigma),\quad
M=\tfrac12\mathrm{Tr}[(\rho+\sigma)L^2],\quad
J_4=\tfrac12\mathrm{Re}\mathrm{Tr}(\rho TT^\dagger+\sigma T^\dagger T).
$$

For `M>0,J4>M^2`, the exact feasible interval is

$$
\mathrm{sech}(\sqrt M/2)\lt A\le
1-\frac{M^2}{J_4}\left[1-\mathrm{sech}\left(\frac12\sqrt{J_4/M}\right)\right].
$$

The formal equivalence includes strict lower exclusion, upper attainment, the zero-moment case, and the zero-variance singleton. **Every feasible triple is realized by commuting faithful states in dimension four.** Thus any faithful finite pair, including arbitrary noncommuting states of any dimension, has the same three data as such a four-dimensional pair. This matches three statistics, rather than asserting equivalence of the full statistical models.

The actual diagonal-state construction, its CFC logarithms and square roots, positivity, normalization, and exact ordered moments are proved. The scalar two-atom interpolation uses continuity and the intermediate value theorem. The main declarations are `FaithfulRange.fourDimensional_exact_range` and `faithful_pair_has_fourDimensional_realization`. [Formal scope and sources](https://github.com/WillyNilsson/open-math-agents/blob/134ea6ab39bf586c6bcbefcdeef1b16146388d1f/research/physics/2026-12-11-exact-affinity-range/faithful_range/README.md).

### 2. Centered-log and actual Gibbs spectral-width affinity, now formal

For every real `c`, Lean proves

$$
A(\rho,\sigma)\ge\cosh(c/2)\mathrm{sech}(\lVert\log\rho-\log\sigma-cI\rVert_{\mathrm{op}}/2).
$$

The weighted block exponential, partition function, overlap and exact commutator operator norm are derived. Actual spectral extrema and the midpoint norm identity give, for all real inverse temperatures,

$$
A(\rho_{H,\beta},\rho_{K,\beta})\ge
\mathrm{sech}\left(\frac{|\beta|}{4}\mathrm{osc}(H-K)\right).
$$

These are actual normalized Gibbs states of arbitrary finite Hermitian `H,K`. [Scope, assumptions and receipt](https://github.com/WillyNilsson/open-math-agents/blob/134ea6ab39bf586c6bcbefcdeef1b16146388d1f/research/physics/2026-12-11-exact-affinity-range/centered_affinity/README.md). The written sharpness examples and trace-distance consequence remain separately identified.

### 3. Full all-orders Chernoff inequality and a stronger logarithmic-width bound

The exploration produced a [complete written proof](https://github.com/WillyNilsson/open-math-agents/blob/134ea6ab39bf586c6bcbefcdeef1b16146388d1f/research/physics/2026-12-11-exact-affinity-range/chernoff/CHERNOFF_THEOREM.md) of the inequality stated as a conjecture in the remark after Proposition 20, printed p.24, of [Reeb–Kastoryano–Wolf (2011)](https://arxiv.org/abs/1102.5170). In fact, for faithful finite states and every `s` in `[0,1]`,

$$
\mathrm{Tr}(\rho^s\sigma^{1-s})\ge
\mathrm{sech}\left(\frac{\mathrm{osc}(\log\rho-\log\sigma)}4\right)
\ge\mathrm{sech}\left(\frac{h(\rho,\sigma)}4\right).
$$

Taking the minimum over `s` proves the displayed 2011 inequality. Symmetric commuting qubits attain equality. The Gibbs specialization bounds the optimal binary-discrimination exponent by `log cosh(|beta| osc(H-K)/4)`.

There are two checked written routes: explicit binary preparation plus Lieb joint concavity proves the Hilbert-distance statement; Stahl's positive representing measure, an integrated classical endpoint bound, and Golden–Thompson prove the stronger logarithmic-width statement. The manuscript treats support/endpoints and gives exact obstructions to two tempting stronger claims.

The sharp hyperbolic scalar endpoint step is independently **Lean-verified**, including all `s` in `[0,1]` and equality, in two modules with 20 audited declarations. **The complete quantum proof remains written and uses the cited established theorems; it is not certified by that scalar audit.** Internal independent AI reviews and reproducible diagnostics accompany it.

The literature check identified the **scalar bound as an existing consequence of Furuta’s 2004 generalized Kantorovich theorems** ([primary paper](https://acta.hu/download.phtml?id=2785), Theorem 1(ii)/Remark 1 and Theorem 3(ii)). The quantum inequalities therefore follow by combining established results; our record supplies the explicit correspondence, independent derivation and formal scalar verification. Reverse tests and the representing measure are also credited, including Rey-Bellet’s recent explicit formulation. **Priority for the quantum formulations is unresolved.** We do not claim a new scalar inequality or the first resolution of an open conjecture.

The registered PC-3084 source and its earlier **Audited** acceptance remain unchanged. This continuation is submitted for assessment separately from that venue verdict. Willy Nilsson directed and authorized the research and publication; ChatGPT performed the mathematics, code, formalization, literature comparison and internal reviews. This does not claim personal proof verification by Willy.

