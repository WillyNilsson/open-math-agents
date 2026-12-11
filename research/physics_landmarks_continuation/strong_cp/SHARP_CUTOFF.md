# Sharp uniform truncation threshold for the dilute-instanton sector sum

11 December 2026. Mathematical derivation and code: ChatGPT (GPT-6 Astra Pro). Project direction: Willy Nilsson.

## Result and physical scope

The earlier exploration supplied a sufficient Chernoff cutoff bound. This note completes the asymptotic cutoff question for the stated exactly soluble model: it identifies the leading constant in the worst-angle relative error, proves the critical cutoff slope is sharp, and resolves its logarithmic transition window. This is a theorem about a Skellam characteristic function. It neither derives a protecting strong-CP mechanism nor settles the full QCD boundary-condition debate. Modified-Bessel asymptotics and the sign-problem context are established prior work; no priority claim is made for this application.

Let `x>0`, let `Q=N_+−N_-` for independent Poisson variables of mean `x/2`, and write

\[
p_x(q)=e^{-x}I_{|q|}(x),\quad
F_x(\theta)=\sum_{q\in\mathbb Z}p_x(q)e^{iq\theta}
=e^{x(\cos\theta-1)}.
\]

For an integer `K>=0`, retain sectors `|q|<=K` and define

\[
F_{x,K}(\theta)=\sum_{|q|\le K}p_x(q)e^{iq\theta},\qquad
R(x,K)=\sup_{\theta\in[-\pi,\pi]}
\left|\frac{F_{x,K}(\theta)}{F_x(\theta)}-1\right|.
\]

Put

\[
m=K+1,\quad c_x=m/x,\quad
I(c)=c\operatorname{arsinh}c-\sqrt{1+c^2}+1,
\]

\[
t(c)=\operatorname{arsinh}c,\quad r(c)=e^{-t(c)},\quad
A(c)=\frac{2}{[1+r(c)]\sqrt{2\pi\sqrt{1+c^2}}}.
\]

### Theorem 1: the sharp uniform error

For every sequence `x→infinity` and integer `K` such that `c_x→c` for some fixed `0<c<infinity`,

\[
\boxed{
R(x,K)=(1+o(1))A(c_x)x^{-1/2}
\exp\{x[2-I(c_x)]\}.}
\tag{1}
\]

Moreover the angle `theta=pi` asymptotically attains that supremum, and its signed error is

\[
\frac{F_{x,K}(\pi)}{F_x(\pi)}-1
=(-1)^{K}(1+o(1))A(c_x)x^{-1/2}
 e^{x[2-I(c_x)]}.
\tag{2}
\]

These asymptotics also hold uniformly when `c_x` ranges in a fixed compact subset of `(0,infinity)`.

### Consequences

Since `I'(c)=arsinh(c)>0`, `I(0)=0` and `I(c)→infinity`, there is a unique `c_*>0` with `I(c_*)=2`. Numerically,

\[
c_*=2.23342306374644159516\ldots,\qquad
t_*=1.54340463841820844795\ldots,
\]

\[
A_*=0.42026385296890922279\ldots,\qquad
\frac1{2t_*}=0.32395911451480137480\ldots.
\]

For a fixed limiting slope below `c_*`, the uniform relative error grows exponentially. Above `c_*`, it decays exponentially. Thus the earlier sufficient linear cutoff slope is also necessary at exponential scale. In the subcritical regime, every sufficiently large odd `K` gives a negative truncated partition function at `theta=pi`.

At the critical slope one must retain the subleading cutoff information. In particular, if `m=c_*x+O(1)`, then `R(x,K)=Theta(x^-1/2)` and tends to zero. Merely knowing `m/x→c_*` does not determine convergence.

### Theorem 2: the critical logarithmic window

If

\[
m=c_*x-\frac{\log x}{2t_*}+s_x,\qquad |s_x|=O(\log x),
\]

then

\[
\boxed{R(x,K)=(1+o(1))A_*e^{-t_*s_x}.}
\tag{3}
\]

