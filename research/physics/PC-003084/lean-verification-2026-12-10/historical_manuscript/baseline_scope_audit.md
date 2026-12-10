# PC-003084: adversarial audit of formal scope

Audit performed on 10 December 2026 by ChatGPT / GPT-6 Astra Pro, as a separate review agent. Project direction: Willy Nilsson. This is an internal AI review, not independent human peer review. This report reviews source statements and mathematical scope. Compilation, kernel axiom output, and any official comparator verdict must be taken from the corresponding execution logs produced by the verification task.

## Main finding

The four final Lean modules prove useful finite-matrix and scalar-analytic implications. Their combined single-file source has now successfully compiled under Lean 4.35.0. They do not prove either official PC-003084 target. The missing parts are substantive mathematical formalization, rather than a missing invocation of the checker.

The official downloaded `Challenge.lean` also resolves an uncertainty in the older manuscript: its growth premise is exactly the stated numerical exponential window. It contains no additional condition of chaotic dynamics, ergodicity, extensive operator spreading, or order-one response across many sites. Consequently the manuscript's engineered transfer construction is a candidate for the formal counterexample alternative. The remaining limitation is that this candidate has not been connected to the official Hamiltonian definitions by Lean proofs.

One precise scope correction is needed in the manuscript's arbitrary-probe extension. The central same-probe matrix theorem is unaffected.

## 1. Official definitions and their strength

The checked task source is `official_task/tests/verifier/lean/Challenge.lean`. It defines a family of finite complex matrix Hamiltonians indexed by system size `N = n + 2`, together with two norm-one probes on distinct sites.

`Family.IsAdmissible` requires:

1. Every local dimension is positive.
2. The two chosen sites are distinct and both probes have operator norm one.
3. There is one fixed interaction order `k` for the whole family, and every Hamiltonian is Hermitian and a sum of embedded terms on at most `k` sites.
4. A single uniform constant bounds `‖H_N‖/N` from above.
5. A single uniform constant bounds commutators with **every** norm-at-most-one operator on **every** individual site.

The norm scope is `Matrix.Norms.L2Operator`. The operator and tensor-embedding definitions use the complete product basis. The complement coordinates must agree in `embed`, giving the identity on the complement. The growth assumption guarantees nonempty intervals eventually, positive inverse-size prefactors eventually, and a positive fixed lower bound on starting time. The small-signal and relative-fit requirements are uniform throughout the intervals. These conditions do not have an empty-window or negative-prefactor loophole.

`Family.correlator` uses matrix exponentials of the actual Hamiltonian to define both the dynamics and the Gibbs factors. For positive temperature and a Hermitian finite matrix, its expression agrees with the real part of `Tr(rho^(1/2) D† rho^(1/2) D)`. Merely declaring a scalar function with the desired growth cannot satisfy this definition.

The formal definition does **not** require:

- Nonzero couplings on every pair of sites.
- A positive lower bound proportional to `N` on the energy norm or spectral width.
- Uniformly bounded local Hilbert-space dimensions.
- A positive density of responding pairs, late-time saturation, or an extensive scrambling diagnostic.
- A window occupying a fixed fraction of `log N`.

These are observations about the formal statement, not recommendations to exploit malformed definitions. They explain which mathematically ordinary constructions are actually allowed by this task.

## 2. Existing Lean modules: what their statements establish

### MatrixCore.lean

The finite index type is arbitrary. The real matrices `M`, `S`, and `K` are two-index functions. The module proves the finite nested-indicator decomposition instead of assuming it. That discharges a genuine step in the layer-cake argument. It also treats zero weighted energies explicitly, avoiding division by zero.

The main theorem, `deterministic_response_bilinear`, takes these explicit premises:

- `J_i >= 0` and `alpha >= 0`.
- `M` is entrywise nonnegative and symmetric.
- `M_ij <= alpha (S_ij - K_ij)` entrywise.
- Every rectangle sum of `S` is at most `c` times the minimum of the two corresponding `J`-masses.
- Every quadratic form of `K` is nonnegative.

It concludes

`|sum_ij x_i M_ij z_j| <= alpha*c * sqrt(sum_i J_i x_i^2) * sqrt(sum_i J_i z_i^2)`.

`thermal_constant_response_bilinear` specializes `alpha = beta^2/(2*pi)` and `c = 2*k`, including the exact constant `k*beta^2/pi`. `deterministic_response_sum` gives the total-sum consequence. Neither theorem requires `M` itself to be positive semidefinite; entrywise positivity, symmetry, absolute-value domination, and polarization suffice. This matches the manuscript's intended finite matrix step.

