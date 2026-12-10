# PC-3084 full formal-verification report

## Result and current evidence

The partial verification has been extended to a complete Lean proof of the registered counterexample alternative. The exact conclusion is an admissible physical family F, a positive temperature T, and a positive rate λ satisfying every registered early-growth condition with \(2\pi T<\lambda\). The constructed witnesses use T=1 and λ=8.

Both the modular theorem PC3084.FullCounterexample.counterexample and the standalone registered declaration PC003084.thermalChaosCounterexample have compiled under the exact Lean 4.35.0 runtime. The registered theorem's transitive axiom dependencies are only propext, Classical.choice and Quot.sound. It has no assumed Hamiltonian realization, transfer amplitude, Gibbs normalization or asymptotic window.

The generated standalone source is 136,086 bytes, with SHA-256

~~~
b8f7b863d0917b8917ba3ba0bcfc7a848d4a3f7264568ce3f11844145049c38a
~~~

Its ordinary compilation is documented in [checks/full_solution_ordinary_compile.json](checks/full_solution_ordinary_compile.json). The unchanged original task checker subsequently accepted this exact source: valid true, level A, milestone L3, score 1, with process exit 0 after 820.245 seconds. The complete task-comparator outcome and literal output are recorded in [CHECKER_STATUS.md](CHECKER_STATUS.md). The public portable helper was also exercised on a privately regenerated, byte-identical input: compilation exited 0 in 97.452 seconds and a fresh-object target-axiom audit exited 0 in 43.061 seconds. Its exact pin checks and actual execution are in [checks/full_verification_report.json](checks/full_verification_report.json). Local formal verification, public submission and independent scientific review are distinct statuses.

## What changed from the partial result

The initial seven modules proved the scalar sine-power window and conditional algebraic consequences. They did not construct a registered admissible quantum family whose correlator was that function.

The extension closes that entire chain of obligations. It builds explicit matrices in the actual qubit configuration basis; proves their local embeddings and two-site support; establishes L2 operator bounds; derives the concrete Jordan–Wigner anticommutation relations; exponentiates the resulting finite commutator closure; proves the engineered transfer amplitude from tensor evolution and normalized Hamming-weight layers; incorporates spectator sites; and evaluates the actual Gibbs-normalized correlator. It then instantiates the literal registered Family and growth predicates.

The completed main theorem depends on 20 local modules. The old MatrixCore, SpectralGram and GrowthWindow results are still included, but they are not needed for this counterexample. Their broader physical premises remain separate from this completion.

## Physical family and bounds

For experiment m there are N=m+2 qubits. Define

\[
c=\log 2+\pi/2,\qquad
n_m=2\left\lfloor\frac{\log(m+2)}{2c}\right\rfloor+1.
\]

The chosen separation is always positive and odd. A new arithmetic proof shows \(n_m\le m+1\) for every m, including the smallest experiment. The construction therefore needs no finite exceptional definition.

The selected probes are Pauli X at sites 0 and \(n_m\). With natural-number subtraction in the square root, set

\[
w_{m,k}=\frac4{n_m}\sqrt{(k+1)(n_m-k)},\qquad
H_m=-\frac12\sum_{k=0}^{m}w_{m,k}(X_kX_{k+1}+Y_kY_{k+1}).
\]

The later edges have exactly zero coupling. Lean proves the following literal registered conditions:

| Condition | Uniform witness |
|---|---|
| Positive local Hilbert-space dimensions | Dimension 2 at every site |
| Distinct selected sites | Positive odd separation \(n_m\) |
| Unit norm local probes | Actual Pauli X, L2 operator norm 1 |
| Fixed interaction order | Actual finite-subset IsKLocal with k=2 |
| Hermitian Hamiltonian | Each weighted XX+YY edge is Hermitian |
| Extensive upper energy bound | \(\|H_m\|\le4N\) |
| Local commutator bound for every local contraction | \(\|[H_m,O_i]\|\le16\) |

The last quantifier includes non-Hermitian complex local matrices. It is not limited to the two selected probes.

## Exact transfer and finite-temperature response

The explicit Jordan–Wigner matrices obey canonical anticommutation. Their commutator with the quadratic Hamiltonian closes on the same finite family. A block-matrix exponential argument derives the exact evolution with coefficient propagator \(e^{-itK}\); no differential-equation solution is assumed.

