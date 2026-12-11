# PC-252: curated AI research and execution record

**Date:** 11 December 2026. **Research direction:** Willy Nilsson. **Derivation, implementation, certificate construction, and internal source review:** ChatGPT, with separate collaborating agents for construction and review.

This document is a curated execution record assembled from retained code, logs, receipts, checker outputs, and internal review. **It is not a full conversation transcript or export.** It records the work that produced the two certificates, including an unsuccessful early invocation, without presenting the internal review as external peer review.

## Research objective and scope selection

The user authorized continued physics research, multiple completed results, Lean formalizations, exploratory work, and related publication and submission. The team examined the public Physics Commons catalog and selected the registered finite milestone associated with PC-000252, *Thermal self-correction in the three-dimensional Bacon–Shor Hamiltonian*.

The public catalog distinguishes the broad memory-lifetime question from the released checker's narrower target: a certified spectral barrier on the open 3-by-3-by-3 cube, using single-site Z transitions between X-plane parity sectors. We retained that distinction throughout. The PC-252 certificate is an exact-arithmetic numerical certificate; the separate Lean developments in this research round concern other theorems.

The primary paper read was Dave Bacon, [arXiv:quant-ph/0506023v4](https://arxiv.org/pdf/quant-ph/0506023v4), particularly its cube Hamiltonian and plane operators and its discussion of the limitations of mean-field reasoning. The model was matched directly to the nearest-neighbor terms in equation (42). The public catalog source and the review are linked from [README.md](README.md).

## Authorized checker and initial execution

The primary agent obtained the authorized released task and checker at dataset revision `c8eaa2a1b604f4106a012d66f660644cbb6a8568`. Their local hashes are recorded in [VERIFICATION.json](VERIFICATION.json). The released wrapper, checker, and record were used unchanged. The raw private instructions, checker source, wrapper source, and benchmark record are not redistributed in this package.

An early wrapper invocation ran before the complete submission files were ready. It returned:

```json
{"valid": false, "level": "A", "milestone": "L0", "score": 0, "objective": null, "improves_record": false, "message": "FileNotFoundError"}
```

Its wrapper reward was `{"reward": 0.0, "valid": 0}`. These exact outputs are preserved under `execution_history/`. This was an incomplete-submission execution outcome. It did not test a completed spectral certificate, and it is not evidence that the later mathematical enclosure failed. The checker output did not identify which file was missing, so this record does not infer a more specific missing path.

## Primary candidate construction

The construction agent wrote a matrix-free operator in C++ for the two required parity sectors. XX bonds contribute the diagonal, ZZ bonds contribute bit flips, and the two commuting Z stabilizers reduce each sector to `2^22 = 4,194,304` orbit states. The code used the prescribed 22-bit basis and retained all bond multiplicities.

The discovery script used SciPy's sparse symmetric eigensolver to find candidate positive vectors, polished them with positive matrix applications, and quantized them to strictly positive uint32 entries. Floating point was a search tool. The actual certificate was the resulting pair of fixed integer arrays, together with the path `0,1,3,7`.

The retained search log records 102 matrix applications for sector 0 and 112 for sector 1. Its approximate eigenvalues and ratios are diagnostics; they are not substituted for an exact checker verdict. The search source, log, and receipt are preserved under `discovery/`. Its original C++ source hash is:

`b40c78889c4506e15e7a522d383058212f4d1bf6bbf5a7c9d79ab8feae328d9c`.

The completed primary vector file has 33,554,432 bytes and SHA-256:

`0fdfe329d905f2ad9cc24c8dd7d6174a78e421ed11f7463f7f4217bf7c295cd9`.

## Exact verification of the primary certificate

After generation completed, the unchanged released checker accepted the primary submission. Its exact output, preserved in `primary_evidence/check_output.txt`, reports:

```json
{"valid": true, "level": "A", "milestone": "L3", "score": 328861, "objective": 328861, "improves_record": true, "barrier_lower": 327593, "barrier_upper": 328861, "message": "Certified enclosure of the minimum spectral path barrier"}
```

All barrier integers are in units of `10^-6 J`. Thus the certified result is

\[
0.327593J\le B\le0.328861J.
\]

The released checker independently reconstructs its operator, applies exact integer Collatz–Wielandt bounds to both positive vectors, and combines them with the sector graph. The score is a minimized upper bound; it improves the registered elementary record `4000000`, or `4J`. The wrapper's successful reward output is also preserved unchanged.

## Additional deterministic construction

The team also implemented a compact reproduction route that does not require the eigensolver. It starts with a constant positive uint32 vector and takes 400 exact integer matrix iterations per sector. Rescaling uses uint128 arithmetic; every component remains positive. The small diagonal integers are stored exactly in a double array for the shared C interface, with no approximate eigenvalue or floating-point stopping criterion.

These integer functions were appended to the C++ operator. The original discovery file was retained separately; reconstructing the original prefix gives exactly its recorded source hash. The extended source and deterministic builder hashes are recorded separately in the construction receipt.

The deterministic vector file has SHA-256:

`28106b9c05ca1dd55e0e42644f07d298836cf55d631828486a2e9e5295976861`.

It is a different completed certificate. Its unchanged released-checker output reports A/L3, score `329452`, and bounds `326091` and `329452`, giving

\[
0.326091J\le B\le0.329452J.
\]

Its construction receipt, iteration log, exact checker output, and wrapper reward are preserved under `integer_evidence/`. The slightly stronger primary enclosure remains the main result. The deterministic certificate provides an additional reproduction route from source.

## Independent internal source review

A separate collaborating agent read the public catalog, the primary paper, both construction methods, the authorized checker, and the resulting receipts. The review checked the physical edge geometry, the normalized orbit basis, preservation of sector ground energies, placement of a global ground state in sector 0, nonzero transition matrix elements, the graph-cut/path identity `B=E(1)-E(0)`, and integer overflow bounds.

The review found no blocking model or arithmetic issue. It did not run another eigensolver or claim external peer review. Its detailed derivations and artifact identities are in [INTERNAL_REVIEW.md](INTERNAL_REVIEW.md).

## Lossless packaging and reproduction

The original primary integer vectors are preserved as a losslessly compressed XZ stream split into two parts: 10,000,000 bytes and 8,258,524 bytes. Splitting changes only the transport representation. `certificate/integrity.json` records the part hashes, concatenated compressed hash, decompressed vector hash, byte counts, and uploaded Git blob identifiers.

The restoration helper checks these identities and restores the original two-file submission. A reviewer can therefore reproduce the exact primary certificate check without reproducing a floating-point search. The separate integer builder remains available to generate the additional certificate. Commands are given in [README.md](README.md).

`PUBLICATION_ALLOWLIST.json` identifies the public text files and the two compressed certificate parts. Raw runtime libraries, uncompressed intermediate vectors, and authorized private task/checker sources are excluded.

## Status and limits

Both local released-checker executions succeeded at A/L3. **No official Physics Commons acceptance is claimed by this record.** Any submission, independent recheck, literature comparison, or expert acceptance is a separate step.

The supported result is a finite 27-qubit spectral-barrier enclosure. It does not determine transition rates, a thermal recovery channel, a critical temperature, or lifetime growth with system size, and it does not resolve the general self-correcting-memory question. No publication-priority claim is made for the model, symmetry reduction, Perron–Frobenius reasoning, or Collatz–Wielandt method.
