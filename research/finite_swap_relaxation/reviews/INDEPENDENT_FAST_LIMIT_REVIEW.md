# Independent semantic review of the actual fast-swap limit

Reviewer: ChatGPT agent `count_variational_bridge`. Project direction: Willy Nilsson.

## Verdict

The three actual-model modules reviewed below have a mathematically complete route to the claimed fixed-size fast-swap limit and the stated existential `C/epsilon` error bound. I found no missing mathematical premise, circular assumption of the target limit, incorrect rate normalization, or mismatch between the actual model and the finite-dimensional operator theorem.

This is a semantic/model review, separate from the root agent's compiler and CI checks. The initial review preceded compilation of the three actual-model modules. The addenda below record the final proof-only repairs, their source-integrity checks, and successful local compilation of all five new modules. The final semantic verdict applies to the source hashes in the final addendum. Integrated CI evidence remains a separate record supplied by the root agent.

## Source snapshot reviewed

| Source under `round8/model_lean/FiniteSwap/` | SHA256 |
| --- | --- |
| `ConfigurationCountFibers.lean` | `bb447bf71961f26053416b9a1bbaacd6d2d2e5784b7cc5d7bdb1132c9a76231e` |
| `ConfigurationExchangeKernel.lean` | `c147f45a2f0945d3efac14828f958566b9d261980501946696110a2c661adde0` |
| `FullEastFastLimit.lean` | `75484dbdb92884606fa147995e77735d6707b9b0af183a0525fefadf16011fc8` |

The reviewed imported bridge sources are:

| Source under `round8/fast_limit_lean/FiniteSwap/` | SHA256 | Local compiler result |
| --- | --- | --- |
| `FastRateLimit.lean` | `e8fafb53f3dffdbf6ceab97b76a6d18121d3b47aa7cacd3f14f1564b964b7065` | Exit 0, no warnings |
| `CountHarmonicOrthogonality.lean` | `6f21c8ce9a9bee133163a823bbd21edca8279766a26016c9f465f9c01b895fc5` | Exit 0, no warnings |

## Model and rate convention

The actual generator definitions in `Configuration.lean` and `FullEast.lean` were checked directly. There are `n=N+1` physical sites. Site zero has the Bernoulli heat-bath reservoir; every interior heat-bath update is multiplied by the occupation of its left neighbor. Each adjacent exchange contributes exactly `epsilon * (f(swap eta)-f eta)`. Thus the difference of the full negative-generator conjugates at rates one and zero is exactly the unit exchange operator `B`; it contains neither a residual reservoir term nor a facilitated-update term.

`configurationEastFlow` is the previously defined square-root conjugation of the spectral flow of the actual full generator. `configurationEastIAT` is its centered total-count correlation integral divided by the actual count variance. The new final statements use these definitions directly.

## Count fibers and the exchange kernel

The cardinality of the true Boolean fiber is the actual natural count; the false fiber cardinality follows by complement. Equal-count configurations consequently admit matching equivalences of both Boolean fibers. `Equiv.ofFiberEquiv` supplies a coordinate permutation `p` with `xi ∘ p = eta`, which has the correct orientation for the subsequent invariance argument.

The set of permutations preserving an observable is a submonoid. The multiplication convention is consistent: `eta ∘ (p*q)` becomes `(eta ∘ p) ∘ q`. Adjacent-swap invariance includes the generating adjacent transpositions, so mathlib's closure theorem gives invariance under every coordinate permutation. The equal-count permutation therefore proves constancy on actual count fibers. Factoring through the natural count yields a function on all natural numbers, with arbitrary values outside the attainable count range doing no work.

The unit exchange quadratic form is one half the sum of actual product expectations of squared swap differences. It is nonnegative. At physical density `0<c<1`, every configuration has strictly positive product weight. Hence a zero quadratic form forces every adjacent-swap difference to vanish pointwise. Combining this with the preceding count-fiber argument proves that every exchange kernel vector is the weighted image of a count function. The converse follows from the separately proved preservation of count under each actual adjacent swap.