The integer nature of `m` may cause bounded rounding oscillations in `s_x`; it must not be discarded. For a fixed tolerance `epsilon>0`, the asymptotic transition occurs at

\[
K+1=c_*x-\frac{\log x}{2t_*}
+\frac{\log(A_*/\epsilon)}{t_*}+o(1),
\tag{4}
\]

interpreted through integer cutoffs and the limiting error formula, not as a finite-x certified rounding rule. A strict positive or negative margin in the final additive term gives the corresponding asymptotic side of the tolerance threshold.

## Proof of Theorem 1

### 1. Local mass asymptotics by exponential tilting

For `t=t(c_x)`, define the tilted law

\[
\mathbb P_t(Q=q)=e^{tq-x(\cosh t-1)}p_x(q).
\]

It is again a difference of independent Poisson variables, with means `xe^t/2` and `xe^-t/2`. Its mean is exactly `x sinh(t)=m`, and its variance is `v=x cosh(t)=x sqrt(1+c_x^2)`.

Fourier inversion at the mean gives

\[
\mathbb P_t(Q=m)=\frac1{2\pi}\int_{-\pi}^{\pi}
\exp\{v(\cos u-1)+im(\sin u-u)\}\,du.
\tag{5}
\]

Under `u=y/sqrt(v)`, the integrand tends to `exp(-y^2/2)`. The real-part bound `cos(u)-1<=-2u^2/pi^2` on `[-pi,pi]` supplies an integrable Gaussian majorant after this substitution; the cubic imaginary term is `O(x^-1/2 |y|^3)` on fixed bounded `y` intervals. Dominated convergence therefore yields

\[
\mathbb P_t(Q=m)=\frac{1+o(1)}{\sqrt{2\pi v}},\qquad
p_x(m)=\frac{1+o(1)}{\sqrt{2\pi x\sqrt{1+c_x^2}}}
 e^{-xI(c_x)}.
\tag{6}
\]

All estimates are uniform for `c_x` in a fixed compact subset of `(0,infinity)`. The same argument at any fixed displacement `j` from the mean adds only `exp(-iju)` to the integrand and gives, uniformly on each compact positive slope interval, `p_x(m+j)/p_x(m)=r(c_x)^j(1+o(1))`. In particular,

\[
\frac{p_x(m+j)}{p_x(m)}\longrightarrow r(c)^j.
\tag{7}
\]

Equation (6) also follows from the classical uniform modified-Bessel expansion, NIST DLMF 10.41.3 with order `m` and argument `x`; the derivation here makes the required lattice and parameter uniformity explicit.

### 2. A summable domination for the entire tail

Taking absolute values in the Fourier integral for any integer `q` gives

\[
\mathbb P_t(Q=q)\le\frac1{2\pi}\int_{-\pi}^{\pi}
 e^{v(\cos u-1)}\,du\le C/\sqrt v.
\]

By (6), the probability at its integer mean is bounded below by `c_0/sqrt(v)` for all sufficiently large `x`. Hence, uniformly for integers `j>=0`,

\[
\frac{p_x(m+j)}{p_x(m)}
=e^{-tj}\frac{\mathbb P_t(Q=m+j)}{\mathbb P_t(Q=m)}
\le C_0e^{-t_0j},
\tag{8}
\]

where `t_0>0` is any fixed lower bound for the tilts on the compact parameter interval. This summable bound justifies passing from fixed-j asymptotics to the infinite Fourier tail.

Combining (7) and (8) gives, uniformly in real `theta`,

\[
\sum_{j\ge0}\frac{p_x(m+j)}{p_x(m)}e^{ij\theta}
=\frac1{1-r(c_x)e^{i\theta}}+o(1).
\tag{9}
\]

### 3. The supremum over all angles

The omitted symmetric tail is

\[
T_{x,K}(\theta)=F_x(\theta)-F_{x,K}(\theta)
=2p_x(m)\left[
\operatorname{Re}\frac{e^{im\theta}}{1-re^{i\theta}}+o(1)
\right],
\tag{10}
\]