The module does not define quantum Gibbs states, time evolution, the physical matrices, the analytic-strip boundary sum rule, or the locality/Bernstein estimate. In particular the statements `hdom`, `hrect`, and `hK` remain premises whose physical derivations must be proved elsewhere. They are not custom axioms, but calling this a complete formal proof of the Hamiltonian theorem would still overstate its scope.

### GrowthWindow.lean

The module proves the scalar consequences of a supplied integral budget. Its meaningful connections include the lower bound on the hyperbolic-secant thermal weight, conversion from an observable lower envelope and thermal-weighted integral budget to a transformed exponential integral bound, and the finite-window logarithmic rate deficit.

`collective_rate_strict` proves that a fixed rate is strictly below the thermal rate when a continuous sequence of observables has a fixed positive inverse-size exponential lower envelope over diverging positive-time windows and a compatible inverse-size integral budget. The integral budget is a hypothesis; it is not derived from a Hamiltonian in this file. The theorem quantifies over abstract observables and does not identify them with `Family.correlator` or a physical pair average.

The source comment about a half-prefactor explains how one may use a relative fit, but the main statement itself takes the lower envelope directly. `relative_fit_lower` proves the elementary half-prefactor step; users still need to assemble it with the original asymptotic window hypotheses.

### TransferWindow.lean

The module proves a uniform scalar approximation for the sine-power transfer profile. For positive natural `n`, and phase shifts kept in `[pi/6, pi/3]`, it establishes

`|sin(pi/4 + g*u/n)^(2*n) / ((1/2)^n * exp(2*g*u)) - 1| <= exp(8*g^2*u^2/n) - 1`.

It then proves uniform convergence of the relative fit when the squared window width divided by chain length tends to zero, with the phase and positivity conditions explicit.

This verifies a quantitative analytic ingredient of the transfer construction. It does not construct an operator family, prove the Jordan-Wigner identities, evaluate a matrix exponential, prove the actual Gibbs correlator equals the sine-power function, choose rounded chain lengths from the total site number, or establish all inverse-size prefactor and small-signal limits required by `HasEarlyScramblingWindow`.

### ScalarWindow.lean

Added during the verification turn, this module expresses the transfer profile in absolute time, proves inverse-size prefactor bounds from an explicit bounded-rounding hypothesis, and assembles the full numerical scalar-window conditions from explicit assumptions on integer chain lengths and real window widths. Its final theorem `scalar_window_from_sequences` includes the positive exponent, inverse-size prefactors, positive starting-time cutoff, diverging width, uniform relative fit, and uniform small signal.

The integer sequences, rounding error bound, width limits, and vanishing upper envelope remain explicit hypotheses. It does not construct those sequences or identify the scalar profile with an admissible Hamiltonian correlator. It therefore narrows the analytic gap but does not prove `thermalChaosCounterexample`.

### Source trust inspection

The reviewed supporting modules contain no `sorry`, `admit`, user `axiom` declarations, `native_decide`, kernel-skipping option, custom elaborator, or foreign-code proof shortcut. A source scan alone does not establish their complete transitive axiom dependencies. Successful compilation plus `#print axioms` output is the appropriate evidence for the ordinary Lean proof check; the official comparator's exported-environment replay is an additional separate check. The harmless `linter.unusedSectionVars` option only changes a linter.

## 3. Concrete manuscript correction: selected probes versus arbitrary probes

At the start of the manuscript, `J_i = ‖[H,B_i]‖` and `J = max_i J_i` refer to the **chosen** involution family. The subsequent block-probe extension states

`‖[H,O_S]‖ <= 2 |S| J ‖O_S‖`

using successive one-site Haar twirls. That estimate requires a bound uniform over **all** norm-one operators on each site. It does not follow from the chosen-probe definition of `J`.

A direct counterexample to the literal notation is `H = sum_i Z_i` with chosen probes `B_i = Z_i`. Then every chosen-probe commutator vanishes, so `J = 0`. However, for `O_S = X_i`, `‖[H,X_i]‖ = 2`, contradicting the displayed extension with that `J`.

Repair: introduce

`J_all = sup_{i, ‖O_i‖ <= 1} ‖[H,O_i]‖`

in the arbitrary, mixed, and block-probe extension, or explicitly assume a uniform bound of this type. The original matrix theorem for one selected family should retain its sharper probe-specific weights `J_i`. This is also the uniform norm condition actually present in official `Family.IsAdmissible`.

The central same-family A/B argument and the engineered Pauli construction D are unaffected by this notation repair. This audit found no additional algebraic contradiction in the nested-layer, Gram-subtraction, or polarization implications. It is not a full independent reconstruction of every analytic theorem in the manuscript.

