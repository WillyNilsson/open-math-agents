# From one counterexample to general growth-window obstructions

**Research continuation, 11 December 2026.** Willy Nilsson directed the project. ChatGPT (GPT-6 Astra Pro, with parallel agents of the same model) developed the mathematics, Lean proofs, checks and research notes. Internal agent review is not independent human peer review.

## The result of this continuation

The earlier PC-3084 construction gave one formally checked counterexample, with fitted rate 8 at temperature 1. We have now proved a stronger theorem in Lean: **the registered fitted rates have no finite universal upper bound even when the temperature, local dimension and numerical interaction bounds are fixed**. Each selected family works at every positive temperature. The seven new modules and their compilation records accompany this report.

A second, written theorem removes the main physical restrictions of that formal construction. It uses the ordinary uniform XX chain, with the same nonzero coupling on every bond and all spins participating. The same Hamiltonian sequence realizes every positive fitted rate by changing the selected probe separation. This argument includes the actual finite-temperature Gibbs factor and the finite-boundary error. It has been checked internally and supported by numerical diagnostics, but has not yet been formalized in Lean or externally reviewed.

Together these results identify a general issue with defining scrambling through a selected pair and a freely positioned exponential fitting window: a very small propagation tail can have an arbitrarily large fractional growth rate while all microscopic interactions remain bounded. The signal remains small throughout the window. The conclusion concerns that precise definition; it does not establish arbitrarily fast transport of an appreciable signal across the whole system.

## 1. What is formally proved

The main declaration is in [PhaseFamily.lean](../../PhaseFamily.lean):

```lean
theorem arbitrary_rate_fixed_scale (R : ℝ) :
    ∃ (F : PC003084.Family) (rate : ℝ),
      R < rate ∧ HasFixedMicroscopicScale F ∧
        ∀ T > 0, F.HasThermalGrowth T rate
```

The quantifiers matter. Given any proposed finite upper limit R, the theorem produces a family and a rate larger than R. The numerical resource bounds below are the same for every such choice. Once that family is selected, it satisfies the registered growth conditions for every positive temperature. The theorem does not obtain large rates by increasing the coupling normalization or lowering the temperature.

| Resource or condition | Uniform formal guarantee |
|---|---|
| Local Hilbert-space dimension | Exactly 2 at every site |
| Probes | Distinct sites, both local operator norms exactly 1 |
| Hamiltonian | Hermitian and two-local in the registered definition |
| Individual engineered hopping weights | At most 4 in absolute value |
| Hamiltonian operator norm | At most 4N |
| Commutator with any one-site contraction | At most 16, including complex non-Hermitian contractions |
| Temperature | Every fixed T>0, using the same selected family |
| Fitted rate | Exceeds any prescribed finite R |
| Prefactor | Bounded above and below by positive constants times 1/N |
| Window | Length tends to infinity; eventually beyond a fixed cutoff |
| Error and signal | Relative exponential-fit error and absolute signal both tend uniformly to zero |

Here N=m+2 is the number of qubits. The positive constants in the inverse-N prefactor bounds may depend on the fixed phase. The system-size threshold needed for a small fitting error also depends on that phase.

### How the larger family is constructed

For a fixed phase 0<θ≤π/4, set

\[
\lambda_\theta=8\cot\theta,\qquad
c_\theta=2(\theta\cot\theta-\log\sin\theta),\qquad
n_N=2\left\lfloor\frac{\log N}{2c_\theta}\right\rfloor+1.
\]

The same engineered XX-chain weights as in the earlier proof are used, with the active separation now chosen by this phase-dependent logarithmic index. Lean proves that the active chain fits in the N-site system for every N≥2. The exact registered correlator remains

\[
C_N(t)=4\sin(4t/n_N)^{2n_N}.
\]

Its window is centered at t_N=n_Nθ/4, has half-width n_N^(1/4)/4, and uses the prefactor a_N=4exp(−c_θn_N). A controlled Taylor estimate for log(sin x) gives the uniform exponential fit with rate 8cotθ. Taking smaller fixed θ makes this rate arbitrarily large.

The formal order of limits fixes θ first and then lets N tend to infinity. It does not assert uniform convergence if θ shrinks with N. At very small θ, the finite sizes required for a good fit can be extremely large. The active block still has O(log N) sites, other spins are spectators, and the engineered endpoint weights can become small. These restrictions are removed by the next written construction, rather than silently removed from the Lean theorem.