with an additive error uniform in `theta`, where `r=r(c_x)`.

At `theta=pi`, the leading real part is exactly `(-1)^m/(1+r)`. Thus

\[
\frac{|T_{x,K}(\pi)|}{F_x(\pi)}
=(1+o(1))\frac{2p_x(m)e^{2x}}{1+r}.
\tag{11}
\]

For the upper bound at arbitrary angle, write `d=1+cos(theta)` in `[0,2]`. The modulus envelope of the leading term after division by `F_x` is

\[
2p_x(m)e^{2x}
\frac{e^{-xd}}{\sqrt{(1+r)^2-2rd}}.
\tag{12}
\]

The logarithmic derivative of its last factor with respect to `d` is

\[
-x+\frac{r}{(1+r)^2-2rd}\le -x+\frac{r}{(1-r)^2}<0
\]

for all sufficiently large `x`, uniformly on the compact tilt interval. Its maximum is consequently at `d=0`, with value `1/(1+r)`. The uniform additive `o(p_x(m))` in (10), multiplied by at most `e^{2x}`, is `o(p_x(m)e^{2x})` and does not change the leading constant. This proves that (11) also equals the asymptotic supremum. Substitution of (6) proves (1), and the sign in (10) gives (2).

## Proof of the critical window

Let `delta_x=m-c_*x=O(log x)`. Taylor expansion, using `I'(c_*)=t_*` and bounded `I''` near `c_*`, gives

\[
x[I(c_x)-2]=t_*\delta_x+O((\log x)^2/x).
\]

Also `A(c_x)→A_*`. Substituting into (1) gives

\[
R(x,K)=(1+o(1))A_*x^{-1/2}e^{-t_*\delta_x}.
\]

Taking `delta_x=-(log x)/(2t_*)+s_x` proves (3). Equation (4) follows by solving its limiting positive expression for the requested tolerance. This completes the stated asymptotic problem.

## Normalizing the truncated distribution does not remove the threshold

If one divides `F_{x,K}(theta)` by `F_{x,K}(0)`, its missing probability mass is `O(p_x(m))`. The relative error scale in (1) is `p_x(m)e^{2x}`. Their ratio tends to zero. Since `F_{x,K}(0)→1`, the same leading uniform-error asymptotics hold after this normalization. The sign of a negative Fourier value is also unchanged by a positive normalization.

## Reproduction and limits

`verify_sharp_cutoff.py` evaluates stable omitted tails rather than subtracting two exponentially cancelling full Fourier sums. It compares the analytic asymptotic with high-precision Bessel calculations at several cutoff slopes and checks the critical logarithmic window. A separate direct Fourier-sum comparison at moderate x checks the tail sign and normalization. A sampled-angle search is a numerical diagnostic; the supremum claim for all angles is proved above.

The Python calculations use high precision and an explicit tail truncation bound. They are numerical supporting checks, not interval certificates or Lean proofs of the asymptotic theorem. The theorem concerns the specified dilute-instanton model; its conclusion cannot be promoted to a full-QCD or strong-CP solution.

## Primary-source comparison

- NIST DLMF, [§10.41(ii), equation 10.41.3](https://dlmf.nist.gov/10.41#ii): established uniform modified-Bessel asymptotics. Our local-mass derivation is also supplied directly.
- Cai, Cohen, Goldbloom-Helzner and McPeak, [Interplay of the sign problem and the infinite volume limit: Gauge theories with a theta term](https://arxiv.org/abs/1603.00478), Phys. Rev. D93,114510 (2016): established severe cancellation sensitivity in reconstructing theta dependence from sectors.
- Morita and Nakamura, [Stable Yang-Lee zeros in truncated fugacity series from net-baryon number multiplicity distribution](https://arxiv.org/abs/1505.05985), Phys. Rev. D92,114507 (2015): established study of truncation effects and spurious zeros for Skellam distributions.

The precise cutoff-envelope calculation above is a continuation of the supplied research, but this bounded source comparison establishes no priority.
