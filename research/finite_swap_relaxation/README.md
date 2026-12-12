# Finite-swap East model: a uniform all-rate profile and formal endpoints

**12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
literature review, formalization, code and writing: ChatGPT, GPT-6 Astra Pro.**

The continuation proves a finite bound at **every exchange rate, including
zero**, under `0<c<=1/4` and **`Nc^4>=4`**. Put
`ell=log(1/c)`, `a_E=1/(2 log 2)` and `E(c)=exp(-a_E ell^2)`. Then

\[
\boxed{\tau_N(c,\epsilon)\ge\frac{c^8}{E(c)+\epsilon},\qquad
\gamma_N(c,\epsilon)\le c^{-8}[E(c)+\epsilon],\quad\epsilon\ge0.}
\]

Combining this with the established intrinsic East gap and the block
comparison determines a uniform logarithmic profile. Both `log tau_N` and
`log gamma_N^(-1)` differ from
`min(a_E ell^2,log_+(1/epsilon))` by `o(ell^2)`, uniformly over every rate
and every finite size satisfying `Nc^4>=4`. Here `log_+` is the nonnegative
part of the logarithm and is infinite at zero exchange. The explicit error
bound appears below. This fixes the leading logarithmic crossover; a
uniform multiplicative crossover formula remains open.

A separate finite hierarchy gives matching bounds of order
`min(c,epsilon*c^2)` for the gap and `max(1/c,1/(epsilon*c^2))` for the
count correlation integral at every fixed algebraic lower scale, with
explicit cutoff-dependent constants and size thresholds. The earlier
finite `epsilon>=c^4`, `Nc>=20` theorem retains its smaller threshold.
These stochastic crossover results are written proofs with exact checks
and independent internal reviews.

The Lean development now also proves the actual protected-marker recursion,
isolation lemma and logarithmic lower bound on pivotal excitation counts.
For the actual finite stochastic model it proves the dilute-density limit
and exact supremum over densities, in addition to the earlier fast-swap
limit and its fixed-size `C/epsilon` error. The renewal, covariance and
conditional-energy arguments for the stochastic crossover remain written.

| Current result | Conditions | Verification scope |
|---|---|---|
| Uniform all-rate logarithmic profile | `0<c<=1/4`, `Nc^4>=4`, every `epsilon>=0` | Written finite proof, exact checks, established intrinsic East theorem |
| Finite matching crossover at every fixed algebraic lower scale | Cutoff `s`, `Nc>=27(s+1)^3+s(s+1)/2`, `0<c<=1/4`, `epsilon>=c^(floor(log_2 s)+2)` | Written finite hierarchy, exact checks, independent internal review |
| Finite matching crossover through `epsilon>=c^4` | `0<c<=1/4`, `Nc>=20` | Computer-assisted written proof, exact checks, independent internal review |
| Actual marker recursion, isolation and pivotal seed lower bound | Every integer-lattice configuration and cutoff `s>=1` | Lean deterministic development |
| Dilute-density limit and exact density supremum of the actual count IAT | Every fixed physical size and positive exchange rate | Lean, actual normalized improper integral |
| Exact full-East fast-swap count-IAT limit and `C/epsilon` error | Every physical size, fixed `0<c<1` | Lean, actual generator to normalized improper integral |
| Geometric lower and reservoir upper count-IAT bounds; rate monotonicity and convexity | Every physical size, `0<c<1`, positive rates | Lean, actual configuration model |

Research review continues in [PR #1](https://github.com/WillyNilsson/open-math-agents/pull/1).
The formal inventory contains **341 public theorem/lemma declarations in
33 modules**, including intermediate and generic results. The clean build,
exhaustive axiom audit and all sixteen reproducibility programs passed; the
[current verification receipt](verification/ALL_RATE_DENSITY_MARKER_ACTIONS_RECEIPT.md)
tracks its status and source evidence. Earlier receipts retain their
historical snapshots. Sixteen reproducibility programs cover the exact
calculations and separate numerical diagnostics.

[Current results and review record](ALL_RATE_AND_FORMAL_ENDPOINTS_REVIEW.md),
[precise formal coverage](lean/README.md),
[all-rate proof](weak_swap/GROWING_CUTOFF_CROSSOVER.md),
[finite hierarchy](weak_swap/FINITE_ALL_ALGEBRAIC_CROSSOVER.md),
[deterministic marker scope](lean/PROTECTED_MARKER_SCOPE.md), and
[formal density endpoints](lean/FULL_EAST_DENSITY_ENVELOPE_SCOPE.md).
The [literature comparison](LITERATURE_SCOPE_2026-12-12.md) credits the
established East gap-elimination, interval-growth and intrinsic-gap results.
Mathematical priority and external acceptance remain unestablished. These
are results for the stipulated kinetic model; they do not complete the
molecular glass-transition landmark PC-911.

## Model and observables

There are `N` binary variables, a permanently excited left boundary
`eta_0=1`, and equilibrium density `0<c<1`. With `q=1-c`, an excitation
is created at an unexcited site at rate `c eta_(i-1)` and an excited site
is removed at rate `q eta_(i-1)`. Each adjacent unequal pair exchanges at
rate `epsilon>=0`.
The additional exchanges leave the baseline flip clocks unchanged. The fixed
boundary is not exchanged.

The positive-rate Lean IAT results and the all-rate written estimates state
their rate ranges separately.
The reversible equilibrium law is product Bernoulli(c). Write `K` for the
total excitation count, `gamma_N` for the full spectral gap of minus the
generator, and

\[
\tau_N=\frac1{Nc(1-c)}\int_0^\infty
\operatorname{Cov}_{\pi}(K(t),K(0))\,dt
\]

for the normalized count correlation integral. The inverse gap is the longest
exponential L2 relaxation time. The count integral can be smaller, and the
proofs do not identify these two quantities.

## 1. Finite and bulk crossover bounds

For every `N>=1`, `0<c<=1/2`,

\[
\boxed{\epsilon\ge32/c\quad\Longrightarrow\quad
\gamma_N(c,\epsilon)\ge c/288.}
\]

Rescaling the positive generator also gives, for every positive swap rate,

\[
\boxed{\gamma_N(c,\epsilon)\ge
\min\{c/288,\epsilon c^2/9216\}.}
\]

The new finite cluster-start estimates give, for every `N>=1` under
**`0<c<=1/4`, `Nc>=4`, and `epsilon>=c^2`**,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\gamma_N(c,\epsilon)\le600\min(c,\epsilon c^2),}
\]

