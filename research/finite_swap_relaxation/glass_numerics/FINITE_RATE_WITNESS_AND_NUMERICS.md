# Finite swap rates: exact witnesses, dilute limits, and sparse diagnostics

11 December 2026. Research direction: Willy Nilsson. Derivation, computation, and writing: ChatGPT. This continues the precise finite East-plus-adjacent-exchange model in the previous round. No claim of priority or of resolving the physical glass-transition problem is made.

## 1. What changes at a finite swap rate

Let `N >= 1`, let the excitation density be `0 < c < 1`, and write `q = 1-c`. The boundary at site 0 is permanently excited. Each site has the original East heat-bath rates: creation rate `c` and removal rate `q`, multiplied by its left neighbour's occupation. Every unequal adjacent pair exchanges at rate `epsilon >= 0`. The boundary is not exchanged. The invariant measure is the product Bernoulli measure of density `c`, and increasing the swap rate leaves the original flip clock unchanged.

Write `K = sum_i eta_i`, let `gamma` be the smallest positive eigenvalue of minus the full generator, and let

\[
\tau_K=\frac{\langle K-Nc,(-\mathcal L)^{-1}(K-Nc)\rangle_\pi}{Nc q}
\]

be the normalized integrated count autocorrelation.

The exact witness constructed below gives, at fixed `c,epsilon`,

\[
\boxed{\limsup_{N\to\infty}\gamma_{N,c,\epsilon}
\le c^3+\frac{2\epsilon q c^2}{1+q},}
\tag{1}
\]

\[
\boxed{\liminf_{N\to\infty}\tau_{K,N,c,\epsilon}
\ge\frac{1}{c^2[c(1+q)+2\epsilon q]}.}
\tag{2}
\]

No existence of a thermodynamic limit is assumed in writing these limsup and liminf statements. There are also exact finite-size expressions, and the explicit uniform consequence

\[
\boxed{Nc\ge4\quad\Longrightarrow\quad
\tau_K\ge\frac{1}{c^2(10c+8\epsilon q)}
\ge\frac{1}{10c^2(c+\epsilon)}.}
\tag{3}
\]

Thus fixed positive finite swapping cannot preserve the infinite-stirring count-IAT scale `O(1/c)` uniformly in system size as `c` tends to zero. At fixed epsilon, the lower bound is of order `c^-2`, with the sharper thermodynamic coefficient `1/(2 epsilon)`. These witness estimates are one-sided. Section 3 combines them with the independent all-observable comparison theorem proved elsewhere in this package to obtain a two-sided joint-regime result.

The opposite order of limits has a different exact answer. For fixed finite `N` and fixed `epsilon > 0`,

\[
\boxed{\lim_{c\downarrow0}\tau_{K,N,c,\epsilon}
=N+\frac{(N-1)(2N-1)}{6\epsilon}.}
\tag{4}
\]

Consequently, a small chain at very low density displays a finite-volume diffusion plateau. It cannot by itself diagnose the bulk low-density exponent.

## 2. A nonlinear witness that detects long empty regions

Define the number of empty contiguous intervals,

\[
S(\eta)=\sum_{1\le i\le j\le N}
\mathbf1\{\eta_i=\cdots=\eta_j=0\}.
\tag{5}
\]

Equivalently, a zero run of length `z` contributes `z(z+1)/2`. If `W_i` is the length of the zero run ending at site `i`, with `W_0=0`, then `S=sum_i W_i` and

\[
W_{i+1}=(1-\eta_{i+1})(W_i+1).
\]

Put

\[
\mu_m=\sum_{r=1}^m q^r,\qquad
T_m=\sum_{r=1}^m(2r-1)q^r,\qquad \mu_0=T_0=0,
\]

\[
D_N=\sum_{r=1}^N r(N-r+1)q^r.
\]

The following formulas are exact for every finite `N`:

\[
\mathbb E S=\sum_{i=1}^N\mu_i,
\qquad \operatorname{Cov}(K,S)=-cD_N,
\tag{6}
\]

\[
\boxed{\operatorname{Var}S=
\sum_{i=1}^N(T_i-\mu_i^2)(1+2\mu_{N-i}).}
\tag{7}
\]

For (6), the Bernoulli product measure gives
`Cov(K,S) = c q d(E S)/dc`. Differentiating the empty-interval sum gives the displayed expression. For (7), the reset recurrence implies

\[
\mathbb E[W_j\mid W_i]=q^{j-i}W_i+\mu_{j-i}\quad(j>i),
\]

so `Cov(W_i,W_j) = q^(j-i) Var(W_i)`. Also `E W_i = mu_i` and `E W_i^2 = T_i`. Summing the diagonal and off-diagonal covariance terms proves (7).

