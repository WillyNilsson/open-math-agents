# A uniform intrinsic East comparison at the factorial scale

**Date:** 12 December 2026. **Status:** complete mathematical argument,
with the finite equilibrium-scale relaxation estimate taken from a named
primary theorem. The probabilistic argument below has not been Lean checked.

## 1. Statement and clock convention

On sites `1,...,N`, let `eta_0=1` be fixed. Site `i` refreshes from
Bernoulli(`c`) at rate one when `eta_(i-1)=1`. Thus the actual birth and
death rates are `c eta_(i-1)` and `(1-c) eta_(i-1)`, respectively. Let

\[
 \mathcal D_N(f)=\sum_{i=1}^{N}
       \pi_c[\eta_{i-1}\operatorname{Var}_i(f)],
 \qquad \gamma_N^E(c)=\inf_{\operatorname{Var}_{\pi_c}f>0}
       \frac{\mathcal D_N(f)}{\operatorname{Var}_{\pi_c}f},
 \qquad T_N^E(c)=1/\gamma_N^E(c).
\]

No density-dependent clock change is made. For `0<c<1`, put
`b=ceil(1/c)`. We prove, uniformly over every integer `N>=1`,

\[
 \boxed{\gamma_N^E(c)\ge\frac1{64}\gamma_{2b}^E(c).} \tag{1}
\]

Consequently, there are constants `a>=0` and `c_*>0`, independent of
`N`, such that, for `0<c<=min(c_*,1/4)`, writing

\[
 m=\lfloor\log_2(1/c)\rfloor,\qquad
 Q(c)=\frac{c^m2^{m(m-1)/2}}{(m-1)!},
\]

one has

\[
 \boxed{\gamma_N^E(c)\ge \frac1{128}c^{a+3}Q(c)
       \quad\text{for every }N\ge1.} \tag{2}
\]

The exponent `a` is the fixed-`d=3` upper exponent in the
Chleboun--Faggionato--Martinelli finite-size theorem. Its numerical value is
not asserted here. If a statement on all `0<c<=1/4` is wanted, a further
fixed enlargement of `a` extends (2) to that range; see Section 5.

## 2. A coarse East Poincare inequality

This step is for **oriented one-block resampling**. It is not the symmetric
pair-resampling chain used in `JOINT_CROSSOVER_BLOCK_PROOF.md`; the latter's
constant `1/24` is not imported.

Let `mu=mu_1 tensor ... tensor mu_M` be any finite product space. At each
coordinate choose a good event `g_i` of probability `p=1-rho`, with
`0<=rho<1/2`. The coordinates may themselves be entire binary blocks.
Let `g_0=1`. For any real-valued `f`, define

\[
 E_i=\mu[g_{i-1}\operatorname{Var}_i(f)].
\]

Then

\[
 \left(\sqrt{1-\rho}-\sqrt\rho\right)^2
        \operatorname{Var}_\mu(f)
 \le \sum_{i=1}^M E_i. \tag{3}
\]

### Proof

Write `mu_<i` for averaging coordinates `1,...,i-1` and define reverse
martingale differences

\[
 h_i=\mu_{<i}f-\mu_{\le i}f.
\]

They are pairwise orthogonal, have zero mean, and telescope to `f-mu(f)`.
Thus `sum_i ||h_i||_2^2=Var_mu(f)`. For `i>=2`, put

\[
 A_i=\mu_{<i}\big[g_{i-1}(I-\mu_i)f\big],
 \qquad
 B_i=\mu_{i-1}\big[(g_{i-1}-p)(I-\mu_i)h_{i-1}\big].
\]

Because `g_(i-1)-p` has zero mean, commuting the independent conditional
expectations gives the exact identity

\[
 A_i=p h_i+B_i.
\]

Conditional Cauchy--Schwarz and `mu(g_(i-1))=p` give
`||A_i||_2<=sqrt(p E_i)`. Since
`mu((g_(i-1)-p)^2)=p rho`, and `I-mu_i` is an orthogonal projection,
`||B_i||_2<=sqrt(p rho)||h_(i-1)||_2`. Hence

\[
 \sqrt p\,\|h_i\|_2\le\sqrt{E_i}
              +\sqrt\rho\,\|h_{i-1}\|_2. \tag{4}
\]

For `i=1`, `h_1=(I-mu_1)f` and `||h_1||_2^2=E_1`, so (4) also holds
with `h_0=0`. Applying the triangle inequality in `R^M` to the
nonnegative sequences in (4), and using
`sum_i ||h_(i-1)||_2^2<=sum_i ||h_i||_2^2`, yields

