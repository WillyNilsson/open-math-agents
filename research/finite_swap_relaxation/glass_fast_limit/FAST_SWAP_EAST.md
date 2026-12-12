# Arbitrary-length East chains in the fast-swap limit

This is the retained earlier theorem. The new finite-rate and size-uniform
approximation results are in the sibling `glass_uniform` and
`glass_corrector` folders. Only the reproduction paths below have been
adapted for this self-contained package.

**Status:** complete theorem for the stated finite stochastic model, including an
exact total-excitation correlation integral and a uniform bound for all
observables of its limiting chain. This does **not** solve PC-911 or explain the
glass transition in three-dimensional liquids. No claim of mathematical or
physical priority is made.

Project direction: Willy Nilsson. Derivation, research and verification:
ChatGPT, GPT-6 Astra Pro. Date: 11 December 2026.

## 1. Main result and conventions

Use exactly the finite East convention in the original package: there are
\(N\geq1\) sites, spins \(\eta_i\in\{0,1\}\), a permanently excited left
boundary \(\eta_0=1\), and \(0<c<1\). Site \(i\) changes from zero to one
at rate \(c\eta_{i-1}\), and from one to zero at rate
\((1-c)\eta_{i-1}\). Each unequal adjacent pair exchanges at rate
\(\epsilon\), in addition to those unchanged East rates. The equilibrium
measure is the product Bernoulli measure \(\pi_c\). The boundary is not
exchanged and does not count toward the total excitation
\(K=\sum_{i=1}^{N}\eta_i\).

Time is continuous and normalized to these fixed baseline flip rates.
Increasing \(\epsilon\) does not reduce the baseline flip rate. The order of
limits is **fixed finite \(N\), then \(\epsilon\to\infty\)**.

In this limit, the total count is a reversible birth–death chain with rates

\[
\boxed{b_k=\frac{c(N-k)(k+1)}N,\qquad
       d_k=\frac{(1-c)k^2}N,\quad 0\leq k\leq N.}\tag{1}
\]

Its stationary law is \(p_k={N\choose k}c^k(1-c)^{N-k}\). For the centered
total excitation \(f(k)=k-Nc\), define the normalized integrated
autocorrelation time by

\[
\tau_{N,c}=\frac{1}{Nc(1-c)}\int_0^\infty
   \mathbb E_p[f(K_t)f(K_0)]\,dt.
\]

Then

\[
\boxed{\tau_{N,c}=\frac{1-(1-c)^N}{c}.}\tag{2}
\]

Let \(\gamma_{N,c}\) be the spectral gap of the limiting birth–death
generator. A bound for **all** its centered observables is

\[
\boxed{
\frac{3+c(N-1)}{3N}\leq\gamma_{N,c}
\leq\frac{c}{1-(1-c)^N}.}\tag{3}
\]

In particular, \(\gamma_{N,c}\geq c/3\), uniformly in \(N\), and the
limiting relaxation time is at most \(3/c\). More precisely,
\(\gamma_{N,c}=\Theta(c+N^{-1})\), with universal comparison constants.
This is a statement about the limiting chain. It does not assert a uniform
fast-swap approximation for fixed finite \(\epsilon\) as \(N\to\infty\).

## 2. Deriving the reduced rates

Adjacent swaps connect every binary configuration with the same count. For
example, successive swaps can move all occupied sites to the leftmost
positions. Within a sector, the product equilibrium weights are equal, and
the swap chain is symmetric. Its unique sector equilibrium is therefore
uniform on the \({N\choose k}\) configurations with count \(k\).

For \(N\geq2\), conditional on that count,

\[
\mathbb P(\eta_1=0)=\frac{N-k}{N},\quad
\mathbb P(\eta_1=1)=\frac{k}{N},
\]

\[
\mathbb P(\eta_{i-1}=1,\eta_i=0)=\frac{k(N-k)}{N(N-1)},\quad
\mathbb P(\eta_{i-1}=1,\eta_i=1)=\frac{k(k-1)}{N(N-1)}
\]

for every interior site. The boundary contribution plus the \(N-1\)
interior contributions give (1). For \(N=1\), (1) follows directly without
using the pair probabilities. The identity

\[
p_kb_k=p_{k+1}d_{k+1}
\]

proves reversibility. Every adjacent count transition has a positive rate,
so the reduced chain is irreducible.

### A self-contained justification of the fast limit

Write \(A=-L_{\rm East}\), \(B=-L_{\rm swap}\) in \(L^2(\pi_c)\),
where the swap generator has unit rate per unequal adjacent pair. Both
operators are positive and self-adjoint. Let \(P\) be conditional expectation
given \(K\), and \(Q=I-P\). The sector argument gives
\(\ker B=\operatorname{ran}P\). For \(N\geq2\), let \(\beta_N>0\)
be the smallest eigenvalue of \(B\) on \(\operatorname{ran}Q\).

