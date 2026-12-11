# PC-3084: formal counterexample and general growth-window extensions

## Extension: 11 December 2026

**The registered fitted rates are now proved unbounded at fixed temperature and fixed numerical resource bounds.** The new [PhaseFamily.lean](PhaseFamily.lean) theorem provides one family and rate exceeding any finite threshold, with qubit dimension 2, Hamiltonian norm at most 4N, every one-site contraction commutator norm at most 16, and thermal growth at every positive temperature. The separate 25-module standalone source compiled and passed fresh-object type and axiom audits. See [PHASE_PROOF_BUILD.md](PHASE_PROOF_BUILD.md) for reproduction and exact evidence.

A [completed written uniform-chain theorem](extensions/2026-12-11/UNIFORM_CHAIN_THEOREM.md) removes spectators and engineered weights: every bond has the same positive coupling and every site participates. That stronger physical construction is not yet Lean-checked. The [research report](extensions/2026-12-11/RESEARCH_REPORT.md) develops its meaning, general Majorana/Gibbs and Taylor-window lemmas, finite-N stability, and further Physics Commons directions. The original local checker verdict below remains tied to the earlier exact source; it is not represented as a new checker verdict for this extension.

The hosted intake's first attempt on the earlier parallel implementation [stopped at an HTTP 429 download error](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7604814456), before proof checking. Hosted acceptance and independent review remain pending.

## Earlier complete counterexample and checker result

**The complete counterexample theorem compiles in Lean 4.35.0 and is accepted by the unchanged original Physics Commons checker run locally.** The explicit physical family has temperature 1 and growth rate 8, exceeding \(2\pi T\). Its final theorem's axiom dependency closure contains only propositional extensionality, classical choice and quotient soundness.