## Residual orthogonality and corrector existence

The harmonic count trial is `h(eta)=n H_{K(eta)}`. The imported orthogonality theorem is derived from the exact actual-model count energy by polarization, then the harmonic forward difference and the binomial Stein identity. It is stronger than merely matching this one trial's covariance and energy: the residual `f-Ah`, with `A=H(0)`, is orthogonal to every count function.

The kernel characterization transfers this result to orthogonality against the whole kernel of the actual symmetric exchange operator. Finite-dimensional symmetry identifies the orthogonal complement of that kernel with the actual range of `B`. Therefore an exchange corrector `w` with `Bw=f-Ah` exists. This step proves corrector existence; it does not take it as a new physical assumption.

Swaps annihilate the count trial, so `H(epsilon)h=Ah` for every rate. The same corrector consequently satisfies `H(epsilon)h=f-Bw` for all rates. It is fixed before `epsilon` is universally quantified, as required for both the squeeze theorem and the all-positive-rate error bound.

## Quantitative comparison and normalization

The full quadratic form dominates `epsilon` times the exchange form because their difference is the nonnegative rate-zero East form. This is the domination used by `FastRateLimit.lean`. For positive `epsilon`, the generic theorem gives the actual integrable-correlation estimate

\[
0\le I(\epsilon)-\langle f,h\rangle
\le \langle w,Bw\rangle/\epsilon.
\]

The previously proved harmonic pairing is

\[
\langle f,h\rangle=n(1-c)[1-(1-c)^n],
\]

and the actual count variance is `v=n c(1-c)>0`. Division therefore gives the stated IAT limit

\[
\tau(\epsilon)\longrightarrow \frac{1-(1-c)^n}{c}
\]

and a nonnegative finite constant `C=inner w (B w)/v` with

\[
0\le \tau(\epsilon)-\frac{1-(1-c)^n}{c}\le C/\epsilon
\quad(\epsilon>0).
\]

The scaling in the final proof is correct: dividing the unnormalized error bound by `v` changes its coefficient to `inner w (B w)/v`, with no additional rate or density factor.

## Scope and edge cases

The final quantifier order fixes arbitrary natural `N` and density `0<c<1`, then obtains one finite `C` valid for every positive swap rate. It asserts no uniform bound on `C` as `N` grows or `c` approaches an endpoint. It also asserts no joint thermodynamic, dilute, or rate limit. The limit's all-real domain causes no issue: only eventually positive rates are used by the squeeze proof.

The one-site case `N=0` is included consistently. There are no exchange edges, the exchange operator is zero, the harmonic residual is zero, and the IAT is exactly one. The excluded endpoint densities would have zero count variance and would invalidate the strictly positive weight conjugation, so their exclusion is essential to the stated normalized theorem.

No source in the reviewed new modules introduces `sorry`, `admit`, an axiom declaration, `unsafe`, or `native_decide`. Final kernel/CI verification remains a separate recorded gate.

## Addendum: compiled count-fiber repairs

The repaired `ConfigurationCountFibers.lean` was reread and reviewed at SHA256 `98605763aa514b85659013562ddfa1ea1ca90d619ac06822cad746a9ab4be1a1`. Its local `.compile.json` records exit code 0 and 29.46 seconds for this exact source hash.

The repairs replace the first cardinality proof with `Fintype.card_subtype` followed by the indicator-sum identity `Finset.sum_boole`, and make the local permutation-invariance submonoid construction explicit. The product closure proof now composes `hq (xi ∘ p)` with `hp xi` directly. Both changes preserve the mathematical argument. No theorem statement, assumption, definition, or conclusion changed.

As a source-integrity check, reversing precisely those two proof-block replacements in memory reproduces the initial reviewed SHA256 `bb447bf71961f26053416b9a1bbaacd6d2d2e5784b7cc5d7bdb1132c9a76231e`. The semantic verdict therefore applies to the repaired and successfully compiled count-fiber source. No Lean source was edited during this review.