\[
 \sqrt p\,\sqrt{\operatorname{Var}_\mu f}
 \le\sqrt{\sum_i E_i}
       +\sqrt\rho\,\sqrt{\operatorname{Var}_\mu f}.
\]

Rearrange and square to obtain (3). This proof does not reduce a block's
state space to two states and so has no unproved multiplicity argument.

For blocks of exactly `b=ceil(1/c)` sites, let a block be good when it
contains at least one excitation. Its bad probability is

\[
 \rho=(1-c)^b\le e^{-cb}\le e^{-1}<3/8.
\]

The last numerical inequality follows, for example, from
`e>1+1+1/2+1/6=8/3`. Also

\[
 \sqrt{1-\rho}-\sqrt\rho
 =\frac{1-2\rho}{\sqrt{1-\rho}+\sqrt\rho}
 \ge\frac{1/4}{\sqrt2}.
\]

Therefore (3) gives the convenient uniform bound

\[
 \operatorname{Var}_{\pi_c}(f)
 \le32\sum_{j=1}^M
    \pi_c[g_{j-1}\operatorname{Var}_{B_j}(f)]. \tag{5}
\]

## 3. Comparing one block update with actual East updates

First suppose `N=M b` and let
`B_j={(j-1)b+1,...,jb}`. Denote the summand in (5) by `D_j` and put
`T=T^E_(2b)(c)`.

For `j>=2`, partition the event `g_(j-1)=1` by the leftmost excitation
`r` in `B_(j-1)`. Let

\[
 H_r=\{\eta_x=0\text{ for every }x\in B_{j-1},\ x<r;
                 \ \eta_r=1\}.
\]

The events `H_r` are disjoint, their union is `g_(j-1)=1`, and each is
determined entirely by sites at or left of `r` inside `B_(j-1)`. Define

\[
 I_r=\{r+1,\ldots,jb\}.
\]

Condition on `H_r` and on all coordinates outside `I_r`. The coordinates
in `I_r` retain their independent Bernoulli(`c`) law, while their left
boundary `eta_r=1` is fixed. Averaging over `I_r\setminus B_j`, the law
of total variance gives

\[
 \pi_{I_r}[\operatorname{Var}_{B_j}(f)]
       \le\operatorname{Var}_{I_r}(f).
\]

The interval `I_r` has length at most `2b-1`. Applying the finite East
Poincare inequality there, and using length monotonicity of `T_L^E`, gives

\[
 \pi_c[1_{H_r}\operatorname{Var}_{B_j}(f)]
 \le T\sum_{i=r+1}^{jb}
       \pi_c[1_{H_r}\eta_{i-1}\operatorname{Var}_i(f)]. \tag{6}
\]

The first rate in this conditional interval equals one because `eta_r=1`;
this is exactly the actual East rate on `H_r`. For every other site the
facilitator is also the actual left neighbour. No unconstrained physical
update has been introduced on the right-hand side of (6).

For a fixed physical site `i`, the sum of those indicators `1_(H_r)`
with `r<i` is at most one. Summing (6) over `r` therefore yields

\[
 D_j\le T\sum_{i\in B_{j-1}\cup B_j}
            \pi_c[\eta_{i-1}\operatorname{Var}_i(f)]. \tag{7}
\]

For the first block, the fixed boundary `eta_0=1` gives directly

\[
 D_1\le T\sum_{i\in B_1}
            \pi_c[\eta_{i-1}\operatorname{Var}_i(f)]. \tag{8}
\]

In (7)--(8), each site is counted at most twice. Combining with (5),

\[
 \operatorname{Var}_{\pi_c}(f)
       \le64\,T^E_{2b}(c)\,\mathcal D_N(f). \tag{9}
\]

For arbitrary `N`, pad on the right to `N'=b ceil(N/b)` and extend `f`
to ignore the added coordinates. Both its variance and Dirichlet form
are unchanged: every gradient at an added site is zero, and every rate
at an original site depends only on original sites and the fixed left
boundary. Applying (9) at `N'` proves (1), including `N<b`.

Length monotonicity itself follows by the same extension argument:
`gamma_(L+1)^E<=gamma_L^E`, because functions ignoring the last coordinate
have precisely the smaller chain's Rayleigh quotients. It also appears
as Lemma 3.1 of the primary source below.

