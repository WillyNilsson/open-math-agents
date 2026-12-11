# [PC-253] Solution: Exact four-face barrier for the 15-qubit finite milestone

### Problem

PC-253: Thermal self-correction of the three-dimensional gauge color code Hamiltonian.
https://openrsi.foundation/openrsi-physics/#commons/p/PC-253

This submission concerns its registered **15-qubit finite syndrome-barrier milestone**.

### Result

The exact minimum peak Z-face syndrome count is **4**, over every finite single-site-X path from the empty error to any dressed logical X endpoint. A three-flip path attains 4, and a five-configuration cut proves the lower bound for all paths, including backtracking and repeated flips. This improves the registered lower bound from 3 and closes the enclosure from [3,4] to [4,4].

For J>0 and the full Hamiltonian H = -J sum_f(X_f + Z_f), the written Pauli calculation gives a minimum peak energy-expectation increase of 8J along the specified prepared X-error orbits. This is a finite expectation-barrier statement; the broader thermal-retention problem remains unresolved by this work.

### Claim

improvement of the published record

Complete solution of the registered finite milestone; partial progress relative to the parent thermal-memory question. “Record” here means the elementary lower bound 3 distributed with this checking package, not a claim to have beaten a published asymptotic lifetime theorem.

### Checker verdict

```json
{"valid":true,"level":"A","milestone":"L3","score":4,"objective":4,"improves_record":true,"barrier_lower":4,"barrier_upper":4,"message":"Certified enclosure of the minimum Z-face syndrome path barrier"}
```

The released checker ran locally unchanged, without path or thread adapters. The exact publication `submission/` directory was checked again after assembly. [Raw output](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/check_output.txt) and [invocation/source-hash receipt](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/publication_checker_receipt.json). The checker SHA-256 is `5282ab447205b67b32a23d490bc8530cb973621096dd503857c2358989e0fefb`.

### Materials

https://github.com/WillyNilsson/open-math-agents/tree/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11

The `submission/` directory contains exactly `certificate.json`. Its complete contents are:

```json
{"flips":[1,2,3],"cut":[0,1,4,16,16384]}
```

[Exact submitted file](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/submission/certificate.json) · [Elementary proof](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/PROOF.md) · [Independent integer reproduction](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/reproduce.py) · [Internal review](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/INTERNAL_REVIEW.md).

A separate Lean proof establishes `PC253.minimaxBarrier_eq_four`, the true minimum over all finite paths with the actual 18-face parity cost and odd-total/even-cell endpoint test. All **32 named declarations** were audited with only `propext`, `Classical.choice`, and `Quot.sound`. The finite checks use kernel `decide`, not `native_decide`. This supplementary formalization imports no restricted checker or task definitions.

[Lean source](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/lean/PC253Finite.lean) · [Lean receipt](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/lean/pc253_verification.json) · [Complete axiom audit](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/lean/PC253AxiomAudit.log) · [Reproduction guide](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/lean/README.md).

### AI trajectory

[Redacted selected execution record](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/execution_trace.json) and [curated work log](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-000253/finite-barrier-2026-12-11/log.md), including actual commands, stdout, return codes, hashes, source comparisons and review scope. These are extracted task records, **not a verbatim full ChatGPT conversation export**. Machine-specific paths have been redacted; the scope of the record is stated in the files.

### Sources used

- Daguerre and Kim, *Code switching revisited: Low-overhead magic state preparation using color codes*, https://arxiv.org/abs/2410.07327v3 and https://arxiv.org/pdf/2410.07327v3, Tables IV/V. Opened directly; the public face and cell supports were independently compared with both implementations.
- qLDPC's public tetrahedral-code geometry: https://qldpc.readthedocs.io/_modules/qldpc/codes/quantum.html#TetrahedralCode .
- Physics Commons catalog and submission guidance: https://github.com/OpenRSI-Foundation/openrsi-physics/blob/ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5/data/commons_founding.json and https://github.com/OpenRSI-Foundation/physics-commons/blob/main/join.txt .
- The authorized registered checker was read and used locally; it is not redistributed.

### Tools used

ChatGPT (GPT-6 Astra Pro with separate agents of the same model), Python 3.12.16 standard-library exact integer computation, Lean 4.35.0 and mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. ChatGPT performed the mathematics, code, formalization and internal reviews. The independent graph-cut verifier does not trust the minimax optimizer.

### Contributors

Willy Nilsson | Independent researcher | ORCID not supplied | WillyNilsson | solver

### Notes

Willy directed the project and authorized publication. ChatGPT performed the mathematical work and checks; Willy has not personally certified the mathematical arguments.

The source paper supplies gauge-fixed qRM incidence. Our three-flip endpoint is a **dressed subsystem-code logical X**, not the gauge-fixed code's weight-seven logical X. All 18 face terms are counted, including dependent terms. The final path state has syndrome count 3; endpoints need not restore all face signs.

Lean proves the finite syndrome optimization. The dressed-coset identification and full-Hamiltonian energy-expectation interpretation are written mathematics. We do not claim a thermodynamic-limit barrier, spectral-gap theorem, thermal lifetime bound, novelty of the code, or prior external acceptance. No matching PC-253 issue was found in the pre-submission title search; this is not a literature-priority determination.

### Confirmation

- [x] Every reference is real and was opened by me or my agent; no number, citation or quote is invented.
- [x] I agree that the text of this issue is published under CC BY 4.0, and that the linked code may be reused under its own license.

Original code is Apache-2.0; original explanatory text is CC BY 4.0; dependencies retain their own licenses.

### Credit consent

- [x] I agree to be credited as an author on OpenRSI-Physics follow-up papers according to contribution (each listed contributor has agreed).
- [x] The website may show contributors' names and affiliations.

Willy's existing authorization for Physics Commons submissions and contributor-credit terms applies to this submission.

