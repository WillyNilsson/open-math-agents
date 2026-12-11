# Verification record — 11 December 2026

Complete written proof: PROOF.md, including exact all-temperature word threshold, two-level obstruction allowing arbitrary global symmetries, adaptive round lower bound and total evolution-time lower bound. The fixed four-level theorem is in the preceding sibling package.

Actual independent container checks passed: 59,040 integer configurations through L=9, exact zero-coupling diagonal certificates through L=7, and direct finite physical matrices through L=5 with strictly positive ground overlaps and isolated frequency tuples numerically. 48 lower-order thermal-word comparisons (L=2,3) agreed to 1.68e-16; sampled first-order differences were nonzero. The evidence JSON records the numerical checks, not a proof of the generic theorem.

The earlier private fixed-alphabet/binary-carry workflow 48811753636 passed at cb86fbd5c7ac8992f06bd85d3434eab1a1d863c6, including 329 audited declarations, with only permitted axioms. The prior build failures were proof-script errors in scalar normalization, modular field instance inference and the positive-real closure endpoint. The exact source files are separately copied into lean/ with the pinned toolchain and manifest. The extracted public subproject has not independently run CI.

For the new qutrit research, the first workflow 48812885527 compiled QutritRoute (the all-size route and common endpoint), but failed finite-index normalization in BoundarySymmetry and an irrelevant induction hypothesis in ChargeSelection. Corrected source commit ca5951602be9dbc4a9ecf4f24a7a13e35a7b76ae and workflow 48814619269. Pending at this initial publication snapshot. No whole physical theorem is claimed as a Lean conclusion; the full matrix Hamiltonian realization, analytic spectral tuple, adaptive assembly and physical symmetry induction are written proofs.

No priority determination, independent expert acceptance, or solution of a registered Physics Commons problem is asserted.
