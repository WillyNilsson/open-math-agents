# Verified weak-swap and end-to-end finite-model continuation

11 December 2026. Project direction: Willy Nilsson. Research, mathematical
proofs, formalization, verification code and writing: ChatGPT, GPT-6 Astra Pro.

Both clean GitHub workflows passed at source commit
[`6349163d5453a09a714df7876b2bf3222d2d56fd`](https://github.com/WillyNilsson/open-math-agents/commit/6349163d5453a09a714df7876b2bf3222d2d56fd)
on branch `research/finite-swap-glass-20261211` in
`WillyNilsson/open-math-agents`. The research review is
[PR #1](https://github.com/WillyNilsson/open-math-agents/pull/1).

The evidence was downloaded and checked locally after the runs completed.
This receipt reports observed workflow and kernel results. It does not
report external scientific acceptance or certify mathematical priority.

## Clean workflow results

| Check | Result | Run | Job | Artifact |
|---|---|---:|---:|---:|
| Seven research reproducibility programs | PASS | [48830125988](https://github.com/WillyNilsson/open-math-agents/actions/runs/48830125988) | 150141946904 | 16547137613 |
| Lean build and exhaustive theorem/lemma axiom audit | PASS, 183 declarations in 16 modules | [48830125343](https://github.com/WillyNilsson/open-math-agents/actions/runs/48830125343) | 150141944683 | 16545674483 |

Both artifacts identify the same tested commit. The Lean workflow checked
the pinned mathlib revision and unchanged dependency lock before building.
The research workflow records its commit, Python/dependency versions,
return codes, source hashes, log hashes and result hashes.

## Downloaded artifact integrity

| Artifact | Archive bytes | Verified archive SHA-256 |
|---|---:|---|
| Research | 23,980 | `49cc515847477aa30ccbffbc4bc9d834c4469a587736c54c16a6ecaf5ad0deec` |
| Lean | 7,180 | `3d77b4f5910384884cc5227cd33e9710412dcf87b1ec5bf4fa73cb64a62d1b53` |

Archive digests matched GitHub's artifact metadata. The extraction rejected
paths outside the chosen destination. Every checker source hash matched the
corresponding submitted program, and every numerical log/result hash matched
the downloaded bytes. All 22 hashes in the Lean audit matched the submitted
modules, root import, toolchain/dependency files, audit program and generated
exhaustive axiom query.

The retained evidence is separated from older receipts so earlier records
continue to refer to their own original outputs:

- [Research summary](round5_research/verification/verification_summary.json).
- [Cluster-start exact-check output](round5_research/verification/weak_swap_verify_cluster_start_witness.txt).
- [Complete Lean declaration/axiom/hash report](round5_lean/lean-verification.json).
- [Kernel axiom output](round5_lean/axioms.log).
- [Clean build log](round5_lean/build.log).
- [Generated exhaustive axiom queries](round5_lean/AxiomAudit.lean).
- [Machine-readable integrated receipt](WEAK_SWAP_ACTIONS_RECEIPT.json).

## Lean result and exact scope

Toolchain: **Lean 4.35.0**. Mathlib revision:
`56a005855ea17e0b0958f73ec801ae140b0a1679`. Transitive revisions are pinned.

The audit enumerated all **183** public theorem and lemma declarations in
all **16** source modules. It accepted only `propext`, `Classical.choice`
and `Quot.sound`. No declaration depended on a nonstandard axiom. Source
scanning also rejected unfinished proofs, custom axioms, unsafe/native
decision shortcuts and unaudited private theorem declarations.

Two final results now connect actual finite transition rules, equilibrium
laws, Poisson equations, variances, generator flows, integrability and the
normalized improper correlation integral:

\[
\tau_N^{\rm count}=\frac{1-(1-c)^N}{c},\qquad N\ge1,\quad0<c<1,
\]

\[
\tau_n^{\rm reservoir}=n+\frac{(n-1)(2n-1)}{6\epsilon},
\qquad n\ge1,\quad0<c<1,\quad\epsilon>0.
\]

The first is the explicitly defined averaged count chain. The second is
the full binary-configuration reservoir-plus-swaps process. Both are proved
in the generator-semigroup formulation. The full East-plus-swap crossover,
cluster-start bulk passage, singular averaging limit, uniform corrector
bounds and full-model density envelope remain written arguments. A separate
probability space of sample paths is not constructed.

The generic spectral flow is derived from the actual operator. Its initial
condition, semigroup and ODE are proved; a uniqueness theorem characterizes
every globally differentiable solution of that ODE. Zero modes are handled
through the actual Poisson equation, without an inverse on the full singular
operator.

## Research checks

All seven programs completed with return code zero. They cover the earlier
rapid count formula, graph comparison, empty-interval witness, uniform
corrector, full-generator floating diagnostics, joint crossover/error
identities and the new cluster-start witness.

The new checker passed 32 exact finite expectation/covariance/energy cases,
4,096 birth-increment comparisons, 3,076 exchange-increment comparisons and
24 exact independent full-model Poisson comparisons. The increment totals
include four tested rational densities. It also checked the geometric
moments, bulk coefficients and universal constant symbolically. The new
thermodynamic boundary argument is a written proof, not a conclusion inferred
from these finite checks.

The subsequent documentation/evidence update preserves the tested formal
sources, checker programs, dependency files and workflows. The receipt always
names the tested source commit explicitly; a later metadata commit should
not be confused with a second build of the scientific sources.