\[
\boxed{\frac1{600}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\tau_N(c,\epsilon)
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\]

These inequalities hold directly at every permitted finite size and
therefore along every joint sequence satisfying their conditions. All
constants are universal and conservative; the theorem determines powers
and the crossover, rather than exact prefactors. In the earlier region
`epsilon>=c`, the preceding empty-interval proof improves the constant
600 to 20 and allows `0<c<=1/2`.

| Swap regime, with the finite size and density conditions above | Full gap order | Count correlation time order |
|---|---|---|
| `c^2 <= epsilon <= 1/c` | `epsilon c^2` | `1/(epsilon c^2)` |
| `epsilon` of order `1/c` | `c` | `1/c` |
| `epsilon >= 1/c` | `c` | `1/c` |

For every `epsilon>=0`, the new witness also proves

\[
\tau_N\ge\frac1{312c^4+288\epsilon c^2},\qquad
\gamma_N\le312c^4+288\epsilon c^2
\]

under `0<c<=1/4` and `Nc>=4`. Its explicit ingredients are
`-Cov(K,F_N)>=N/(3c)`, East energy at most `32Nc+32/3`, and unit-exchange
energy at most `32N/c`. The proof retains the suppressed left-boundary
cluster start and treats both exchange endpoints directly. The large-rate
`1/c` scale follows from the actual count-energy bound and no longer
needs the averaging-limit comparison.

[Complete finite proof](weak_swap/FINITE_CLUSTER_START_CROSSOVER.md),
[exact finite verifier](weak_swap/verify_finite_cluster_start.py), and
[independent audit](reviews/ROOT_FINITE_SIZE_AUDIT.md).

For sequences with `c` tending to zero and `Nc>=4`, boundedness of `c tau_N`
is equivalent to `c epsilon` staying bounded away from zero. This last
criterion also follows from the original witness when `epsilon<c`; it does
not require a thermodynamic limit to exist.

**How the missing estimate was obtained.** Partition the chain into blocks
of approximately `1/c` sites. On a closed block conditioned to be nonempty,
a count-projection calculation controls the coupling to the fast exchange
modes for every count function. It yields an active-block gap of at least
`c/6`. Each block's empty probability is at most one half, so its two ground
vectors define an effective two-state site. A heterogeneous empty-set
comparison gives the coarse process a gap of at least `1/24`. Physical
terms are counted at most twice, giving `c/(6*24*2)=c/288`.

This argument uses local blocks and retains the slow exchange modes of a
long chain. It does not impose global equilibration of exchanges before
allowing the system size to grow.

[Complete block proof](joint_limit/JOINT_CROSSOVER_BLOCK_PROOF.md) and
[independent mathematical audit](joint_limit/INDEPENDENT_BLOCK_AUDIT.md).

### Earlier bulk estimate with a smaller upper constant

For every fixed `0<c<=1/4` and **every `epsilon>=c^2`**, the cluster-start
witness extends the thermodynamic estimates to

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\liminf_{N\to\infty}\gamma_N
\le\limsup_{N\to\infty}\gamma_N
\le128\min(c,\epsilon c^2),}
\]

\[
\boxed{\frac1{128}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\liminf_{N\to\infty}\tau_N
\le\limsup_{N\to\infty}\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\]

These inequalities do not require existence of a thermodynamic limit.
The volume limit in this earlier proof is taken at each fixed density
and rate. The new finite result above now supplies `Nc>=4` throughout
`c^2<=epsilon<c`; its universal constant is 600 instead of the bulk
constant 128. For `c^2<=epsilon<=1`, the lower gap and upper
correlation-time constants improve to `1/12` and `12`.

The new witness marks starts of occupied clusters,
`sigma_i=eta_i(1-eta_(i-1))`, and counts intervals without such a start.
An enabled East flip changes it only through a `101 <-> 111` bridge/split.
Its bulk East energy is of order c, while its unit-swap energy is of order
`1/c`. Their balance therefore moves the controllable threshold to `c^2`.
The complete calculation includes all four swap neighborhoods and a
boundary argument using uniform eighth moments at fixed density.

[Full cluster-start proof](weak_swap/CLUSTER_START_WEAK_SWAP.md),
[exact verifier](weak_swap/verify_cluster_start_witness.py), and
[independent audit](reviews/ROOT_WEAK_SWAP_AUDIT.md).

### Earlier bulk second-marker estimate with a smaller constant

A second protected marker keeps an ordinary cluster start only when its
preceding cluster start is more than two sites away:

\[
a_1(i)=\eta_i(1-\eta_{i-1}),\qquad
a_2(i)=a_1(i)[1-a_1(i-2)].
\]

Its renewal calculation and conditional gap estimates give, for every
fixed `0<c<=1/4` and `epsilon>=0`,

\[
\liminf_N\tau_N\ge\frac1{1640c^5+440000\epsilon c^2},\qquad
\limsup_N\gamma_N\le1640c^5+440000\epsilon c^2.
\]

Combining this with the all-size block comparison and actual count trial
gives, for every fixed `0<c<=1/4` and **`epsilon>=c^3`**,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\liminf_N\gamma_N\le\limsup_N\gamma_N
\le500000\min(c,\epsilon c^2),}
\]

