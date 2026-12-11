# Verification status at initial publication

The written statements in the two research notes include complete lower and upper arguments in their specified model classes. They have not yet been independently peer reviewed. No novelty priority or acceptance is asserted.

## Numerical diagnostics

The ring workflow passed, including 585 exhaustive short words at N=4, 73 independent direct-matrix comparisons, 3,000 thermal word comparisons, maximal witness contrast for N=4,6,8,10,12, and four example signed graphs. The isospectral single-probe workflow passed for m=1,2,3,4,5,8,11,16, including 3,200 thermal arbitrary-word comparisons. These are floating-point diagnostics, not proofs of universal quantifiers.

## Formalization scope

The initial public package is the analytic proofs and reproducible scripts. Companion Lean formalization is maintained separately. At this snapshot the actual ring finite-matrix word, cut-gauge, support and matching witness proofs, the finite thermal algebra, the Fourier cancellation, and the finite-dimensional reachable-space arguments have formalization targets. Earlier independent finite-correlation compression and four-point matrix modules passed compilation and axiom audits (235 and 248 declarations including dependencies respectively); that does not verify the new physical hierarchy. The new ring and Fourier build corrections are pending at the initial publication snapshot. Do not equate the complete written proof with a completed Lean audit.

The public scripts are independent of any benchmark checker or gated input. See log.md for the development and limitations.
