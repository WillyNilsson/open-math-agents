# Independent internal review: perturbed evolution in its own Gibbs state

**Reviewer:** a separate ChatGPT (GPT-6 Astra Pro) agent responsible for the exact-distance package. **Date:** 11 December 2026. **Verdict:** no mathematical or semantic defect found in the three reviewed Lean modules. This is an internal source review, not external refereeing or a literature-priority determination.

## Reviewed scope and source identities

The review read all of `DuhamelStability.lean`, `PerturbedGibbs.lean`, and `PerturbedDynamics.lean`, plus the relevant earlier definitions and statements in `GibbsMatrixBound.lean`, `StaticThermal.lean`, and `ResponseStability.lean`. It checked the package's final verification receipt: 43 named declarations, all audited, successful clean rebuild, no missing audit entries, no unexpected axioms, and unchanged sources.

Reviewed source SHA-256 values:

| Source | SHA-256 |
|---|---|
| `DuhamelStability.lean` | `23cd5fa4d91280f0bd4da2ad19ef7e07b9c59ba52916b26ef833e01ec307bc24` |
| `PerturbedGibbs.lean` | `c886635b3f82c4b088a665ddfebf9b333c74fd89f01a2cf8b196a8f10de366d6` |
| `PerturbedDynamics.lean` | `1777966bcd9fe917499626d372b12456a1fca7e7a839392d61b8bf8e0290661e` |

## 1. Matrix norms and actual evolution

All modules explicitly select `Matrix.Norms.L2Operator`. The generic Duhamel module works with the actual matrix exponential and a Hermitian finite matrix, rather than a scalar proxy or a merely postulated unitary. Its propagator has sign convention `exp(i t H)`, matching the preexisting Heisenberg definition `exp(i t H) A exp(-i t H)`.

For the interpolation `F(s)=exp(i(t-s)(H+V)) exp(i s H)`, the derivative is `exp(i(t-s)(H+V)) (-iV) exp(i s H)`. The code correctly uses opposite multiplication forms of the exponential derivative to obtain this cancellation without assuming H commutes with V. Unitary invariance bounds the derivative norm by `||V||`. The Banach-space mean-value inequality on the full real line handles positive and negative time with `|t|`; it does not omit an oriented-integral sign case.

The second estimate expands the difference of the two conjugations into two terms and obtains `2|t| ||V|| ||A||`. The result is valid for arbitrary finite index types. The one optional propagator-norm-equals-one lemma has the appropriate nonempty-index hypothesis; the generic perturbation bound does not improperly use it in the empty-index case.

For the six-site physical source, `evolved V` is exactly `timeEvolution (staticHamiltonian+V) (onSite 6 5 pauliZ) (3*pi/4)`. It uses the established static Hamiltonian and exact observation time. The unit norm of Z_5 and the earlier exact unperturbed transfer are substituted to give `||evolved V-output|| <= (3*pi/2)||V||`.

## 2. Gibbs-state identity and all inverse temperatures

The new density is definitionally `matrixGibbsDensity beta (staticHamiltonian+V)`. The imported definition is the normalized exponential of `-beta*(staticHamiltonian+V)`. Hermiticity, positivity and trace one are derived for the same matrix. There is no substitution of the old Gibbs state, no assumed closeness of Gibbs states, and no spectral-gap hypothesis.

The old output W is used only as an intermediate observable inside this new fixed density. The actual perturbed observable is connected later by the error estimate. This distinction is explicit in the source comments and theorem dependencies.

For each original physical target Z_j, `channel j = W Z_j` is the established unitary and `[W,Z_j]=2 channel j`. The scalar factor four in each squared-commutator response is derived using conjugate transpose and the complex scalar norm, rather than inserted by hand. The first two channels have zero unperturbed energy commutator; each of the other four has norm at most four. The general Hermitian perturbation contributes at most `2||V||`, giving the claimed thermal lower bound

`L(beta,v)=8 sech(|beta|v)+16 sech(|beta|(2+v))`.

The arbitrary-Hamiltonian thermal theorem is applied directly to H+V. All cosh arguments used for monotonicity are nonnegative because they contain `|beta|` and nonnegative norm bounds. The theorem therefore covers finite negative beta and beta=0 as stated. Physical T>=2 is a separate positive-temperature interpretation of `0<beta<=1/2`.

## 3. Response continuity and the rational robustness window

The square-root response continuity theorem is applied with both observables evaluated in the single perturbed density. This removes any need for a thermal-state perturbation theorem. Its `2sqrt(6)` Lipschitz factor combines with the dynamical coefficient `3pi/2` to give the correct loss `3pi sqrt(6) v`.

The final lower bound squares `max(0,sqrt(L)-loss)`. This safeguard is mathematically necessary and correctly present. It prevents a false positive lower bound when the unsquared expression becomes negative. The proof separately derives nonnegativity of the response before replacing its square-root square by the response.

For `|beta|<=1/2` and `0<=v<=1/100`, the source bounds the two nonnegative cosh arguments by `1/200` and `201/200`. Its exponential upper estimates are deliberately loose but correctly directed. They give `L>=(199/50)^2`. The elementary bounds on pi and sqrt(6) give `3pi sqrt(6)v<=1/4`. Thus the response square root is at least `199/50-1/4=373/100`. Every comparison is rational after these checked estimates; no floating-point evaluation is used in the theorem.

The resulting lower bound `(373/100)^2=13.9129` strictly exceeds `40/3`. The final exclusion theorem applies the previous all-density comparison bound to the exact perturbed density and derives a contradiction if the evolved observable belongs to the specified normalized bilinear orbit. This is the correct comparison state and the correct six-site orbit budget.

## 4. Limits and wording

The perturbation hypothesis is the operator norm of the entire Hermitian V. The formal theorem does not impose locality or parity; it consequently includes local parity-preserving perturbations as a subfamily. The written five-bond specialization correctly divides the sufficient norm allowance by five. It does not silently identify a per-bond norm bound with a global norm bound.

The provided rescaling observation is consistent: scaling the Hamiltonian by 1/c and time by c leaves the observable unchanged, while the same density requires inverse temperature multiplied by c, or temperature divided by c.

The all-even-length continuation is explicitly identified as written and uses the prior written transfer family. The six-site statement is the one formalized end to end. The discussion does not claim robustness to fixed disorder per bond in the thermodynamic limit or representation-independent chaos.

One minor documentation clarification was recommended to the author: replace “sharp finite-size comparison budget” with “finite-size comparison bound” unless optimality of the actual regularized response bound, as opposed to the intermediate operator-norm budget, has been separately established. This does not affect any formal statement or the strict separation.

The existing reference for the standard Duhamel method is an appropriate acknowledgment. This review did not make a separate novelty search and does not establish priority for the combined theorem.