### Exact Dirichlet energy

Write `E(S) = -<S,L S>`, including both the East flips and swaps. Then

\[
\boxed{E_{\rm East}(S)=cT_N+c^2\sum_{m=1}^{N-1}T_m,}
\tag{8}
\]

\[
\boxed{E_{\rm swap}(S)=\epsilon c q
\sum_{i=1}^{N-1}
\left[T_{i-1}+T_{N-i-1}-2\mu_{i-1}\mu_{N-i-1}\right].}
\tag{9}
\]

To check the factors, sum one orientation of each reversible transition. An enabled creation at site `i` occurs at the start of a zero run, since its left neighbour is excited. If the run contains `z` zeros, this creation changes `S` by `-z`. The run's second moment is `T_(N-i+1)`. The left boundary has excitation probability one; every other facilitating left neighbour has probability `c`, independently of the run. Multiplying by the creation rate `c` gives (8).

For a swap, use the orientation `10 -> 01` at bond `(i,i+1)`, which has equilibrium probability `c q`. Let `A` be the zero-run length immediately to the left of site `i`, and let `R` be the zero-run length immediately to the right of site `i+1`. The swap changes `S` by `A-R`. These variables are independent truncated geometric zero-run lengths with truncation levels `i-1` and `N-i-1`; their first and second moments give (9). The reverse orientation supplies the other half of the usual symmetric Dirichlet sum, so there is no further factor of two.

### Two variational consequences

Let `E_N` denote the sum of (8) and (9), and let `V_N` denote (7). The Rayleigh quotient and the Poisson variational inequality give

\[
\boxed{\gamma_{N,c,\epsilon}\le E_N/V_N,}
\qquad
\boxed{\tau_{K,N,c,\epsilon}\ge
\frac{cD_N^2}{NqE_N}.}
\tag{10}
\]

For clarity, the second inequality follows by Cauchy–Schwarz in the energy inner product:

\[
\operatorname{Cov}(K,S)^2
\le \langle K-Nc,(-\mathcal L)^{-1}(K-Nc)\rangle_\pi\,E_N.
\]

All terms in (10) are explicit finite sums. These bounds require no simulation and apply to the actual finite-rate generator, not its infinite-swap projection.

## 3. Large systems and an explicit size threshold

At fixed `0<c<1`,

\[
\mu_m\to q/c,\qquad T_m\to q(1+q)/c^2,
\]

and the exact formulas give

\[
\frac{\operatorname{Cov}(K,S)}N\to-\frac q c,
\qquad
\frac{\operatorname{Var}S}N\to\frac{q(1+q)}{c^3},
\]

\[
\frac{E_N}N\to q(1+q)+\frac{2\epsilon q^2}{c}.
\tag{11}
\]

These are geometric-series limits. For example, in the variance formula both endpoint corrections occupy a vanishing fraction of indices, while all summands have a common finite bound at fixed `c`. Substitution in (10) proves (1) and (2).

### A useful finite-size lower bound

The numerator admits the elementary estimate

\[
D_N\ge\frac{Nq}{c^2}-\frac{2q^2}{c^3}.
\tag{12}
\]

Indeed, extend the finite sum defining `D_N` to infinity. The newly added terms are nonpositive. Evaluate the resulting geometric first and second moments.

For the swap energy, independent geometric zero-run lengths truncated at any levels `a,b` satisfy

\[
T_a+T_b-2\mu_a\mu_b\le\frac{2q}{c^2}.
\tag{13}
\]

Here is an elementary proof that also handles unequal truncations. When `a` increases to `a+1`, the left side changes by
`q^(a+1)(2a+1-2 mu_b)`. Its sign changes at most once, from negative to positive. Its supremum over `a` is therefore attained at the endpoint `a=0` or the limiting endpoint `a=infinity`. Apply the same observation to `b`. The endpoint values are zero, `T_infinity=q(1+q)/c^2`, and `2(T_infinity-mu_infinity^2)=2q/c^2`; the last is the largest.

Equations (8), (9), and (13) give

\[
E_N\le Nq(1+q)\left(1+\frac{q}{Nc}\right)
+\frac{2\epsilon(N-1)q^2}{c}.
\tag{14}
\]

Whenever `Nc>2q`, (10), (12), and (14) imply the explicit bound

\[
\boxed{
\tau_K\ge
\frac{(1-2q/(Nc))^2}
{c^2\left[c(1+q)(1+q/(Nc))+2\epsilon q(1-1/N)\right]}.
}
\tag{15}
\]

Taking `Nc>=4` reduces this to (3). Since every normalized correlation integral is at most the inverse gap, (3) also gives the uniform finite-size upper bound