In the \(P,Q\) decomposition, set

\[
A=\begin{pmatrix}a&b\\b^*&d\end{pmatrix},\qquad
B=\begin{pmatrix}0&0\\0&B_Q\end{pmatrix}.
\]

For \(v(t)=e^{-t(A+\epsilon B)}v_0=x(t)+y(t)\), with \(x=Pv\) and
\(y=Qv\), variation of constants gives

\[
\|y(t)\|\leq e^{-\epsilon\beta_Nt}\|v_0\|
             +\frac{\|b\|}{\epsilon\beta_N}\|v_0\|,
\]

because the full semigroup is contractive and \(d\geq0\). Substituting
this bound into \(x'=-ax-by\) shows

\[
\|x(t)-e^{-ta}Pv_0\|
\leq\frac{\|b\|+t\|b\|^2}{\epsilon\beta_N}\|v_0\|.
\]

Thus, for fixed \(N\) and \(t>0\),

\[
e^{-t(A+\epsilon B)}\longrightarrow Pe^{-ta}P.
\tag{4}
\]

The operator \(-a=PL_{\rm East}P\), restricted to count functions, is
precisely the birth–death generator (1). For \(N=1\) there are no swaps,
and the reduction is already exact. This elementary finite-dimensional
argument is an instance of established fast–slow Markov aggregation [1].

## 3. Exact Poisson solution and correlation integral

Let \(\overline L\) denote the generator in (1). Write
\(H_k=\sum_{j=1}^k j^{-1}\), with \(H_0=0\), and define

\[
u(k)=N\bigl(H_k-\mathbb E_pH_K\bigr).
\]

For \(k\geq1\),

\[
\begin{aligned}
\overline L u(k)
 &=b_k\frac{N}{k+1}-d_k\frac{N}{k}\\
 &=c(N-k)-(1-c)k=Nc-k.
\end{aligned}
\]

At \(k=0\), the same result is \(b_0N=Nc\), and at \(k=N\) the
birth term is absent. Thus \(-\overline L u=f\) everywhere. Since \(u\)
is centered, it is the unique mean-zero Poisson solution.

For a finite irreducible reversible chain, integrating its spectral
decomposition gives
\(\int_0^\infty\langle f,e^{t\overline L}f\rangle_pdt=\langle f,u\rangle_p\).
The Dirichlet form then yields

\[
\begin{aligned}
\langle f,u\rangle_p
 &=\sum_{k=0}^{N-1}p_kb_k\,[u(k+1)-u(k)]^2\\
 &=Nc\,\mathbb E_p\!\left[\frac{N-K}{K+1}\right].
\end{aligned}
\]

The elementary binomial identity

\[
\mathbb E_p\frac1{K+1}
 =\int_0^1(1-c+ct)^Ndt
 =\frac{1-(1-c)^{N+1}}{(N+1)c}
\]

evaluates the expectation. Dividing by \(\operatorname{Var}_pK=Nc(1-c)\)
gives (2).

This is an integrated autocorrelation time. It does not give the complete
time-dependent correlation curve or identify a threshold-defined alpha
relaxation time.

### Exact crossover and comparison with the earlier example

Equation (2) is also the geometric sum
\(\tau_{N,c}=\sum_{j=0}^{N-1}(1-c)^j\). Consequently,

\[
1\leq\tau_{N,c}\leq\min(N,1/c).
\]

If \(Nc\to0\), then \(\tau_{N,c}/N\to1\). If \(Nc\to\infty\),
then \(c\tau_{N,c}\to1\). In the joint dilute limit
\(c\to0\), \(N\to\infty\), \(Nc\to\alpha\in(0,\infty)\),

\[
\frac{\tau_{N,c}}N\longrightarrow\frac{1-e^{-\alpha}}{\alpha}.
\]

For \(N=2\), (2) gives \(2-c\), exactly the large-swap limit of the
original two-site formula. For \(N=8,c=0.1\), it gives
\(\tau_{8,0.1}=5.6953279\). These values use the same generator and clock
as the original source package.

## 4. A spectral-gap bound for every observable

The argument below is a finite-dimensional weighted-gradient calculation.
Weighted-gradient intertwining and its application to spectral gaps are
established methods; see Chafaï and Joulin, especially Corollary 3.3 [2].
All steps needed here are supplied explicitly.

For \(g\) on \(\{0,\ldots,N\}\), put
\((Dg)_k=g(k+1)-g(k)\), for \(0\leq k<N\). Direct subtraction gives

\[
(D\overline Lg)_k
 =b_{k+1}(Dg)_{k+1}+d_k(Dg)_{k-1}
  -(b_k+d_{k+1})(Dg)_k,
\tag{5}
\]

with out-of-range terms omitted. Let \(M\) be the negative of the edge
operator on the right. Every nonconstant eigenfunction of
\(-\overline L\) has a nonzero gradient; (5) transfers its eigenvalue to
\(M\). Conversely, \(D\) identifies functions modulo constants with the
\(N\)-dimensional edge space. Hence the eigenvalues of \(M\) are exactly
the nonzero eigenvalues of \(-\overline L\).

Choose the positive weights

\[
h_k=\frac1{(k+1)(k+2)}.
\]

The row sum of \(\operatorname{diag}(h)^{-1}M\operatorname{diag}(h)\)
is

\[
\begin{aligned}
V_k
 &=b_k+d_{k+1}
   -b_{k+1}\frac{h_{k+1}}{h_k}
   -d_k\frac{h_{k-1}}{h_k}\\
 &=\frac{1-c}{N}
   +\frac{c(N+2)(k+1)}{N(k+3)}.
\end{aligned}\tag{6}
\]

The term containing \(d_0\) is omitted at \(k=0\); (6) holds there by
direct calculation. The last birth term is similarly absent at \(k=N-1\).
The transformed off-diagonal entries are nonpositive. Gershgorin's row
bound therefore puts every eigenvalue in the half-plane
\(\operatorname{Re}\lambda\geq\min_kV_k\). These eigenvalues are real
because the original chain is reversible. Equivalently, one can evaluate
an eigenvector at a component of maximal absolute value to obtain the
same bound without invoking a spectral comparison theorem.

Finally,

\[
V_{k+1}-V_k=\frac{2c(N+2)}{N(k+3)(k+4)}>0,
\]

so the minimum is

\[
V_0=\frac{3+c(N-1)}{3N}=: \ell_{N,c}.
\]

This proves the lower half of (3). For any normalized centered observable,
its correlation integral is a positive-weight average of inverse positive
eigenvalues, and hence is at most \(1/\gamma_{N,c}\). Applying this to
the exact value (2) proves the upper half of (3).

An additional direct Rayleigh bound, using \(g(k)=k\), is

\[
\gamma_{N,c}\leq
\frac{\sum_kp_kb_k}{Nc(1-c)}
=\frac{1+c(N-1)}{N}.
\]

Together with the lower bound this implies, for all \(N\geq1\) and
\(0<c<1\),

\[
\frac{c+N^{-1}}3\leq\gamma_{N,c}\leq c+N^{-1}.
\]

The constants are comparison bounds, not an exact formula for the gap.
For every centered count observable \(g\),

\[
\|e^{t\overline L}g\|_{L^2(p)}
\leq e^{-\ell_{N,c}t}\|g\|_{L^2(p)},\qquad
\tau_g\leq\ell_{N,c}^{-1}\leq3/c.
\]

## 5. Relation to finite swap rates

Restrict throughout this section to the stationary mean-zero space. Formulas
involving \(\beta_N\) assume \(N\geq2\); for \(N=1\), \(Q=0\), there are
no swaps, and the reduced result is already exact.
The East generator is irreducible under the stated excited boundary, so
\(A>0\). The count compression \(a\) is positive, with
\(a\geq\ell_{N,c}I\).

For a count observable \(f\), the block inverse gives exactly

\[
\langle f,(A+\epsilon B)^{-1}f\rangle
=\left\langle f,
 [a-b(d+\epsilon B_Q)^{-1}b^*]^{-1}f\right\rangle.
\tag{7}
\]

This proves convergence of the integrated correlation, rather than merely
pointwise convergence of the correlation function. The positive correction
in (7) vanishes as \(\epsilon\to\infty\).

For an explicit error estimate define

\[
\delta_\epsilon=\frac{\|b\|^2}{\epsilon\beta_N}.
\]

If \(\delta_\epsilon<\ell_{N,c}\), Loewner ordering in (7) gives

\[
\boxed{
\tau_f(\infty)\leq\tau_f(\epsilon)
\leq\frac{\tau_f(\infty)}{1-\delta_\epsilon/\ell_{N,c}}.}
\tag{8}
\]

One may replace \(\|b\|\) by \(N\): each constrained heat-bath flip is
a positive operator of norm at most one, so \(\|A\|\leq N\). This is a
valid but loose finite-rate estimate. It is not a uniform-in-size claim.
Already the one-excitation swap sector is a reflected nearest-neighbor
random walk on \(N\) sites with gap
\(2(1-\cos(\pi/N))\). Consequently \(\beta_N\) cannot stay bounded
away from zero as \(N\) grows. No exchange of the \(N\) and
\(\epsilon\) limits is used here.

The spectral gap of the full finite chain increases to
\(\gamma_{N,c}\). To see this, its Rayleigh minimum is increasing in
\(\epsilon\), and testing a count eigenvector bounds it above by
\(\gamma_{N,c}\). A convergent subsequence of normalized minimizing
vectors has zero \(B\)-energy in the limit, hence belongs to
\(\operatorname{ran}P\). Its limiting \(A\)-energy is at least
\(\gamma_{N,c}\), proving equality of the limit.

### Strict acceleration even though swaps conserve the observable

For \(N\geq2\), the total count is unchanged by every swap, yet its
integrated correlation strictly decreases at every finite swap rate.
Indeed, for \(u_\epsilon=(A+\epsilon B)^{-1}f\),

\[
\frac{d}{d\epsilon}\langle f,(A+\epsilon B)^{-1}f\rangle
=-\langle u_\epsilon,Bu_\epsilon\rangle.
\]

Equality would require \(u_\epsilon\) to be a count function. Compressing
its Poisson equation would then force
\(u_\epsilon(k)=NH_k+\text{constant}\), by Section 3. Compare the
configuration with only site 1 excited to the configuration with only
site \(N\) excited. Both have exactly one enabled birth, whereas the
first has one enabled death and the second none. Applying \(A\) to this
candidate Poisson solution therefore gives values differing by
\(N(1-c)>0\). They cannot both equal \(f(1)\). This contradiction makes
the derivative strictly negative.

Thus the original two-site mechanism extends to every finite \(N\geq2\),
and its limiting integrated time is exactly (2).

## 6. Scope and prior art

This closes the proposed arbitrary-length fast-swap calculation in the
restricted source model. It supplies explicit effective rates, an exact
Poisson solution, an exact correlation integral, a uniform limiting
spectral-gap bound, and a controlled fixed-size approach to that limit.

Fast–slow aggregation, reversible Poisson equations and weighted-gradient
gap estimates are established mathematics [1,2]. Swap-accelerated East
models also have clear prior art: Gutiérrez, Garrahan and Jack study local
softness variables and swaps that accelerate a constrained model [3].
That is not the identical generator studied here: this note exchanges the
binary excitations themselves in a hard East chain with an excited boundary.
The calculation should be described as a completed restricted-model result,
not an original discovery of swap acceleration. A focused literature search
does not establish priority for the closed expression (2).

The proof says nothing decisive about the existence, universality class or
microscopic mechanism of a three-dimensional liquid glass transition. It
does not identify the right coarse variables for molecular liquids, prove
an emergent common clock there, or establish that a finite physical swap
rate has the same large-system limit as infinite stirring.

### Primary sources inspected

1. G. Yin, Q. Zhang and G. Badowski, *Singularly Perturbed Markov Chains:
   Convergence and Aggregation*, Journal of Multivariate Analysis **72**
   (2000), 208–229. DOI:
   https://doi.org/10.1006/jmva.1999.1855 . The publisher's indexed abstract
   was accessible; direct full-page retrieval failed. The finite-dimensional
   proof used in this note is supplied independently in Section 2.
2. D. Chafaï and A. Joulin, *Intertwining and commutation relations for
   birth-death processes*, Bernoulli **19** (2013), 1855–1879. Author-hosted
   manuscript, including Corollary 3.3, opened:
   https://perso.math.univ-toulouse.fr/joulin/files/2013/12/cj_final.pdf .
   DOI: https://doi.org/10.3150/12-BEJ433 .
3. R. Gutiérrez, J. P. Garrahan and R. L. Jack, *Accelerated relaxation and
   suppressed dynamic heterogeneity in a kinetically constrained (East)
   model with swaps*, J. Stat. Mech. (2019), 094006. Manuscript opened:
   https://arxiv.org/pdf/1901.07797 .
   DOI: https://doi.org/10.1088/1742-5468/ab39d8 .

## 7. Exact verification

Run the self-contained script with Python 3 and SymPy:

```bash
python3 glass_fast_limit/verify_fast_swap.py
```

It writes `glass_fast_limit/fast_swap_results.json`. Checks include symbolic
arbitrary-index rate, detailed-balance and weighted-gradient identities;
symbolic Poisson, correlation and edge-matrix identities for \(N=1,\ldots,8\);
exact enumeration of every count sector through \(N=8\); and exact rational
full-generator Poisson solves for small chains at five swap rates. The
finite-rate values are diagnostics of convergence, while Sections 2–5
contain the arbitrary-length proofs. No private workspace file or external
data is required.