Suggested replacement wording at the start of **Other local probes**:

> For extensions to arbitrarily chosen source, target, or block probes, assume the uniform one-site bound `J_all = sup_{i, ‖O_i‖ <= 1} ‖[H,O_i]‖ < infinity`. This is a separate quantity from the probe-specific `J_i = ‖[H,B_i]‖` in (3). Apply the random-choice argument with each selected family's commutator weights bounded by `J_all`. The mixed-family spectral norm is then bounded by four times `k beta^2 J_all/pi`. The convex and real/imaginary decompositions give the stated additional factors. For a block `S`, successive one-site Haar twirls give `‖[H,O_S]‖ <= 2|S| J_all ‖O_S‖`.

## 4. Simpler honest route to the official counterexample

Because the official hypotheses only impose an upper extensive-energy bound and permit arbitrary subsets, the complete-graph `Q^2` layer is unnecessary for the formal counterexample target. One engineered XX transfer block on `m = n + 1` sites, with inert spectator sites, is sufficient as a candidate. The odd chain parameter can be chosen near `log(N)/(log(2)+pi/2)` as in the manuscript.

The simplified candidate has fixed interaction order two, a uniform one-site commutator bound, and `‖H_N‖ = O(log N) <= O(N)`. The unperturbed derivation gives the exact fixed-temperature correlator

`C_N(t) = 4 sin(g*t/n)^(2*n)`

for the endpoint Pauli probes when `n` is odd. The parity operator in the commutator commutes with the Hamiltonian, which is why the normalized Gibbs factor cancels. No mean-field Gibbs tilt, thermal perturbation comparison, or relative remainder estimate is then needed.

This simplification does not supply the missing Lean proof. The tensor-product Hamiltonian and probe definitions, their operator-norm estimates, the exact evolution identity, and the asymptotic reindexing all remain to be formalized. It is a clearer route to the actual formal target than trying to derive a pairwise bound from the collective response theorem.

The stronger fully connected model can remain a separate manuscript result. Claims about genuine extensive chaotic scrambling remain outside what this candidate establishes.

### Exact operator identity and sign check

Use the manuscript convention `c_l = (product_{r<l} Z_r)(X_l - i Y_l)/2` and positive hopping coefficients in `H = sum_l w_l(c_l† c_{l+1} + c_{l+1}† c_l)`. In direct spin matrices this is `-sum_l (w_l/2)(X_l X_{l+1} + Y_l Y_{l+1})`. The minus sign follows from the Jordan-Wigner convention and should be retained when formalizing the operator identity.

For `A = X_1 = c_1 + c_1†` and `B = X_m`, all `c_l` with `l < m` commute with `B`. With `P = product_{l=1}^m Z_l`, the endpoint commutators are `[c_m,B] = -P` and `[c_m†,B] = P`. The transfer amplitude is `u(t) = (-i)^n sin(g*t/n)^n`, where `m = n+1`. Hence

`[A(t),B] = (conjugate(u(t)) - u(t)) P`.

For **odd** `n`, `u(t)` is purely imaginary for real time, so this is `-2u(t)P`. Also `P†P = I` and `[H,P] = 0`. Therefore `P` commutes with the Gibbs square root and

`Tr(rho^(1/2) D† rho^(1/2) D) = 4|u(t)|^2 Tr(rho) = 4|u(t)|^2`.

Inert spectators contribute identity factors to the dynamics and a trace-one Gibbs factor. The temperature independence follows from this exact commutation argument, not from a high-temperature approximation. For even `n`, the chosen `X/X` endpoint commutator instead vanishes identically; the odd-rounding condition is essential for these probes.

An independent direct-spin diagnostic in `sparse_transfer_check.py` checked the **operator** identity and then the actual Gibbs correlator for `n = 1, 3, 5`, each with one explicitly tensorized inert spectator, at three times and inverse temperatures `0.1`, `1`, and `7`. All 27 cases passed. Maximum entrywise operator-identity error was `1.243e-13`; maximum Gibbs-correlator error was `1.867e-14`. The raw results are in `sparse_transfer_check.json`. These are floating-point diagnostics, not formal proofs or an official verdict.

## 5. Official checker inconsistency: mutually exclusive targets

The official targets are:

- `thermalChaosBound`: every admissible growth family satisfies `rate <= 2*pi*T`.
- `thermalChaosCounterexample`: an admissible growth family exists with `2*pi*T < rate`.

They are logical alternatives. If both were proved in a consistent kernel under the stated permitted axioms, instantiating the universal theorem at the counterexample would yield `rate <= 2*pi*T < rate`, a contradiction.

