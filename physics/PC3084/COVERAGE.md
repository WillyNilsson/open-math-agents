# PC-003084: formal coverage audit

Reviewed 10 December 2026 against the actual source of the seven support modules and `REGISTERED_SCOPE_COUNTEREXAMPLE.md`, together with the retrieved official `Challenge.lean`. This document audits what the statements prove; compiler acceptance and the official challenge verdict are separate checks.

## Finding

The seven support modules prove substantive finite matrix algebra, spectral positivity, scalar growth consequences, a complete explicit scalar early window, and a conditional Gibbs trace identity. **Every quantitative condition of the registered early-window predicate is now proved for the explicit sine-power response. The modules do not define the proposed `PC003084.Family` or identify its actual thermal correlator with that response.** They also do not prove either official target. All seven compile successfully on the exact official Lean 4.35.0/mathlib pins. This is partial formal verification of the full physical claim, not a pass of `PC003084.thermalChaosCounterexample`.

## Coverage and explicit hypotheses

### MatrixCore.lean

- `exists_nested_layers`: every nonnegative vector on a finite index type has a nonnegative finite linear combination of nested indicator vectors. The decomposition is constructed; it is not assumed.
- `rectangle_to_quadratic`: for real matrices S, nonnegative weights J, and a real constant c, assumes **every** rectangular subset sum of S is at most c times the minimum of the two J-masses. It proves `xᵀSx ≤ c Σ Jᵢxᵢ²` for every nonnegative x. The conversion of the minimum to intersection mass is justified by the proved nested decomposition.
- `deterministic_response_bilinear`: assumes J≥0, α≥0, M entrywise nonnegative and symmetric, `Mᵢⱼ ≤ α(Sᵢⱼ−Kᵢⱼ)`, the rectangular subset bound on S, and `xᵀKx≥0` for every real x. It proves the weighted bilinear bound for all x,z, including zero-weight/zero-energy cases.
- `thermal_constant_response_bilinear`: specializes α to β²/(2π) and c to 2k, proving the exact coefficient kβ²/π. It retains the explicit matrix hypotheses above. `deterministic_response_sum` gives the corresponding total-response bound.

**Unformalized physical connection:** define M,S,K from the Hamiltonian and Gibbs state; prove the exact strip/Fourier sum rule yielding entrywise domination; prove symmetry and nonnegativity for the actual M; and derive the rectangular bound from k-locality via the conditioned trace formula and Bernstein inequality. No theorem in this module establishes those premises from `Family.IsAdmissible`.

### SpectralGram.lean

- `complexGram_identity`: for arbitrary finite complex features v and real weights w, expresses the quadratic form of `Kᵢⱼ=Σᵣwᵣ Re(conj(vᵢᵣ)vⱼᵣ)` as a sum of squares of weighted real/imaginary feature sums. No positivity is needed for this identity.
- `complexGram_nonnegative`: assumes w≥0 and proves PSD of that explicit Gram matrix.
- `thermal_spectralGram_nonnegative`: assumes h≥0 and uses a proved scalar inequality `ω tanh(hω)≥0` to obtain PSD for those specific spectral weights, for arbitrary real gaps and complex features.

**Unformalized physical connection:** identify the paper's spectral covariance with this Gram matrix using an energy eigenbasis, the conjugated Gibbs square roots, and the commutator superoperator. In particular, PSD of the explicit Gram construction does not prove its equality to a strip-boundary derivative.

### GrowthWindow.lean