The new files are [PhaseAnalytic.lean](../../PhaseAnalytic.lean), [CotangentRates.lean](../../CotangentRates.lean), [PhaseIndex.lean](../../PhaseIndex.lean), [PhaseWindow.lean](../../PhaseWindow.lean), [PhaseFamily.lean](../../PhaseFamily.lean), [PhaseRegistered.lean](../../PhaseRegistered.lean), and [TemperatureUniversality.lean](../../TemperatureUniversality.lean). The last file also records the simpler temperature consequences of the earlier fixed-rate family.

![Exact scalar rates and finite-size fitting errors](figures/phase_windows.png)

The figure evaluates the exact scalar formula at 60 decimal digits. The horizontal size variable in the right panel is the active separation n, not the much larger total system size N. The source script and tabulated values accompany the figure.

## 2. A uniform chain with every site interacting

[UNIFORM_CHAIN_THEOREM.md](UNIFORM_CHAIN_THEOREM.md) gives the complete written argument for

\[
H_N=-\frac J2\sum_{j=1}^{N-1}(X_jX_{j+1}+Y_jY_{j+1}),\qquad J>0.
\]

Every nearest-neighbor bond has the same coupling J, independent of system size. The graph is connected, every site participates, and both the Hamiltonian norm and the energy width grow proportionally to N. The local commutator bound is at most 4J for every one-site contraction.

Fix an inverse temperature β>0 and any v in (0,1). Define

\[
r=\sqrt{1-v^2},\quad \alpha=\operatorname{arcosh}(1/v),\quad
\lambda=\frac{4Jr}{v}.
\]

Use the first spin as the source, and an even target site at

\[
m_N=\frac{\log N-\log\log N}{2\alpha}+O(1).
\]

The proof gives a precise clamped choice for all N. Around t_N=vm_N/(2J), with half-width Δ_N=m_N^(1/4)/(2J), the actual Gibbs-regularized commutator has a uniform exponential fit with relative error O(m_N^(−1/2)) and prefactor Θ(1/N). The signal tends to zero throughout the window. Every positive prescribed λ is obtained by taking

\[
v=\frac{4J}{\sqrt{\lambda^2+16J^2}}.
\]

For example, J=β=1 and v=1/2 give λ=4√3>2π. All physical bonds remain at strength 1. This is a written theorem about the same Hamiltonian sequence with different selected probe separations, stronger in this respect than the engineered Lean family.

### Why the thermal and boundary steps are substantive

The chain dynamics reduces the commutator exactly to a scalar amplitude times a Hermitian unitary:

\[
D_N(t)=-2i\sqrt{p_N(t)}P_N(t),\qquad
C_N(t)=4p_N(t)G_N(t).
\]

The scalar p_N is a tail probability for the one-particle propagator. The thermal overlap G_N is computed in the actual finite-N Gibbs state. It is not replaced by an infinite-temperature value. A dimension-independent comparison proves

\[
e^{-2\beta J}\le G_N(t)\le1.
\]

The normalized tail changes by o(1) across the fitting window, so G_N(t)/G_N(t_N) tends uniformly to 1. Its bounded center value can be included in the prefactor without assuming a thermodynamic limit for that value.

The half-line propagator is expressed through Bessel functions. The standard Debye expansion, together with explicit estimates for all tail ranges, gives both the tail amplitude and its normalized direction. The finite-end error is bounded by

\[
\frac{(Jt)^N}{N!}+\frac{(Jt)^{N+1}}{(N+1)!}.
\]

