# Research continuation record, 11 December 2026

Willy Nilsson directed and authorized this work. ChatGPT performed the derivation, implementation, formalization, literature search and internal reviews. The prior source was `f405efe84b5e2d7d19c2c24b8bb0fbbfd9351fe7`; the new formal source is `218e918a72199090028be41cbbe7aad8a7308823`.

## Completed target and strengthening

The previous package had a complete written exact-affinity range and a written centered-log extension. This continuation formalized both. Independent work streams proved strict scalar Jensen and continuous two-atom interpolation; actual diagonal faithful-state logarithms, roots and ordered moments; and the weighted-block/actual Gibbs/spectral-extrema machinery. The root joined scalar necessity and actual matrix realization into an equivalence covering every real data triple and every degenerate case.

The constructive interpolation strengthened the original arbitrary-dimension written argument: two squared-gap atoms, each represented by a swapped binary block, suffice for every allowed value. Thus dimension four is fixed throughout. This gives an exact three-statistic realization for any arbitrary finite faithful pair. The construction preserves faithfulness at the upper endpoint's zero-gap atom. It makes no claim to preserve the entire statistical model.

The joined range was reviewed independently for the ordering of A,M,J4, actual moment definitions, strict endpoint, trace normalization and zero cases. A development import-path discrepancy was caught and resolved by a fresh final build against the manifest-locked scalar outputs.

## Exploratory Chernoff connection

The earlier work established affinity, which is the Petz overlap at order one half. The next question was whether the same spectral-width control holds for every order and hence for the Chernoff minimum. The direct Hilbert route uses explicit binary preparation and Lieb joint concavity. Its scalar endpoint reduces to a convexity calculation for t log(sinh(tx)/t), with second-derivative numerator N satisfying N′(u)=4u sinh²u. This endpoint inequality, all closed order endpoints and an equality case were also formalized in two additional Lean modules.

A second route uses Stahl's positive representing measure for the log-interpolated partition function Z(s). Golden–Thompson compares this intermediary to the actual Petz overlap. This proves the stronger width bound and sharp Gibbs consequence. Independent reviews checked the primary theorem's support, the continuous-measure scope, normalizations, constants and equality examples. Exact counterexamples show that the stronger centered numerator cannot survive the order minimization, and that the Petz exponential-sum distribution itself need not have the narrower logarithmic support.

The full quantum argument is a written proof using cited established theorems. The scalar certificate is not presented as a Lean certificate for Lieb, Stahl, Golden–Thompson or the entire quantum argument.

## Literature finding that changes attribution

An adjacent-terminology search found the exact scalar bound in Takayuki Furuta's 2004 generalized Kantorovich results. Theorem 1(ii)/Remark 1 identify the minimum constant at order one half; Theorem 3(ii) applies to positive operators and gives the general-measure version directly. The manuscript now includes the exact parameter correspondence and an alternative short proof through that prior result.

Consequently, no new scalar inequality is claimed. The quantum bounds follow by combining prior mathematics. The explicit quantum formulations, the derivation and the formalization are recorded here, while first-proof status and broader priority remain unresolved. The 2011 paper's conjecture statement is directly verified; its appearance there does not establish that it was still open in December 2026.

## Evidence boundaries

The new local total is 15 proof modules and 180 audited named declarations, including definitions and lemmas, with zero warnings and only the three standard Lean axioms. The hosted aggregate has 20 stages and 133 frozen inputs. Published proof files, portable runners, local receipts and primary-source comparisons are retained.

The registered PC-3084 result was previously accepted by Physics Commons as Audited. The continuation and Chernoff note are submitted separately for assessment. Internal AI review, successful formal compilation, venue acceptance and scientific priority are distinct evidence.

## Hosted completion

GitHub Actions run 48797896112 completed successfully at source `218e918a72199090028be41cbbe7aad8a7308823`. The downloaded artifact was checked against its GitHub SHA-256 digest; all 20 stage receipts, all 133 frozen input files and all five new package audits were validated. The 15 new proof modules account for 180 named declarations, all audited, with no unexpected axioms or Lean compiler warnings. Documentation and prior-art records were updated after this build without changing the frozen proof inputs.
