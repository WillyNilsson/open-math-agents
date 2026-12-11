# Reproducible physics proof builds

This workflow installs Lean 4.35.0 from its checksum-verified release archive,
checks out Mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`, downloads
that revision's public library cache, and rebuilds the public project sources.
Project proof outputs are removed before each component is compiled.

The prerequisite inventory covers the 26 earlier prerequisite modules, the three
interacting-witness/response-continuity modules, the two scalar and five matrix
thermal modules, and the two PC-253 finite-barrier modules. The bundled copy of
the previously published trace inequality is also hash checked and rebuilt.
The continuation adds the arbitrary-degree Majorana rank bound, the local
driven witness, the finite spectral-counting/entropy equivalence, and the
static six-site transfer with its same-Hamiltonian Gibbs response.
The next continuation adds the sharp thermal bandwidth envelope, actual
perturbed Gibbs dynamics, and exact distances from lower-degree Majorana
spaces and the bilinear orbit. The distance package uses the newly built
Duhamel estimate from the perturbation package.
Component runners audit every named declaration with `#print axioms`; only
`propext`, `Classical.choice`, and `Quot.sound` are accepted.

The subsequent packages add the fourth-moment thermal kernel and matrix envelope, arbitrary faithful-state affinity, the exact Clifford-tail distance, the exact scalar and quantum affinity range, actual four-dimensional state realizations, and centered/spectral Gibbs bounds.

`source_manifest.json` freezes 133 proof and build files, including the
component runners, aggregate runner, runtime installer, and workflow. Both
initial hash mismatches and source changes during compilation fail the build.
The aggregate runner requires every component receipt to report success. It
keeps full compiler/audit logs and machine-readable receipts as an Actions
artifact for 30 days. The source packages retain their published records.

The workflow runs on relevant pushes to `pc3084-lean-verification-20261210`
and can also be started manually. It has read-only repository permissions.
It uses no gated task files, no private checker, and no deployment credentials.
Its outcome checks the displayed Lean statements; it is separate from Commons
submission checking, expert review, and literature-priority assessment.
Numerical diagnostics are reproduced separately using the commands in the
individual packages; they are not stages of this Lean workflow.

## Run locally

From a repository checkout, with a new directory selected for the runtime:

```bash
bash research/physics/verification-2026-12-11/install_runtime.sh /path/to/new-runtime
python3 research/physics/verification-2026-12-11/verify_published.py \
  --repository-root "$PWD" \
  --runtime-root /path/to/new-runtime \
  --output /path/to/verification-output
```

An existing compatible runtime can be reused by skipping installation. Its
`packages/` directory must contain Mathlib and links to the packages in
Mathlib's `.lake/packages/`, as arranged by the installer.

Attribution: Willy Nilsson directed the research. ChatGPT implemented and
reviewed the verification workflow. Code: Apache-2.0; text: CC BY 4.0.
