# Verification receipt: all-rate crossover and formal endpoints

12 December 2026. Project direction: Willy Nilsson. Research, proofs,
formalization, code and writing: ChatGPT, GPT-6 Astra Pro.

**Both clean GitHub Actions workflows passed at tested source commit
`bad94ee1db64953f85466b5e2ed9db117d634781`.** Both archives were independently downloaded;
their lengths and SHA256 digests match GitHub's metadata. Source, log and
result identities were checked against the exact tested Git tree.

| Check | Result | Run |
|---|---|---|
| Lean 4.35.0 clean build | PASS, 33 modules | [48992286683](https://github.com/WillyNilsson/open-math-agents/actions/runs/48992286683) |
| Exhaustive public theorem/lemma axiom audit | PASS, 341 declarations | Same Lean run |
| All sixteen reproducibility programs | PASS | [48992286239](https://github.com/WillyNilsson/open-math-agents/actions/runs/48992286239) |

## Formal scope and source identity

The three new modules add 34 declarations. ProtectedMarker and
ProtectedMarkerSeeds prove the actual integer-lattice recursion, full
two-buffer isolation, distinct original-seed growth, causal truncation,
and the floor(log_2 s)+2 lower bound for every pivotal facilitated birth.
FullEastDensityEnvelope proves an explicit affine dilute error bound,
the actual fixed-size density limit, and the exact supremum over physical
densities. It assumes no density monotonicity or positive-density maximizer.

The project retains its actual generator-to-integral bridges, geometric
bounds, rate comparison, fixed-size fast-swap limit and C/epsilon error.
The declaration count includes intermediate and generic results.

The audit derives the complete declaration list, including qualified
structure-namespace theorem names, and invokes Lean's axiom printer for
every entry. Only propext, Classical.choice and Quot.sound appear. Source
screening rejects sorry, admit, declared axioms, unsafe, native_decide,
opaque declarations and private theorem declarations. The downloaded
axiom log was compared against the entire source-derived theorem set.

All 39 source/configuration/generated-audit hashes were verified.
AxiomAudit.lean was reconstructed from sorted declarations and matched
the CI hash. Mathlib is pinned to
`56a005855ea17e0b0958f73ec801ae140b0a1679`; CI checks that revision and
the transitive dependency manifest. Nonfatal style/deprecation warnings
in older modules do not prevent the build or axiom audit from passing.

The stochastic probability, renewal, covariance, conditional energy and
block estimates remain written mathematics. The external intrinsic-East
asymptotic is credited literature, not an added Lean axiom. Full process
averaging and size-uniform error estimates retain their written scope.

## Reproducibility and analytic scope

All sixteen programs passed under pinned Python dependencies. Sixteen
checker-source, sixteen transcript and sixteen result-file hashes were
verified. The current result copies are the successfully executed artifact
files. Historical evidence remains in its earlier folders.

The new finite-hierarchy checker covers 742400 configurations, 3261696
enabled births, 2890496 swaps including 2093120 crossing-buffer swaps,
and 1023408 coordinate pairs. It includes exact covariance tests at
actual theorem thresholds through N=5856. The new growing-cutoff checker
covers 2082 complete local windows, sixteen certificate-growth depths,
sixty rational moment cases, sixty-three dyadic densities and universal
symbolic identities. Independent internal reviewers reproduced both
frozen result files byte for byte before the clean workflow run.

The universal proofs establish a finite hierarchy at every fixed algebraic
scale and a uniform all-rate logarithmic profile under Nc^4>=4. Finite
checks support those proofs; they do not prove the unbounded statements
by extrapolation. Multiplicative-sharp crossover bounds, finer intrinsic
corrections and optimal size thresholds remain separate questions.

## Downloaded archives

| Artifact | ID | Bytes | SHA256 |
|---|---:|---:|---|
| Lean evidence | 16623904380 | 11189 | `5b89feef22b7c27de5b6c1dd8d610786c2525bf0b8d9dd459c5404c3c3c575f3` |
| Research evidence | 16623839602 | 74807 | `58c044f3e26cd8586a4bc896a4485f6241729d004820bf61166bceb578ae4f2a` |

The identity check covers 58 exact Git
source, configuration and workflow files. The [JSON receipt](ALL_RATE_DENSITY_MARKER_ACTIONS_RECEIPT.json)
records every retained evidence hash and the complete checked source list.

## Publication boundary

The follow-up publication commit adds evidence, receipts, the package
manifest and documentation updates. All mathematical Lean sources,
executable Python sources, dependencies and workflows are preserved from
the tested commit. The final ZIP is compared with the publication Git
tree; its comment identifies the tested and publication commits, and its
manifest covers every project file except its own hash plus both workflows.

ChatGPT performed the research, proofs, formalization, implementation and
writing. Willy Nilsson directed the work. AI-agent reviews are internal
verification. This package makes no mathematical-priority, external-
acceptance or molecular glass-transition landmark PC-911 completion claim.