The engineered weighted path is obtained by compressing a sum of independent Pauli-X generators onto normalized Hamming-weight layers. Lean proves the bit-flip neighbor counts, binomial square-root recurrences, the actual rectangular intertwining identity, and its endpoint row and column conditions. It then passes this identity through the matrix exponential and includes the active path in the larger matrix with spectators. The result is

\[
u_m(t)=(-i)^{n_m}\sin(4t/n_m)^{n_m}.
\]

The endpoint probe commutator is exactly
\[
D_m(t)=(\overline{u_m(t)}-u_m(t))P_m,
\]
where the active parity \(P_m\) is unitary and commutes with the Hamiltonian. Oddness makes the amplitude purely imaginary.

The proof uses the actual registered half-temperature and full-temperature matrix exponentials. It proves the partition trace is positive and nonzero, and that it cancels in the normalized correlator. Consequently,

\[
C_m(t)=4\sin(4t/n_m)^{2n_m}
\]

holds for every experiment and every real time, at every positive temperature. This is a finite-dimensional identity, not an infinite-temperature approximation.

## Complete uniform growth window

Set
\[
a_m=4e^{-cn_m},\qquad t_m=n_m\pi/16,\qquad
\Delta_m=n_m^{1/4}/4.
\]

On the interval \([t_m-\Delta_m,t_m+\Delta_m]\), all of the following are proved:

- \(a_m\) is bounded above and below by fixed positive multiples of \(1/(m+2)\).
- The left endpoint eventually exceeds the fixed positive microscopic time 1.
- The endpoints are ordered and the interval duration tends to infinity.
- For every positive tolerance, eventually at every time in the interval, the relative fit to \(a_m e^{8t}\) has that tolerance.
- For the same tolerance and throughout the same interval, the correlator is absolutely small.

The last two conditions have exactly the registered uniform quantifier order. They are transferred to the physical family by equality of the actual correlator functions, not by an unproved resemblance between two profiles. At T=1 the strict violation is \(2\pi<8\), using \(\pi<4\).

## Reproducibility and restricted task material

The exact pins are Lean 4.35.0, compiler commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc, and Mathlib 56a005855ea17e0b0958f73ec801ae140b0a1679. The original task revision is c8eaa2a1b604f4106a012d66f660644cbb6a8568.

The public package contains all original proof modules, source hashes, compiler logs, the source assembly manifest, and a reconstruction script. Dataset access terms prohibit redistribution of the supplied definitions. The generated combined Solution, which contains those definitions as required by the checker, is therefore private.

Given an authorized original Challenge.lean, the public generator reconstructs the exact 136,086-byte checked file. It removes both original unfinished targets and appends the completed counterexample under the registered name. It does not import the original target placeholders. See [submission/README.md](submission/README.md) and [FULL_PROOF_BUILD.md](FULL_PROOF_BUILD.md).

The recorded ordinary compilation includes four harmless unused-simp-argument lint warnings. There are no unfinished-proof warnings, additional axioms or skipped kernel checks.

## Scope and review

The registered assumptions allow a logarithmically growing active chain and spectator qubits, require an extensive upper energy bound, and ask about one selected pair. This construction therefore refutes the universal bound in that precise formulation.

Its mechanism is coherent engineered transport. The proof does not establish extensive chaotic scrambling, resolve a stronger formulation with added assumptions, or contradict the MSS theorem under its factorization assumptions. It also does not formalize every collective-response claim in the broader historical manuscript. The selected-probe versus all-probe commutator-constant correction remains documented in the amended manuscript.

A parallel continuation has separately published another full construction and checker record in the same Physics Commons issue. It uses a different combined source and different conservative bounds. This version's source hash, all-size construction and bounds 4N/16 are recorded separately; no checker verdict from that other source is applied to this one.

Willy Nilsson directed the project. ChatGPT performed the mathematical development, proof coding and internal review. Physics Commons publication records the submission; acceptance, novelty assessment and independent human review are separate from these local formal checks.

## Primary evidence

- [FullCounterexample.lean](FullCounterexample.lean)
- [SEMANTIC_STATEMENT_AUDIT.md](SEMANTIC_STATEMENT_AUDIT.md)
- [COVERAGE.md](COVERAGE.md)
- [checks/full_solution_ordinary_compile.json](checks/full_solution_ordinary_compile.json)
- [CHECKER_STATUS.md](CHECKER_STATUS.md)
- [Physics Commons issue 483](https://github.com/OpenRSI-Foundation/physics-commons/issues/483)
- [Registered task and access terms](https://huggingface.co/datasets/OpenPhysics-Bench/physics-commons-tasks)
