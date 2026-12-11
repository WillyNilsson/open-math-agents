# Density–swap crossover, sharp rapid-swap error, and Lean proof components

**11 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
literature review, formalization, code and writing: ChatGPT, GPT-6 Astra Pro.**

This package gives complete written proofs for an East chain with adjacent
exchanges of excitations. The latest continuation closes the previously open
joint density–swap question: the rate scale needed for relaxation of order
`1/c` is now necessary and sufficient in order. It also determines exactly
when the rapid-swap approximation becomes uniformly accurate over all system
sizes as the density changes.

There are two distinct verification levels. The arbitrary-size model theorems
have written proofs, separate AI-assisted mathematical audits, and exact
finite and symbolic computational checks. **Thirty-three supporting Lean
statements have additionally compiled and passed an exhaustive axiom audit.**
The full stochastic-model proofs are not yet formalized in Lean. Mathematical
priority and independent external acceptance have not been established.
These are results for the specified kinetic model; they do not complete the
physical glass-transition landmark PC-911.

The work is published in [research review PR #1](https://github.com/WillyNilsson/open-math-agents/pull/1).
The [Lean verification receipt](verification/LEAN_ACTIONS_RECEIPT.md) identifies
the compiled commit, toolchain, audited declarations and downloaded artifact.
Both workflows passed at the same integrated source commit: all six research
programs in [run 48819609226](https://github.com/WillyNilsson/open-math-agents/actions/runs/48819609226)
and all 33 Lean declarations in [run 48819609138](https://github.com/WillyNilsson/open-math-agents/actions/runs/48819609138).
The [integrated receipt](verification/JOINT_ACTIONS_RECEIPT.md) records the
exact commit, downloaded artifacts, source hashes and retained CI outputs.
The [earlier numerical receipt](verification/GITHUB_ACTIONS_RECEIPT.md)
remains as historical evidence of the preceding five-check package.

## Model and observables

There are `N` binary variables, a permanently excited left boundary
`eta_0=1`, and equilibrium density `0<c<1`. With `q=1-c`, an unexcited site
is created at rate `c eta_(i-1)` and an excited site is removed at rate
`q eta_(i-1)`. Each adjacent unequal pair exchanges at rate `epsilon>0`.
The additional exchanges leave the baseline flip clocks unchanged. The fixed
boundary is not exchanged.

The reversible equilibrium law is product Bernoulli(c). Write `K` for the
total excitation count, `gamma_N` for the full spectral gap of minus the
generator, and

\[
\tau_N=\frac1{Nc(1-c)}\int_0^\infty
\operatorname{Cov}_{\pi}(K(t),K(0))\,dt
\]

for the normalized count correlation integral. The inverse gap is the longest
exponential L2 relaxation time. The count integral can be smaller, and the
proofs do not identify these two quantities.

## 1. The crossover is determined at sharp order

For every `N>=1`, `0<c<=1/2`,

\[
\boxed{\epsilon\ge32/c\quad\Longrightarrow\quad
\gamma_N(c,\epsilon)\ge c/288.}
\]

Rescaling the positive generator also gives, for every positive swap rate,

\[
\boxed{\gamma_N(c,\epsilon)\ge
\min\{c/288,\epsilon c^2/9216\}.}
\]

Combined with the earlier empty-interval witness and exact rapid-limit
comparison, whenever `epsilon>=c` and `Nc>=4`,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\gamma_N(c,\epsilon)\le20\min(c,\epsilon c^2),}
\]

\[
\boxed{\frac1{20}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\tau_N(c,\epsilon)
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\]

All constants are universal and conservative. The result determines the
powers and the transition between the two regimes, not exact prefactors.

| Swap regime, with the size and density conditions above | Full gap order | Count correlation time order |
|---|---|---|
| `c <= epsilon <= 1/c` | `epsilon c^2` | `1/(epsilon c^2)` |
| `epsilon` of order `1/c` | `c` | `1/c` |
| `epsilon >= 1/c` | `c` | `1/c` |

For sequences with `c` tending to zero and `Nc>=4`, boundedness of `c tau_N`
is equivalent to `c epsilon` staying bounded away from zero. This last
criterion also follows from the original witness when `epsilon<c`; it does
not require a thermodynamic limit to exist.

**How the missing estimate was obtained.** Partition the chain into blocks
of approximately `1/c` sites. On a closed block conditioned to be nonempty,
a count-projection calculation controls the coupling to the fast exchange
modes for every count function. It yields an active-block gap of at least
`c/6`. Each block's empty probability is at most one half, so its two ground
vectors define an effective two-state site. A heterogeneous empty-set
comparison gives the coarse process a gap of at least `1/24`. Physical
terms are counted at most twice, giving `c/(6*24*2)=c/288`.

This argument uses local blocks and retains the slow exchange modes of a
long chain. It does not impose global equilibration of exchanges before
allowing the system size to grow.

[Complete block proof](joint_limit/JOINT_CROSSOVER_BLOCK_PROOF.md) and
[independent mathematical audit](joint_limit/INDEPENDENT_BLOCK_AUDIT.md).

## 2. Optimal rapid-swap error uniformly in both density and size

The exact infinite-swap count expression is

\[
\tau_N(c,\infty)=\frac{1-(1-c)^N}{c}.
\]

Let `Delta_N=tau_N(c,epsilon)-tau_N(c,infinity)`, which is nonnegative.
For `0<c<=1/2` and `epsilon>=64/c`,

\[
\boxed{\frac1{8c\sqrt{c\epsilon}}
\le\sup_{N\ge1}\Delta_N(c,\epsilon)
\le\frac{1024}{c\sqrt{c\epsilon}}.}
\]

The error relative to the bulk time scale `1/c` therefore has order
`1/sqrt(c epsilon)`, with constants uniform in density and system size.
In particular, for arbitrary sequences `0<c_j<=1/2`, `epsilon_j>0`,

\[
\boxed{c_j\sup_N\Delta_N(c_j,\epsilon_j)\longrightarrow0
\quad\Longleftrightarrow\quad c_j\epsilon_j\longrightarrow\infty.}
\]

This separates two questions. Rates of order `1/c` already give the desired
relaxation order. Uniformly vanishing error in the rapid-swap approximation
requires a rate growing faster than `1/c`. If additionally `N_j c_j` tends
to infinity, the normalized count time `c_j tau_(N_j)` tends to one.

The upper proof combines the new block gap with the earlier harmonic
corrector. The lower proof computes the exact East Dirichlet energy of
harmonic quadratic trial functions, then solves a half-line variational
problem. It proves the more explicit bound, for every `0<c<1`, `epsilon>0`,

\[
\liminf_{N\to\infty}\Delta_N(c,\epsilon)
\ge\frac{1-c}{c[1-c+\sqrt{c^2+4c\epsilon}]}.
\]

The trial argument does not assume that the East generator preserves the
harmonic quadratic subspace.

[Complete joint-error proof](joint_limit/SHARP_JOINT_FAST_SWAP_ERROR.md) and
[independent mathematical audit](joint_limit/INDEPENDENT_SHARP_ERROR_AUDIT.md).

## 3. An exact envelope over all densities

For each fixed `N>=1` and `epsilon>0`,

\[
\boxed{\sup_{0<c<1}\tau_N(c,\epsilon)
=N+\frac{(N-1)(2N-1)}{6\epsilon}.}
\]

Deleting the interior East flips leaves adjacent swaps and a single
heat-bath reservoir. Its linear Poisson solution has coefficients

\[
t_i=N+\frac{(i-1)(2N-i)}{2\epsilon}.
\]

Their mean is the displayed envelope, at every density. Dirichlet comparison
bounds the full model by this reservoir process, and the earlier fixed-size
limit as `c` tends to zero attains the envelope as a limit. No density
monotonicity is required.

The earlier explicit first-order corrector coefficient also becomes an
all-rate estimate:

\[
0\le\Delta_N(c,\epsilon)\le a_N(c)/\epsilon.
\]

Its proof uses that the residual is orthogonal to the exchange kernel;
it does not take an unrestricted inverse of a singular operator. Both
results are proved in the [joint-error note](joint_limit/SHARP_JOINT_FAST_SWAP_ERROR.md).

## 4. What Lean verifies

The toolchain is Lean 4.35.0, with mathlib and its transitive revisions pinned.
[Run 48819609138](https://github.com/WillyNilsson/open-math-agents/actions/runs/48819609138)
compiled every module and audited all 33 public theorem and lemma
declarations at commit `2fb683d23d67e87e0d50cb777c475a2c2efc9e0f`.

| Module | Declarations | Formal content |
|---|---:|---|
| `LocalComparison` | 8 | Actual two-site quadratic forms, exact sum-of-squares identity, local comparison, square-root density bound |
| `WeightedRow` | 7 | Weighted maximum principle for finite real matrices and the local dual row identities |
| `CountChain` | 18 | Actual finite count generator, harmonic Poisson equation including boundaries, geometric expression, killed-walk Poisson profile and exact mean |

The audit rejects unfinished proofs and nonstandard axioms. The resulting
axiom lists contain only `propext`, `Classical.choice`, and `Quot.sound`.
The artifact was downloaded, its archive SHA-256 verified, and its source
hashes matched against this package.

The empty-set basis/generator identification, transfer to the full graph
spectrum, stochastic interpretation of the Poisson formula, limiting
arguments, and the new block and joint-error theorems remain written proofs.
There is no claim of an end-to-end Lean formalization of this model.

[Lean sources and reproduction instructions](lean/README.md),
[verified declarations and hashes](verification/lean/lean-verification.json),
and [receipt](verification/LEAN_ACTIONS_RECEIPT.md).

## 5. Reproduce the computational checks

Use Python 3.12.16 and the pinned dependency file:

```bash
python -m pip install -r requirements.txt
python run_all.py
```

The runner executes six check programs and retains stdout, stderr, return
codes, source and result hashes, elapsed times and dependency versions under
`verification/`. The retained earlier programs cover the fast-limit Poisson
formula, graph comparison, empty-interval witness, uniform corrector, and
full-generator floating diagnostics. The new joint checker uses only SymPy
and the standard library.

Its exact checks cover 10 closed-block cross-matrix comparisons, 12 harmonic
quadratic-energy examples, 36 reservoir cases including 30 full-model inverse
comparisons, three heterogeneous comparator systems, and symbolic count-row
and half-line identities. The closed-block comparison certifies the entire
count-function quadratic form in each tested case through positive leading
minors after removing its constant mode. The energy examples are finite
examples, not an exhaustive proof for arbitrary pair coefficients.

[Joint verifier](joint_limit/verify_joint_crossover.py),
[exact results](joint_limit/joint_crossover_results.json), and
[separate checker review](joint_limit/EXACT_CHECKER_REVIEW.md).

Exact finite checks support the arbitrary-size written proofs. Floating
spectrum and Poisson residual checks are separate diagnostics. Earlier
full-generator diagnostics include 30 cases up to 18 sites, or 262144 states.

## Dependencies, prior work and remaining questions

The preceding [uniform gap note](glass_uniform/UNIFORM_GAP_COMPARISON.md)
proves a weaker gap at every positive rate on more general connected graphs,
including a product-equilibrium infinite-volume extension. The sharper
crossover here is proved for the chain. The preceding
[corrector note](glass_corrector/UNIFORM_FAST_SWAP_CORRECTOR.md),
[witness note](glass_numerics/FINITE_RATE_WITNESS_AND_NUMERICS.md), and
[fast-limit note](glass_fast_limit/FAST_SWAP_EAST.md) are retained as explicit
dependencies.

The comparator, empty-set duality, reservoir exchange paths, block
comparison, and reversible Poisson methods have established antecedents.
Relevant primary sources include
[Cancrini, Martinelli, Roberto and Toninelli](https://doi.org/10.1007/s00220-010-1038-3),
[Hartarsky, Martinelli and Toninelli](https://arxiv.org/abs/2006.01426),
[Filmus and Mossel](https://arxiv.org/abs/1507.02713), and
[Kipnis and Varadhan](https://www.numdam.org/article/AST_1985__132__65_0.pdf).
[Gutiérrez, Garrahan and Jack](https://arxiv.org/abs/1901.07797) study swaps
of softness variables; this package exchanges excitations. A targeted
comparison does not establish mathematical priority.

The next substantive questions are the regime `epsilon << c`, exact
crossover prefactors or scaling functions, and formalizing the remaining
probabilistic and spectral bridges. The previously missing joint crossover
order and uniform relative-error criterion have written proofs in this
version. Their relation to molecular liquids requires additional physical
assumptions and evidence.

[Current exploration and review record](JOINT_EXPLORATION_AND_REVIEW.md).
The [earlier exploration record](EXPLORATION_AND_REVIEW.md) documents the
previous stage and is retained as historical provenance.
