# PC-3084: what the Lean verification establishes

**Seven supporting modules and their self-contained assembly compiled successfully with the exact Lean 4.35.0/mathlib versions required by the task. The complete official Hamiltonian-family counterexample remains a written candidate.**

## Result in mathematical terms

The proposed physical family has an engineered transfer chain on \(m_N=n_N+1=O(\log N)\) active qubits, with spectator qubits filling the remaining sites. It uses bounded two-site couplings and norm-one Pauli probes at the two chain endpoints. The written calculation gives

\[
C_N(t)=4\sin(4t/n_N)^{2n_N}
\]

at \(T=1\), and indeed at every positive temperature. The temperature independence follows from an exact conserved-parity identity: the endpoint commutator is a scalar times a unitary that commutes with the Hamiltonian and hence with the Gibbs factors.

Set

\[
c=\log2+\pi/2,\qquad
n_N=2\left\lfloor\frac{\log N}{2c}\right\rfloor+1,\qquad
a_N=4e^{-cn_N}.
\]

On the interval centered at \(n_N\pi/16\) with half-width \(n_N^{1/4}/4\), the scalar function has a uniform fit \(a_Ne^{8t}(1+o(1))\). The prefactor is bounded above and below by fixed positive multiples of \(1/N\), the interval length tends to infinity, its left endpoint eventually exceeds a fixed positive time, and the signal tends uniformly to zero. Lean now proves all of those scalar conditions together in ScalarWindow.complete_scalar_window.

The claimed rate is \(8\), while \(2\pi T=2\pi<8\). The physical interpretation is a selected-pair transfer signal. The registered quantitative definition permits this kind of active subsystem and spectators; the intended meaning of genuine many-body scrambling needs separate scientific review.

## What “passed Lean” means here

A fresh portable project compiled all seven modules using ordinary Lake and the exact pinned dependencies. Every compiler exit code was zero. The same supporting proofs were then consolidated into submission/Solution.lean, which also compiled with exit code zero.

The source hashes in checks/verification_report.json match the delivered module files. The printed axiom closures contain only propext, Classical.choice and Quot.sound, the standard axioms allowed by the official task. The source audit found no unfinished proof placeholders or custom axiom declarations. These are actual compiler results, not an informal assessment that the code looks plausible.

This verification checks the propositions stated in these files. Some are general implications with explicit mathematical hypotheses. For example, the finite matrix estimate assumes the required rectangle inequality, positivity and domination; it does not silently derive those premises from a physical Hamiltonian. Likewise, the Gibbs cancellation is proved once the conserved-unitary commutator form and nonzero normalization are supplied.

## Mapping to the original manuscript

| Original part | Formal coverage now | Remaining work |
|---|---|---|
| A: static boundary sum rule | Positivity of the explicit thermal spectral Gram matrix. | The complete strip/Fourier identity and its identification with the Hamiltonian's covariance and response. |
| B: deterministic response bound | The full finite matrix implication, including a constructed nested-layer decomposition, all real vectors and zero-energy cases, with coefficient \(k\beta^2/\pi\). | Deriving the rectangle/Bernstein and sum-rule premises from locality and the Gibbs state. |
| C: growth-window consequences | Strict fixed-rate bound and finite-window deficit from a global thermal integral budget and uniform inverse-size exponential fit. | The physical integral budget; the other first-crossing and exceptional-source statements have not all been formalized. |
| D: selected-pair counterexample | The entire scalar early window, odd rounding and prefactor bounds, plus the conditional exact Gibbs trace cancellation. | The actual qubit family, its admissibility, Jordan–Wigner evolution, transfer amplitude and identification of its thermal correlator. The stronger complete-graph modification in the earlier manuscript is not covered by this formalization. |
| E: thermal comparison inequalities | No complete formalization in this package. | The energy-tail, ordinary-to-regularized and fractional Gibbs comparison arguments remain written research. |

[COVERAGE.md](COVERAGE.md) lists the precise statements and hypotheses for every module. The main formal gap is substantive quantum-operator work, not a few missing arithmetic steps.

## Why the simpler construction is relevant

The authorized official task was inspected. Its extensive-energy condition is an upper bound proportional to \(N\); its locality condition allows supports of bounded size without a spatial restriction; and its numerical early-window predicate contains no separate extensive-spreading or ergodicity requirement.

That makes the simpler spectator construction relevant to the registered statement. The earlier complete-graph layer and Gibbs approximation can be omitted from this candidate, reducing the verification burden. The written candidate was checked internally for the endpoint sign convention, support cancellation, hopping normalization, Gibbs trace, rounding and asymptotic conditions. No error was found in that internal review. An external expert has not yet assessed it.

This is also why a passing scalar theorem cannot be presented as a completed physical counterexample. A formal proof must still construct the admissible family and show that its actual correlator equals the verified scalar function for all sufficiently large system sizes. The finite small-size fallback can then be handled by the eventual nature of the window conditions.

## Official checker and submission status

The Physics Commons checker compares exact theorem statements and replays the proof environment. That is a different check from compiling our supporting lemmas. The local attempt exceeded its configured first-comparator time budget and was terminated without a JSON verdict. Its literal output is in [check_output.txt](check_output.txt), with the execution circumstances in [CHECKER_STATUS.md](CHECKER_STATUS.md). A timeout is not a rejection of the written mathematical argument. There is no official checker pass, hosted acceptance or confirmed-discovery status.

The [prepared issue](PC3084_Physics_Commons_Issue.md) labels the contribution as a partial result, includes the written candidate and checked supporting lemmas, and describes the missing operator formalization. The proposed public credit says that Willy Nilsson directed the project and ChatGPT performed the mathematical development and coding.

Physics Commons' official form requires personal acceptance of publication and credit terms. Willy expressly approved those publication and credit terms on 10 December 2026; see [SUBMISSION_STATUS.md](SUBMISSION_STATUS.md). The user-supplied conversation share link is recorded as provided; the agent could not independently inspect it because access to that domain was blocked.

## Reproducible evidence

The package contains the full Lean sources, pinned dependency configuration, a standard-library Python check runner, successful module and assembly logs, the complete written counterexample, the detailed coverage audit and the earlier manuscript. No gated task files or giant dependency trees are redistributed.

A separate small-matrix floating-point diagnostic checked 27 finite examples of the endpoint operator and Gibbs correlator identities. The maximum operator error was approximately \(7.15\times10^{-14}\), and the maximum correlator error approximately \(1.33\times10^{-14}\). These results support implementation consistency in those examples. The universal claims are the written proof and the precisely scoped Lean theorems.

The principal sources are linked in [README.md](README.md). The spin-transfer amplitude is established in Christandl et al., Physical Review Letters 92, 187902 (2004), Eq. (15). The distinction from the original chaos bound follows the factorization conditions discussed by Maldacena, Shenker and Stanford, JHEP 08 (2016) 106.