- `fixed_rate_lt_of_diverging_windows`: assumes eventually nonnegative ordered time intervals, diverging lengths, and a uniform upper bound B on `∫exp((rate−Λ)t)dt` over each interval. It concludes the strict inequality `rate<Λ`, including exclusion of equality.
- `finite_window_deficit`: assumes `0≤s<t`, `0<B<t−s`, and the same exponential integral bound. It proves `log((t−s)/B)/t ≤ Λ−rate`.
- `observable_to_exponential_budget`: assumes a continuous real observable, Λ≥0, positive size N and lower-envelope coefficient a, a lower envelope `(a/N)exp(rate*t)` on a nonnegative interval, and a weighted-integral budget K/N. It derives the bound K/a for the transformed exponential integral.
- `collective_rate_strict`: applies that result to a sequence with diverging intervals and a fixed positive inverse-size lower-envelope coefficient.
- `collective_rate_of_uniform_relative_fit`: assumes each observable is continuous and nonnegative; Λ≥0; a fixed positive lower bound a/(n+2) on the fitted prefactor; eventually nonnegative intervals with diverging lengths; uniform relative-fit error tending to zero; weighted integrability; and an eventual **global** weighted integral budget K/(n+2). It derives `rate<Λ`. `interval_budget_of_global` proves the restriction from the global budget to the window.

**Unformalized physical connection:** establish the global integral budget for the actual system-wide averaged thermal commutator. It is an explicit hypothesis, not a consequence of the registered selected-pair assumptions proved here. The result cannot be presented as a proof of the official general selected-pair chaos-bound alternative. The final full-fit corollary is included in the successful reproduced build and axiom report.

### TransferWindow.lean

- `logSin_tangent_bound`: on `[π/6,π/3]`, proves the quadratic remainder bound for log(sin x) about π/4.
- `sin_power_exponential_fit`: assumes a positive integer chain length n and that the shifted angle is in that interval; proves the quantitative relative-fit bound for the scalar sine-power profile.
- `sin_power_uniform_fit`: assumes nonnegative width w and `|g|w/n≤π/12`; proves a single bound simultaneously for all displacements `|u|≤w`.
- `sin_power_uniform_relative_limit`: assumes eventually positive chain lengths, nonnegative widths, the eventual phase bound, and `w²/n→0`; proves uniformly vanishing relative fit error for the scalar profile.

**Physical connection:** prove that the proposed Hamiltonian's actual thermal correlator equals the sine-power profile. The generic relative-limit theorem itself assumes the relevant width and phase limits; `ScalarWindow.lean` now proves those limits for the specific chosen width and assembles all scalar window conditions.

### TransferIndex.lean

- `oddRound_positive` and `oddRound_odd` prove positivity and oddness of `2 floor(x/2)+1` using the natural floor.
- `oddRound_error` assumes x≥0 and proves a rounding error of at most one.
- `inverse_size_prefactor` assumes real N≥1 and c>0 and proves the precise bounds `4exp(−c)/N ≤ 4exp(−c*oddRound(log N/c)) ≤ 4exp(c)/N`.
- `odd_log_index_tendsto` assumes c>0 and proves divergence of the odd rounded logarithmic index for the experiment size N=m+2.

**Instantiation:** `ScalarWindow.lean` now chooses c=log2+π/2 and combines the index with the chosen time windows. Establishing that the chain fits inside N sites eventually and defining the small-N fallback physical family remain part of the unformalized physical construction.

### ScalarWindow.lean

This module has no unproved hypotheses for its final theorem. It defines, for experiment index m and N=m+2:

- `cost = log 2 + π/2` and positive odd `chain m = oddRound(log(N)/cost)`;
- `size m = (chain m : ℝ)`, `center m = size m * π/16`, and `width m = (size m)^(1/4)/4`;
- `left = center − width`, `right = center + width`, `prefactor = 4 exp(−cost * size)`;
- `response m t = 4 sin(4t/size m)^(2 * chain m)`.

`complete_scalar_window` proves a positive rate of 8, positive constant upper and lower inverse-N bounds on the prefactor, an eventual microscopic cutoff of 1, eventual ordered endpoints, diverging interval length, and—for every ε>0—eventually the relative exponential-fit inequality and absolute smallness bound simultaneously for every t in the interval. Its ingredients include `prefactor_bounds`, `window_length_tendsto`, `microscopic_cutoff`, `relative_fit`, and `uniformly_small`; the width and phase limits are proved rather than assumed.