At t=O(log N), this is negligible even relative to the small signal amplitude. The extra −loglog N in the target distance cancels a 1/m_N factor in the Bessel asymptotic and is needed for the exact inverse-N normalization. The standard asymptotic inputs are identified in [NIST DLMF §10.19](https://dlmf.nist.gov/10.19) and [§10.20](https://dlmf.nist.gov/10.20); the remaining estimates are derived in the note.

### What its physical scope is

The uniform chain removes spectators, weak connecting bonds, engineered weights and subextensive energy. Those conditions alone therefore do not repair the selected-pair definition. The model remains integrable, the chosen pair is O(log N) sites apart, and the fitting interval occupies a shrinking fraction of the propagation time. The theorem does not prove extensive chaotic scrambling, response for a positive fraction of all pairs, or an exponential fit on a fixed fraction of a log N time interval.

The signal is a small tail ahead of a ballistic front. Its large logarithmic derivative is compatible with a bounded speed for substantial transport. Existing work already studies free-fermion fronts and velocity-dependent OTOC exponents, including [Khemani, Huse and Nahum](https://arxiv.org/abs/1803.05902). Establishing novelty of the exact selected-pair, actual-Gibbs and inverse-N formulation requires a fuller literature comparison. We make no priority claim. The result also does not contradict the [Maldacena–Shenker–Stanford argument](https://arxiv.org/abs/1503.01409) under its additional hypotheses.

## 3. The general mechanism and stability estimate

[GENERAL_MECHANISMS.md](GENERAL_MECHANISMS.md) extracts two reusable results. The first is a quadratic-Majorana algebra lemma: when a probe commutes or anticommutes with each axis of a Majorana expansion, the commutator squared is scalar. A bounded energy commutator of its normalized unitary controls the true thermal overlap. This separates the operator algebra from the particular graph or propagation profile.

The second is a general smooth-profile lemma. Suppose

\[
C_N(t)=A\exp\{n_N\ell(gt/n_N)\},
\]

where A,g>0 are fixed, ℓ is twice continuously differentiable near τ>0, ℓ(τ)<0, and ℓ′(τ)>0. Set c=τℓ′(τ)−ℓ(τ), n_N=log N/c+O(1), and t_N=n_Nτ/g. Then any diverging half-width w_N with w_N²/n_N→0 gives a uniform exponential fit of rate gℓ′(τ), with prefactor Θ(1/N) and a uniformly vanishing signal. This is a Taylor theorem with explicit error control. Its value here is to identify exactly why a local segment of a curved small-signal profile can satisfy the registered conditions.

[FINITE_N_STABILITY.md](FINITE_N_STABILITY.md) supplies a separate quantitative theorem for perturbing the earlier conserved-parity construction. For H_1=H_0+E, centered perturbation norm δ=inf_c‖E−cI‖, and unperturbed commutator D_0(t)=z(t)P, it proves

\[
\left|\frac{C_{H_1,\beta}(t)}{|z(t)|^2}-1\right|
\le\frac{\beta^2\delta^2}{2}
+\frac{8|t|\delta}{|z(t)|}
+\frac{16t^2\delta^2}{|z(t)|^2}.
\]

The dynamical perturbation must be small relative to the amplitude √C, rather than relative to C itself. The note also gives an operator-specific Duhamel estimate that can handle perturbations with large global norm when their effect on the relevant observables is small. It retains the full left-window amplitude correction, which matters when taking relative errors of a vanishing signal.

## 4. Further Physics Commons targets

The catalog audit inspected the first-party founding catalog at repository commit `ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5`. That snapshot contains 13 landmark and 128 grand-challenge labels among 1,950 entries. These are the catalog's classifications, not independent assessments of solvability. The full audit, scope distinctions and primary references are in [catalog/CATALOG_SHORTLIST.md](catalog/CATALOG_SHORTLIST.md).

The most productive continuation is a coherent group of questions about thermalization, information propagation and thermal response. Our existing exact spin algebra and Gibbs estimates are relevant to all three. Two concrete notes were developed during this exploration.

**PC-4440, phase spacings and Floquet thermalization.** [The synthesis note](catalog/SPECTRAL_ENGINEERING_OBSTRUCTION.md) proves a conditional obstruction: bounded nearest-neighbor drives with a period allowed to grow with N can realize any prescribed limiting nearest-neighbor eigenphase spacing law while every eigenstate remains locally nonthermal. It includes a deterministic construction for the genuine limiting CUE spacing law and an explicit parity-preserving pulse synthesis. The theorem identifies evolution time as a material resource. It does not solve the fixed-period version, and the final Floquet unitary retains local stroboscopic conserved quantities. The exact gated PC-4440 statement has not been checked, so this is not a task-resolution claim.

**PC-4351, a Planckian lower bound for hydrodynamic equilibration.** [The response note](catalog/KMS_RETARDED_BRIDGE.md) derives the exact finite-dimensional relation between the two-sided Gibbs correlator and retarded response. Under an energy-transfer cutoff Ω it proves the sharp comparison

\[
\sup_{t>0}|R(t)|\le2\sinh(\beta\Omega/2)F(0).
\]

A one-qubit example attains the constant and rules out a temperature-independent amplitude comparison. The underlying spectral identity is standard KMS structure; the note makes the relevant hypotheses and failure mode explicit. A two-level system does not have diffusion, so this is a prerequisite calculation, not a counterexample to the hydrodynamic problem.

The broader grand-challenge targets with the closest conceptual connection are [PC-664, strong eigenstate thermalization](https://openrsi.foundation/openrsi-physics/#commons/p/PC-664), [PC-663, interacting many-body localization](https://openrsi.foundation/openrsi-physics/#commons/p/PC-663), and [PC-254, higher-dimensional entanglement area laws](https://openrsi.foundation/openrsi-physics/#commons/p/PC-254). Each requires substantial new mathematics. The catalog also has landmark questions about measurement, Yang–Mills theory and quantum gravity; the present finite-chain work does not provide a direct proof route to those. Measurement and particle-foundation questions overlap ongoing user projects and should be coordinated with them.

## 5. Evidence and exact verification levels

| Result | Evidence completed | Remaining review |
|---|---|---|
| Earlier rate-8 PC-3084 counterexample | Full Lean compilation and unchanged original checker run locally, accepted at level A/L3 | Hosted decision and independent scientific review |
| Unbounded rates at fixed resource bounds | New Lean modules compile; main target uses only the standard three Lean axioms; separate standalone compilation and fresh-object audit recorded with this extension | No new original-checker verdict is attributed to the extension |
| Uniform all-site XX-chain construction | Complete written argument; internal mathematical audit; finite matrix and scalar diagnostics | Lean formalization and independent review |
| General mechanism and finite-N stability | Written finite-dimensional and asymptotic proofs | Formalization or independent review |
| Floquet spectral-engineering obstruction | Written conditional construction; actual bounded pulse schedule checked for N=3,4 | Exact problem-scope comparison and formalization |
| Gibbs-to-retarded bridge | Direct spectral derivation and sharp equality case | A genuine hydrodynamic theorem remains open |

The numerical audit for the uniform and stability notes contains 81 dense spin-matrix cases, 75 random-matrix stability cases and 15 Bessel-tail cases. All diagnostics passed. The largest scalar-identity residual was about 1.82×10^−13. These floating-point checks support the derivations; they do not prove the limiting theorems. The files include the complete scripts and outputs, and report slow convergence where it occurs.

The new formalization uses Lean 4.35.0, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. The audited axiom closure is `propext`, `Classical.choice`, and `Quot.sound`. See [FORMAL_VERIFICATION.md](FORMAL_VERIFICATION.md) for exact generated-source identity, commands and scope.

The public package contains our original proof modules and a reconstruction script. The task dataset prohibits redistribution of its contents, so its original definitions, checker and generated combined source are not included. An authorized task copy allows the same standalone proof to be reconstructed locally. The earlier checker result remains tied to its earlier exact source hash; it is not reused as a verdict on this new source.

The latest public intake message, inspected on 11 December 2026, reports that the first hosted attempt on the separately pinned earlier implementation stopped at an HTTP 429 download error. It did not evaluate a proof. [That automatic message](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7604814456) and the existing request for authorized private input preparation remain distinct from all successful local checks. A hosted acceptance or human mathematical review has not been reported.

## 6. The next research boundary

The strongest completed extension is the unbounded-rate theorem. The strongest written extension is the uniform chain. Together they narrow the next useful question: **which additional hypotheses force a selected-pair growth window to represent collective scrambling?** Positive-density probe response, distances comparable to the system diameter, or a fitting interval occupying a fixed fraction of log N would address features our examples do not have. We have not proved that any one of these conditions is sufficient for a thermal chaos bound.

The immediate technical continuation is to formalize the generic thermal-unitary comparison and the uniform-chain propagation estimates, while checking the precise period and symmetry quantifiers of PC-4440. The substantial hydrodynamic problem should be approached through a controlled spectral remainder, rather than inferred from the coherent transfer example. This keeps the broad exploratory program attached to explicit mathematical claims and evidence.

Original text is offered under CC BY 4.0 and original code under Apache-2.0, as in the parent package. Third-party sources retain their own licenses. Catalog attribution and source identities are recorded in the accompanying notes.