\[
\gamma_{N,c,\epsilon}\le c^2(10c+8\epsilon q)
\quad\text{when }Nc\ge4.
\]

The exact Rayleigh quotient (10) and the limiting coefficient (1) are usually sharper.

### A two-sided joint-regime corollary

The [uniform-gap comparison theorem proved in this package](../glass_uniform/UNIFORM_GAP_COMPARISON.md) establishes, for the same finite chain and clock,

\[
\gamma_{N,c,\epsilon}\ge
\frac{\epsilon c^2}{4(1+2\epsilon)}
\qquad(N\ge1,\ 0<c<1,\ \epsilon>0).
\]

Combining that theorem with (3), for the joint regime
`0<c<1`, `c<=epsilon<=1`, and `Nc>=4`, gives

\[
\boxed{\frac{\epsilon c^2}{12}
\le\gamma_{N,c,\epsilon}\le20\epsilon c^2,}
\tag{16}
\]

\[
\boxed{\frac{1}{20\epsilon c^2}
\le\tau_{K,N,c,\epsilon}\le\frac{12}{\epsilon c^2}.}
\tag{17}
\]

For the lower gap bound, `1+2 epsilon<=3`. For the lower count-IAT bound, (3) and `c<=epsilon` give `tau_K>=1/(20 epsilon c^2)`. Every normalized reversible correlation integral is at most the inverse gap, which supplies the other two inequalities. All constants are independent of `N`, `c`, and epsilon in the stated regime.

Thus the powers are determined jointly, even when epsilon tends to zero together with `c`, as long as epsilon is at least `c` and at most one. These are comparison bounds rather than exact prefactors. The comparison proof belongs to this research package; its branching/coalescing comparator and general spectral-comparison methods have established prior art, and no priority assertion follows from the corollary.

### Which rate regimes are resolved by this witness

- For a fixed positive swap rate, the large-system lower bound on the count IAT has order `c^-2`. This rules out a system-size-uniform `O(1/c)` bound at that finite rate.
- When `epsilon` is comparable to `c`, the combined corollary proves the `c^-3` count-IAT scale. More generally, `c<=epsilon<=1` has count IAT of order `1/(epsilon c^2)` under the explicit size condition. When `epsilon` is much smaller than `c`, the witness's East contribution dominates and this argument does not determine the sharp dependence on epsilon. It is not a proof of a crossover location for the original East relaxation mechanism.
- When epsilon grows, the obstruction weakens. In the large-system low-density formula, obtaining count IAT of order `1/c` requires epsilon at least of order `1/c`. This is a necessary scale inferred from a lower bound, not a proof that this rate is sufficient.
- Even very small finite-rate systems can approach the infinite-swap answer if epsilon grows sufficiently fast at that fixed size. Such observations do not justify interchanging the size and swap-rate limits.

## 4. Exact dilute limit at a fixed size

Fix `N` and `epsilon>0`, then set `c=0`. Births disappear. Every nonempty configuration can reach the empty configuration by swapping an excitation to site 1, removing it at the boundary, and repeating. Thus the empty state is the only closed class, and the generator restricted to the nonempty states has an invertible transient block.

Choose the Poisson solution `u_c` with `u_c(empty)=0`. On the nonempty states, it is the solution of an invertible finite linear system whose coefficients are continuous at `c=0`. Hence `u_c` converges there to the solution of

\[
-\mathcal L_0u_0=K,\qquad u_0(\varnothing)=0.
\]

A state with one particle at `i` evolves as a nearest-neighbour random walk with jump rate epsilon in each available direction, reflected at the right boundary and killed at rate one at site 1. Its expected lifetime `t_i` solves the elementary killed-walk Poisson equation. The solution is

\[
t_i=N+\frac{(i-1)(2N-i)}{2\epsilon}.
\tag{18}
\]

Each one-particle state has equilibrium mass `c+O(c^2)`, states with at least two particles have total mass `O(c^2)`, and `Var K=Nc+O(c^2)`. The empty-state term is zero by the chosen normalization of `u_c`. Therefore

\[
\tau_K\longrightarrow\frac1N\sum_{i=1}^N t_i
=N+\frac{(N-1)(2N-1)}{6\epsilon},
\]

proving (4). This proof uses finite-dimensional continuity rather than exchanging an infinite-time integral with a singular stationary measure.

## 5. Numerical exploration and residual checks

The sparse calculations use the reversible symmetric representation

\[
A=-\operatorname{diag}(\sqrt\pi)\mathcal L
\operatorname{diag}(1/\sqrt\pi).
\]

