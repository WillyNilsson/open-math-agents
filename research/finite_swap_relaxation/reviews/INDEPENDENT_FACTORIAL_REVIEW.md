# Independent review of the factorial crossover refinement

**Date:** 12 December 2026. **Reviewer:** ChatGPT, separate intrinsic-comparison
work stream. **Reviewed draft:** `round10/factorial_crossover/FACTORIAL_CROSSOVER.md`.

## Result

The mathematical argument in Sections 2--6 passes independent review.
The review is conditional on the earlier, explicitly cited finite-witness
covariance, energy and certificate-existence results; those earlier full
proofs were not reconstructed in this review.

1. **Shifted boxes.** The normalized spans obey `y_j>=y_(j+1)`. With
   `S_j=S_(j+1)+2^(-(j+1))`, the translated half-open interval for
   coordinate `j` lies strictly above every allowed value of coordinate
   `j+1`. The top coordinate is strictly below two, the last is positive,
   and translation preserves both disjointness and volume. The bound by
   the ordered simplex of volume `2^k/k!` is valid for every depth, including
   the separately stated empty tuple at `k=0`.

2. **Certificate encoding.** The old interval endpoints, new span and
   orientation determine the new point uniquely. The point is outside the
   old interval, so earlier points cannot be repeated. Hence span tuples
   and orientation strings encode complete ordered certificates injectively.
   Multiplication by `2^k` gives the stated `4^k` factor.

3. **Product probability.** The selected seed set includes the facilitator,
   excludes the empty birth site and contains distinct sites. A prescribed
   certificate and empty birth therefore have probability `c^m(1-c)`.
   Dropping `1-c` and applying a union bound is legitimate regardless of
   overlap between certificates. No monotonicity of pivotality is assumed.
   Restricting to certificates inside the complete causal input window
   preserves independence of the outside anchors used by the earlier energy
   proof.

4. **Finite constants.** With `s=2^(m-2)`, `s<=1/(4c)` and
   `4^(m-1)<=1/(4c^2)`. Substitution in the actual inverse-Dirichlet
   denominator gives exactly `13/256` on `Q` and `125/2048` on epsilon.
   The condition `Nc^4>=4` implies the required volume condition since
   `27(s+1)^3+R_s<=217s^3<=217/(64c^3)<4/c^3<=Nc`.

5. **Explicit logarithmic remainder.** The exact dyadic identity in
   equation (19) is correct. Integral bounds for `log(k!)` and the estimate
   `t log t-k log k<=2t`, valid for `t>=2` and `1<=t-k<2`, imply
   `F-6ell<=log(Q^-1)<=F+(3/2)ell`. This includes the smallest case `m=2`.

6. **All-rate conclusion.** The split at epsilon=`Q` and epsilon=`1`
   covers every nonnegative rate. For the middle regime the exchange
   comparison uses `epsilon c<=32`, which is automatic here. The count trial
   supplies the high-rate lower bound, and monotonicity in epsilon supplies
   the high-rate upper bound. The minimum with a fixed second argument is
   increasing and one-Lipschitz, so the transfer from `H_Q` to `H_F` is
   uniform even across the crossover. With the independently established
   intrinsic comparison, take `A=a+3`, `C=128` in that draft.

The companion intrinsic proof was reciprocally reviewed by the factorial
work stream. That review explicitly checked the martingale identity,
conditional Cauchy--Schwarz constants, prefix-event independence, twofold
physical overlap, right padding, finite-to-infinite local-function
extension, and the CFM factorial-ratio algebra; no defect was found.

## Independent execution and exact result reproduction

The reviewer read the complete `verify_factorial_crossover.py` before
execution. It performs local deterministic calculations using the standard
library and SymPy. Its only file write is its sibling result JSON; it has
no network, subprocess, system-command or external-service calls.

An independent execution from the factorial work folder exited with code
zero, emitted `PASS`, and reproduced the pre-existing result file
byte for byte. The result SHA-256 both before and after the execution was

```
50ec0c741e663e20741038bf377d415f3e1d094a11cac702545158328796d5e1
```

The exact script executed had SHA-256

```
29da47ad62f0863f1b44bc87e6bde0163edea87d761dfd9755555bde162c1668
```

The reproduced coverage was 178,711 complete span boxes, 13,427 oriented
certificates reconstructed, 21 exact geometric-tree depths, 2,082 complete
local windows and 315 rational dyadic parameter cases. The execution
record is `factorial_checker_reproduction.json`. No numerical asymptotic
fit or floating-point estimate of a logarithmic coefficient is involved.

## Scope

The result resolves the second logarithmic term with uniform `O(log(1/c))`
error. The review does not certify a constant-factor asymptotic, a linear
logarithmic coefficient, a thermodynamic limit, or a full Lean formalization
of the probabilistic theorem. Existing algebraic and deterministic Lean
certificates should continue to be described separately.
