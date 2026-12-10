# Audit and research triage

## Scope and evidence labels

- **Reconstructed**: the proof was re-derived in this turn from the stated mathematical identities and definitions and appears logically consistent. This is self-review by the same AI system, not external independent proof certification.
- **Preserved**: the original derivation and checks have been retained, and its scope assessed from the notes; the complete proof has not been independently re-derived in this turn.
- **Unresolved**: no claimed theorem settles that question.
- Earlier assertion counts are not added into a misleading cumulative confidence score. The newly executed checks are 1,699 + 2,016 = 3,715.

| Version | Main research result | Decision |
|---|---|---|
| 1 | Perfect-transfer block chain with mean-field ZZ layer and super-bound exponential pair window | Reconstructed in D; emphasize strict quantitative scope. New result: same pair approaches 4 at O(log N); maximal affine window o(sqrt(log N)) in the negligible-relative-correction regime. |
| 2 | Connected gauge tree, near-linear violating shell, symmetry-breaking perturbation | Preserved; candidate extension of D. Its own upper bound rules out extensive target-average growth at logarithmic time. |
| 3 | Extensive linear-time collective phase profile; static strip conditions | Preserved; not evidence of logarithmic scrambling; earlier defect route superseded by V4. |
| 4 | Exact static boundary sum rule and deterministic inverse-N bulk integral | Reconstructed in A and B. Highest priority. |
| 5 | Source isolation, diffuseness, termwise versus norm locality | Preserved; conditional class results, not general pair theorem. |
| 6 | Weighted spectral response matrix and hybrid geometry | Main matrix proof reconstructed in B. Hybrid/diffuse results preserved. |
| 7 | Asynchronous threshold and exponential networks; conditional augmented scrambler | Threshold and window consequences reconstructed in C. Augmentation preserved as conditional. |
| 8 | Polynomial time lower bounds for diffuse sources and commuting models | Preserved; possible separate paper; not an unrestricted no-go. |
| 9 | Quadratic gauge obstruction and interacting Pauli graph simulation | Preserved; finite-system evidence only for positive spreading. |
| 10 | Factorial moments, positive-density Lanczos coefficients, 31-qubit estimates | Preserved; interesting separate project; no inference to real-time extensive scrambling. |
| 11 | Thermal moment bounds and spatial light cone | Preserved; candidate operator-growth paper. |
| 12 | Coherent branching acceleration in prepared states | Preserved; subextensive growth and not Gibbs Heisenberg spreading. |
| 13 | Seed-sector rarity, controlled extensive endpoint, spectral matching | Preserved; controlled not autonomous, equal spectral measures not transfer. |
| 14 | Generic nonresonance gives extensive late-time thermal signal | Preserved; no quantitative logarithmic onset, small perturbations may require very long times. |
| 15 | Perturbation stability, delayed scrambling, finite-window spectral criterion | Preserved; supports why exact nonresonance is insufficient. |
| 16 | Recursive approximate contour contraction and error bounds | Preserved; coarse-time results not certified continuous-time values. |
| 17 | Exact discretized front and energy-transfer defect | Preserved; explicit warning against mistaking a split circuit for autonomous evolution. |
| 18 | Energy-transfer tails, power-law thermal comparison, front suppression | General comparison reconstructed in E1. Mirror-specific concentration results preserved. |
| 19 | Fractional Gibbs comparison and single-pass clock freezing | General comparison reconstructed in E2. Specific clock theorem preserved. |
| 20 | Recurrent clocks and collective current estimate | Preserved, deprioritized; no extensive log-time lower bound. |

## Specific adversarial findings

1. **Collective-versus-individual ambiguity.** The current public statement names specified probes and a “genuine large-N early scrambling regime.” V1 meets the numerical window, not any independent global chaos criterion. The proof that C approaches four for the same pair does not make it an extensive scrambler. If the task defines genuine separately, Theorem D is not a full answer. No official verdict is available.
2. **Sharper bulk statement.** The integral budget excludes exact equality of the rate with 2πT for a uniformly exponential diverging positive-time window with prefactor bounded below by a constant/N. It does not imply a uniform spectral gap below that rate for variable rates or amplitudes. The explicit length/endpoint trade-off is in C.
3. **Correction: almost all sources.** Prior V4 summary overstates an additive O(1) bound for almost all individual sources. V7 moment estimate gives a vanishing failure fraction when the subtractive loss diverges, for example ε log N with fixed ε>0. A fixed subtractive constant need not imply a vanishing fraction. The O(1) bound remains valid for the bulk average and symmetry-equivalent row averages.
4. **Covariance sign.** In the new seeded 4-site example, the smallest off-diagonal K is -0.3716512417 although K is PSD. The exact proof requires PSD only on collective quadratic forms. One cannot use it to eliminate every row's negative covariance. This finite counterexample to entrywise positivity does not refute an N-asymptotic bound on an averaged row.
5. **Width restriction of V1.** A transfer-chain exponential is a tangent approximation to a strictly concave log-profile. Uniform relative approximation on the chosen rising branch requires width o(sqrt(log N)) when the full-Gibbs correction is relatively negligible. A Θ(log N) window is not obtained merely by increasing the original width. This is an analytical no-go for that mechanism, not for all Hamiltonians.
6. **Normalization and hypotheses.** The main proof is for tensor-product site-local commuting Hermitian involution probes and uses a mixed-probe reduction; distinct Majorana anticommutator OTOCs need a different argument. V18–19 assume a bounded termwise incidence sum, stronger than norm-locality for general k>=3. Keep these conditions distinct. A first crossing bound does not imply an exponential-window bound for vanishing signals.
7. **Scope of the new tests.** The new Fourier audit explicitly computes the real-time commutator spectrum without invoking the analytical-strip construction. It compares all entries against the static boundary sum rule. The largest discrepancy was 1.954e-14. The tests include mixed-axis site probes, 1-, 2- and 3-local Hamiltonians and three positive temperatures. The new thermal tests compare both general and Gibbs-specific inequalities. All are finite floating-point checks. No independent external researcher or second independent model has reviewed the results in this turn.
8. **Prior art.** Ma, Li and Deng 2611.20958 already derive deterministic analytic-strip reductions, double-average defects and a Poisson/swap boundary lemma; their random-spin applications use centering and source isolation. Candidate novelty is the deterministic norm-locality matrix estimate and exact physical-boundary covariance, not those underlying methods. Absence of the word Bernstein in one PDF does not establish priority. Existing literature already distinguishes exponential OTOCs from chaos, and perfect transfer itself is known.
9. **Unfinished ambitious direction.** No new autonomous extensive logarithmic-time scrambler was proved. The present iteration tested a wider transfer window and proved the curvature obstruction; the more ambitious alternative mechanisms remain unproved. Recommend independent review of the strong existing theorem before further architectural speculation.

## Recommended disposition

One focused manuscript: A–D plus concise E as an appendix. Expert reviewers should examine A/B first; if a flaw is found, remove dependent consequences. D and E are independently derived and remain separately reviewable. The archived V10–V11 operator-moment results and V8–V9 no-go results could form separate work only after their own proof/priority audit. Do not present twenty candidate notes as twenty independent established discoveries.
