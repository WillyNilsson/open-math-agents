# Quantum and condensed-matter scout: exact target and bounded experiments

## Status

The requested new completion has **not been established** by this investigation. The main unfinished target is Physics Commons Problem 98 at exactly `(g,h)=(0.63,0.09)` on every sufficiently large even periodic box. The useful new output is a coherent local operator direction with an exact zero translated sum, together with a reproducible adaptive search that tests whether such directions can close the gap. A numerical ray relaxation, a negative local matrix, and a physical ground-state theorem are different statements throughout this note.

The catalogue snapshot contains 39 primary-field entries in quantum information, quantum physics, condensed matter, and statistical physics, 15 labeled partially resolved. Original targets were read before the detailed partial proofs for the selected candidates. The community overlay matters: public submissions for Problem 73 already report exceeding the required `7/2` floor, and our earlier PC-3084 thermal-chaos counterexample is already accepted. Neither was counted as a new completion here. The Problem 73 certificate was status-checked rather than independently replayed in this investigation.

## Ranking after correcting stale labels

1. **Problem 98, stacked orthogonal dimers:** explicit exact target, public local certificates and witnesses, a real remaining gap, and methods compatible with positivity and representation theory. This received the analytic and computational work.
2. **Problem 73, Rydberg exposure:** the exact requested target has already been exceeded by D21 and issue 288. Its current reported bound is about 3.53118. It is an audit opportunity, not an unfinished target.
3. **PC-003084, thermal chaos:** the registered target is already addressed by our accepted issue 483. Its long genuine growth-window requirements were read; a fresh static or finite-time bound would not constitute another completion.

Other partial entries remain substantially beyond a bounded certificate experiment. The exact unresolved clauses are recorded below rather than replaced by nearby tractable versions.

| Catalogue target | Remaining requirement relevant to triage |
|---|---|
| PC-000233, fault-tolerant computing | Physical universal logical operations and distance scaling under actual correlated noise; a threshold theorem alone is insufficient. |
| PC-000254, area law | Uniform-gap von Neumann area law for arbitrary bounded local lattice models, including dimension at least three. A two-dimensional result does not finish it. |
| PC-000435 and PC-001108, pairing | Predict microscopic mechanisms, symmetry and transition temperatures across specified material families, with controlled comparison to measurements. |
| PC-000457, Néel–VBS criticality | Genuine continuous single-parameter transition in the thermodynamic limit, or a full negative result for the stated class. |
| PC-000464, ideal glass | Positive-temperature equilibrium ideal-glass transition in the stated three-dimensional short-range continuous-interaction setting. |
| PC-000474, non-Abelian braiding | Controlled physical quasiparticle exchange and readout distinguishing the order of exchanges. |
| PC-000671, nonlinear Landau limit | Full interacting Newtonian weak-coupling dynamics and convergence over each finite classical kinetic interval, including correlations. |
| PC-000904, spin liquids | Unambiguous thermodynamic identification for realistic SU(2)-invariant frustrated Heisenberg models; solvable toy models are explicitly insufficient. |
| PC-000905, Anderson criticality | Controlled strong-coupling theories and exponents, including the precise conformal-invariance question. |
| PC-001068, BGS | At least one fixed non-arithmetic chaotic quantum system; random-system averages and arithmetic counterexamples are already excluded. |
| PC-001894, upper superconducting temperature | Material-independent statement under explicit pressure, dimensionality and stability assumptions, and quantitative approach by materials. |
| PC-002954, loop O(n) | Full parameter regimes, arbitrary admissible exterior for macroscopic loops, and the specified complete nested-loop limit. |
| PC-005688, FK/CLE | The complete nested ensemble beyond known special weights; a single interface is insufficient. |

This is a triage assessment, not a claim that those remaining problems are impossible.

## Problem 98: normalization and prior boundary

For a dimer `i`, write `T_i=S_{i,1}+S_{i,2}` and `Q_i=T_i²/2`. The latter projects onto the triplet. With `D=sum_i Q_i`, the dimensionless energy relative to the dimer-singlet product is

\[
K(g,h)=\frac{H-E_D}{J}=D+gB+hV,
\qquad E_D=-3NJ/8.
\]

`B` is the sum of directed planar triangles `T_i·S_{j,a}`, two outgoing triangles per dimer. `V` counts each vertical `T_i·T_j` bond once. The averaged orbit of one dimer projector is `D`, of one planar triangle is `B/2`, and of one vertical exchange is `V`.