\[
\boxed{\frac1{500000}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\liminf_N\tau_N\le\limsup_N\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\]

No existence of a thermodynamic limit is assumed. This earlier bulk
calculation has constant 500000. The finite theorem below now supplies
`Nc>=8` throughout `epsilon>=c^3`, with constant 1000000. The preceding
finite `Nc>=4` theorem and its smaller constant 600 continue to apply
for `epsilon>=c^2`.

The second witness has East energy density at most `410c^2`, unit-exchange
energy density at most `110000/c`, and count covariance density with
magnitude at least `1/(2c)`. The proof controls long gaps conditionally on
the actual birth and exchange edits and justifies the fixed-density
boundary passage. The exact local screen was a route to this proof;
its rare-pattern counts alone do not prove the energy estimates.

[Complete bulk proof](weak_swap/CUTOFF_TWO_BULK_CROSSOVER.md),
[exact checker](weak_swap/verify_cutoff_two_bulk.py),
[independent semantic review](reviews/INDEPENDENT_CUTOFF_TWO_REVIEW.md), and
[exploratory record](weak_swap/SHORT_GAP_PRUNING_EXPLORATION.md).

### Finite extension to `epsilon>=c^3`

Keep the same second marker, but count mark-free intervals only inside
physical sites `5,...,N`. Its input bits lie in `2,...,N`, so the witness
is independent of the reservoir bit at site 1. The dynamics and all
exchange bonds remain unchanged. The proof bounds crossing exchanges at
the counting endpoint explicitly and retains both ends of the physical
chain.

For `0<c<=1/4`, `Nc>=8`, and every `epsilon>=0`,

\[
\boxed{\tau_N\ge\frac1{3690c^5+990000\epsilon c^2},\qquad
\gamma_N\le3690c^5+990000\epsilon c^2.}
\]

Consequently, throughout **`epsilon>=c^3`**,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\gamma_N\le10^6\min(c,\epsilon c^2),}
\]

\[
\boxed{\frac1{10^6}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\tau_N\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\]

The estimates hold for each permitted finite size and along joint
parameter sequences satisfying these conditions. The proof establishes
`-Cov(K,F)>=N/(3c)`, actual East energy at most `410Nc^2`, and unit-exchange
energy at most `110000N/c`. A coefficientwise positive generating-function
derivative supplies the covariance estimate at every length; finite
enumeration alone is not used to extrapolate it.

[Complete finite second-marker proof](weak_swap/FINITE_CUTOFF_TWO_CROSSOVER.md),
[exact checker](weak_swap/verify_finite_cutoff_two.py), and
[independent review](reviews/INDEPENDENT_FINITE_CUTOFF_TWO_REVIEW.md).

### Earlier bulk fourth-marker result with a smaller constant

Continue the protected-marker rule to level four:
`a_0(i)=eta_i` and `a_s(i)=a_(s-1)(i)[1-a_(s-1)(i-s)]`.
For every fixed `0<c<=1/4` and `epsilon>=0`,

\[
\liminf_N\tau_N\ge
\frac1{729000000c^6+1170000000\epsilon c^2},
\]

\[
\limsup_N\gamma_N\le729000000c^6+1170000000\epsilon c^2.
\]

Set `C=2000000000`. For **`epsilon>=c^4`**, this gives

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\liminf_N\gamma_N\le\limsup_N\gamma_N
\le C\min(c,\epsilon c^2),}
\]

\[
\boxed{\frac1C\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\liminf_N\tau_N\le\limsup_N\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\]

No existence of the limits is assumed. The finite theorem below now covers
`c^4<=epsilon<c^3` under `Nc>=20`. The earlier bulk constant remains
smaller. These large constants establish matching powers;
they should not be used as accurate physical relaxation estimates.

The local birth event is certified over all 524288 input windows. Its
exact probability is `c^4(1-c) beta(c)` with `0<=beta(c)<=7` on
`0<=c<=1/4`. Outside anchors are independent of this entire input window,
which preserves the rare-event factor when bounding long gap lengths.
This gives East energy density at most `81000000c^3`, unit-exchange energy
density at most `130000000/c`, and covariance density magnitude at least `1/(3c)`.
A proposed shortcut using only seven minimal pivotal patterns fails; the
proof uses the complete enumerated probability polynomial.

[Complete fourth-marker proof](weak_swap/CUTOFF_FOUR_BULK_CROSSOVER.md),
[exact checker](weak_swap/verify_cutoff_four_bulk.py), and
[independent review](reviews/INDEPENDENT_CUTOFF_FOUR_REVIEW.md).

### Finite extension to `epsilon>=c^4`

The fourth-level witness counts mark-free intervals inside sites `12,...,N`.
Its dependency radius is ten, so it is independent of the reservoir bit at
site 1. The proof still includes every physical exchange, including bonds
crossing the counting endpoint. A positive-coefficient generating-function
argument yields the covariance estimate at every permitted finite length.

For **`0<c<=1/4`, `Nc>=20`**, and every `epsilon>=0`,

\[
\boxed{\tau_N\ge\frac1{1296000000c^6+2080000000\epsilon c^2},\qquad
\gamma_N\le1296000000c^6+2080000000\epsilon c^2.}
\]

Thus for **`epsilon>=c^4`**, with `C=4000000000`,

\[
\frac1{9216}\min(c,\epsilon c^2)\le\gamma_N\le C\min(c,\epsilon c^2),
\]

\[
\frac1C\max\{c^{-1},(\epsilon c^2)^{-1}\}\le\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.
\]

These inequalities hold along every joint sequence satisfying their finite
conditions. The constants determine scaling powers and are conservative.
The sharper constants in the earlier finite regimes remain useful.

[Finite fourth-marker proof](weak_swap/FINITE_CUTOFF_FOUR_CROSSOVER.md),
[exact verifier](weak_swap/verify_finite_cutoff_four.py), and
[independent review](reviews/INDEPENDENT_FINITE_CUTOFF_FOUR_REVIEW.md).

### Earlier bulk hierarchy for every fixed algebraic exchange scale

For each fixed `alpha>0`, there is an explicit finite `C_alpha>=1` such that,
for every fixed `0<c<=1/4` and `epsilon>=c^alpha`,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\liminf_N\gamma_N\le\limsup_N\gamma_N
\le C_\alpha\min(c,\epsilon c^2),}
\]

