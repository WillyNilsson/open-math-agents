# Geometric lower bound, rate dependence, and the protected-marker hierarchy

12 December 2026. Project direction: Willy Nilsson. Mathematical research,
formalization, code and writing: ChatGPT, GPT-6 Astra Pro. Independent reviews
in this record were performed by separate AI agents within the same project.

## Completed results and their scope

The continuation advances four connected parts of the finite-swap East model.
The full model has independent Bernoulli(c) equilibrium, a permanently excited
left boundary, facilitated heat-bath flips, and adjacent excitation exchanges
of rate epsilon. Exchanges do not modify the flip clocks. Let gamma_N be the
full spectral gap and tau_N the integrated equilibrium count covariance
divided by Var(K)=Nc(1-c).

| Result | Parameter range | Status |
|---|---|---|
| Geometric count-IAT lower bound and reservoir upper bound | Every N>=1, 0<c<1, epsilon>0 | End-to-end Lean theorem for the actual finite generator-semigroup integral |
| Count IAT nonincreasing and convex in exchange rate | Every N>=1, 0<c<1, positive rates | Lean theorem for the actual full model |
| Matching finite gap and count-IAT orders | 0<c<=1/4, Nc>=8, epsilon>=c^3 | Written theorem with exact computation and independent semantic review |
| Matching bulk gap and count-IAT orders | Fixed 0<c<=1/4, epsilon>=c^4 | Computer-assisted written theorem with an exhaustive finite local certificate |

The formal inventory is 273 theorem/lemma declarations in 25 modules. These
include intermediate identities and generic machinery, not 273 separate
physical discoveries. The clean build, exhaustive axiom audit and all twelve
research check programs are tied to the exact source in the
[verification receipt](verification/GEOMETRIC_HIERARCHY_ACTIONS_RECEIPT.md).
The code uses N+1 for the physical size in configuration modules; N in this
report is the physical number of sites.

The new results concern the stipulated kinetic model. They do not establish
the molecular glass-transition landmark PC-911. Mathematical priority,
external peer review and acceptance are not established by this package.

## 1. The stronger lower bound reaches the actual model

For all physical N>=1, 0<c<1 and epsilon>0, the formal theorem is

\[
\boxed{\frac{1-(1-c)^N}{c}\le\tau_N(c,\epsilon)
\le N+\frac{(N-1)(2N-1)}{6\epsilon}.}
\]

The upper bound was already formalized in the preceding stage. The new lower
bound replaces N/[1+(N-1)c] by the exact geometric expression associated with
the averaged count chain. The strengthening is itself proved in Lean.

The route avoids a large conditional configuration-counting argument. First
define the actual natural-valued count and prove that its real cast is the
existing physical count. Induction over the actual product expectation then
gives its pushforward to the explicit binomial law. Every count-only trial
h(K) is preserved pointwise by adjacent exchanges. Evaluating the reservoir
and each facilitated interior contribution gives

\[
\mathcal E(h(K))=c(1-c)\,
\mathbb E_{X\sim\mathrm{Bin}(N-1,c)}
[(X+1)(h(X+1)-h(X))^2].
\]

This is an identity for the actual full-model Dirichlet form. It does not
assert that the full generator preserves count-only functions. That
distinction matters: the variational principle needs the equilibrium energy
of a trial, and does not require the trial space to be invariant.

For h(k)=N H_k, the binomial identities give

\[
\langle K-Nc,h(K)\rangle_\pi
=\mathcal E(h(K))
=N(1-c)[1-(1-c)^N].
\]

An actual full-model Poisson solution has already been derived from energy
domination. Its completed-square variational inequality therefore bounds
the actual Poisson pairing below by this common value. The proved spectral
integration identity converts the pairing to the actual normalized improper
correlation integral. All final hypotheses are physical parameter
restrictions; no target correlation or averaging-limit identity is assumed.

The two new modules have twenty declarations. Their statement-to-model
derivation is described in the [formal bridge note](lean/COUNT_VARIATIONAL_BRIDGE.md).
The root review checks the source definitions and the final assembly in
[ROOT_GEOMETRIC_HIERARCHY_AUDIT.md](reviews/ROOT_GEOMETRIC_HIERARCHY_AUDIT.md).

## 2. Exchange-rate monotonicity and convexity

For every fixed finite size and density,

\[
0<e_1\le e_2\quad\Longrightarrow\quad
\tau_N(c,e_2)\le\tau_N(c,e_1),
\]

and for positive e_1,e_2 and 0<=a<=1,

\[
\tau_N(c,ae_1+(1-a)e_2)
\le a\tau_N(c,e_1)+(1-a)\tau_N(c,e_2).
\]

