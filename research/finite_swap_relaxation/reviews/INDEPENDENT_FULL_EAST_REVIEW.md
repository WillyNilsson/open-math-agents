# Independent semantic review of the finite full-East result

12 December 2026. Review by a separate ChatGPT research agent from the
authors of the new full-model modules and final assembly. This is an
internal mathematical and statement-scope review, not external peer review
or a compiler/axiom-audit receipt. Project direction: Willy Nilsson.

## Verdict and reviewed scope

**Semantic review: PASS.** I found no mismatch between the specified finite
East-plus-adjacent-exchange model, its equilibrium semigroup correlation,
and the final two-sided IAT statement. The physical parameter conditions
are explicit: `N : Nat`, `0 < c < 1`, and `0 < epsilon`. The number of
physical sites is **n = N+1**, including the freely resampled first site.

Reviewed in full: `ConfigurationLocalEnergy.lean`, `FullEast.lean`,
`FullEastCountEnergy.lean`, and `FullEastFlow.lean`. I also checked their
uses of the preceding reservoir model, its exact IAT formula, and the
generic operator comparison. The latter was authored by this reviewer,
so this note does not describe that component as independently authored
and reviewed.

## Model, equilibrium, and clocks

The state space is the full binary configuration space on n sites. In
zero-based notation the generator is

\[
 Lf=R_0f+\sum_{j=1}^{n-1}\eta_{j-1}R_jf
   +\epsilon\sum_{j=0}^{n-2}\bigl(f(\eta^{j,j+1})-f(\eta)\bigr),
\]

where `R_j` resets bit j to 1 with rate c and to 0 with rate 1-c. Self
updates have zero increment. `i.castSucc` is the facilitating left bit,
and `i.succ` is the updated right bit. The first term implements a fixed
excited left boundary. No averaging or count-state reduction occurs.

The new generator adds precisely the interior facilitated resampling
terms to the existing reservoir-plus-exchange generator. Each exchange
clock remains at rate epsilon. Under the explicitly defined Bernoulli(c)
product law, the exact added energy is

\[
 \mathcal E_{\rm East}(g)-\mathcal E_{\rm res}(g)
 =c(1-c)\sum_{j=1}^{n-1}
     \mathbb E[\eta_{j-1}(\Delta_jg)^2]\ge0.
\]

The constraint is proved invariant under updates of the target bit, which
is the needed hypothesis of the local bilinear identity. Reversibility,
stationarity, nonnegativity, and form domination follow from the actual
transition formulas. The exchange energy uses the usual epsilon/2
coefficient before the expectation of the squared swap increment; no
factor of two is lost when comparing it with the resampling identity.

## Actual flow, Poisson existence, and upper bound

`configurationEastFlow` is obtained by conjugating the spectral flow of
minus this generator with the positive square roots of the product masses.
Its initial condition, semigroup identity, and derivative for the original
configuration generator are proved. The pairing identity then identifies
its equilibrium correlation with the spectral correlation used in the
integration theorems.

Let A be the conjugated reservoir operator, B the conjugated full operator,
and f the weighted centered total count. Their established properties give

\[
 0\le A\le B,\qquad Au_0=f.
\]

The generic comparison derives `ker B <= ker A` and `range A <= range B`.
Consequently a solution `Bu=f` exists; it is not supplied as an assumption
of the model theorem. This also supplies genuine correlation integrability
through the finite spectral theorem. Completing the square gives
`<f,u> <= <f,u0>`, and the separately proved reservoir integral evaluates
the right side. No strict spectral gap, identified constant kernel, or
model-specific inverse is assumed to make this argument work.

## Lower bound and final normalization

For `K = sum eta_j`, the sources prove both

\[
 \operatorname{Var}(K)=nc(1-c),\qquad
 \mathcal E_{\rm East}(K)=c(1-c)[1+(n-1)c].
\]

The variance is strictly positive in the stated parameter range. The count
is preserved by every exchange, its resampling difference is 1, and each
interior facilitating bit has mean c, explaining the exact energy formula.
Applying the generic Poisson variational inequality with the scaled count
gives `Var(K)^2 / E(K)` below the unnormalized correlation integral.
Dividing by the positive variance yields the lower IAT bound.

The definition uses the one-sided continuous-time integral, with no extra
factor of two:

\[
 \tau_n=\frac{1}{\operatorname{Var}(K)}
      \int_0^\infty\mathbb E[(K-nc)P_t(K-nc)]\,dt.
\]

Thus `configuration_east_iat_bounds` states exactly

\[
 \boxed{\frac{n}{1+(n-1)c}\le\tau_n(c,\epsilon)
 \le n+\frac{(n-1)(2n-1)}{6\epsilon}},
 \quad n\ge1,\quad 0<c<1,\quad\epsilon>0.
\]

The n=1 specialization makes both bounds 1, a useful indexing and clock
normalization check. For larger n these are certified bounds, not an exact
full-East solution. The upper bound grows with n and is singular as
epsilon tends to zero; this statement alone does not establish a uniform
thermodynamic limit, sharp crossover, or an epsilon=0 theorem. The sharper
cluster-witness results and their written comparison arguments have a
separate verification scope.

## Source identity and verification boundary

The review was against the following source hashes, as read from the
working research tree. A later source change requires checking the diff.

| Source | SHA-256 |
|---|---|
| `ConfigurationLocalEnergy.lean` | `a8f10daa604a7704c23f8b4e73bb83678d770c6ae0b1306d6756a98d912a224a` |
| `FullEast.lean` | `e5ae892c149c3d3499527400be3268c7f7b9556872e58c4b42fb8d8b27c5766f` |
| `FullEastCountEnergy.lean` | `c44a5cfa57a2a452b980e4f8a4dbe7e12f941799b27acd1d98124d05550f27a7` |
| `FullEastFlow.lean` | `d90e416d81462ebd471d774bc4c44c8da605a09c4a4b1550d5d64d9569f304c0` |
| `OperatorComparison.lean` | `9c70ddeb595db428ea8f3b82d01e1a20cbb66018e2cde9152fe60dd8063f6fbe` |

`OperatorComparison.lean` passed the local Lean 4.35.0 compilation against
the pinned mathlib source, with an unchanged source hash. That local pass
does not certify compilation of the full-model assembly. The clean CI run
and exhaustive axiom-audit receipt must separately establish the build
status and trusted dependencies of the published final snapshot. This
review makes no claim that an integrated CI run has passed.

## Root addendum after the final count-proof repair

The later FullEastCountEnergy source hash is
`181c526aad8ad322e95fbbee963015c3e1b0df9cee382c01ae0d91973b0eccf4`.
Its only change exposes the existing count difference before applying
`sub_eq_zero.mp`; all definitions and theorem statements are unchanged.
Root checked that diff. The complete model assembly then passed clean
Lean run 48912010599 and the 244-declaration axiom audit on commit
`17c5dac98ba4c710f0b5233f829aee26108788b1`. The final continuation receipt
records any later documentation and reproducibility packaging.