**Exact predicate comparison:** the theorem's conjunction is precisely the body of official `PC003084.HasEarlyScramblingWindow response 8` after supplying the explicit prefactor, left, and right witnesses. Both use the same eventual quantifiers, denominator m+2, and a single ε for the fit and smallness conditions. No scalar quantitative gap remains. The support module does not import the official definition, so its theorem is stated as the fully expanded conditions rather than under that registered name.

**Remaining physical connection:** show the proposed admissible family's `Family.correlator 1` eventually equals this response, for every time, after the finite small-N modification. Eventual equality suffices for transferring all the window conditions. The source does not prove this equality or construct the family.

### GibbsParity.lean

- `conserved_unitary_trace`: for arbitrary finite complex matrices K,P and scalar z, assumes `P†P=I` and `KP=PK`. It proves `tr(K(zP)†K(zP))=|z|² tr(K²)`.
- `conserved_unitary_correlator`: additionally assumes `tr(K²)≠0` and proves the exactly normalized real correlator is |z|².

**Unformalized physical connection:** prove the commutator actually has the form `zP` with `z=−2u(t)`; prove the parity identities for the embedded qubit chain; set `K=exp(−H/(2T))`; identify `K²=exp(−H/T)`; and establish the partition function is nonzero. The lemma does not construct H, derive its dynamics, or prove these assumptions for it.

## Written supplement versus Lean claims

The current supplement correctly labels itself a written candidate without a completed official Lean proof or passing verdict. Its final coverage paragraph now identifies `ScalarWindow.complete_scalar_window` as proving every quantitative window condition for the explicit scalar response. This agrees with the actual theorem. Its claims about the rounding, transfer estimates, and conditional Gibbs trace reduction also match their sources and successful build reports. No substantive overstatement of Lean coverage was found.

The supplement still explicitly leaves the Hamiltonian family, operator embeddings, locality and norms, Jordan–Wigner evolution, transfer amplitude, physical correlator identification, and finite small-N patch unformalized. These disclosures remain necessary. The packaged supplement's opening status sentence has also been updated to describe the complete scalar coverage.

## Source integrity and validation boundary

A token scan after stripping nested block comments and line comments found **no `sorry`, `admit`, `axiom` declarations, `unsafe`, `native_decide`, or `run_tac` in any of the seven modules**. None declares `PC003084.thermalChaosBound` or `PC003084.thermalChaosCounterexample`. This scan supplements compiler/axiom checks; it is not a substitute for them.

The portable validation report at `checks/verification_report.json` records seven exit codes of 0 on Lean 4.35.0, with the exact official mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. Every module's recorded source hash matches the current delivered source and its portable copy. The report includes both the final `GrowthWindow.collective_rate_of_uniform_relative_fit` and `ScalarWindow.complete_scalar_window`; their logs were inspected directly. All printed axiom closures contain only `propext`, `Classical.choice`, and `Quot.sound`, with no unexpected axiom or `sorry` warning. The report explicitly states that no official PC-003084 target and no hosted Physics Commons verdict has been checked.

These are ordinary kernel-checked support-module builds. The recorded `#print axioms` output covers the listed declarations and does not replace the official comparator's environment audit. Keep the report and source hashes with the delivered files.

## Feasibility of completing the registered target

The existing work does not leave only a short assembly proof. The main missing part is the construction and exact dynamics of a finite qubit chain in the official dependent product basis: support embeddings and norms, Jordan–Wigner/CAR algebra, closure of Heisenberg evolution, the finite-spin/Krawtchouk transfer amplitude, and the connection to the Gibbs-normalized trace. The installed Physlib/QuantumInfo source contains useful Pauli, Kronecker, Hermitian-matrix, exponential, and Schatten machinery, but the library survey found no prebuilt Jordan–Wigner or perfect-transfer theorem that closes these steps. The scalar final assembly is now complete. It does not remove the missing quantum-operator formalization or establish admissibility of the physical family.

A defensible submission description is: **written candidate counterexample to the registered quantitative formulation, with a kernel-checked complete scalar early window and supporting matrix results; the physical-family construction and full official target formalization remain pending.** A complete official Lean counterexample claim requires the remaining bridges and an actual passing official checker verdict.