The same lower bound applies to the infinite-volume gap defined over
local functions. Indeed, embed the support of a local function in a finite
interval with at least one additional site to its left. The function
does not depend on that leftmost site, so its reservoir energy is zero;
the remaining nonzero energies coincide with the infinite-volume product
energies. Equation (9) applies without a boundary mismatch.

## 4. Importing the precise finite-size theorem

Primary source: P. Chleboun, A. Faggionato and F. Martinelli,
*Time scale separation and dynamic heterogeneity in the low temperature
East model*, arXiv:1212.2399v2, Theorem 2, equation (2.8):

<https://arxiv.org/html/1212.2399v2>

The theorem gives, for fixed `d>0` and `L<=d/q`, an exponent `a=a(d)`
such that the upper relaxation bound is

\[
 T_{\rm rel}(L)\le q^{-a}
          \frac{n!}{q^n2^{n(n-1)/2}},
       \qquad n=\lceil\log_2 L\rceil. \tag{10}
\]

We use its low-temperature range only, so there is no need to enlarge
the theorem's temperature quantifier. If necessary replace its upper
exponent by its maximum with zero; this only weakens (10), and ensures
`a>=0`. Their spins refresh to zero with
probability `q`, facilitated by a zero on the left. Complementing spins
and setting `q=c` gives exactly our generator, with identical unit
heat-bath clocks and a free leftmost update.

For `c<=1/4`, `L=2ceil(1/c)<=2/c+2<=3/c`, so take `d=3` in (10).
Let `m=floor(log_2(1/c))` and `n=ceil(log_2 L)`. Then

\[
 d_0:=n-m\in\{1,2\},\qquad x=2^m c\in(1/2,1].
\]

The notation `d_0` here is an integer offset and is unrelated to the
fixed length constant `d=3`. A direct factorial ratio gives

\[
 \frac{c^n2^{n(n-1)/2}/n!}{Q(c)}
   =\frac{x^{d_0}2^{d_0(d_0-1)/2}}
      {m(m+1)\cdots(m+d_0)}
   \ge\frac1{2(m+2)^3}\ge\frac{c^3}{2}. \tag{11}
\]

For the final step, `m>=2` implies `m+2<=2^m<=1/c`; the first
inequality follows immediately by induction from `m=2`.
Taking reciprocals in (10), then using (1) and (11), proves (2).

The logarithmic consequence is

\[
 \log\big(\gamma_N^E(c)^{-1}\big)
 \le \log Q(c)^{-1}+(a+3)\log(1/c)+\log128. \tag{12}
\]

The primary theorem supplies the factorial-scale finite interval estimate.
Sections 2--3 supply the uniform-size reduction required to use it here.
This does not assert novelty for East-model entropy estimates.

## 5. Quantifiers and extension away from zero

Choose a fixed `c_*>0` for which (10), with `d=3`, holds throughout
`0<c<=c_*`; reduce it to at most `1/4`. All preceding constants and the
exponent `a` are independent of `N` and of the swap rate.

For `c` in the compact remainder `[c_*,1/4]`, the length
`2ceil(1/c)` has only finitely many possible values. Each fixed finite
East chain is irreducible, and its symmetrized matrix has coefficients
continuous in `c`. Its gap is therefore positive and uniformly bounded
away from zero on this compact interval. The positive function `Q(c)`
also has only finitely many analytic pieces there and is bounded above.
Equation (1) consequently gives `gamma_N^E/Q>=delta>0` on that remainder,
uniformly in `N`. Enlarging `a` until `4^(-(a+3))/128<=delta` extends
(2) to all `0<c<=1/4`. Thus a whole-range existence statement is valid,
although no explicit numerical exponent is extracted by this argument.

## 6. Consequence for the all-rate crossover

This section assumes the separately proved factorial witness estimate

\[
 \tau_N(c,\epsilon)\ge\frac{c^8}{Q(c)+\epsilon},
 \qquad 0<c\le1/4,\quad Nc^4\ge4,\quad\epsilon\ge0. \tag{13}
\]

Adding swaps increases the Dirichlet form, so (2) remains a lower bound
for the actual gap. Together with the already established swap comparison
and count trial,

\[
 \gamma_N(c,\epsilon)\ge
    \min\{c/288,\epsilon c^2/9216\},\qquad
 \frac1{2c}\le\tau_N(c,\epsilon)\le\gamma_N(c,\epsilon)^{-1},
\]

define, with `log_+(1/0)=+infinity`,