These are actual-model parameter inequalities. The proof derives the affine
dependence of the energy on the exchange rate from its transition clocks.
The equilibrium weights, count source and count variance stay fixed as the
rate changes. Monotone energy comparison yields the first inequality.

For convexity, let A, B and C be the actual symmetric operators at the two
endpoint rates and their mixture. Use a Poisson solution u_C as a trial in
the variational inequalities for A and B. The weighted sum of their energies
is exactly the C-energy. This proves convexity of the Poisson pairing and,
through the already proved integral identity, of the actual IAT. The generic
argument allows operator kernels; it uses actual source equations instead
of an unrestricted inverse of a singular matrix.

There are nine declarations in the two new modules. The claims are
nonincreasing dependence and convexity, without strictness. The one-site
chain is independent of the exchange rate. The
[independent rate review](reviews/INDEPENDENT_RATE_REVIEW.md) checks the
physical hypotheses, normalization and final source hashes.

## 3. The second marker now gives an explicit finite-size theorem

The preceding second-marker theorem used the stationary bulk process. The
new proof obtains a uniform finite result by changing the witness's counting
window. It counts mark-free intervals only in sites 5 through N. The second
marker depends on the preceding three bits, so this observable uses bits
2 through N and has exactly zero increment under the reservoir update at
site 1. The physical reservoir and all physical exchange bonds remain in
the model. Swaps crossing the counting endpoint are evaluated explicitly.

With q=1-c and p=cq, the mark-free word probabilities have generating function

\[
V(z)=\frac{1-p(1-p)(z+z^2)+p^2z^3}
{(1-qz)(1-cz)(1-pz^2)}.
\]

The derivative with respect to p has coefficients of a single sign, proved
for every word length. Exact sums and first moments of those coefficients
then supply the finite covariance bound. This is the step that makes a
density-uniform length condition possible; the checker corroborates it but
does not replace the all-length argument.

The final estimates are, for 0<c<=1/4 and Nc>=8,

\[
-\operatorname{Cov}(K,F_N)\ge\frac{N}{3c},\qquad
\mathcal E_A(F_N)\le410Nc^2,\qquad
\mathcal E_B(F_N)\le110000N/c.
\]

Here B is the unit-rate exchange generator. Ordered edits to the marker
set are clipped at the fixed counting endpoints, so the bulk gap-product
bounds remain valid at both physical ends. The first four exchange bonds
use a separate bounded-left-gap estimate. The argument includes the bond
between physical sites 1 and 2.

The variational principle gives, for every epsilon>=0,

\[
\tau_N\ge\frac1{3690c^5+990000\epsilon c^2},\qquad
\gamma_N\le3690c^5+990000\epsilon c^2.
\]

Combining it with the existing all-size block comparison and actual count
trial proves, whenever epsilon>=c^3,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\gamma_N\le10^6\min(c,\epsilon c^2),}
\]

\[
\boxed{\frac1{10^6}\max(c^{-1},(\epsilon c^2)^{-1})
\le\tau_N\le9216\max(c^{-1},(\epsilon c^2)^{-1}).}
\]

These hold directly at every permitted finite size and along joint sequences
satisfying the conditions. The preceding finite theorem for epsilon>=c^2
retains its smaller constant 600 and weaker length requirement Nc>=4.

The checker covers 364544 enabled births, including 45055 zero-increment
reservoir births, and 319489 oriented exchanges. It also checks 56 exact
finite rational cases, twelve longer covariance cases through N=768,
an eight-state word automaton, and an exact transition-energy dynamic
program at N=32 and c=1/4. The three resulting variational quotients are
witness bounds; they are not full-generator Poisson solves.

See the [complete proof](weak_swap/FINITE_CUTOFF_TWO_CROSSOVER.md) and
[independent review](reviews/INDEPENDENT_FINITE_CUTOFF_TWO_REVIEW.md).

## 4. A fourth protected level extends the bulk theorem

Use the established gap-pruning rule
a_0(i)=eta_i and a_s(i)=a_(s-1)(i)[1-a_(s-1)(i-s)]. At level four a marker
depends on ten preceding bits, and surviving markers are at least five
sites apart. The construction is related directly to the East gap-elimination
algorithm of Chleboun, Faggionato and Martinelli, Section 5.2.2, equations
(5.12)-(5.13), after reversing the bit convention. That antecedent is credited
in the [literature note](LITERATURE_SCOPE_2026-12-12.md).

The renewal calculation extends to every fixed cutoff. If G_(s-1) is the gap
generating function and r_s is its probability of a gap exactly s, then