The elementary spin-addition bounds give `B >= -2D` and `V >= -2D`. Thus `2(g+h)<=1` gives the calibration `g<=.41` at `h=.09`. Chen and Büttner's projection construction supplies the primary precedent for this type of local argument: https://arxiv.org/abs/cond-mat/0201003 . The registered alternating stack and the physical numerical context are described by Vlaar and Corboz, https://arxiv.org/abs/2302.07894 . Their numerical phase diagram is evidence about the physical phase, not an exact SOS certificate.

The latest public input examined was Denis Titov's issue 505:

- https://github.com/OpenRSI-Foundation/physics-commons/issues/505
- https://github.com/DTitovAI/physics-commons-research/blob/aa5f23e340e59e99b2567847d2fab73d1ba887b1/problem-98-four-dimer/proof.md

It reports the uniform ground-state rectangle `g<=.615790, h<=.09` with a positive gap. It also gives an exact ceiling below `.615793683086` for a specified family whose original twenty-spin parent is frozen while charges, face transfers, spectator-conditioned exchanges, and 15 independent four-triplet occupation differences vary. This ceiling is a statement about that family, not a physical phase boundary.

The local parent contains nine complete dimers and two extra spins. Its zero-magnetization nonvacuum sector has dimension 184,754; the seam fragment adds 923 dimensions. Spin rotation and conserved occupations permit smaller blocks. Our numerical reconstruction reproduces the prior ceiling as `.6157936830850961`, inside the published exact enclosure. We did **not** independently replay all of the prior integer Gram certificates.

## Three geometry tests

The first tests changed the local geometry instead of tuning the frozen parent. Each used the public matrix constructor with a deterministic seed and a bounded cutting-plane search. These are floating diagnostics only.

| Local cell | Physical spins | Numerical lower search value | Final cut-relaxation upper value |
|---|---:|---:|---:|
| Two-layer cube of eight dimers | 16 | .4401068 | .4907828 |
| Seven-dimer hinge plus two tips | 16 | .2933832 | .5871977 |
| Three-layer eight-dimer cell | 16 | .2341058 | .5330093 |

All three relaxations were already below `.63`. Their negative target spectra reject those trial local decompositions; they do not produce lower-energy states on the infinite physical lattice. The search did not improve the published positive endpoint.

## An exact coherent correction

Use the pinned bulk's declared dimer order. The physical dimer centres in `(u,v,z)` coordinates are:

| Matrix index | Dimer centre |
|---:|---|
| 0 | `(0,-1,1)` |
| 1 | `(0,-1,0)` |
| 2 | `(0,0,0)` |
| 3 | `(0,0,1)` |
| 4 | `(1,0,1)` |
| 5 | `(1,0,0)` |
| 6 | `(0,1,0)` |
| 7 | `(2,0,0)` |
| 8 | `(1,1,0)` |

Physical anchors are `(x,y,z)=(u+v,v-u,z)`. In the formula below, endpoint index `1` means the second endpoint in the lexicographically sorted physical pair.

Define the commuting-factor seed and its difference

\[
P=Q_5\,(T_3\!\cdot T_4)\,(T_6\!\cdot S_{2,1}),
\]

\[
R=P-Q_0\,(T_2\!\cdot T_1)\,(T_4\!\cdot S_{3,1}).
\]

The physical covering symmetry

\[
\gamma(x,y,z)=(y,1-x,1-z)
\]

maps the positive seed to the negative one. Hence `R=P-gamma(P)` and its complete symmetry/translation orbit sums to zero. This argument takes place in the periodic operator algebra before quotienting to a finite box; it does not require swapping unequal torus periods as an automorphism of that individual torus.

The support contains 14 physical spins and has spans `(3,3,1)`. It therefore embeds injectively in every box whose periods are at least four, including unequal even periods. Both seeds annihilate the local dimer-singlet product, with arbitrary states of the two unused spins, because their disjoint spectator projector annihilates it. The correction preserves the vacuum kernel of a local certificate.

Spin addition gives `||T_i·T_j||<=2`, `||T_i·S_{j,a}||<=1`, and `||Q_i||=1`. The factors within each seed act on disjoint dimers, so `||P||<=2` and

\[
\|R\|\le4.
\]

The exact Pauli dictionary has 576 terms. Of these, 432 have per-dimer support pattern `(1,1,1,1,2)`: one Pauli on each of four dimers and two on the spectator dimer. Such terms are absent from a single exchange multiplied by scalar triplet spectators, and from an ungated product of two exchanges. This identifies a direction outside the earlier operator span, as well as outside the smaller variable correction family. The operator fails to commute with `Q_2` and `Q_3`, so it carries actual occupation coherence.

`new_bulk_direction.json` contains exact rational coefficients only. `verify_zero_orbit.py` reconstructs them using Python's rational arithmetic, verifies the explicit symmetry identity, checks the zero orbit and support, and rejects optimized Python mode that would suppress assertions. It uses only the Python standard library. The result is an exact operator identity, **not** a positive decomposition of `K(.63,.09)`.