\[
 H(c,\epsilon)=\min\{\log Q(c)^{-1},\log_+(1/\epsilon)\},
 \qquad \ell=\log(1/c),\quad K=\max\{a+3,2\}.
\]

Since `m>=2` gives `Q(c)<=1/8`, the cases `epsilon<=Q(c)`,
`Q(c)<epsilon<=1`, and `epsilon>=1` yield the explicit common envelope

\[
 \boxed{\quad
 H-8\ell-\log2\ \le\ \log\tau_N
 \ \le\ \log\gamma_N^{-1}
 \ \le\ H+K\ell+\log9216.\quad} \tag{14}
\]

The constant `128` in (12) is smaller than `9216`, as used here.
For `epsilon>=1`, the upper swap bound is at most `9216/c^2`, and
the count trial handles the lower bound. Thus (14) is uniform over
**all** rates, including zero and arbitrarily large rates.

Finally, elementary factorial bounds or Stirling's formula give

\[
 \log Q(c)^{-1}
 =\frac{\ell^2}{2\log2}
     +\frac{\ell}{\log2}\log\ell+O(\ell). \tag{15}
\]

For clarity, if `delta=ell/log2-m` lies in `[0,1)`, the energetic part
is exactly

\[
 m\ell-\tfrac12\log2\,m(m-1)
 =\frac{\ell^2}{2\log2}+\frac\ell2
       -\frac{\log2}{2}\delta(\delta+1),
\]

while `log((m-1)!)=(ell/log2) log ell+O(ell)`. The map
`u -> min(u,v)` is one-Lipschitz. Therefore (14)--(15) imply,
simultaneously for the observable relaxation time and reciprocal gap,

\[
 \boxed{
 \begin{aligned}
 \log\tau_N(c,\epsilon)
  &=\min\left\{\frac{\ell^2}{2\log2}
      +\frac{\ell}{\log2}\log\ell,
               \log_+(1/\epsilon)\right\}+O(\ell),\\
 \log\gamma_N(c,\epsilon)^{-1}
  &=\min\left\{\frac{\ell^2}{2\log2}
      +\frac{\ell}{\log2}\log\ell,
               \log_+(1/\epsilon)\right\}+O(\ell).
 \end{aligned}} \tag{16}
\]

Here a single fixed error constant works for every admissible `N` and
every `epsilon>=0` as `c` tends to zero. This proves the next-order
logarithmic profile; it does not determine the coefficient of the
remaining `O(ell)` term or a constant-factor asymptotic.

For a fully explicit version of the remainder transfer, Section 5 of
the independently reviewed `FACTORIAL_CROSSOVER.md` proves
`F(ell)-6ell<=log(Q^-1)<=F(ell)+(3/2)ell`, where `F` is the first
entry of the minimum in (16). Writing `H_F=min(F,log_+(1/epsilon))`,
equation (14) consequently sharpens the displayed `O(ell)` notation to

\[
 H_F-14\ell-\log2\le\log\tau_N
 \le\log\gamma_N^{-1}
 \le H_F+(K+3/2)\ell+\log9216. \tag{17}
\]

## Supporting verification

`verify_intrinsic_comparison.py` uses exact rational arithmetic to check
the rational weakening `(1-2rho)^2/2` of the coarse gap bound on 24
binary and three-state product chains of up to three coordinates.
It constructs the full Dirichlet and variance matrices and checks their
Poincare difference by exact symmetric elimination, so this is a check
for every function on each tested finite state space. Additional checks
cover 156 rational density choices in the dyadic index/factorial ratio,
and the prefix partition and overlap counts on 784 binary configurations.
Results are recorded in `intrinsic_comparison_results.json`.

These finite checks support the proof above; they do not replace its
universal martingale or conditional-variance argument.

## Audit boundaries

- The coarse `1/32` bound is derived here, independently of the earlier
  symmetric coarse projector theorem.
- Conditioning is on the **leftmost** excitation, so the entire interval
  to its right retains product equilibrium; using the rightmost excitation
  would invalidate that particular conditional-product argument.
- Padding occurs only on the right and does not change original rates.
- The proof uses genuine finite East Poincare inequalities, not a local
  process with extra reservoir updates.
- The sole substantive external estimate is CFM Theorem 2. Its polynomial
  error exponent is fixed but not numerically evaluated here.
- Equation (16) additionally requires the independent factorial witness
  proof behind (13); this file proves the intrinsic side of that match.
