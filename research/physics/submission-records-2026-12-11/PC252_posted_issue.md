# [PC-252] Solution: Certified spectral barrier below 0.329J for the 27-qubit cube

### Problem

PC-252: Thermal self-correction in the three-dimensional Bacon–Shor Hamiltonian. This submission addresses the registered open 3×3×3, 27-qubit single-site-Z spectral-barrier milestone. https://openrsi.foundation/openrsi-physics/#commons/p/PC-252

### Result

For the specified open 27-qubit cube, the minimum spectral path barrier satisfies **0.327593 J ≤ B ≤ 0.328861 J**. The unchanged released checker accepts the exact positive-integer certificate at A/L3, score 328861 in units of 10^-6 J. This improves the registered elementary upper bound of 4 J by approximately 91.78%.

### Claim

improvement of the published record

### Checker verdict

```json
{"valid":true,"level":"A","milestone":"L3","score":328861,"objective":328861,"improves_record":true,"barrier_lower":327593,"barrier_upper":328861,"message":"Certified enclosure of the minimum spectral path barrier"}
```

### Materials

https://github.com/WillyNilsson/open-math-agents/tree/963867d4e4dae71bb12dcd0bde85f8102f5da093/research/physics/PC-000252/spectral-barrier-2026-12-11

### AI trajectory

[Curated AI research and execution record](https://github.com/WillyNilsson/open-math-agents/blob/963867d4e4dae71bb12dcd0bde85f8102f5da093/research/physics/PC-000252/spectral-barrier-2026-12-11/AI_RESEARCH_LOG.md) and [machine-readable verification evidence](https://github.com/WillyNilsson/open-math-agents/blob/963867d4e4dae71bb12dcd0bde85f8102f5da093/research/physics/PC-000252/spectral-barrier-2026-12-11/VERIFICATION.json). These retain actual source and certificate identities, both successful local checker outputs, the pre-generation missing-file invocation, construction logs, and the independent internal review. This is a selected execution record, **not a verbatim full conversation export**.

### Sources used

- Dave Bacon, *Operator Quantum Error Correcting Subsystems for Self-Correcting Quantum Memories*, https://arxiv.org/abs/quant-ph/0506023 and https://arxiv.org/pdf/quant-ph/0506023v4, especially Sections V–VII and the open-cube Hamiltonian in PDF equation (42). The HTML conversion numbers the equation differently.
- Public Physics Commons catalog at https://github.com/OpenRSI-Foundation/openrsi-physics/blob/ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5/data/commons_founding.json, entry PC-000252; the public entry and its provenance are preserved in the package.
- The authorized released checker and wrapper at dataset revision c8eaa2a1b604f4106a012d66f660644cbb6a8568, used unchanged locally. Their hashes are recorded; private source is not redistributed.
- Standard Perron–Frobenius positivity and Collatz–Wielandt enclosures; the application and exact normalized orbit-basis derivation are written in the internal review.

### Tools used

ChatGPT (GPT-6 Astra Pro, with separate collaborating agents for construction and review); Python 3.12.16; NumPy 2.3.5; SciPy 1.17.0; GNU C++ 14.2.0 with OpenMP. Floating point generated candidate vectors; the released verifier certifies their fixed integer bytes using exact integer arithmetic. A separate integer-only construction also passes. GitHub Actions restored the exact primary input from its hash-verified compressed representation. This PC-252 milestone is not claimed as a Lean formalization.

### Contributors

Willy Nilsson | Independent researcher | ORCID not supplied | WillyNilsson | solver

### Notes

The numerical search suggested B/J ≈ 0.328248448827; that approximation is a diagnostic, while the outward integer enclosure stated above is the certified claim. The path [0,1,3,7] and two positive integer vectors certify B=E(1)-E(0) through Collatz–Wielandt bounds.

## Direct input for the automatic checker

The immutable materials commit is `963867d4e4dae71bb12dcd0bde85f8102f5da093`. Its `submission/` directory already contains exactly the required `certificate.json` and `vectors.u32le`; no build, extraction or network step is needed before the checker runs.

The JSON is:

```json
{"method":"sector_vectors","path":[0,1,3,7]}
```

The vector file has 33,554,432 bytes and SHA-256 `0fdfe329d905f2ad9cc24c8dd7d6174a78e421ed11f7463f7f4217bf7c295cd9`. It stores sector 0 followed by sector 1, each with 2^22 strictly positive little-endian uint32 entries. The exact primary integer vectors are also preserved in two lossless compressed parts with a standard-library restoration helper.

[Input directory](https://github.com/WillyNilsson/open-math-agents/tree/963867d4e4dae71bb12dcd0bde85f8102f5da093/research/physics/PC-000252/spectral-barrier-2026-12-11/submission) · [Raw local verdict](https://github.com/WillyNilsson/open-math-agents/blob/963867d4e4dae71bb12dcd0bde85f8102f5da093/research/physics/PC-000252/spectral-barrier-2026-12-11/primary_evidence/check_output.txt) · [Verification receipt](https://github.com/WillyNilsson/open-math-agents/blob/963867d4e4dae71bb12dcd0bde85f8102f5da093/research/physics/PC-000252/spectral-barrier-2026-12-11/VERIFICATION.json) · [Detailed model and certificate review](https://github.com/WillyNilsson/open-math-agents/blob/963867d4e4dae71bb12dcd0bde85f8102f5da093/research/physics/PC-000252/spectral-barrier-2026-12-11/INTERNAL_REVIEW.md) · [Successful publication workflow](https://github.com/WillyNilsson/open-math-agents/actions/runs/48754195122).

## Independent reproduction route

A deterministic 400-step positive integer iteration generates a second certificate with enclosure **[0.326091 J, 0.329452 J]**, also accepted locally by the unchanged checker at A/L3. This is a distinct, slightly wider certificate. Its source, logs, output and expected vector hash are included. The primary stronger certificate above is the submitted input.

## Scope

This completes the registered finite spectral milestone. It does not evaluate B in exact closed form, prove a thermodynamic barrier, bound thermal transition rates, establish a recovery-channel lifetime, or settle the parent asymptotic self-correcting-memory question. Nonzero transition matrix elements do not supply a size-independent lower bound on transition rates.

The model, symmetry reduction and Perron–Frobenius/Collatz–Wielandt methods are established ingredients. “Record” refers to the elementary 4 J upper bound distributed with this checking package. No literature-priority determination or prior official acceptance is claimed. No matching PC-252 title was found in the pre-submission issue search.

## Attribution and licensing

Willy directed the project and authorized publication. ChatGPT performed the derivation, implementation, certificate construction and internal reviews; Willy has not personally certified the mathematical arguments. Original code is Apache-2.0; original explanatory text is CC BY 4.0; generated certificate data is CC0-1.0; dependencies retain their own licenses. Existing authorization for Physics Commons submissions and contributor-credit terms applies.

### Confirmation

- [x] Every reference is real and was opened by me or my agent; no number, citation or quote is invented.
- [x] I agree that the text of this issue is published under CC BY 4.0, and that the linked code may be reused under its own license.

### Credit consent

- [x] I agree to be credited as an author on OpenRSI-Physics follow-up papers according to contribution (each listed contributor has agreed).
- [x] The website may show contributors' names and affiliations.