\[
\boxed{\frac1{C_\alpha}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\liminf_N\tau_N\le\limsup_N\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\]

At cutoff `s`, a pivotal enabled birth requires at least
`m_s=floor(log_2(s))+2` pre-existing excitations, and this minimum is attained.
A zero-buffer isolation
lemma proves that a surviving discrepancy must recruit another excitation
before its supporting interval can grow; each recruitment at most doubles
the interval span. The renewal and conditional-energy estimates then give
East witness energy density of order `c^(m_s-1)` and unit-exchange energy
density of order `1/c`. The covariance density has order `1/c`, producing
an IAT lower denominator of order `c^(m_s+2)+epsilon*c^2`.

For a fixed alpha choose `k=max(2,ceil(alpha))` and `s=2^(k-2)`.
This earlier bulk theorem takes volume to infinity at each fixed density
and rate, without assuming existence of either limit. The finite hierarchy
below now supplies an explicit threshold at every cutoff. The subsequent
growing-cutoff result also covers rates below every fixed algebraic power.

[General proof and explicit constants](weak_swap/ALL_ALGEBRAIC_BULK_CROSSOVER.md),
[exact cross-check](weak_swap/verify_all_algebraic_bulk.py), and
[independent review](reviews/INDEPENDENT_ALL_ALGEBRAIC_REVIEW.md).

### Finite hierarchy at every fixed algebraic scale

For a positive integer cutoff `s`, put

\[
R_s=\frac{s(s+1)}2,\qquad m_s=\lfloor\log_2s\rfloor+2,
\qquad M_s=27(s+1)^3+R_s.
\]

There is an explicit finite `C_s>=2` such that, for **`0<c<=1/4`,
`Nc>=M_s`, and `epsilon>=c^(m_s)`**,

\[
\frac1{9216}\min(c,\epsilon c^2)\le\gamma_N
\le C_s\min(c,\epsilon c^2),
\]

\[
\frac1{C_s}\max\{c^{-1},(\epsilon c^2)^{-1}\}\le\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.
\]

For every fixed `alpha>0`, choosing `s=2^(max(2,ceil(alpha))-2)` covers
`epsilon>=c^alpha`. Both constants and the finite threshold depend only
on this cutoff. The inequalities hold along every joint sequence satisfying
their finite conditions.

The witness counts mark-free intervals inside `R_s+2,...,N`. Its actual
reservoir increment is zero, and every physical exchange is retained.
Differentiating a no-marker probability coordinate by coordinate allows
at most one disjoint `0^s1` block to be discarded. This yields

\[
\sum_{r\ge1}r|v_r'(c)|\le\frac{536(s+1)^3}{81c^3},
\qquad sc\le1/4.
\]

A signed finite-tail estimate then gives
`-Cov(K,F_N)>=N/(4c)` under `sc<=1/4` and `Nc>=M_s`. It does not require the separate
derivatives to have one sign. Conditional outside anchors bound the actual
energies, including every exchange crossing the counting endpoint. The
count trial extends the matching result from `c<=1/(4s)` to `c<=1/4`.
The earlier finite cutoffs retain their smaller thresholds and constants.

[Finite hierarchy proof and constants](weak_swap/FINITE_ALL_ALGEBRAIC_CROSSOVER.md),
[exact checker](weak_swap/verify_finite_all_algebraic.py), and
[independent review](reviews/INDEPENDENT_FINITE_HIERARCHY_REVIEW.md).

### Uniform logarithmic profile at every exchange rate

The cutoff can now grow with density while all losses remain controlled.
Write `ell=log(1/c)`, `a_E=1/(2 log 2)` and `E(c)=exp(-a_E ell^2)`.
For **`0<c<=1/4`, `Nc^4>=4`, and every `epsilon>=0`**,

\[
\tau_N\ge\frac{c^8}{E(c)+\epsilon},\qquad
\gamma_N\le c^{-8}[E(c)+\epsilon].
\]

Let `lambda_E(c)` be the infinite-volume gap of the process without
exchange. The established intrinsic East theorem gives
`log(lambda_E(c)^(-1))/ell^2 -> a_E` and a lower bound `lambda_E(c)` for
the gap on every finite interval. These statements are recalled in
[CFM, Proposition 1.4(i)](https://arxiv.org/abs/1212.2399v2), with the
facilitating state complemented and the same unit update clocks. Together
with the block comparison, they give the actual finite sandwich

\[
\max\left\{\frac{N}{1+(N-1)c},\frac{c^8}{E(c)+\epsilon}\right\}
\le\tau_N\le\gamma_N^{-1}\le
\left[\max\left\{\lambda_E(c),
\min\left(\frac c{288},\frac{\epsilon c^2}{9216}\right)\right\}\right]^{-1}.
\]

Define

\[
h_c(\epsilon)=\min\{a_E\ell^2,\log_+(1/\epsilon)\},\qquad
r_E(c)=|\log\lambda_E(c)^{-1}-a_E\ell^2|=o(\ell^2),
\]

where `log_+(1/0)=+infinity`. Uniformly over all permitted finite sizes
and all rates,

\[
\boxed{h_c(\epsilon)-8\ell-\log2\le\log\tau_N
\le\log\gamma_N^{-1}
\le h_c(\epsilon)+r_E(c)+2\ell+\log9216.}
\]

The normalized error therefore tends to zero uniformly, even when the
normalized log-rate has no limit. If a family has
`beta=lim log(1/epsilon(c))/ell^2` in the extended reals, with
`log(1/0)=+infinity`, and
`N(c)c^4>=4` eventually, both normalized log-observables converge to

\[
\min\{(2\log2)^{-1},\max(\beta,0)\}.
\]

For `E(c)<=epsilon<=1`, the sharper direct bounds place both logarithms
between `log(1/epsilon)-8ell-log2` and
`log(1/epsilon)+2ell+log9216`. They give relative logarithmic error tending
to zero whenever `log(1/epsilon)/ell -> infinity` in that range.

The proof counts ordered interval-growth certificates, obtaining pivotal
probability at most `2^(m(m-1)/2)c^m`. It retains `q^s>=1-sc>=3/4` when
`sc<=1/4` and bounds the finite energy per physical site by
`832s^8 W_m(c)/c` and `4000s^10/c`. Taking
`m=floor(log_2(1/c))` and `s=2^(m-2)` gives
`W_m(c)<=2 sqrt(c) E(c)`. The condition `Nc^4>=4` implies the finite
covariance threshold, so this is a joint finite estimate. Bulk liminf and
limsup statements follow at fixed density and rate without assuming the
limits exist.

The result determines the leading logarithmic crossover over all rates.
Multiplicative-sharp bounds, subleading crossover shifts and optimal size
thresholds remain open. The stochastic estimates and the intrinsic-gap
input retain their written and literature-based scope.

[Growing-cutoff proof](weak_swap/GROWING_CUTOFF_CROSSOVER.md),
[exact checker](weak_swap/verify_growing_cutoff.py), and
[independent review](reviews/INDEPENDENT_GROWING_CUTOFF_REVIEW.md).

## 2. Optimal rapid-swap error uniformly in both density and size

The exact infinite-swap count expression is

\[
\tau_N(c,\infty)=\frac{1-(1-c)^N}{c}.
\]

Let `Delta_N=tau_N(c,epsilon)-tau_N(c,infinity)`, which is nonnegative.
For `0<c<=1/2` and `epsilon>=64/c`,

\[
\boxed{\frac1{8c\sqrt{c\epsilon}}
\le\sup_{N\ge1}\Delta_N(c,\epsilon)
\le\frac{1024}{c\sqrt{c\epsilon}}.}
\]

The error relative to the bulk time scale `1/c` therefore has order
`1/sqrt(c epsilon)`, with constants uniform in density and system size.
In particular, for arbitrary sequences `0<c_j<=1/2`, `epsilon_j>0`,

\[
\boxed{c_j\sup_N\Delta_N(c_j,\epsilon_j)\longrightarrow0
\quad\Longleftrightarrow\quad c_j\epsilon_j\longrightarrow\infty.}
\]

This separates two questions. Rates of order `1/c` already give the desired
relaxation order. Uniformly vanishing error in the rapid-swap approximation
requires a rate growing faster than `1/c`. If additionally `N_j c_j` tends
to infinity, the normalized count time `c_j tau_(N_j)` tends to one.

The upper proof combines the new block gap with the earlier harmonic
corrector. The lower proof computes the exact East Dirichlet energy of
harmonic quadratic trial functions, then solves a half-line variational
problem. It proves the more explicit bound, for every `0<c<1`, `epsilon>0`,

\[
\liminf_{N\to\infty}\Delta_N(c,\epsilon)
\ge\frac{1-c}{c[1-c+\sqrt{c^2+4c\epsilon}]}.
\]

The trial argument does not assume that the East generator preserves the
harmonic quadratic subspace.

[Complete joint-error proof](joint_limit/SHARP_JOINT_FAST_SWAP_ERROR.md) and
[independent mathematical audit](joint_limit/INDEPENDENT_SHARP_ERROR_AUDIT.md).

## 3. An exact envelope over all densities

For each fixed `N>=1` and `epsilon>0`,

\[
\boxed{\sup_{0<c<1}\tau_N(c,\epsilon)
=N+\frac{(N-1)(2N-1)}{6\epsilon}.}
\]

Deleting the interior East flips leaves adjacent swaps and a single
heat-bath reservoir. Its linear Poisson solution has coefficients

\[
t_i=N+\frac{(i-1)(2N-i)}{2\epsilon}.
\]

Their mean is the displayed envelope, at every density. Dirichlet comparison
bounds the full model by this reservoir process. The actual dilute limit
and exact density supremum are now formalized in Lean. Writing

\[
R_N(\epsilon)=N+\frac{(N-1)(2N-1)}{6\epsilon},\qquad
D_N(\epsilon)=\frac1N\sum_{i=2}^N t_i^2\ge0,
\]

the actual reservoir Poisson potential supplies the full-model trial bound

\[
\boxed{R_N(\epsilon)-cD_N(\epsilon)
\le\tau_N(c,\epsilon)\le R_N(\epsilon),\quad0<c<1,\ \epsilon>0.}
\]

For each fixed size and positive rate, this proves
`lim_(c->0+) tau_N(c,epsilon)=R_N(epsilon)` and proves that `R_N` is the
least upper bound over all physical densities. No density monotonicity is
assumed. The supremum is approached as density tends to zero; an interior
maximizing density is not asserted.

[Formal density-endpoint scope](lean/FULL_EAST_DENSITY_ENVELOPE_SCOPE.md) and
[actual-model source](lean/FiniteSwap/FullEastDensityEnvelope.lean).

The earlier explicit first-order corrector coefficient also becomes an
all-rate estimate:

\[
0\le\Delta_N(c,\epsilon)\le a_N(c)/\epsilon.
\]

Its proof uses that the residual is orthogonal to the exchange kernel;
it does not take an unrestricted inverse of a singular operator. The
[joint-error note](joint_limit/SHARP_JOINT_FAST_SWAP_ERROR.md) retains the
written derivations of the density envelope and explicit corrector estimate.

## 4. What Lean now verifies

The toolchain is Lean 4.35.0, with mathlib revision
`56a005855ea17e0b0958f73ec801ae140b0a1679` and all transitive revisions pinned.
There are 341 public theorem/lemma declarations across 33 modules. The
integrated clean build and exhaustive axiom audit passed at tested source
`bad94ee1db64953f85466b5e2ed9db117d634781`. The current receipt records the
downloaded evidence and exact-source verification.

For the explicit count rates

\[
b_k=c(N-k)(k+1)/N,\qquad d_k=(1-c)k^2/N,
\]

Lean proves the binomial equilibrium law, detailed balance, actual finite
Poisson equation, variance, symmetric positive generator conjugation,
semigroup initial condition and generator ODE. It proves integrability and
then the actual normalized improper correlation integral

\[
\tau_N^{\mathrm{count}}=\frac{1-(1-c)^N}{c}
\]

for every `N>=1` and `0<c<1`. The final theorem supplies no assumed target
correlation, stationarity or Poisson identity. The actual full-model scalar
IAT fast-swap limit is also formalized; full process averaging remains a
separate written argument.

For the full binary-configuration reservoir process, Lean likewise starts
from the actual single heat-bath reservoir and adjacent swap transitions,
and derives its product equilibrium, exact Dirichlet form, semigroup and
Poisson formula. For every physical size `n>=1`, `0<c<1`, `epsilon>0`,

\[
\tau_n^{\mathrm{res}}=n+\frac{(n-1)(2n-1)}{6\epsilon}.
\]

For the actual full model, the original-coordinate flow is constructed
from its actual transition rules and its correlation is proved integrable.
The harmonic trial `h(K)=n H_K` has equal covariance and energy
`n(1-c)[1-(1-c)^n]` under the actual product law. Its evaluated variational
bound strengthens the earlier count-energy lower bound to

\[
\boxed{\frac{1-(1-c)^n}{c}\le\tau_n(c,\epsilon)
\le n+\frac{(n-1)(2n-1)}{6\epsilon}.}
\]

The combined declaration is `configuration_east_iat_geometric_bounds`.
Its hypotheses contain only the physical size, density and positive
exchange rate. No target integral, Poisson identity or averaging limit
is assumed. The source also proves that the geometric bound dominates
the preceding `n/[1+(n-1)c]` bound.

The new rate theorems establish, for positive `e1<=e2`,
`tau_n(c,e2)<=tau_n(c,e1)`, and for `0<=a<=1`,

\[
\tau_n(c,ae_1+(1-a)e_2)
\le a\tau_n(c,e_1)+(1-a)\tau_n(c,e_2).
\]

These are inequalities for the genuine full-model normalized integral.
The source derives the affine energy from actual exchange clocks and
supplies the required Poisson solutions. No strictness is claimed: for
one physical site the rate has no effect.

The fast-limit module also proves the full-model limit
`lim_(epsilon->infinity) tau_n(c,epsilon)=[1-(1-c)^n]/c`, and, for each fixed
size and density, existence of one finite nonnegative C bounding the excess
by C/epsilon at every positive rate. The actual exchange kernel and residual
corrector existence are derived within the proof. The rate theorem supplies
nonincreasing convergence from above. This scalar integral limit and
fixed-parameter error estimate are distinct from full process averaging and
uniform-in-size error estimates.

`FullEastDensityEnvelope` adds eleven declarations proving the actual
reservoir-trial energy, the explicit linear-density squeeze, the dilute
limit and the exact density supremum. Its final statements refer to the
original full-model IAT, with the size and positive exchange rate fixed.
They supply the endpoint needed for the supremum argument within Lean.

`ProtectedMarker` and `ProtectedMarkerSeeds` add fifteen and eight
declarations respectively. They begin with the actual Boolean deletion
recursion on the integer lattice and prove causal radius, separation,
the zero-buffer isolation lemma, distinct-seed interval growth and
truncation to the complete causal window. The final theorem gives
`Nat.log2 s+2` as a lower bound for the number of actual original occupied
sites in that window whenever an enabled birth is pivotal. It does not
assume an abstract growth estimate in place of the marker dynamics. The
sharpness examples, Bernoulli probability estimates, renewal law and
stochastic crossover remain written parts of the argument.

The formal configuration files use `N+1` for the physical number of sites.
All formal IAT results use equilibrium generator-semigroup correlations;
a separate probability measure on sample paths is not constructed.

The generic spectral bridge derives its flow from the actual operator's
spectral theorem and proves the real time integral. Zero modes are handled
through the proved equation `Hu=f`. A separate theorem proves uniqueness
for every globally differentiable solution of the symmetric finite-dimensional
equation `y'=-Hy`.
Generic finite reversible-rate Dirichlet, variational, comparison and
residual identities are also formalized. The previous local comparison,
weighted-row and killed-walk algebra are retained.

| Formal layer | Declarations | Scope |
|---|---:|---|
| Earlier local, matrix-row and count/killed-walk modules | 33 | Concrete algebra and comparison components |
| Explicit binomial equilibrium and finite count flow | 46 | Actual count generator to normalized time integral |
| Full binary configuration reservoir model | 58 | Actual configuration generator to normalized time integral |
| Weighted coordinate conjugations | 16 | Preservation of pairings, symmetry, positivity and Poisson equations |
| Generic reversible operators | 15 | Dirichlet identity, variational formula, rate comparison, residual identity |
| Spectral time-integral bridge and uniqueness | 15 | Constructed flow, integrability, actual integral and ODE uniqueness |
| Full-East model, count energy and actual IAT bounds | 47 | Actual facilitated transitions to the two-sided normalized integral bound |
| Nonnegative operator comparison | 14 | Derived range inclusion, Poisson existence and actual integral comparison |
| Actual count pushforward and harmonic trial | 20 | Geometric lower bound from actual full-model energy |
| Operator convexity and actual rate comparison | 9 | Nonincreasing and convex count IAT at positive rates |
| Actual exchange kernel, harmonic residual and fast-swap limit | 34 | Actual full-model IAT convergence and fixed-parameter C/epsilon bound |
| Actual protected-marker recursion and isolation | 15 | Integer-lattice recursion, causal radius, separation and global isolation |
| Actual pivotal seed lower bound | 8 | Distinct-seed growth, causal truncation and the logarithmic occupied-window bound |
| Actual dilute limit and density supremum | 11 | Explicit linear-density error, endpoint limit and least-upper-bound theorem |

The stochastic crossover, renewal and conditional-energy estimates,
finite witness covariance, empty-set basis identification, thermodynamic
passages and uniform corrector estimates remain written proofs. The
deterministic marker barrier and the density-endpoint argument are now
formalized, alongside the exact reservoir formula and its actual-model
upper comparison.

The audit enumerates all public theorem and lemma declarations and rejects
unfinished proofs or nonstandard axioms. The permitted standard axioms are
`propext`, `Classical.choice` and `Quot.sound`.

[Lean sources and reproduction instructions](lean/README.md),
[count-flow scope](lean/FINITE_COUNT_FLOW_SCOPE.md), and
[reservoir-flow scope](lean/CONFIGURATION_SEMIGROUP_SCOPE.md), and
[full-East IAT scope](lean/FULL_EAST_IAT_SCOPE.md),
[marker scope](lean/PROTECTED_MARKER_SCOPE.md), and
[density-endpoint scope](lean/FULL_EAST_DENSITY_ENVELOPE_SCOPE.md).

## 5. Reproduce the computational checks

Use Python 3.12.16 and the pinned dependency file:

```bash
python -m pip install -r requirements.txt
python run_all.py
```

The runner executes sixteen check programs and retains stdout, stderr, return
codes, source and result hashes, elapsed times and dependency versions under
`verification/`. The retained earlier programs cover the fast-limit Poisson
formula, graph comparison, empty-interval witness, uniform corrector, and
full-generator floating diagnostics. The joint and cluster-start checkers use only SymPy
and the standard library.

Its exact checks cover 10 closed-block cross-matrix comparisons, 12 harmonic
quadratic-energy examples, 36 reservoir cases including 30 full-model inverse
comparisons, three heterogeneous comparator systems, and symbolic count-row
and half-line identities. The closed-block comparison certifies the entire
count-function quadratic form in each tested case through positive leading
minors after removing its constant mode. The energy examples are finite
examples, not an exhaustive proof for arbitrary pair coefficients.

[Joint verifier](joint_limit/verify_joint_crossover.py),
[exact results](joint_limit/joint_crossover_results.json), and
[separate checker review](joint_limit/EXACT_CHECKER_REVIEW.md).

The cluster-start checker additionally covers 32 exact finite expectation,
covariance, variance and energy cases through eight sites, 4,096 birth
increment comparisons, 3,076 exchange increment comparisons, and 24 exact
full-model Poisson comparisons. The transition-comparison totals include
repetitions at four rational densities. It checks symbolic geometric moments
and the universal constant independently of finite-size extrapolation.

The added finite checker uses 48 exact cases at sizes 1 through 10, 12 and
16, at four rational densities. It checks 296,960 enabled-birth and 261,121
oriented-exchange increments before density evaluation, including 17,908
all-one-prefix births. It also checks 20 finite-covariance cases through
N=256, three direct witness quotients at N=16 and c=1/4, and symbolic
nonnegative-coefficient certificates for the finite constants. The witness
quotients are separate from the earlier full-generator Poisson solves.

The second-marker checker verifies 8,704 enabled births, including 2,176
removals, 1,088 insertions and 544 simultaneous double edits; these edit
counts overlap. It checks 4,408 exchanges without an initial retained mark
and 2,920 with one, the symbolic renewal moments and uniform inequalities,
and an independent eight-state word automaton for the exact interval mean.
The exploratory program checks 44,633 local configurations across cutoffs
one through seven and records the first excitation counts that can change
a marker. The current fourth-marker result uses the separate exhaustive
certificate described below.

The finite second-marker checker verifies 364544 enabled births, including
45055 reservoir births with zero increment, and 319489 oriented exchanges.
It covers 56 exact finite rational cases, 12 longer covariance cases through
N=768, an independent eight-state automaton, and an exact transition-energy
dynamic program at N=32 and c=1/4. The three resulting variational quotients
are witness bounds, not additional full-model Poisson solves.

The fourth-marker checker verifies all 524288 nineteen-free-bit birth
windows and 5767168 independent positionwise truth-table comparisons.
It reproduces the pivotal polynomial, rational Bernstein bounds, renewal
moments, an independent fourteen-state word automaton, and exact energy
constant inequalities. It checks 81760 exchanges without an initial retained
mark and 16545 with one through N=14. The finite local truth table is part
of this computer-assisted written theorem; the remaining analytic bounds
are stated and reviewed separately.

The finite fourth-marker checker verifies 360446 configurations, 1638400
births and 1458177 oriented exchanges, exact symbolic covariance
certificates, and every transition contribution at N=80,c=1/4 through a
paired-word automaton. Its no-marker generating function is proved for
all lengths by an exact vector annihilator and initial values. The general
hierarchy checker verifies 12288 isolation pairs, 62761 exhaustive
below-threshold seed windows, 21 sharpness cases through cutoff 2047,
8190 renewal future words, and exact rational constants through cutoff 16.
The arbitrary-cutoff result rests on the written universal argument.

The finite hierarchy checker covers 742400 configurations, 3261696 enabled
births and 2890496 oriented exchanges, including every crossing-buffer case
in its enumerated systems. It verifies 138348 no-marker words and 1023408
coordinate pairs, including the untouched-success-word exclusion used in
the derivative proof. Its 44 finite rational cases, 48 influence cases,
sixteen cutoff constant checks and three exact covariance cases at the
actual theorem thresholds reach N=5856.

The growing-cutoff checker covers all 2082 birth input windows at cutoffs
one through three, counts every geometric certificate choice through
sixteen selected seeds, and checks sixty rational moment cases and
sixty-three dyadic density choices. The dyadic logarithmic identity,
finite threshold conversion and universal rounding constants are checked
exactly. No numerical fit is used to infer the asymptotic exponent.

Exact finite checks support the arbitrary-size written proofs. Floating
spectrum and Poisson residual checks are separate diagnostics. Earlier
full-generator diagnostics include 30 cases up to 18 sites, or 262144 states.

## Dependencies, prior work and remaining questions

The preceding [uniform gap note](glass_uniform/UNIFORM_GAP_COMPARISON.md)
proves a weaker gap at every positive rate on more general connected graphs,
including a product-equilibrium infinite-volume extension. The sharper
crossover here is proved for the chain. The preceding
[corrector note](glass_corrector/UNIFORM_FAST_SWAP_CORRECTOR.md),
[witness note](glass_numerics/FINITE_RATE_WITNESS_AND_NUMERICS.md), and
[fast-limit note](glass_fast_limit/FAST_SWAP_EAST.md) are retained as explicit
dependencies.

The comparator, empty-set duality, reservoir exchange paths, block
comparison, and reversible Poisson methods have established antecedents.
Relevant primary sources include
[Cancrini, Martinelli, Roberto and Toninelli](https://doi.org/10.1007/s00220-010-1038-3),
[Hartarsky, Martinelli and Toninelli](https://arxiv.org/abs/2006.01426),
[Filmus and Mossel](https://arxiv.org/abs/1507.02713), and
[Kipnis and Varadhan](https://www.numdam.org/article/AST_1985__132__65_0.pdf).
[Gutiérrez, Garrahan and Jack](https://arxiv.org/abs/1901.07797) study swaps
of softness variables; this package exchanges excitations. A targeted
comparison does not establish mathematical priority.

The protected-marker rule has an established antecedent in Chleboun,
Faggionato and Martinelli's [gap-elimination construction](https://arxiv.org/abs/1212.2399v2),
Section 5.2.2, equations (5.12)-(5.13) and Remark 5.6. Their Lemma 5.11
and equation (5.19) supply the interval-growth antecedent. The intrinsic
East gap asymptotic and finite-interval comparison are established inputs
recalled in their Proposition 1.4(i), rather than new results of this
project. The
[targeted literature note](LITERATURE_SCOPE_2026-12-12.md) distinguishes
that known construction from the calculations documented in this project.

The finite hierarchy now supplies an explicit threshold at every cutoff,
and the controlled growing cutoff covers all rates at leading logarithmic
order under Nc^4>=4. Remaining questions are multiplicative-sharp crossover
bounds, subleading shifts, optimal finite thresholds and constants, and
formalization of the stochastic block, renewal, covariance and energy
arguments. The deterministic barrier and actual density supremum are no
longer open formal obligations. Full process averaging and uniform joint
error estimates retain their written scope. The relation to molecular
liquids requires additional physical assumptions and evidence.

[Current completion and review record](ALL_RATE_AND_FORMAL_ENDPOINTS_REVIEW.md).
The [all-algebraic and fast-limit record](ALL_ALGEBRAIC_AND_FAST_LIMIT_REVIEW.md)
documents the preceding stage.
The [geometric and protected-hierarchy record](GEOMETRIC_AND_PROTECTED_HIERARCHY_REVIEW.md)
documents the preceding stage.
The [full-East and finite-size record](FULL_EAST_AND_FINITE_SIZE_REVIEW.md)
documents the preceding stage.
The [weak-swap and two-model formalization record](WEAK_SWAP_AND_FORMALIZATION_REVIEW.md)
documents the preceding stage.
The [joint-crossover record](JOINT_EXPLORATION_AND_REVIEW.md) documents the preceding stage.
The [earlier exploration record](EXPLORATION_AND_REVIEW.md) documents the
previous stage and is retained as historical provenance.