\[
G_s(z)=\frac{G_{s-1}(z)-r_sz^s}{1-r_sz^s},\qquad
f_s(c)=\frac{1-c}{c}+\sum_{j=1}^s\frac{jr_j}{1-r_j}.
\]

For cutoff four, r_1=c, r_2=r_3=p, and r_4=p(1-p). This gives

\[
f_4(c)=\frac1p-2+\frac{5p}{1-p}
+\frac{4p(1-p)}{1-p+p^2},
\]

and count covariance density with magnitude at least 1/(3c).

The main difficulty is controlling the energy without losing the small
probability of a local change. The full birth window has nineteen free
bits after the enabled central transition is fixed. Exhaustive evaluation
of all 524288 windows proves that the enabled pivotal probability is
c^4(1-c) beta(c), where

\[
\beta(c)=7-20c+31c^2-33c^3+27c^4-18c^5+10c^6-4c^7+c^8.
\]

Rational Bernstein coefficients certify 0<=beta(c)<=7 on 0<=c<=1/4.
The source independently compares 5767168 positionwise truth-table values.

Long gaps are controlled by anchors outside this entire input window. A
past all-zero block provides a common retained left anchor before the
unchanged facilitating excitation. A future 00001 block provides a right
anchor. Their scans are independent of the local pivotal event. Their
second moments are bounded by a density-independent constant on the left
and a multiple of c^-2 on the right. Consequently the c^4 pivotal factor
survives averaging; including the actual birth rate gives the required
East energy density of order c^3.

For exchanges, an initially retained source remains retained at the shifted
destination at every cutoff. This follows from minimum separation and the
one-sided dependence of the pruning rule. Moving that mark first bounds
all subsequent edit gaps. The two exchange cases yield the final densities

\[
e_A^{(4)}\le81000000c^3,\qquad
e_B^{(4)}\le130000000/c.
\]

The finite-to-stationary passage takes N to infinity at each fixed c and
epsilon. It uses geometric tails, eighth moments and a derivative bound.
The common left anchor must lie beyond the first ten boundary-affected
physical sites; independent review caught and corrected that qualification.
The proof gives

\[
\liminf_N\tau_N\ge
\frac1{729000000c^6+1170000000\epsilon c^2},
\]

\[
\limsup_N\gamma_N\le729000000c^6+1170000000\epsilon c^2.
\]

For epsilon>=c^4, these combine with the opposite bounds to give matching
min(c,epsilon c^2) and max(c^-1,(epsilon c^2)^-1) orders, with constants
1/9216 and C=2000000000 for the gap, and 1/C and 9216 for the count IAT.
No existence of the thermodynamic limits is assumed. The added interval
c^4<=epsilon<c^3 has no new uniform finite-size threshold. The large
constants establish the powers and have little value as numerical estimates.

### A rejected shortcut

There are seven pivotal patterns with the minimum number of occupied bits.
It was tempting to cover every pivotal configuration by containment of one
of those patterns. The exhaustive test disproved this: 5888 pivotal windows
are uncovered. Occupied offsets [-6,-3,-2,-1,+1] give one counterexample.
The proof therefore uses the full probability polynomial. This failure is
retained because it rules out an attractive but invalid generalization.

The independent fourteen-state automaton reproduces the exact interval
mean. Finite exchange checks cover 81760 cases without an initial retained
mark and 16545 with one through N=14. The complete proof and internal
review are [here](weak_swap/CUTOFF_FOUR_BULK_CROSSOVER.md) and
[here](reviews/INDEPENDENT_CUTOFF_FOUR_REVIEW.md).

## 5. What the exploratory work suggests next

The fixed-cutoff renewal transform and the independent outside-anchor
construction are reusable. At every fixed cutoff the proof obtains an
exchange energy bound O_s(1/c). A local pivotal probability bound of order
c^m transfers to an East energy bound of order c^(m-1). This separates the
remaining combinatorial rarity problem from the long-gap moment problem.

A general theorem for every algebraic exchange scale would still require
proof of sufficiently growing pivotal excitation requirements, and careful
control of cutoff-dependent constants. The exploration has not established
that result. The failed minimal-pattern cover is one reason to avoid
extrapolating the small-cutoff data.

Two concrete next targets are the finite fourth-marker theorem and a Lean
proof of the finite-size singular fast-swap limit. The current formal
harmonic trial already gives its correct lower expression; proving that the
actual IAT converges to it still requires controlling the exchange kernel
and the penalized complementary modes. The written crossover and rapid-swap
error results also retain their separate formalization obligations.

The repository includes complete statements, source code, exact checkers,
internal reviews and independently downloaded CI evidence. The research
review is [PR #1](https://github.com/WillyNilsson/open-math-agents/pull/1).