## Dual response and the target feasibility tests

The corrected separating functional has response about `.0756828855641` on `R`. It has response about `.0635192289320` on a controlled-triangle difference that was already present with a fixed coefficient inside the old parent. Freeing the latter is still a valid enlargement of the variable family, even though its operator direction is not historically new.

Using all 71 published rays, the target LP is infeasible in the old family. It becomes feasible after the four selected new directions. The minimum extra coefficient L1 norm in that relaxation is about `.1877084470`, using `R` alone. This is only a necessary-ray test.

The next search retains all 70 old free variables, the coupling shift, one formerly frozen controlled triangle, and three gated products: 75 variables in total. The first target candidate has a local eigenvalue near `-.43088`; additional full-spectrum cuts also find substantial negative directions. The accumulated ray LP remains infeasible after removing all coefficient bounds. Its numerical ceiling is about `.6240010462`, with a nonnegative separating combination of 75 rays. Those floating multipliers and all witness vectors/features are preserved. No exact rational obstruction is claimed.

An adaptive extension then prices all 98 gated-product differences and all 60 controlled-triangle differences against the **new** functional. Each round adds four independent high-response directions and repeats full-spectrum cuts. Every selected direction receives an exact rational zero-orbit check. The final three-round run has 87 variables, 367 necessary rays, and the unbounded numerical ray ceiling **`.628501705626766`**, still below `.63`. Its final nonnegative separating combination uses 87 rays, with cancellation residual `1.5215035828464174e-11`. The last target candidate has a local eigenvalue `-.2121447002162823`; the maximum eigensolver residual in that pass is `1.3196757075498294e-8`. All tested target candidates failed.

In this final run, the necessary ceilings after the successive enlarged-family cutting passes were `.6237608271889707`, `.628299974145646`, and `.628501705626766`. Enlarging a variable family and then adding cuts change different parts of the relaxation, so monotonic increase across the complete passes is not required. In particular, a higher necessary ceiling is evidence that the variable family is richer; it is **not** a certified physical lower-bound improvement. The published positive endpoint `.615790` remains unchanged. The final numerical data and active witness vectors are preserved, but no exact rational separation or PSD certificate is claimed.

All 16 selected directions pass the independent standard-library rational audit, including zero translated orbit, support injectivity, spectator-projector vacuum annihilation, and preservation of the three passive triplet projectors used for block decomposition. The bounded search stopped after the third round. This procedure uses a failed search to generate new operators while continuing to test the original `.63` target.

## Numerical correction and reproducibility

An independent cross-check caught an initial dtype error: NumPy's square root of an `int8` norm array produced `float16`. This caused errors near `1e-4` in the first numerical reconstruction. Those outputs were explicitly invalidated; they are not final results. All basis norms now convert to `float64` before square roots. The exact rational operator identity was unaffected.

After correction, independently assembled normalized two-spin matrices agree with the integer Pauli construction to at most `4.44e-16`. The full feature reconstruction agrees with the published-ray implementation to `1.62e-14`. The old ceiling is recovered inside its published rational enclosure. These checks support the numerical interpretation but do not convert floating PSD tests into proofs.

All external inputs are pinned to immutable commit `aa5f23e340e59e99b2567847d2fab73d1ba887b1`. `input_manifest.json` lists repository, commit, path, local filename, original Git blob SHA, upstream SHA256, prepared-file SHA256, and the sole import rewrite. `fetch_inputs.py` downloads those exact inputs and checks every hash; `--verify-only` performs an offline audit. The Apache license is included. The exact zero-orbit proof does not depend on these downloads.

The eigensolver uses deterministic seeds, but degenerate eigenspaces can yield different valid witness vectors across BLAS or ARPACK builds. Thus literal numerical fingerprints are not expected to be identical across platforms. The exact rational identity and input hashes are the stable checks. Failed or interrupted solver runs are logged, and no tolerance is silently promoted to an exact result.

## What remains open

The full required certificate at `(.63,.09)` remains the goal. The search outputs do not establish it, do not refute dimer stability, and do not rule out more general local certificates. The next strongest route is to extend the newly priced coherent operator family or the physical support, then certify any genuinely positive candidate by exact rational arithmetic with enough margin for coefficient rounding. The norm bound on `R` can control the error from rounding its coefficient.

The primary physical literature predicts a dimer phase near the target; its simulation evidence does not settle the registered theorem. Our work narrows which certificate searches are plausible and provides an exact new direction with a complete audit trail. It should be published as exploratory progress with that scope.
