# Independent integration review: extended physics verification

**11 December 2026. Scope:** the isolated publication snapshot prepared for
`WillyNilsson/open-math-agents`, especially the aggregate runner, source
manifest, installer, GitHub Actions workflow, and the three new packages.
No repository files were modified during this review.

## Verdict

**Pass for the reviewed build order, imports, command-line interfaces,
fresh-source gates, and hosted workflow integration.** No blocking hosted
build defect was found. A complete hosted run remains a separate verification
event; this review does not itself constitute one.

One local-environment condition was identified promptly: the supplied
`research_repo` directory is a source export without Git metadata. The
aggregate runner's complete mode records `git rev-parse HEAD`, so a complete
local run requires an actual Git checkout. Its manifest-only mode succeeds
in the source export. GitHub Actions uses `actions/checkout`, so this does
not affect the hosted workflow. The reproduction README correctly describes
running from a repository checkout.

## New dependency and execution order

The aggregate runner builds all existing prerequisites before the new
packages. The relevant order is:

1. Public prerequisites, response stability, thermal matrices, finite barrier,
   rank bound, local driven witness, spectral entropy, and static local witness.
2. `thermal_bandwidth_envelope`.
3. `perturbed_gibbs_dynamics`.
4. `exact_observable_distances`.

The thermal-envelope stage includes the freshly generated thermal-matrix
library. That library contains not only the matrix modules but also the
freshly compiled `ThermalScalar`, `ThermalGibbs`, and `TraceBound`
dependencies. Thus `ThermalEnvelope`'s import of `ThermalGibbs`, and the
sharpness module's import of `ThermalMatrixSharpness`, are resolved.

The perturbation stage includes the public prerequisite, response, thermal,
rank, local-witness, and static-witness build directories. Its internal
order is `DuhamelStability`, `PerturbedGibbs`, `PerturbedDynamics`, followed
by its audit. This resolves `SpinDynamics`, `SpinNorms`, `StaticMain`, and
the new internal imports.

The exact-distance stage includes all those directories **and the newly
built perturbation library**. Its internal order is trace separation,
Majorana separation, low-degree separation, static exact distance, static
robust distance, then audit. In particular, `StaticRobustDistance` receives
the newly compiled `DuhamelStability` rather than a local development olean.
No dependency cycle is introduced.

## CLI and path checks

I parsed the aggregate and new component Python sources and invoked all
three new component runners with `--help`. Each returned exit code zero
and advertises the flags supplied by the aggregate runner:
`--lean-binary`, `--mathlib-root`, and repeated `--include`.
The source and receipt filenames used by the aggregate match the component
implementations: `envelope_verification.json`,
`perturbed_verification.json`, and `distance_verification.json`.

The new runners contain no hardcoded scratch path. They derive their
package directory from their own file location, resolve the supplied
runtime and include directories, and build their import paths explicitly.
Absolute paths recorded in old or new receipts are provenance data, not
paths required to reproduce the proofs. The aggregate derives all package
locations from its explicit repository root.

## Source freshness and success gates

The aggregate removes each component's generated `build` directory before
launching it. Each new component also clears its own generated build tree.
Its first import location is the fresh output directory, followed by the
explicitly supplied dependency build directories and pinned Mathlib
libraries. The source directory is rejected as an include fallback.

Every new component verifies its frozen proof-source allowlist and hashes,
compiles every listed source and a regenerated named-declaration audit,
rejects forbidden proof tokens, checks audit coverage, and permits only the
standard axioms. Source hashes are checked again after compilation. The
perturbation runner additionally makes zero warnings a success condition.
The envelope and distance runners record warning counts but do not use
them as a hard success gate; their current inspected successful receipts
contain zero warnings. A future general claim that *every* component fails
on warnings would therefore be too broad.

The aggregate accepts a component only when its process exits zero and its
receipt explicitly contains `passed: true`. It records the receipt hash,
collects logs and receipts, and checks the aggregate frozen sources again
after all stages. A failed component prevents aggregate success.

At the initial review point, the aggregate manifest contained **86 unique
entries**, all present with matching SHA-256 hashes. The manifest-only
command returned zero and printed the matching count. The coordinator's
planned addition of the aggregate runner, installer, and workflow hashes
raises this to 89 and adds useful provenance. Those three pending additions
should receive the same manifest-only check after the final edits.

## GitHub Actions

The workflow parsed successfully as YAML. Its push path filters cover the
new Lean files, Python runners, and component source manifests. The existing
verification-package filter also covers changes to the aggregate manifest
and runner. Execution is restricted to the intended repository and
`pc3084-lean-verification-20261210` branch, including manual dispatches.

The job checks out the selected commit, installs the checksum-verified Lean
4.35.0 archive and pinned Mathlib revision, invokes the aggregate runner
with the documented flags, and retains verification output as an artifact.
Its repository permission is read-only. Checkout disables persisted
credentials. The installer arranges the flat dependency links required by
the older finite-barrier runner, while the new packages use Mathlib's usual
dependency build directories.

The current workflow verifies Lean compilation and axiom dependencies. It
does **not** invoke the numerical diagnostic scripts. Their separately
recorded successful runs may be reported, but should not be described as
automatic numerical CI gates unless explicit steps are added.

## Limits of this review

I inspected integration code, import declarations, source manifests, and
current component verification records, and exercised parser and
manifest-only paths. I did not reinstall the toolchain or rerun the full
aggregate workflow during this read-only review. Fresh package rebuilds
and the final hosted commit check remain the authoritative execution
evidence. No external acceptance or literature novelty follows from these
software checks alone.