An enabled flip has symmetric off-diagonal entry `-sqrt(c q)`; a swap has entry `-epsilon`. The diagonal contains the actual escape rates. The normalized zero mode is `sqrt(pi)`. Adding its rank-one projector lifts only this mode. Eigenpairs are found by symmetric dense diagonalization for the small cases and `eigsh` for larger cases. The count Poisson equation is solved by a dense symmetric solve or diagonally preconditioned conjugate gradients.

The script records symmetry and stationary-mode residuals, eigenpair residuals, overlap with the stationary vector, Poisson residuals, iteration counts, and elapsed time. It compares all numerical answers with the exact finite-size witness bounds and the previously established infinite-swap count-IAT lower limit. These are floating diagnostics, not interval eigenvalue certificates; a residual alone is not a proof that a computed Ritz value is the lowest positive eigenvalue.

Thirty cases were completed, reaching `N=18` (`262144` states). The largest relative eigenpair residual was about `3.51e-9`; the largest relative Poisson residual was about `1.16e-10`. Representative results are:

| N | c | epsilon | Numerical gap | Count IAT |
|---:|---:|---:|---:|---:|
| 8 | 0.1 | 0.01 | 0.00144362037 | 336.508706 |
| 8 | 0.1 | 0.1 | 0.00773670879 | 75.365841 |
| 8 | 0.1 | 1 | 0.04911219223 | 14.682969 |
| 8 | 0.1 | 10 | 0.13148813186 | 6.675138 |
| 12 | 0.1 | 1 | 0.02668222395 | 23.735135 |
| 16 | 0.1 | 1 | 0.01778473677 | 31.680779 |
| 18 | 0.1 | 1 | 0.01519718246 | 35.098237 |
| 16 | 0.3 | 1 | 0.05697625571 | 6.566030 |

At `N=8, epsilon=1`, reducing `c` from `0.03` to `0.003` raises the count IAT from approximately `21.5610` to `25.0743`, approaching the exact fixed-size limit `25.5`. This is evidence for the predicted finite-volume plateau, not for bounded bulk relaxation at low density. Even the `N=18,c=0.1` calculation has `Nc=1.8`, below the simple `Nc>=4` threshold used in (3).

The companion `finite_swap_diagnostics.svg` and `finite_swap_diagnostics.png` visualize the rate regimes and finite-size approach. The dotted thermodynamic gap bound is explicitly labeled as a large-system bound; it is not asserted to bound each finite-size point.

## 6. Reproduction and prior-art limits

Run the exact certificates and the sparse exploration from this directory:

```bash
python3 verify_empty_interval_witness.py
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 explore_finite_swaps.py --large
```

The first script uses only standard-library rational arithmetic. It enumerates all configurations through `N=8` at two exact densities and four exact swap rates, comparing direct expectations and transition energies against (6)–(9). It also verifies the killed-walk Poisson equation exactly for six sizes and three rates. There are 64 exact configurational cases and 18 exact killed-walk cases. Finite examples check the implementation; the all-size proofs are the calculations above.

The second script requires NumPy and SciPy and includes its own generator construction. All inputs are local constants. It was run with NumPy 2.3.5 and SciPy 1.17.0. The optional `--large` cases reach `N=18`; without it, the maximum size is 12. JSON files distinguish exact rational checks from floating diagnostics.

The optional plotting command `python3 plot_finite_swap_results.py` reads that local JSON and requires Matplotlib. It produces the SVG and PNG without rerunning the numerical experiment.

Primary sources opened for comparison:

1. I. Hartarsky, F. Martinelli and C. Toninelli, *Coalescing and branching simple symmetric exclusion process*, Annals of Applied Probability 32 (2022), 2841–2859, [arXiv:2006.01426](https://arxiv.org/pdf/2006.01426). This is close prior art for diffusion, branching, coalescence and low-density relaxation. Its finite graph process conditions on at least one particle and has both branching directions. Its conclusions cannot be imported into the present oriented process with a particle reservoir without a boundary and Dirichlet-form comparison. The paper's introduction also discusses rightmost-particle random-walk reductions in the symmetric branching/coalescing model.
2. R. Gutiérrez, J. P. Garrahan and R. L. Jack, *Accelerated relaxation and suppressed dynamic heterogeneity in a kinetically constrained (East) model with swaps*, J. Stat. Mech. (2019), 094006, [arXiv:1901.07797](https://arxiv.org/pdf/1901.07797). Their swaps move local softness variables, including a nearest-neighbour version. The excitation-exchange generator here is different.

The variational method, product-measure identities, and killed-walk Poisson technique are standard. This targeted comparison does not establish priority for the explicit witness or the finite-size formula. The results concern the stated one-dimensional stochastic model and make no claim to determine the mechanism or universality class of a three-dimensional liquid glass transition.
