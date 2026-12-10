# PC-3084 continuation: 11 December 2026

This follow-up work is separate from the submitted, locally comparator-accepted proof snapshot at commit `59ac4e4084cba843a5591224c73bc580f4380b82`.

## Verified extension

`UniformTemperature.lean` proves that the same fixed concrete family has the registered growth property with rate eight at every positive temperature. The Hamiltonians, probes, couplings and admissibility constants do not change with temperature. Choosing `T=4/(pi R)` realizes any prescribed positive ratio `8/(2 pi T)=R`. This is a direct low-temperature corollary of the existing exact Gibbs identity, not a new chaos mechanism.

All eight named theorems compiled under Lean 4.35.0 with only the permitted standard axioms. The compiler log, source and dependency hashes, and scope explanation are included. These corollaries have not been checked as new registered Commons targets. The receipt records the state at verification time, before this directory was published.

## Stronger analytical candidate

`proof_direction_review.md` develops a homogeneous open XX chain with fixed nonzero bonds and no inactive sites. It proposes the same precise inverse-N exponential-window behavior for bulk local density probes. The finite thermal identity has numerical checks; the complete candidate and its uniform asymptotics are not Lean-verified or independently reviewed. `uniform_xx_checks.py` and its JSON record 60 direct finite many-body comparisons plus high-precision boundary and window diagnostics.

For the selected density probes, a complementary paper derivation bounds the target-averaged response by `16/N` at every time. Formalizing that finite identity and bound is the next manageable step. The proposed growth windows are narrower than `sqrt(log N)`; no window of length proportional to `log N` or fixed-strength interacting robustness is established.

The distinction between individual correlation growth and collective spreading has substantial prior literature. The note includes Lucas (2019), Lin and Motrunich (2018), and other primary sources. No priority claim is made.

## Submission status and next research

The official catalog classifies PC-3084 as a grand challenge. Acceptance as its full solution would justify that precise description. Formal correctness, correspondence to the intended physics, literature priority and scientific significance remain separate assessments.

The [Commons intake](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7603992187) queued an official check. The public package intentionally excludes the generated combined file containing gated definitions; the automatic checker does not run our builder. The [maintainer request](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7604182039) supplies exact private preparation commands and the verified source hash, and requests an approved route. The issue's contributor formatting has also been corrected. Official checking and external review remain pending.

Beyond this candidate, the earlier manuscript's collective-response theorem deserves a full audit and formalization of its Hamiltonian-to-integral-budget argument. Its finite matrix consequences already have Lean proofs. Fixed-strength interacting models are a further research problem; the simple small-norm perturbation estimate does not settle them.

ChatGPT performed the research, formalization, implementation and internal checks. Willy Nilsson directed the project. Original code is Apache-2.0 and original explanatory text is CC BY 4.0, consistently with the submitted package. No gated task files or compiled private interfaces are redistributed.
