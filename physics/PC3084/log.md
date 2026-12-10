# PC-3084 verification work log

## Source recovery and task access

The supplied PC3084_Consolidated_Research_and_Audit.zip was restored and inspected. Its SHA-256 is a35ba9a76a4f1018d69b7716d9e119b8bcfaf496a9c4d7cd4438fac0421758c4. The earlier manuscript, audit and research versions contain written arguments and computational checks; they did not contain a complete Lean proof of the official target.

The public Physics Commons catalog and submission instructions were inspected. The user's existing browser session already had authorized access to the gated PC-003084 task package. The formal definitions, checker and required environment were read from that package. No gated task files are included in this public material.

## Matching the written construction to the formal scope

The formal definition of extensivity uses an upper bound proportional to system size. The locality condition allows arbitrary supports of bounded size; it does not demand that every pair has a nonzero coupling. The specified early window has exact inverse-size, uniformity, time and smallness conditions, with no additional ergodicity or extensive-spreading predicate.

Those observations permit a simpler construction than the earlier complete-graph manuscript: an engineered chain on logarithmically many active qubits, with spectator sites. The active chain has odd separation. Its endpoint commutator is a scalar multiple of conserved total chain parity, so the regularized Gibbs trace is exactly the squared scalar magnitude at every positive temperature. This removes the earlier need for a mean-field perturbation or a Gibbs approximation for the registered-scope argument.

A separate same-model agent checked the Jordan–Wigner sign convention, support cancellation, hopping normalization, parity commutator, Gibbs normalization, index rounding, small-size patch and window estimates. It found no error in the written argument. This is an internal mathematical audit, not an external expert assessment.

## Lean environment

A preliminary compiler installation established that Lean could run. The project was then moved to the exact official Lean 4.35.0 compiler and mathlib revision 56a005855ea17e0b0958f73ec801ae140b0a1679. The compiler archive's SHA-256 was compared with the official task's pinned value. All dependency source revisions were checked against the manifest.

Broad simultaneous imports of Mathlib used substantial memory and caused slow startup. Narrow imports and one compiler worker per module resolved the practical bottleneck. All final proof claims refer to the exact pinned compiler, not the preliminary installation.

Full optional Physlib artifact restoration exhausted the available disk while duplicating cached files. Reproducible download caches were cleaned, and the mathematical build files needed for the support proofs were retained. The standalone support project depends directly on mathlib and requires no Physlib build.

## Formal work completed

The finite matrix argument was reconstructed with a proved nested-layer decomposition, rectangle-to-quadratic bound, positive-semidefinite correction, signed-vector estimate, polarization and zero-energy cases. The thermal coefficient was instantiated exactly. A separate spectral module proved positivity of the explicit complex Gram construction with the thermal weights.

The growth-window module connected a global thermal integral budget to the exponential lower envelope, and established strictness of the fixed-rate conclusion and a finite-window deficit. A final type-inference error in the natural-number size index was corrected; the delivered version compiled with the allowed standard axioms.

The transfer modules proved the logarithmic sine tangent bound, finite uniform relative-error control, odd integer rounding, exact inverse-size prefactor bounds and chain-index divergence. The Gibbs module proved the normalized trace cancellation from conserved-unitary hypotheses.

The final ScalarWindow module assembled the explicit index, prefactor, window endpoints and response. Its complete_scalar_window theorem proves all quantitative early-window conditions with rate 8. This includes the previously separate fourth-root width limits and uniformly vanishing signal. It makes no assumption that the scalar response has already been realized by a formalized physical family.

A fresh portable project then reproduced all seven modules through the publicly included run_checks.py script and ordinary Lake commands. Every module returned exit code 0. The independent small-matrix diagnostic checked 27 finite chain/temperature/time combinations: its largest operator-identity error was approximately 7.15e-14 and its largest correlator error approximately 1.33e-14. These floating-point results are explicitly separate from the formal proofs.

The final source inventory, hashes, compiler output and exit codes are recorded in checks/verification_report.json and the accompanying logs. A source scan and the printed axiom closures supplement compilation. No support file declares either official target, introduces a custom axiom, or leaves an unfinished proof placeholder.

## Remaining formal work and checker boundary

The quantum construction is a complete written candidate but remains an incomplete formalization. Missing steps include the family in the official product basis, support embeddings, norm estimates, Jordan–Wigner/CAR algebra, exact Heisenberg evolution, finite-spin transition amplitude, and the bridge to the registered thermal correlator.

The original checker is run separately on the actual partial submission. Its literal output and the circumstances of that local run are preserved in check_output.txt and CHECKER_STATUS.md. Compilation of the supporting results is never used as a substitute for its exact-target verdict.

## Trajectory and publication

The project director supplied a ChatGPT conversation share link for the required research trajectory. This working environment's browser policy prevented opening that domain, so its completeness and redaction could not be checked by the agent. The link and that limitation are recorded in trace/README.md.

The proposed Physics Commons issue describes the work as a partial formal result and a written candidate counterexample. It requests review of the construction and of the interpretation of the registered early-window conditions. Publication status is recorded separately in SUBMISSION_STATUS.md.
