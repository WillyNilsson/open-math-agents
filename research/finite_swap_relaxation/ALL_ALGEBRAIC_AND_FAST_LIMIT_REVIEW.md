# Completion record: general algebraic crossover and actual fast-swap limit

12 December 2026. Project direction: Willy Nilsson. Mathematical research,
proofs, formalization, implementation and writing: ChatGPT, GPT-6 Astra Pro.
Internal independent reviews were performed by separate AI agents and then
checked by the project root. They are not external peer review.

## Completed statements

The continuation closes three distinct obligations from the preceding
snapshot. The exact model is the finite East chain with a fixed excited
left boundary and additional unconstrained nearest-neighbor excitation
exchanges at rate epsilon. Baseline flip clocks remain unchanged.

| Result | Precise scope | Evidence |
|---|---|---|
| Finite fourth-power crossover | 0<c<=1/4, Nc>=20, epsilon>=c^4, every such finite N | Written proof, exact symbolic and finite-state certificates, two semantic reviews |
| Every fixed algebraic bulk crossover | Fixed alpha>0, 0<c<=1/4, epsilon>=c^alpha; liminf/limsup in N at fixed c,epsilon | Written arbitrary-cutoff proof and exact supporting checks, two semantic reviews |
| Actual full-model fast-swap IAT limit | Every fixed physical n>=1 and 0<c<1 | Five new Lean modules; integrated build and exhaustive axiom audit recorded separately |
| Fixed-size error bound | One finite C(n,c)>=0 works for every epsilon>0 | Lean theorem with proved actual exchange-corrector existence |

The full formal inventory is 307 theorem/lemma declarations in 30 modules.
Thirty-four declarations were added in this continuation. Declaration counts
include supporting identities and generic infrastructure, rather than
representing 307 separate research discoveries.

## 1. Finite fourth-power result

The fourth-level witness counts mark-free intervals inside sites 12,...,N.
Its radius-ten dependency cone excludes the physical reservoir bit. The
proof still includes all transitions; notably, the first eleven exchange
bonds are handled directly with the fixed counting endpoint.

For 0<c<=1/4 and Nc>=20, it establishes

\[
-\operatorname{Cov}(K,F_N)\ge\frac{N}{4c},\quad
\mathcal E_A(F_N)\le81000000Nc^3,\quad
\mathcal E_B(F_N)\le130000000N/c.
\]

Thus at every epsilon>=0,

\[
\tau_N\ge[1296000000c^6+2080000000\epsilon c^2]^{-1},\qquad
\gamma_N\le1296000000c^6+2080000000\epsilon c^2.
\]

Combining the count trial and prior all-size block comparison gives, for
epsilon>=c^4 and C=4000000000,

\[
9216^{-1}\min(c,\epsilon c^2)\le\gamma_N\le C\min(c,\epsilon c^2),
\]

\[
C^{-1}\max(c^{-1},(\epsilon c^2)^{-1})\le\tau_N
\le9216\max(c^{-1},(\epsilon c^2)^{-1}).
\]

The finite covariance proof uses coefficientwise positivity of the
no-marker generating-function derivative. Three exact Bernstein
certificates prove the required polynomial inequalities on their full
intervals. A moment estimate converts the infinite coefficient sum into a
uniform finite estimate; the threshold Nc>=20 is explicit. The constants
are large and determine powers rather than practical numerical prefactors.

The checker exhausts 360446 configurations, 1638400 enabled births and
1458177 oriented swaps. It includes 180223 reservoir births with exactly
zero witness increment, 64 rational finite cases and 12 larger covariance
cases through N=1920. A fourteen-state marker automaton is checked against
all 2048 input words. Its degree-eleven annihilator and initial values prove
the rational no-marker series for all lengths. Paired-word propagation
checks every actual transition contribution at N=80,c=1/4 and is itself
cross-checked against direct small-size enumeration. These exact checks
support the arbitrary-size written energy and covariance argument.

[Proof](weak_swap/FINITE_CUTOFF_FOUR_CROSSOVER.md),
[checker](weak_swap/verify_finite_cutoff_four.py),
[results](weak_swap/finite_cutoff_four_results.json),
[independent review](reviews/INDEPENDENT_FINITE_CUTOFF_FOUR_REVIEW.md).

## 2. Arbitrary-cutoff result

At cutoff s, an enabled pivotal birth requires at least

\[
m_s=\lfloor\log_2s\rfloor+2
\]

pre-existing excitations, and this minimum is attained. A symmetric
zero-buffer lemma proves that an interval of span ell, with a common
occupied left endpoint, loses its interior discrepancy by pruning stage
ell when both outside buffers are empty. If a discrepancy survives, the
supporting interval must recruit a further excitation within its current
span. Each recruitment can at most double the span. Zero-extending the
complete causal window first keeps every recruited seed inside the window
whose probability is estimated. A dyadic sharpness family shows the count
is exact, with no monotonicity assumption about sets of pivotal patterns.

A retained origin shields future pruning from all negative history. This
makes each renewal probability r_j a Boolean-event probability on j fresh
bits, yielding r_j<=c and |r_j'|<=j. Consequently the count covariance has
the required 1/c density on an explicit density interval. Independent
outside anchors preserve the full rare-event factor when controlling long
gaps, giving East energy density O_s(c^(m_s-1)) and unit-exchange energy
density O_s(1/c). The fixed-density boundary passage uses geometric tails
and uniform eighth moments. A count-trial comparison covers the remaining
densities up to 1/4.

For every fixed alpha>0, choose k=max(2,ceil(alpha)) and s=2^(k-2).
Then epsilon>=c^alpha implies epsilon>=c^k, so an explicit finite
C_alpha gives

