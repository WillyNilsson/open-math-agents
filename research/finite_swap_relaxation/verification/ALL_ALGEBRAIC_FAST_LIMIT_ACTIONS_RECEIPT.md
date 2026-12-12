# Verification receipt: all algebraic scales and the actual fast-swap limit

12 December 2026. Project direction: Willy Nilsson. Research, proofs,
formalization, code and writing: ChatGPT, GPT-6 Astra Pro.

**Both clean GitHub Actions workflows passed at tested source commit
`1eff63954362d7b782f5e4f25bc6ebe3024fd2c2`.** Both archives were independently
downloaded; their lengths and SHA-256 digests match GitHub's artifact
metadata. Source, log and result identities were checked against the exact
tested Git tree before the package was assembled.

| Check | Result | Run |
|---|---|---|
| Lean 4.35.0 clean build | PASS, 30 modules | [48987509572](https://github.com/WillyNilsson/open-math-agents/actions/runs/48987509572) |
| Exhaustive public theorem/lemma axiom audit | PASS, 307 declarations | Same Lean run |
| All fourteen reproducibility programs | PASS | [48987509536](https://github.com/WillyNilsson/open-math-agents/actions/runs/48987509536) |

## Formal scope

The new final actual-model declarations are
`configuration_east_iat_fast_swap_limit` and
`configuration_east_iat_fast_swap_error_bound`. For each fixed physical
size n>=1 and density 0<c<1 they prove

\[
\lim_{\epsilon\to\infty}\tau_n(c,\epsilon)=\frac{1-(1-c)^n}{c},
\]

\[
\exists C=C(n,c)\ge0\quad\forall\epsilon>0:\qquad
0\le\tau_n(c,\epsilon)-\frac{1-(1-c)^n}{c}\le C/\epsilon.
\]

The five new modules derive actual count-fiber connectivity, the exact
exchange kernel, harmonic residual orthogonality, corrector existence,
Poisson solvability and time-integrability. The final statement assumes
only the physical size and density restrictions. The code uses n=N+1,
including the one-site case. The earlier theorem supplies nonincreasing
rate dependence, so the limit is approached from above.

The formal development also retains the two exact averaged-count and
reservoir formulas, the actual full-East geometric IAT bracket, convexity
and the supporting finite-operator identities. Its 307 theorem/lemma
declarations include intermediate results; this is not a count of separate
research discoveries.

The audit derives the complete declaration list from all thirty modules
and invokes Lean's axiom printer for every entry. Only the standard axioms
`propext`, `Classical.choice` and `Quot.sound` appear. Source screening rejects
`sorry`, `admit`, declared `axiom`, `unsafe` and `native_decide`, together
with opaque or hidden theorem declarations. The independently downloaded
axiom log was compared against the entire source-derived theorem set.

All 36 source/configuration/generated-audit hashes were verified.
`AxiomAudit.lean` was reconstructed from the sorted declaration names and
matched the hash generated in CI. The retained copy is under `round8_lean/`.
The pinned mathlib revision is
`56a005855ea17e0b0958f73ec801ae140b0a1679`; CI checks the installed revision
and rejects modifications of the pinned transitive dependency manifest.
The build has nonfatal style/deprecation warnings; compilation and the
axiom audit both pass.

Full stochastic-process averaging, the protected-marker crossover proofs,
explicit corrector coefficients and size-uniform error estimates are outside
the current formal coverage. The new C/epsilon theorem is at fixed n,c.

## Reproducibility and written-proof scope

All fourteen programs passed under Python 3.12.16 and the versions pinned
in `requirements.txt`. Fourteen checker-source hashes, fourteen transcript
hashes and fourteen result-file hashes were verified. Current output copies
are the exact successfully executed artifact files; historical evidence
remains in its earlier folders.

The new finite fourth-marker checker verifies 360446 configurations,
1638400 enabled births, 1458177 oriented swaps, 64 rational finite cases,
12 larger covariance cases through N=1920, and every transition contribution
at N=80,c=1/4 through exact paired-word moment propagation. A fourteen-state
automaton and exact vector annihilator prove the no-marker generating
function for all lengths. Three Bernstein certificates prove the polynomial
positivity bounds needed for the finite covariance argument.

The general hierarchy checker verifies 12288 isolation pairs, 62761
exhaustive below-threshold seed windows, 21 sharpness cases through cutoff
2047, 8190 renewal future words and exact constants through cutoff 16.
Its arbitrary-cutoff isolation and interval-growing argument is a written
proof, not an extrapolation from these finite computations.

Together with the reviewed conditional energy and boundary arguments,
the completed written statements cover finite Nc>=20, epsilon>=c^4 and
every fixed algebraic lower exchange scale in bulk. The latter takes the
volume limit at each fixed c,epsilon, with constants depending on the
exponent. No existence of thermodynamic limits is assumed. The finite and
bulk statements have separate independent internal mathematical reviews.
Their frozen exact results were also independently reproduced byte for
byte before the clean workflow run.

## Downloaded archives and source identity

| Artifact | ID | Bytes | SHA-256 |
|---|---:|---:|---|
| Lean evidence | 16622825698 | 10138 | `7b3faac8d700974a6c15337b5a62826e8e6d3b6e9d3052e86443e94dac2b0f6a` |
| Research evidence | 16622700716 | 61195 | `ad68825a5d5431e7bc2ef835e4debe2db214c10c541fd108d6e328161d1d9ffa` |

The identity verification checked 53 exact Git source,
configuration and workflow files. The accompanying
[machine-readable receipt](ALL_ALGEBRAIC_FAST_LIMIT_ACTIONS_RECEIPT.json)
records all evidence hashes and the complete checked source list. Local
file bytes are compared with the tested tree's Git blob identities as well
as the SHA-256 values recorded within the artifacts.

## Publication boundary and credit

The follow-up publication commit adds the verified evidence, receipts,
manifest and final documentation clarifications. Its comparison with the
tested commit preserves all mathematical Lean sources, executable Python
sources, dependencies and workflows. The final ZIP is built from and checked
against the exact publication Git tree. Its comment identifies both the
publication commit and tested source; its manifest covers every project
file except its own self-hash and also covers both workflows.

ChatGPT performed the mathematical research, proofs, formalization,
implementation and writing. Willy Nilsson directed the work. The separate
AI-agent reviews are internal verification, not external peer review.
Mathematical priority, external acceptance and the molecular glass-transition
landmark PC-911 are not established by this package.
