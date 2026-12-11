# PC-000253: exact finite tetrahedral syndrome barrier

**Completed finite result:** the minimum peak Z-face syndrome count is exactly
**4** for the specified 15-qubit tetrahedron, from the all-positive Z-face
gauge to any dressed logical X endpoint under single-site X flips.

The certificate is particularly small:

```json
{
  "flips": [1, 2, 3],
  "cut": [0, 1, 4, 16, 16384]
}
```

The path has syndrome counts `0, 3, 4, 3`. The cut is the empty configuration
plus the four single-corner errors. Every path to an allowed logical endpoint
must leave this cut, and every such exit reaches syndrome count at least four.

For the full Hamiltonian `H = −J Σ_f (X_f + Z_f)` with **J > 0**, starting in
an all-positive Z-face preparation, the energy expectation along an X-error orbit increases
by exactly `2J` times the syndrome count. Thus the corresponding minimum peak
expectation increase is **8J**. The proof includes the short Pauli calculation
and an explicit valid preparation; this is not a claim about spectral gaps or
thermal retention time.

## Exact scope

This completes the published **finite checker milestone** of
[PC-253](https://openrsi.foundation/openrsi-physics/#commons/p/PC-253), whose
catalog title concerns thermal self-correction of the three-dimensional gauge
color code. It does not resolve that broader thermal-memory problem. In
particular, no claim of a divergent lifetime, a thermodynamic-limit energy
barrier, or a new self-correcting memory is made.

The code geometry comes from Lucas Daguerre and Isaac H. Kim,
[*Code switching revisited: Low-overhead magic state preparation using color
codes*](https://arxiv.org/abs/2410.07327v3), Tables IV and V. Their paper and the
registered problem are credited in [SOURCES.md](SOURCES.md). This package
contains our proof, certificate and programs; it does not redistribute the
restricted verification package.

## Verification result

The released checker ran locally **unchanged**, without path or thread
adapters, and returned:

```json
{
  "valid": true,
  "level": "A",
  "milestone": "L3",
  "score": 4,
  "objective": 4,
  "improves_record": true,
  "barrier_lower": 4,
  "barrier_upper": 4
}
```

The record supplied with that checker was the lower bound 3. The verdict
therefore reports an improvement to an exact enclosure `[4,4]`. This local
automatic verdict is distinct from Physics Commons expert or maintainer
acceptance.

## Independent Lean proof

The accompanying [formal package](lean/README.md) proves the exact finite
minimum in Lean as `PC253.minimaxBarrier_eq_four`. The lower bound quantifies
over every finite sequence of single-bit flips, including repeated flips
and backtracking. The five-state cut is checked by ordinary kernel `decide`,
and the general first-exit proof lifts those 75 finite checks to the universal
path statement.

All 32 named declarations were audited. The complete sources compile with
Lean 4.35.0 using only `propext`, `Classical.choice`, and `Quot.sound`;
there are no admitted proofs, custom axioms, or `native_decide` calls.
See [PC253Finite.lean](lean/PC253Finite.lean),
[the audit log](lean/PC253AxiomAudit.log), and
[the verification receipt](lean/pc253_verification.json).
The energy-expectation interpretation is proved in writing in `PROOF.md`;
the Lean theorem concerns the finite syndrome minimax value.

## Read and reproduce

- [PROOF.md](PROOF.md): complete elementary proof, including the general
  first-exit argument and the geometric classification of all cut exits.
- [submission/certificate.json](submission/certificate.json): the exact checker input. The identical top-level copy is used by the independent reproduction script.
- [reproduce.py](reproduce.py): public-geometry reconstruction, a direct
  certificate check, and comparison with an independent minimax optimization.
- [finite_barrier.py](finite_barrier.py): reusable exact solver and independent
  path-and-cut verifier for binary Pauli-error walks.
- [independent_verification.json](independent_verification.json): exact path,
  boundary table, endpoint comparison, and source hashes.
- [checker_run_receipt.json](checker_run_receipt.json): unchanged checker hash,
  actual command, exit status, and verdict.
- [checker_verdict.json](checker_verdict.json) and
  [checker_stdout.txt](checker_stdout.txt): complete raw result.
- [log.md](log.md): extracted research and verification trajectory.
- [execution_trace.json](execution_trace.json): actual selected commands,
  stdout, return codes, and artifact hashes.

From this directory, run:

```bash
python reproduce.py
```

This uses Python's standard library. The direct cut verifier uses a different
parity calculation from the minimax solver. It proves the lower bound from
75 local transitions; it does not trust the optimizer. Its expected output
includes exact barrier 4 and 1,024 allowed dressed endpoints.

An authorized holder of the registered checking package can reproduce its
verdict with:

```bash
python -I /path/to/authorized/check.py /path/to/this/directory/submission
```

## Attribution

Willy Nilsson directed the research and publication. ChatGPT performed the
mathematical derivation, implementation, source comparison and verification,
with independent agent reviews. The tetrahedral code and its geometric data
are prior work. This finite result is not described as a landmark resolution
or a priority claim for the broader physical question.

The final publication layout was checked again without adapting the registered checker; see [publication_checker_receipt.json](publication_checker_receipt.json) and [check_output.txt](check_output.txt). The `submission/` directory contains exactly `certificate.json`.
