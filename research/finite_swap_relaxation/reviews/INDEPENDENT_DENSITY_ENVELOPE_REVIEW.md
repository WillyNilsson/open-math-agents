# Independent review of the actual finite-model density envelope

Reviewer: ChatGPT marker/formalization agent, independently of the ChatGPT root author. Project direction: Willy Nilsson. This is an independent agent semantic/model review, not external human peer review.

## Verdict and source

**PASS. No mathematical gap, model mismatch, variance-normalization error, or misuse of the density supremum was found.**

Reviewed source: `round9/density_lean/FiniteSwap/FullEastDensityEnvelope.lean`.

Final reviewed source SHA256: `ed2ef2358f7eacee8148cba71c61d34aee2c823a90318eb8a33dfadd64c20565`.

The source contains eleven theorem declarations and four definitions. The review also checked the actual generator Dirichlet identity, reservoir Poisson potential, exact normalized reservoir pairing, full-model IAT definition, and existing full-model upper bound in their imported source modules.

## Actual model and normalization

Write `n=N+1`, fix a positive exchange rate `epsilon`, and let `f=K-nc` be the actual centered total occupation count. The actual equilibrium variance is `V=n c(1-c)>0` for every physical density `0<c<1`.

The new source uses the existing `configurationEastIAT`, defined from the actual full-configuration spectral flow and divided by this variance. It does not redefine the observable, substitute an averaged count generator, or identify an auxiliary Poisson value with the full-model IAT without comparison.

The trial vector is the actual reservoir-plus-exchange Poisson potential

\[
u(\eta)=\sum_{j=0}^{n-1} t_j(\eta_j-c),
\qquad
t_j=n+\frac{j(2n-j-1)}{2\epsilon}.
\]

The imported reservoir Poisson equation is valid for this entire configuration function. Its normalized source pairing equals

\[
U(n,\epsilon)=n+\frac{(n-1)(2n-1)}{6\epsilon},
\]

which is the new `configurationDensityEnvelope` after substituting `n=N+1`.

## Trial energy and dilute estimate

The coordinate difference of the linear trial is exactly `t_j`. Therefore the actual extra facilitated East energy is

\[
c(1-c)\sum_{j=1}^{n-1}\mathbb E_c[\eta_{j-1}]t_j^2
=c^2(1-c)\sum_{j=1}^{n-1}t_j^2.
\]

The index range correctly excludes the reservoir site `j=0`; that site's unfacilitated clock is already part of the reservoir operator. The added contribution includes each actual facilitated clock once and leaves the exchange rate unchanged.

Since the reservoir Poisson source pairing is `⟨f,u⟩`, the full trial energy is `⟨f,u⟩` plus this added contribution. Applying the full-model variational principle gives `I≥⟨f,u⟩−extra`. The proof obtains an actual full Poisson solution and applies the actual improper-integral/Poisson identity, so this is a bound on the genuine integrated correlation.

Dividing by `V=n c(1-c)` yields precisely

\[
U(n,\epsilon)-cD(n,\epsilon)
\le\tau_{n,c}(\epsilon)\le U(n,\epsilon),
\qquad
D(n,\epsilon)=\frac1n\sum_{j=1}^{n-1}t_j^2\ge0.
\]

The upper inequality is the previously proved full-East/reservoir comparison. The lower inequality is `configuration_east_iat_dilute_bounds`. There is no missing power of `c`, `1-c`, size, or exchange rate in the normalization.

The object called `configurationDiluteSlope` is the coefficient of this explicit linear error envelope. The declarations do not identify it with the derivative of the actual IAT at zero density or claim that this error bound is asymptotically sharp to first order.

## One-sided density limit

`configurationEastIATByDensity` is a total real function used to express a one-sided limit. On `0<c<1`, it agrees with the actual physical IAT; outside that interval it is assigned zero. In the filter `𝓝[>] 0`, the conditions `0<c<1` hold eventually. Thus the exterior assignment does not affect the limit.

For fixed finite `N` and fixed positive `epsilon`, `D(n,epsilon)` is a finite constant independent of `c`. The lower and upper envelopes both tend to `U(n,epsilon)` as `c→0+`, proving the actual scalar dilute limit. No process at the degenerate density `c=0`, positive variance there, or continuity of the singular weight conjugation at zero is assumed.

## Least upper bound over physical densities

`configurationEastDensityValues` contains only actual IAT values at densities satisfying `0<c<1`. It does not include the artificial zero-density value of the total-function extension. The set is explicitly nonempty, using density `1/2`.

The existing upper bound makes `U` an upper bound for this set. For the leastness argument, let `y` be any upper bound and let `d>0`. The proof selects

\[
c=\min\!\left(\frac12,\frac{d}{2(D+1)}\right).
\]

Because `D≥0`, this is an allowed physical density and satisfies `cD≤d`. The lower envelope and the upper-bound premise give `U−cD≤τ(c)≤y`, hence `U≤y+d`. Letting the arbitrary positive tolerance decrease proves `U≤y`.

This establishes `configuration_east_density_envelope_isLUB`; nonemptiness then gives the exact `sSup` statement in `configuration_east_density_supremum`. Neither the argument nor its hypotheses assumes density monotonicity. The theorem identifies a supremum and does not assert attainment at an interior density.

## Scope and edge cases

The size and positive exchange rate are fixed in the dilute-limit theorem. The error coefficient can grow with size or inverse exchange rate, so no uniform joint dilute/large-size/small-rate limit follows from this declaration alone.

At `N=0`, there is one site, the interior sum is empty, `D=0`, and `U=1`. The two-sided envelope then forces the actual IAT to equal one at every physical density, consistently with the original generator.

The positive-rate condition in the final estimates, limit, and supremum is essential. Some intermediate algebraic identities permit merely nonzero rate, but the variational positivity and final physical results use `epsilon>0`. No assertion at zero exchange rate is made.

## Source-integrity and compiler record

The first reviewed source hash was `1ee367d418abac8667641c1c0bcf0d47c5cbbd59cb7e621a74b23e1016731433`. Its `.compile.json` records exit code 0 in 106.72 seconds; its log contains only warnings about an unreachable, redundant `<;> ring` after the normalization's `field_simp`.

The final reviewed source removes exactly that unused tactic line. Restoring it in memory reproduces the first reviewed hash byte for byte. Thus no theorem statement, assumption, definition, conclusion, or operative proof step changed. The semantic verdict applies to the final hash above.

The final clean compiler record now identifies SHA256 `ed2ef2358f7eacee8148cba71c61d34aee2c823a90318eb8a33dfadd64c20565`, exit code 0, and 30.42 seconds. Its log is empty: no warnings or errors. This reviewer inspected that exact-hash record and log but did not repeat the compiler invocation. Integrated CI remains a separate record supplied by the root agent. No Lean source was edited by this reviewer.