However, `check.py` assigns weight one to each and sets `L4` at score two and `L3` at score one. Its comment says that every target proved resolves the statement. In contrast, the task's `statement.md` correctly says a verified proof of either alternative settles it and explicitly allows the unused target to retain its placeholder.

Thus a correct proof of either alternative can at most receive score one / `L3` under this harness, despite settling the stated either-or question. This is a scoring/label inconsistency to report to the maintainers, not permission to change the checker or seek an inconsistent proof. The axiom restrictions should reject any use of the other target's placeholder.

Neither present module set contains either official target, so the inconsistency does not create acceptance of the current partial result.

## 6. Recommended exact claim for a submission of the present work

Use the **partial result** category while the physical realization and official target remain unproved in Lean. A precise description is:

> A Lean formalization of the finite response-matrix implication underlying a deterministic collective scrambling estimate, together with scalar integral-budget growth bounds and uniform sine-power transfer-window estimates. The Hamiltonian-to-budget derivation and the Hamiltonian realization of the transfer profile remain outside the formalized modules. No official target theorem or full-solution checker acceptance is claimed.

The public report should distinguish:

1. Which statements compile under the chosen pinned Lean/mathlib runtime.
2. Which axiom dependencies the compiled declarations report.
3. Whether the exact official checker was run and its actual JSON output.
4. Which stronger physical claims still rest on the manuscript's mathematical arguments.

Do not present an arbitrary support-lemma comparator success as acceptance of `PC003084.thermalChaosCounterexample` or `PC003084.thermalChaosBound`. Do not describe a normal module compilation as an official Commons verdict.

## 7. Execution update

The final four-module single-file input compiled under Lean 4.35.0 with exit code zero in 48.731 seconds. Its source is 49,192 bytes with SHA-256 `67b5fb1807cf90ce602c2e15292317c7755e18728c227ce5ed19d6c3af5da06f`. The combined-source build emitted ordinary linter warnings and printed only `propext`, `Classical.choice`, and `Quot.sound` for the four matrix declarations whose axiom-print commands were included. The separate full declaration audit supplies the wider axiom inspection.

The untouched official `check.py` was then run on this exact combined input. It returned:

```json
{"valid": false, "level": null, "milestone": null, "score": null, "message": "Lean environment not found at /opt/lean-env"}
```

This is an actual environment failure before theorem checking. A separately labeled local adapter rebased only the runtime/project paths, retained the same targets, comparator, axioms, scoring and official sandbox entry point, and was attempted on an earlier two-module snapshot. It reached an external 120-second execution limit before returning a comparator verdict. The adapter experiment establishes no proof verdict and is not an official acceptance. Details and logs are in `official_check_logs/`.

## Source identity for the initial review

| Source | SHA-256 |
|---|---|
| manuscript.md | `23289bb8fd7df9bafd61e943ba65db37bcc8e7fc4dd30976aaa0d18498afe3ef` |
| MatrixCore.lean | `a51611c53104f30caef54f81be6fa448d62058873c41333007a207b6a67c30a1` |
| GrowthWindow.lean | `0d26c5f378c2ecce60787476ba551669623111524a18dc1e819ca6246dd4393b` |
| TransferWindow.lean | `e4ad7f6067bcfa523778f5d4639a80477bea8d3dfbaf08b4cfc00f0f99718dd6` |
| Official Challenge.lean | `662ddb6ba53852c920451ce0edf77e4868065f08fdd241845d5595357255dd73` |
| Official check.py | `203a650d9769a1409f988d8babdddd53c13fd5748556b1c91ed8ccd48446e787` |

Paths reviewed were under `<SOURCE_WORKSPACE>/`. Changes to these sources after the hashes above require reassessing the affected claims.

The final compiled supporting sources under `lean/` have the following identities. The changes from the initial sources adapt imports and proofs to the actual Lean 4.35.0 runtime, with the additional ScalarWindow module described above.

| Final source | SHA-256 |
|---|---|
| MatrixCore.lean | `d5267569e37192ce380649b4a35fd06b0e336f21b2c3fff48faee4fac2d9a754` |
| GrowthWindow.lean | `d7c0c33b13fd5c92ce667c7e8673cb5b1ab2e3795a7bdafff877f13c6f79fd84` |
| TransferWindow.lean | `7bf5b38af9ed9d1b817fd8e0346f6a96c957d9643436bb1904181dfc58c3b3a4` |
| ScalarWindow.lean | `2d706619deffaf852391784f343801604111335212d6d008cefc0c423b7bb307` |