This continues the seven-module partial result at [commit f0d30754b1aa2fcff68374e89679e7d9293b0619](https://github.com/WillyNilsson/open-math-agents/tree/f0d30754b1aa2fcff68374e89679e7d9293b0619/physics/PC3084). The formerly missing Hamiltonian construction, locality, operator norms, Jordan–Wigner dynamics, exact transfer amplitude, Gibbs normalization and official-family assembly are now proved. The local checker returned valid true, level A, milestone L3, score 1. [CHECKER_STATUS.md](CHECKER_STATUS.md) records the literal verdict and exact source identity. Publication and local verification do not imply hosted acceptance or human peer review.

The submission is [Physics Commons issue 483](https://github.com/OpenRSI-Foundation/physics-commons/issues/483), for [PC-3084](https://openrsi.foundation/openrsi-physics/#commons/p/PC-3084), “Thermal chaos bound for a large-N scrambling window without real-time factorization.”

## Explicit physical construction

For experiment m there are N=m+2 qubits. Set

\[
c=\log 2+\pi/2,\qquad
n_m=2\left\lfloor\frac{\log(m+2)}{2c}\right\rfloor+1.
\]

Lean proves that this active separation is positive, odd, and at most m+1 for every m. The selected probes are Pauli X at sites 0 and \(n_m\). The edge couplings and Hamiltonian are

\[
w_{m,k}=\frac4{n_m}\sqrt{(k+1)(n_m-k)},\qquad
H_m=-\frac12\sum_{k=0}^{m}w_{m,k}(X_kX_{k+1}+Y_kY_{k+1}),
\]

where subtraction inside the square root is natural-number subtraction. Edges after the active segment have weight zero.

The Hamiltonian is Hermitian and two-local in the **actual registered finite-subset embedding definition**. Its L2 operator norm is at most 4N, both local probes have norm one, and every local operator O with norm at most one satisfies \(\|[H_m,O]\|\le16\). All conditions hold for every experiment. No small-system exception is needed.

The exact finite-temperature correlator is

\[
C_m(t)=4\sin(4t/n_m)^{2n_m}.
\]

The registered exponential window uses

\[
a_m=4e^{-cn_m},\qquad t_m=n_m\pi/16,\qquad
\Delta_m=n_m^{1/4}/4,\qquad\lambda=8.
\]

On \([t_m-\Delta_m,t_m+\Delta_m]\), the relative error in \(C_m(t)\approx a_m e^{8t}\) tends uniformly to zero. The prefactor is bounded above and below by fixed positive constants times \(1/(m+2)\); the interval length tends to infinity; its left endpoint eventually exceeds the fixed cutoff 1; and the correlator itself tends uniformly to zero on the same interval. These are precisely the registered quantitative conditions. At T=1, \(2\pi T<8\).

The modular conclusion is in [FullCounterexample.lean](FullCounterexample.lean). [submission/README.md](submission/README.md) explains how to reconstruct the exact standalone registered declaration from an authorized task copy. [COUNTEREXAMPLE.md](COUNTEREXAMPLE.md) gives the written argument, and [SEMANTIC_STATEMENT_AUDIT.md](SEMANTIC_STATEMENT_AUDIT.md) maps it to each registered assumption.

## Scientific scope

The construction uses a logarithmically growing active transfer chain and spectator qubits. The registered statement permits this: it concerns one selected probe pair, has an extensive upper energy bound, and contains no additional requirement that a positive fraction of sites participate or that the system be ergodic.

The result refutes the universal bound under those exact quantitative hypotheses. It does not establish extensive many-body scrambling, settle a stronger formulation with additional dynamical assumptions, or contradict the Maldacena–Shenker–Stanford theorem with its factorization assumptions. The mechanism is engineered endpoint transport. The problem's intended physical interpretation and the novelty of this particular construction remain matters for external review.

## Verification and reproduction

| Component | Exact pin |
|---|---|
| Lean | 4.35.0; compiler commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc |
| Mathlib | 56a005855ea17e0b0958f73ec801ae140b0a1679 |

The task instructions require a single Solution.lean containing its functional definitions and a proof of either named target. The standalone file follows that format: it includes the required definitions, omits both original proof placeholders, and proves PC003084.thermalChaosCounterexample. It does not import Challenge or invoke the unfinished universal-bound declaration.

The dataset access terms prohibit redistribution of its contents. All original proof modules and the reconstruction script are public. The generated Solution, which also contains the supplied task definitions, is kept private. With elan, Git, Python 3 and an authorized copy of the task installed, run from this directory:

~~~bash
lake exe cache get
python3 tools/prepare_submission.py --challenge /path/to/authorized/Challenge.lean
python3 verify_full.py
~~~

This checks the exact compiler/dependency pins, compiles the standalone proof, and records the registered theorem's axiom closure. It is an ordinary Lean verification. The supplied Physics Commons comparator also compares the registered definitions and target types and replays the exported proof environment; its literal outcome and execution record are separate in [CHECKER_STATUS.md](CHECKER_STATUS.md).

The modular sources OfficialLocality, OfficialFamily and FullCounterexample refer to the externally supplied task module while developing the proof. Rebuilding those modular files requires the original task's Challenge.lean. The generated standalone submission has no dependency on an external Challenge module; it imports the pinned Mathlib package. Its exact source hash and ordinary compiler result are public. The original task archive, definitions, generated combined file, checker and container are not redistributed here.

## Proof structure

| Step | Modules |
|---|---|
| Actual qubit product basis and on-site matrices | QubitTensor |
| Concrete fermionic algebra, parity and nearest-neighbor Pauli identity | JordanWigner |
| Exact exponentiation of commutator-closed families | DynamicsBridge |
| Positive Gibbs partition function and trace cancellation | GibbsParity, GibbsThermal |
| Actual chain correlator in terms of its endpoint amplitude | ChainThermal, ChainMatrix |
| L2 norm bounds and literal registered two-locality | AdmissibilityBounds, OfficialLocality |
| Product-spin evolution, Dicke compression and spectator inclusion | PerfectTransfer, DickeCompression, EngineeredWeights, EngineeredTransfer, EndpointScalar |
| Odd logarithmic index and complete uniform growth window | TransferIndex, TransferWindow, ScalarWindow, ChainIndexFit |
| Admissible family and exact registered existential conclusion | OfficialFamily, FullCounterexample |

[COVERAGE.md](COVERAGE.md) distinguishes this completed counterexample from the broader collective-response research. The earlier MatrixCore, SpectralGram and GrowthWindow results remain checked implications with explicit physical premises; this counterexample does not complete every theorem in the broader manuscript.

## Evidence and history

The checks directory contains compiler logs, source hashes and axiom reports. The numerics directory contains the earlier 27 finite diagnostic cases; those floating-point checks are separate from the universal Lean proof. The historical directory preserves the seven-module reports and partial submission. The initial four-module source embedded in the Physics Commons issue is an earlier snapshot again.

The amended broader manuscript is [background/reviewed_manuscript.md](background/reviewed_manuscript.md). Its correction concerning arbitrary and block probes is described in [background/CORRECTIONS.md](background/CORRECTIONS.md). [trace/README.md](trace/README.md) records the supplied conversation links and the limits of our access to them. Curated work logs are not described as full conversation exports.

## Attribution and licenses

Willy Nilsson directed the project. ChatGPT performed the mathematical development, proof coding, internal audits and submission preparation. This continuation used GPT-6 Astra Pro with parallel agents of the same model; the preserved earlier manuscript identifies its mathematical work as ChatGPT (GPT-6.2). Internal agent checks are not independent human peer review.

Willy expressly authorized publication in this repository and submission to Physics Commons. Original code is offered under Apache-2.0 and original research text under CC BY 4.0. Third-party dependencies and required task interfaces retain their own terms; see [NOTICE.md](NOTICE.md).

## Primary sources

1. [Registered PC-003084 task](https://huggingface.co/datasets/OpenPhysics-Bench/physics-commons-tasks/tree/main/tasks/PC-003084), revision c8eaa2a1b604f4106a012d66f660644cbb6a8568; exact definitions, target and submission instructions.
2. [Physics Commons submission instructions](https://github.com/OpenRSI-Foundation/physics-commons/blob/main/join.txt).
3. Christandl, Datta, Ekert and Landahl, [Perfect state transfer in quantum spin networks](https://arxiv.org/abs/quant-ph/0309131), Physical Review Letters 92, 187902 (2004). The transfer identity is independently derived in Lean here.
4. Maldacena, Shenker and Stanford, [A bound on chaos](https://arxiv.org/abs/1503.01409), JHEP 08 (2016) 106.
5. Chen, Lucas and Yin, [Speed limits and locality in many-body quantum dynamics](https://arxiv.org/abs/2303.07386), Reports on Progress in Physics 86, 116001 (2023), listed in the problem catalog.
6. [Pinned Mathlib source](https://github.com/leanprover-community/mathlib4/tree/56a005855ea17e0b0958f73ec801ae140b0a1679).
