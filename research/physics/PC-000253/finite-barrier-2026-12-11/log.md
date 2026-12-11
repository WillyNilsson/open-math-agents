# Extracted research and verification trajectory

This is a selected task record reconstructed from the actual commands and
results of this research session. It is not a full conversation export.
An earlier shared conversation about PC3084 does not, by itself, document
this later PC253 continuation.

1. **Portfolio screening.** The public catalog's finite PC253 milestone was
   compared with its much broader self-correction title. A live exact-title
   GitHub issue search returned zero matching PC253 submissions. Accepted
   PC2620 and other existing results were excluded from fresh-submission
   recommendations. Catalog status alone was not treated as current evidence.
2. **Independent geometric calculation.** Before inspecting the restricted
   PC253 checker, the standard tetrahedron was reconstructed with qubits
   labelled by nonempty subsets of four cell colors. Its 18 geometric faces
   gave an exact minimax value of four, with a three-flip edge path and a
   five-configuration sublevel cut. That preliminary calculation used a
   different qubit numbering and was marked provisional.
3. **Authorized interface comparison.** The registered PC253 package was
   inspected privately. The finite target counts Z-face syndromes and accepts
   every odd-weight, even-cell-parity endpoint. The required artifact has
   exactly `flips` and `cut` fields. The supplied record is three. The private
   source was not included in the publication package.
4. **Primary-source reconstruction.** Daguerre--Kim arXiv:2410.07327v3 was
   opened directly. Tables IV/V establish the paper numbering and incidence.
   The own-source `reproduce.py` reconstructs the faces from the public cell
   membership array. Private comparison confirmed that these faces and cells
   agree with the checker, with no change of the numerical objective.
5. **Elementary proof.** A first-exit cut proof was derived. Single corner
   errors have height three; every exit from the five-configuration cut has
   height at least four. The edge path has heights `0,3,4,3`, and its final
   mask has odd total parity and zero cell parities. This proves an all-path
   optimum, including arbitrary repeated flips and all dressed endpoints.
6. **Independent program.** The solver performs exact integer minimax
   optimization; the certificate verifier separately checks path heights,
   target membership and cut closure. A second parity implementation based
   on integer division checks the 75 cut transitions. The full allowed
   endpoint set agrees with the gauge-coset construction on all 32,768 masks.
7. **Untouched released checker.** The checker was run as a separate process,
   with its original record, no code changes and no path/thread adapter. It
   returned `[4,4]`, level A, L3, score four. Its exact bytes were confirmed
   by the hashes in `checker_run_receipt.json`. Expert acceptance was not
   inferred from this local automatic result.
8. **Physical normalization review.** Independent review strengthened the
   written interpretation from the commuting Z component to the full
   Hamiltonian: conjugation by X errors leaves all X-face terms unchanged,
   so the total energy-expectation increase is exactly twice the violated
   face count times the coupling J. An explicit positive-Z-face and
   positive-X-cell preparation is given in the proof. This does not assume
   that the preparation or its error orbit consists of energy eigenstates.

## Actual selected commands and outputs

Independent reproduction, from the result directory:

```text
$ python reproduce.py
valid: true
exact_barrier_syndrome_count: 4
path_masks: [0, 1, 3, 7]
path_syndrome_counts: [0, 3, 4, 3]
cut_directed_edges_checked: 75
distinct_boundary_vertices: 61
boundary_syndrome_histogram: {4:12, 5:6, 6:11, 7:12, 8:12, 9:8}
dressed_endpoint_count: 1024
```

This display condenses the JSON stdout; the complete structured data and
boundary table are in `independent_verification.json`.

The exact released-checker command, stdout, return code and hashes are saved
in `checker_run_receipt.json` and `checker_stdout.txt`. In shortened form:

```text
$ python private_pc253_checker/check.py next_research/PC253_completion
{"valid":true,"level":"A","milestone":"L3","score":4,
 "objective":4,"improves_record":true,"barrier_lower":4,
 "barrier_upper":4,
 "message":"Certified enclosure of the minimum Z-face syndrome path barrier"}
exit code: 0
```

The public certificate's SHA-256 is
`a1abb1c0057c942de513bc55c8067bde0883c3d96a26dded3a3d53a224158912`.

## Attribution and remaining scope

Willy Nilsson directed the research and publication; ChatGPT performed the
mathematical and computational work with independent agent review. The
tetrahedral geometry is established prior work. No thermal bath dynamics,
large-size scaling or finite-temperature self-correction theorem was proved.
The only acceptance reported here is the local released-checker verdict.
