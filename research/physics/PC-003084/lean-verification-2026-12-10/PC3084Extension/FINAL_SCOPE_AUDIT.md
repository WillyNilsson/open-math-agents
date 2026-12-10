# Independent scope and assumption audit

## Verdict

The completed Lean theorem `PC3084.OfficialFamily.complete_counterexample` proves the counterexample alternative for the registered PC-003084 formulation. It has no hypotheses. Its conclusion has the same mathematical statement as the registered counterexample target, with an explicit family at temperature `T = 1` and growth rate `8`. The inequality `2*pi*T < 8` is proved.

The theorem, its admissibility certificate, its exact correlator formula, and its growth-window certificate all compiled successfully. Their printed axiom dependencies are exactly `propext`, `Classical.choice`, and `Quot.sound`.

This audit addresses mathematical scope and agreement with the supplied interface. The task-supplied checker result and Physics Commons review or acceptance are separate records.

## Concrete family

For total size `N = m + 2`, all sites are qubits. Set `c = log(2) + pi/2` and define the odd candidate edge count

`n_candidate(m) = 2 floor(log(m+2)/(2c)) + 1`.

The active edge count is this candidate when its `n+1` sites fit inside `N`, and is `1` otherwise. This gives a positive odd active length for every natural index, including the smallest family members. The candidate fits eventually, so the fallback does not affect the limiting window.

The Hamiltonian is the actual finite matrix of a nearest-neighbor hopping chain. Its active coefficients are

`w_i = 4 sqrt((i+1)(n-i))/n`, for `0 <= i < n`,

and all subsequent coefficients are zero. The probes are the single-site Pauli-X matrices at sites `0` and `n`. The coordinate map preserves these physical site labels when recursive qubit matrices are converted to the product configurations used by the registered interface.

The formal locality requirements permit spectator sites and zero couplings. The active subsystem therefore occupies only order `log(N)` sites while the family still has exactly `N` sites.

## Requirement-by-requirement result

| Requirement | Verified result and proof source |
|---|---|
| Every local dimension is positive | Every dimension is exactly two; `family_dimensions_positive`. |
| Distinct sites and unit-norm probes | Active length is positive; both Pauli-X matrices have Euclidean operator norm one; `family_probes`. |
| Hermitian Hamiltonian | Each real-weighted hopping term is Hermitian; relabeling preserves Hermiticity; `family_hermitian`. |
| Uniform finite-support locality | The same value `k = 2` works for every size. `OfficialLocality.chainHamiltonian_isKLocal` constructs the required actual embedded two-site decomposition. |
| Global operator-norm bound | `||H_m|| <= 8*(m+2)`, with positive constant eight; `family_energy_bound`. |
| Uniform local commutator bound | For every size, every site, and every local complex matrix `O` with `||O|| <= 1`, the bound is `||[H_m,O_i]|| <= 32`; `family_local_commutator_bound`. No Hermiticity condition or restriction to the chosen probes is imposed on `O`. |
| Positive temperature | The witness is `T = 1`. |
| Actual thermal correlator | For every size, real time, and positive temperature, the registered normalized half-density Gibbs expression equals `4*sin(4*t/n)^(2*n)`; `family_correlator_profile`. |
| Inverse-size exponential prefactor | Eventually `4*exp(-c)/(m+2) <= a_m <= 4*exp(c)/(m+2)`, with `a_m = 4*exp(-c*n_candidate(m))`; `ExplicitWindow` and `ScalarWindow`. |
| Positive window start | The left endpoint eventually exceeds the fixed time one. |
| Diverging duration | The window has center `pi*n_candidate/16` and half-width `sqrt(sqrt(n_candidate))/4`; its duration tends to infinity. |
| Uniform relative exponential fit | The error relative to `a_m*exp(8*t)` tends uniformly to zero on the complete interval. |
| Uniformly small correlator | The absolute correlator tends uniformly to zero on the same interval. |
| Strict rate comparison | `8 > 2*pi*1`, proved using the rigorous bound `pi < 4`. |

## Checks against hidden assumptions

The exact matrix dynamics and endpoint transfer are proved in `WeightedTransferODE`, `SpinDynamics`, and `EngineeredChain`. The final result does not assume a propagator formula. `ParityGibbs` proves the relevant partition function is nonzero and derives the Gibbs normalization from the actual matrix exponentials. Its application is at every positive temperature, rather than only at an infinite-temperature limit.

`ChainPadding` proves that zero extension gives actual identity spectators and preserves the complete time-dependent normalized correlator. `ReindexGibbs` proves preservation of the norm, trace, exponential, and correlator under the coordinate equivalence. The registered on-site matrices and the recursive on-site matrices are also proved equal after that equivalence. Thus neither locality nor normalization is inferred from an arbitrary change of basis.

All explicit sequence conditions are discharged. Finite-size fallback, endpoint distinctness, the full all-site local bound, and eventual equality to the scalar profile are proved. No conditional lemma about an unspecified admissible family or unspecified correlator identity remains as an assumption of `complete_counterexample`.

## Interface and trust checks

The imported official definitions were compared with the original supplied challenge. They are the byte-for-byte identical prefix preceding the original theorem targets, followed only by namespace/section closure. The completed counterexample conclusion matches the original target statement exactly after whitespace normalization. Hashes and the comparison results are recorded in `interface_scope_audit_receipt.json`; the gated definitions themselves are not reproduced here.

Twenty proof-source modules were scanned after removing comments and string literals. No proof placeholders, custom axiom declarations, unsafe declarations, native-decision tactics, external implementations, or kernel-check bypasses were found. The only nondefault proof-source options concerned a linter and elaborator transparency. The final theorem's transitive axiom audit provides the stronger check that no unproved assertion entered its proof dependencies.

The separate `AssemblyAxiomAudit` also checked all 74 declarations in `ExplicitWindow`, `AssemblyBridge`, `QubitConfiguration`, `ReindexGibbs`, `ChainPadding`, and `FullChainWindow`; all passed with only the same three standard axioms. The combined verification record should be used for the complete project's final declaration count and task-checker status.

The precise mathematical conclusion is the registered counterexample alternative for this finite-dimensional formulation. Broader claims about chaos-bound formulations with additional hypotheses require a separate comparison of those hypotheses.

Audit performed independently within the Lean verification workflow, 10 December 2026.
