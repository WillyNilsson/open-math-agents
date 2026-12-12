# Finite all-rate crossover and formal endpoint completion

12 December 2026. Mathematical derivation, implementation, formalization,
verification, and writing: ChatGPT. Research direction: Willy Nilsson.

This continuation completes three specific objectives: a finite theorem
for every fixed algebraic exchange scale, a uniform leading-logarithmic
profile covering every exchange rate, and Lean proofs of the deterministic
marker barrier and actual finite-model density endpoints. The all-rate
analytic theorem is a written proof with exact computational support.
The new formal modules have passed local compilation; the integrated
build and CI status are recorded separately below.

## The physical process and the finite hierarchy

The process has N physical bits, fixed excitation eta_0=1, facilitated
birth and death rates c eta_(i-1) and (1-c) eta_(i-1), and adjacent
excitation exchanges at rate epsilon. Exchanges exclude the fixed
boundary and leave the original flip clocks unchanged. Write gamma_N
for its spectral gap and tau_N for its equilibrium count covariance
integrated over nonnegative time and divided by Nc(1-c).

For each positive integer cutoff s, define

\[
R_s=\frac{s(s+1)}2,\qquad
m_s=\lfloor\log_2s\rfloor+2,\qquad
M_s=27(s+1)^3+R_s.
\]

The [finite hierarchy proof](weak_swap/FINITE_ALL_ALGEBRAIC_CROSSOVER.md)
specifies explicit positive rational A_s,B_s,C_s. For
0<c<=1/(4s), Nc>=M_s and epsilon>=0, it proves

\[
\tau_N\ge\frac1{16(A_sc^{m_s+2}+B_s\epsilon c^2)},\qquad
\gamma_N\le16(A_sc^{m_s+2}+B_s\epsilon c^2).
\]

A count-trial argument extends the matching regime to every 0<c<=1/4:
when epsilon>=c^(m_s) and Nc>=M_s,

\[
\frac{\min(c,\epsilon c^2)}{9216}
\le\gamma_N\le C_s\min(c,\epsilon c^2),
\]

\[
\frac{\max\{c^{-1},(\epsilon c^2)^{-1}\}}{C_s}
\le\tau_N\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.
\]

Choosing s=2^(max(2,ceil(alpha))-2) covers every fixed scale
epsilon>=c^alpha. These are actual finite inequalities, valid along
joint size-density sequences satisfying the explicit threshold. Earlier
finite theorems retain their sharper constants in their original ranges.

The [independent finite-hierarchy review](reviews/INDEPENDENT_FINITE_HIERARCHY_REVIEW.md)
checks the complete argument and reproduces its exact results.

## A uniform profile for every exchange rate

The [growing-cutoff theorem](weak_swap/GROWING_CUTOFF_CROSSOVER.md)
controls its constants while s grows with decreasing c. Put

\[
\ell=\log(1/c),\quad a_E=\frac1{2\log2},\quad
E(c)=e^{-a_E\ell^2}.
\]

For every 0<c<=1/4, epsilon>=0 and finite N with Nc^4>=4,

\[
\boxed{\tau_N\ge\frac{c^8}{E(c)+\epsilon},\qquad
\gamma_N\le c^{-8}[E(c)+\epsilon].}
\]

Let lambda_E(c) be the intrinsic infinite-volume East gap and set
r_E(c)=|log(lambda_E(c)^(-1))-a_E ell^2|=o(ell^2). Define

\[
h_c(\epsilon)=\min\{a_E\ell^2,\log_+(1/\epsilon)\},
\]

where log_+(1/epsilon)=max(log(1/epsilon),0), and its value is
positive infinity at epsilon=0. The completed uniform statement is

\[
\boxed{h_c(\epsilon)-8\ell-\log2
\le\log\tau_N\le\log\gamma_N^{-1}
\le h_c(\epsilon)+r_E(c)+2\ell+\log9216.}
\]

Its normalized error tends to zero uniformly over all permitted sizes
and rates. No convergence assumption on the rate function is needed.
If log(1/epsilon(c))/ell^2 has an extended-real limit beta, both
normalized relaxation logarithms converge to

\[
\min\{a_E,\max(\beta,0)\}.
\]

This includes zero exchange, beta=positive infinity, negative beta, and
rates below every fixed algebraic power. For E(c)<=epsilon<=1, the
stronger bounds have center log(1/epsilon) and errors between
-8ell-log2 and 2ell+log9216. Thus both relaxation logarithms are
asymptotic to log(1/epsilon) whenever that quantity dominates ell in
this range, including superpolynomial families with beta=0.