\[
9216^{-1}\min(c,\epsilon c^2)\le\liminf_N\gamma_N
\le\limsup_N\gamma_N\le C_\alpha\min(c,\epsilon c^2),
\]

\[
C_\alpha^{-1}\max(c^{-1},(\epsilon c^2)^{-1})\le\liminf_N\tau_N
\le\limsup_N\tau_N\le9216\max(c^{-1},(\epsilon c^2)^{-1}).
\]

No thermodynamic limit is assumed to exist. The constants may grow with
alpha. The statement takes the volume limit at each fixed c,epsilon and
does not supply a uniform finite-size threshold for arbitrary alpha or a
result for rates below every fixed algebraic power.

The exact checker verifies 12288 isolation pairs, 62761 exhaustive
below-threshold seed windows, 21 sharpness cases through cutoff 2047,
8190 renewal future words, and rational constants through cutoff 16.
The universal isolation, interval-growth and conditional-energy arguments
are written proofs; finite checks do not establish the universal result
by extrapolation.

The pruning and interval-growth methodology are credited to
Chleboun, Faggionato and Martinelli, arXiv:1212.2399v2, Section 5.2.2,
Lemma 5.11 and the construction through equation (5.19). The complete
[literature scope](LITERATURE_SCOPE_2026-12-12.md) separates that established
methodology from the present excitation-exchange calculations. Priority
of the combined bounds has not been determined.

[Proof](weak_swap/ALL_ALGEBRAIC_BULK_CROSSOVER.md),
[checker](weak_swap/verify_all_algebraic_bulk.py),
[results](weak_swap/all_algebraic_bulk_results.json),
[independent review](reviews/INDEPENDENT_ALL_ALGEBRAIC_REVIEW.md).

## 3. Actual-model Lean completion

Five added modules connect the original finite configuration process to
its exact fast-swap count-IAT limit:

| Module | Declarations | Obligation discharged |
|---|---:|---|
| ConfigurationCountFibers | 6 | Equal-count permutations and factorization of adjacent-exchange invariants |
| ConfigurationExchangeKernel | 8 | Actual exchange energy, its count-function kernel and form domination |
| CountHarmonicOrthogonality | 5 | Actual count cross form and residual orthogonality |
| FastRateLimit | 8 | Poisson existence, integrability, residual bound and convergence |
| FullEastFastLimit | 7 | Actual corrector, original-model normalization and final quantified conclusions |

Strict product-law positivity turns zero exchange energy into invariance
under each actual adjacent swap. Adjacent transpositions generate all
permutations, and equal-count Boolean configurations are permutationally
related. Hence the exchange kernel consists precisely of count observables.
The actual harmonic residual is orthogonal to that kernel by polarization
of the count-trial energy and the binomial Stein identity. Symmetry supplies
an actual, rate-independent exchange corrector. The generic residual
comparison then proves integrability and a C/epsilon squeeze.

The final declarations use configurationEastIAT directly and assume only
natural finite size and 0<c<1. They yield

\[
\lim_{\epsilon\to\infty}\tau_n(c,\epsilon)=\frac{1-(1-c)^n}{c},
\]

\[
\exists C=C(n,c)\ge0\quad\forall\epsilon>0:\qquad
0\le\tau_n(c,\epsilon)-\frac{1-(1-c)^n}{c}\le C/\epsilon.
\]

An earlier formal theorem supplies nonincreasing dependence on exchange
rate; the new convergence is therefore from above. Strict decrease is
not claimed. The one-site case has IAT identically one. This scalar integral
limit does not assert convergence of full stochastic paths or an interchange
of size, density and exchange-rate limits. The constant in the new formal
bound is existential at fixed parameters. The explicit corrector coefficient
and sharp uniform error estimates remain written results.

[Formal scope](lean/FULL_EAST_FAST_LIMIT_SCOPE.md),
[residual bridge](lean/FAST_RATE_BRIDGE.md),
[independent semantic review](reviews/INDEPENDENT_FAST_LIMIT_REVIEW.md),
[final assembly source](lean/FiniteSwap/FullEastFastLimit.lean).

## 4. Root review and provenance

The root review checked the source arguments independently of their stated
conclusions. For the finite proof, it checked the exact no-marker numerator,
negative-coefficient absorption, Bernstein intervals, finite moment
truncation, the Nc>=20 conversion and the clipped endpoint transitions.
For the general proof, it checked causality in the zero-buffer lemma,
localization before interval recruitment, the sharpness construction,
renewal conditioning, every conditional long-gap energy case and the
fixed-density passage. The reviews found no unresolved mathematical gap
at the stated scopes.

For the formal result, the semantic review checked permutation orientation,
strict product positivity, the actual operator difference, count-kernel
orthogonality, corrector rate independence and the variance normalization.
Compiler repairs only changed proof expressions. The actual theorem
statements were preserved. Integrated compilation and the exhaustive axiom
audit are recorded against the exact tested Git commit in the
[verification receipt](verification/ALL_ALGEBRAIC_FAST_LIMIT_ACTIONS_RECEIPT.md).

The research workflow runs all fourteen reproducibility programs. The Lean
workflow uses Lean 4.35.0 with mathlib pinned to
56a005855ea17e0b0958f73ec801ae140b0a1679. Every public theorem and lemma is
included in the axiom audit; only propext, Classical.choice and Quot.sound
are permitted. Downloaded evidence is checked against source hashes and
Git objects before packaging.

The completed statements are contributions about this specified kinetic
model. The molecular glass-transition landmark PC-911, external acceptance,
and mathematical priority are not established by this package.

The final summary consistency review also checked the published scope and
constants against the frozen proofs. It clarified that m_s is the attained
minimum seed count (larger pivotal patterns also exist), retained the
isolation lemma's common occupied left endpoint, and corrected the birth
rate wording. These are exposition repairs only.
