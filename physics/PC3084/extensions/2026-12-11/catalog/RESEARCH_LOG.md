# Research log: Physics Commons catalog and next-step obstructions

## Scope

Read-only research was requested on the current public catalog, plus original analytical notes. No new gated package was fetched, no account consent was requested, and no submission or outreach was made. The completed PC-3084 sources and public baseline were not changed.

## Public catalog audit

- Downloaded `data/commons_founding.json`, `data/commons.json`, and `join.txt` from the official OpenRSI-Foundation website repository using public HTTPS URLs.
- The general web renderer could not parse the large founding JSON; direct public download succeeded. The GitHub connector initially returned a closed-transport error and was not used for a mutation.
- Pinned the founding catalog to official repository commit `ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5` and independently compared the Git blob identifier computed from the downloaded bytes with the repository contents API. They matched.
- Read exact public statements, not only summaries or tier labels. Examined nearby ETH/Floquet, Planckian, Gibbs-information, localization, and grand-challenge entries.
- Searched the public issue repository for the shortlisted exact labels and recorded the results. Nearby PC-327 and PC-6304 already have catalog-linked candidate submissions and were not selected for immediate duplication.
- Opened the primary papers linked in the notes. The catalog's recent two-dimensional area-law PDF link could not be retrieved, and its theorem was not independently audited.

## Mathematical work

- Derived an explicit parity-encoded synthesis of arbitrary diagonal phases using one-site Z, two-site XX and ZZ, SWAP routing, logical Hadamard, and logical CNOT.
- Proved that positive quantile gaps, normalized to mean one, converge to any prescribed unit-mean gap law. Used this to state a deterministic spacing-statistics obstruction when periods may grow with system size.
- Distinguished the simultaneous commutant of the instantaneous drive from the stroboscopic Floquet commutant. The construction removes extra common instantaneous linear symmetries with identity loops but retains stroboscopic Z charges. This distinction is explicitly recorded as a task-scope question.
- Derived the exact finite-dimensional KMS-to-retarded spectral multiplier, its sharp transition-frequency-cutoff bound, and the two-level saturation example. No claim of diffusion or a many-body hydrodynamic counterexample was made.

## Concrete verification

Ran:

```text
python3 PC3084_next/catalog/check_synthesis.py
```

The actual nearest-neighbor pulse schedules for 3 and 4 qubits had all generator norms at most one, zero computed parity-commutator norm, and target-even-sector-unitary operator-norm residuals approximately 9.6×10⁻¹⁶ and 4.5×10⁻¹⁵. In both cases the nonthermal fraction for Z₁ at tolerance 1/2 was one. These are floating-point algebra checks, not a proof of the limiting CUE distribution or a Lean certificate.

Checked that relative document links resolve and that the notes contain no restricted original Challenge, generated Solution, or checker file. A large public catalog snapshot is retained as provenance/intermediate evidence; the original research deliverables are the three Markdown notes, provenance JSON, and the small synthesis script/result.

## Current conclusion

The completed work is a six-entry research shortlist plus two rigorous written analytic observations, with an explicit implementation check for the strongest conditional obstruction. The next decision is whether the PC-4440 authorized formalization admits growing periods and how it defines physical symmetry sectors. No new Physics Commons problem is claimed solved.
