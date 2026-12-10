# PC-3084: engineered transfer window and partial Lean verification

**Status: written candidate counterexample with checked supporting lemmas. The complete Physics Commons target has not been proved in Lean.**

Prepared 10 December 2026 for [Physics Commons PC-3084](https://openrsi.foundation/openrsi-physics/#commons/p/PC-3084), “Thermal chaos bound for a large-N scrambling window without real-time factorization.”

The proposed family is a bounded-coupling, two-local engineered spin chain on a logarithmic number of active sites, with the remaining sites spectators. Its selected-pair regularized thermal commutator is exactly

\[
C_N(t)=4\sin(4t/n_N)^{2n_N}.
\]

Choosing a positive odd chain index \(n_N=\log N/(\log2+\pi/2)+O(1)\) gives a uniform exponential window with inverse-\(N\) prefactor, diverging duration, a uniformly vanishing signal, and fixed rate \(8>2\pi\) at temperature \(T=1\). The complete written construction, including microscopic bounds and the exact thermal trace calculation, is in [COUNTEREXAMPLE.md](COUNTEREXAMPLE.md).

The registered quantitative conditions permit spectator sites and require only an extensive upper energy bound. They contain no additional condition of extensive operator spreading or ergodicity. The proposed family therefore addresses that quantitative formulation. Its growth mechanism is engineered transport. The scientific interpretation of this window as “genuine scrambling” needs review; this work does not overturn the original Maldacena–Shenker–Stanford result under its factorization assumptions.

## What has been checked

The Lean project pins the exact compiler and mathlib revision specified by the task:

| Component | Version |
|---|---|
| Lean | 4.35.0, compiler commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc |
| Mathlib | 56a005855ea17e0b0958f73ec801ae140b0a1679 |

The source files establish the following mathematical implications. Their hypotheses are explicit theorem arguments.

| Module | Checked mathematical content |
|---|---|
| MatrixCore.lean | Weighted finite matrix estimate with coefficient \(k\beta^2/\pi\), from rectangle bounds, positivity, symmetry, domination, and a positive semidefinite correction; includes construction of the nested-vector decomposition. |
| SpectralGram.lean | Sum-of-squares Gram identity and positivity for the thermal spectral weights \(\omega\tanh(h\omega)\). |
| GrowthWindow.lean | A global \(O(1/N)\) thermal integral budget and a uniform inverse-size exponential fit on diverging positive-time intervals imply a strict fixed-rate bound; also a finite-window deficit. |
| TransferWindow.lean | Quantitative tangent and relative-error bounds for the sine-power transfer profile, including a uniform limit. |
| TransferIndex.lean | Positive odd rounding, its error bound, exact inverse-size prefactor inequalities, and divergence of the logarithmic chain index. |
| GibbsParity.lean | Exact normalized thermal trace cancellation when the commutator is a scalar times a conserved unitary. |
| ScalarWindow.lean | All quantitative early-window conditions for the explicit response \(4\sin(4t/n)^{2n}\), with rate 8: the prefactor bounds, positive microscopic cutoff, diverging duration, uniform relative approximation and uniform smallness. |

All seven modules passed in a fresh portable project using the supplied checking script, with compiler exit code 0 for each file. The compiler logs and source hashes are in [checks/](checks/). A complete audit of all 106 named theorem and lemma declarations also compiled successfully, with no unexpected axiom dependencies; see [checks/all_axioms_report.json](checks/all_axioms_report.json). The detailed statement-by-statement boundary is in [COVERAGE.md](COVERAGE.md). The proofs use the ordinary permitted Lean axioms: propositional extensionality, quotient soundness, and classical choice. The files do not use unfinished proof placeholders or add custom axioms.

The missing work is the quantum-operator connection: construct the family in the official tensor-product basis; prove its embeddings, locality and norm bounds; formalize the Jordan–Wigner evolution and perfect-transfer matrix element; identify the resulting commutator with conserved parity; and connect it to the official Gibbs-normalized correlator. The finite matrix module also leaves the Hamiltonian derivation of its sum-rule and rectangular-bound premises separate.

## Reproduce the supporting proofs

With Lean's normal elan version manager, Git, and Python 3 installed, run from this directory:

~~~bash
lake exe cache get
lake env lean --version
python3 run_checks.py
~~~

The script checks the pinned dependency revisions, compiles the modules in dependency order, and saves output, exit codes, source hashes and printed axiom reports. [PORTABILITY.md](PORTABILITY.md) explains the commands and the alternative ordinary Lake build. This is a reproducible check of the supporting proofs; the official comparator also checks the exact target statement and replays its exported proof environment.

## Physics Commons checker

[submission/Solution.lean](submission/Solution.lean) is a self-contained consolidation of the supporting results. It deliberately contains no assertion that either complete official target has been proved. Its lack of a full target proof is material to the submission's status.

The original task package and checker must be obtained from the [official gated dataset](https://huggingface.co/datasets/OpenPhysics-Bench/physics-commons-tasks/tree/main/tasks/PC-003084). They are not redistributed here. In the environment specified by that package, run:

~~~bash
python3 -I /path/to/PC-003084/tests/verifier/check.py /absolute/path/to/this/submission
~~~

The actual local invocation and its outcome are recorded separately in [check_output.txt](check_output.txt) and [CHECKER_STATUS.md](CHECKER_STATUS.md). That local attempt exceeded its configured first-comparator time budget and was terminated without returning a JSON verdict. It supplies no proof rejection or official pass. A local checker execution is also distinct from a hosted Physics Commons review or acceptance.

## Supporting material

[background/original_manuscript.md](background/original_manuscript.md) preserves the earlier, broader research manuscript. It includes a complete-graph modification and collective-response results beyond the simpler registered-scope construction. A reviewed version from the existing submission is included as [background/reviewed_manuscript.md](background/reviewed_manuscript.md), including the correction that arbitrary, mixed and block probe extensions require the uniform all-probe commutator constant, rather than only the selected-probe constant. The original status statements and reported numerical results are historical; [COVERAGE.md](COVERAGE.md) and the present check logs govern current formal-verification claims.

[numerics/check_transfer.py](numerics/check_transfer.py) is a small independent floating-point check of the proposed chain's commutator and thermal identity. Its output is diagnostic evidence for finite examples, and is separate from Lean's universal statements.

[log.md](log.md) records the investigation and verification decisions. [trace/README.md](trace/README.md) records the conversation share link supplied by the project director and the limits of our access to it. This work log is not a replacement for a complete AI trajectory.

## Credit

Willy Nilsson directed the project. ChatGPT performed the mathematical development, proof coding, internal audits and preparation of this submission. The current verification session used GPT-6 Astra Pro, with parallel agents of the same model. The preserved earlier manuscript identifies its mathematical work as ChatGPT (GPT-6.2). Internal agent checks are not independent human peer review.

The approved submission lists Willy as an independent researcher and explains his project-direction role. No institutional affiliation or ORCID is asserted.

## Sources

1. [Physics Commons problem page](https://openrsi.foundation/openrsi-physics/#commons/p/PC-3084), public catalog and [submission instructions](https://github.com/OpenRSI-Foundation/physics-commons/blob/main/join.txt).
2. The authorized [PC-003084 task package](https://huggingface.co/datasets/OpenPhysics-Bench/physics-commons-tasks/tree/main/tasks/PC-003084), revision c8eaa2a1b604f4106a012d66f660644cbb6a8568, including its formal definitions and checker.
3. M. Christandl, N. Datta, A. Ekert and A. J. Landahl, [Perfect state transfer in quantum spin networks](https://arxiv.org/abs/quant-ph/0309131), Physical Review Letters 92, 187902 (2004), especially the engineered-chain transition amplitude, Eq. (15).
4. J. Maldacena, S. H. Shenker and D. Stanford, [A bound on chaos](https://arxiv.org/abs/1503.01409), JHEP 08 (2016) 106, particularly its factorization assumptions and discussion of cases without the bound.
5. C.-F. Chen, A. Lucas and C. Yin, [Speed limits and locality in many-body quantum dynamics](https://arxiv.org/abs/2303.07386), Reports on Progress in Physics 86, 116001 (2023), listed by the public problem catalog.
6. [Lean 4](https://github.com/leanprover/lean4) and [the pinned mathlib source](https://github.com/leanprover-community/mathlib4/tree/56a005855ea17e0b0958f73ec801ae140b0a1679).

The original manuscript retains its own references and earlier audit record. This submission's primary counterexample uses the direct construction above and the cited transfer identity.

## Existing submission

This repository package supplements [Physics Commons issue 483](https://github.com/OpenRSI-Foundation/physics-commons/issues/483). Its earlier four-module source and checker attempt remain historical evidence in that issue. The present seven-module source has its own hashes, successful compilation logs and separately documented local checker attempt.