## Addendum: monotonicity and the direction of convergence

The new residual squeeze and limit theorem establish convergence from above with a `C/epsilon` error. These facts alone do not imply that a generic family covered by `FastRateLimit.lean` is monotone: that generic theorem assumes domination at each rate, not ordering between two different rates.

For the actual East model, the separately proved `configuration_east_iat_antitone_rate` in `FullEastRateComparison.lean` supplies exactly the missing ordering. At fixed physical size and density, its premises `0<e1` and `e1≤e2` give `IAT(e2)≤IAT(e1)`. It derives this from monotonicity of the actual full quadratic form in the exchange rate and the actual Poisson comparison. Together with the new result, the actual IAT is nonincreasing and converges from above to `[1-(1-c)^n]/c`, with the proved fixed-parameter error estimate.

The verified claim is **nonincreasing**, not strict decrease at every increase of the rate. Strict decrease is neither required nor supplied by the existing theorem; the one-site case has constant IAT equal to one. No additional monotonicity theorem or modification to the frozen sources is needed.

## Final addendum: exchange energy and IAT normalization repairs

The final repaired sources were reread and checked against the initial reviewed snapshots:

| Source | Final SHA256 | Local compilation |
| --- | --- | --- |
| `ConfigurationExchangeKernel.lean` | `12978da5f81daa1a42cbc79aad8ac7250dd7a47beed714f014e62b3794462128` | Exit 0, 37.67 seconds |
| `FullEastFastLimit.lean` | `298b2abef85e121dcdd5bab2e630e19f52092b524fcb388c5281136dba4aceb2` | Exit 0, 29.97 seconds |

The exchange-energy repair splits the existing rewrite sequence and explicitly unfolds `configurationEastOperator`, `LinearMap.coe_mk`, and `AddHom.coe_mk` before applying the already proved full and reservoir Dirichlet identities. This exposes the same negative-generator expression already present in the operator definition. It changes no mathematical quantity or rate normalization.

The final IAT normalization repair changes only the rewrite sequence from `[hvar, sub_div, hp, hvalue]` to `[hvar, hp, ← hvalue, sub_div]`. The revised order first identifies the exact harmonic pairing, replaces the scalar limit by that pairing divided by the actual variance, and then distributes the division over subtraction. The established normalization identity and the final bound are unchanged.

Reversing exactly the exchange proof-block replacement in memory reproduces the initially reviewed SHA256 `c147f45a2f0945d3efac14828f958566b9d261980501946696110a2c661adde0`. Reversing exactly the normalization rewrite line reproduces `75484dbdb92884606fa147995e77735d6707b9b0af183a0525fefadf16011fc8`. These checks confirm that **no theorem statement, assumption, definition, or conclusion changed** in either repair. The semantic verdict remains unchanged.

All five new source modules now have successful local compiler records at these final hashes:

| Module | Final SHA256 |
| --- | --- |
| `ConfigurationCountFibers.lean` | `98605763aa514b85659013562ddfa1ea1ca90d619ac06822cad746a9ab4be1a1` |
| `ConfigurationExchangeKernel.lean` | `12978da5f81daa1a42cbc79aad8ac7250dd7a47beed714f014e62b3794462128` |
| `CountHarmonicOrthogonality.lean` | `6f21c8ce9a9bee133163a823bbd21edca8279766a26016c9f465f9c01b895fc5` |
| `FastRateLimit.lean` | `e8fafb53f3dffdbf6ceab97b76a6d18121d3b47aa7cacd3f14f1564b964b7065` |
| `FullEastFastLimit.lean` | `298b2abef85e121dcdd5bab2e630e19f52092b524fcb388c5281136dba4aceb2` |

`FullEastFastLimit.lean` reports two nonfatal lint warnings about the unnecessary use of `<;>` in its final division rearrangement. They do not prevent successful compilation. No warning-free integrated-project claim is made. The project root records the final integrated build and CI evidence separately.

The final-source review is complete for the five hashes above. No Lean source was edited during this review.