The same leading statements hold for separate fixed-density bulk
liminf and limsup quantities; existence of a volume limit is unnecessary.
The finite theorem supplies the justification for joint limits.
The intrinsic East input and finite-interval comparison are credited to
[CFM, Proposition 1.4(i)](https://arxiv.org/html/1212.2399v2), with the
spin convention translated. The [independent growing-cutoff review](reviews/INDEPENDENT_GROWING_CUTOFF_REVIEW.md)
checks that input and every endpoint case.

## The analytic advances that close the gap

The buffered observable counts marker-free intervals only inside
R_s+2,...,N. It cancels the reservoir increment exactly while retaining
every crossing exchange. Differentiating a no-marker probability by
coordinate influences allows all but at most one disjoint forcing word
to remain available. This proves

\[
\sum_{r\ge1}r|v_r'(c)|\le
\frac{536(s+1)^3}{81c^3}.
\]

A signed finite-series comparison then yields
-Cov(K,F_N)>=N/(4c). Individual derivative coefficients need no sign
assumption, and the volume threshold has no implicit boundary remainder.

Counting ordered interval-growth certificates replaces a large causal-window
subset count by 2^(m(m-1)/2)c^m. In the range sc<=1/4, zero-block
probabilities stay at least 3/4. Preserving that fact and the factors
cR_s in the right-gap moments gives controlled energies
832s^8W_m(c)/c and 4000s^10/c per site. The dyadic choice
s=2^(floor(log2(1/c))-2) recovers E(c) with explicit polynomial losses.
The pruning and interval-growth antecedents are credited in the proofs.

## Two formal endpoints now close on the actual definitions

The new [protected-marker modules](lean/PROTECTED_MARKER_SCOPE.md) add
23 theorem/lemma declarations. They define the Boolean recursion on the
integer lattice and prove its causal radius, separation, full two-buffer
isolation, recruitment of distinct original seeds, interval doubling,
causal truncation, and the bound Nat.log2(s)+2 for every pivotal
facilitated birth at s>=1. These results concern the recursion itself.
The [independent semantic review](reviews/INDEPENDENT_PROTECTED_MARKER_LEAN_REVIEW.md)
checks its correspondence to the written model and its exact scope.

The new [density-envelope development](lean/FULL_EAST_DENSITY_ENVELOPE_SCOPE.md)
adds eleven declarations about the actual finite configuration process.
For each fixed physical N>=1 and epsilon>0, it proves

\[
\lim_{c\downarrow0}\tau_N(c,\epsilon)
=\sup_{0<c<1}\tau_N(c,\epsilon)
=N+\frac{(N-1)(2N-1)}{6\epsilon}.
\]

The reservoir Poisson potential supplies an explicit linear-density
lower error bound, paired with the existing upper bound. This establishes
the dilute limit and least upper bound without assuming density
monotonicity. The final declarations use the actual integrated count
correlation. Their model correspondence is addressed in the
[independent density review](reviews/INDEPENDENT_DENSITY_ENVELOPE_REVIEW.md).

ProtectedMarker, ProtectedMarkerSeeds and FullEastDensityEnvelope all
passed exact-source local Lean compilation. They bring the inventory to
341 theorem/lemma declarations across 33 modules, including intermediate
results. The renewal, influence, conditional-energy and all-rate analytic
arguments remain written mathematics; the declaration count does not
mean that the full stochastic theorem is formalized.

## Verification status and remaining mathematical questions

The finite checker passed 742400 configurations, 3261696 enabled births,
2890496 exchanges, and 1023408 coordinate pairs, together with exact
covariance checks at the theorem thresholds. The growing-cutoff checker
passed its certificate-counting, moment, dyadic and constant checks.
Separate agents reviewed the mathematics and reproduced the result files.
These are exact supporting checks; the universal conclusions come from
the written proofs and identified Lean theorems.

The expanded integration passed all sixteen research checks, the complete
Lean build, and the exhaustive declaration/axiom audit at tested source
`bad94ee1db64953f85466b5e2ed9db117d634781`. Both downloaded archives match
their GitHub byte lengths and SHA256 digests. Source verification covers
all 341 declarations, 39 Lean source/configuration/generated-audit hashes,
all sixteen checker/log/result identities, and 58 exact Git source,
configuration and workflow files. The full record is in the
[new verification receipt](verification/ALL_RATE_DENSITY_MARKER_ACTIONS_RECEIPT.md).

The uniform leading-logarithmic profile is complete under its stated
finite condition. Remaining mathematical questions concern finer scales:
a multiplicatively sharp comparison with lambda_E(c)+epsilon c^2,
subleading intrinsic-East corrections and crossover shifts, and optimal
finite-size thresholds. Formalizing the stochastic analytic arguments
and imported intrinsic-gap input is also separate work. None of these
questions changes the completed finite hierarchy, all-rate profile, or
the newly formalized deterministic and density endpoints.

The [bounded primary-literature comparison](reviews/PRIMARY_GENERATOR_COMPARISON.md)
records nearby reaction-diffusion and asymmetric-facilitation results and
compares their generators explicitly. No exact match was located among the
six inspected papers; priority remains unestablished. The result is submitted
for research review with its stated model, proof and formalization scope.
