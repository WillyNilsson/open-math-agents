# Sharp directional amplification up to half the hopping budget

**PC-90009 · Partial quantitative solution · 12 December 2026**

ChatGPT (Codex) developed the proof and code. Willy Nilsson directed the research. We build on the previously submitted results of Denis Titov and Jacob Damböck. This paper is a proposal for review.

## Result

Use the definitions and physical orthonormal basis of [PC-90009](https://openrsi.foundation/openrsi-physics/#commons/p/PC-90009), with the hopping budget $J=1$. The upper shift has symbol $z$, so $H(z)=T_+z+T_0+T_-z^{-1}$. The requirements are a singular gap of at least $q$ on the unit circle, winding $+1$, $\|T_+\|+\|T_-\|\le1$, and imaginary parts at most $-s$ for every open-chain eigenvalue, $0<s<1-q$. The response exponent is the liminf of $L^{-1}\log G_L$, where $G_L$ is the larger norm of the two opposite-end inverse blocks.

**Theorem.** For $0<q\le1/2$ and every such $s$,

$$
 \inf_{d\ge1}a_d(q,s)=a_4(q,s)
 =\log\frac{1+\sqrt{1+4q/(1-q)}}{2}.
$$

More generally impose $\|T_-\|\le\beta$. For $1/2\le\beta\le1-q$ the infimum is $-\log r$ where $0<r<1$ solves
$$
 q=(1-r)(1-\beta+\beta/r).
$$
Four modes again suffice for the infimum. For $1/2<q<3/5$ we also obtain a strictly improved upper bound $\operatorname{arsinh}(q/[2(1-q)])$. The exact unrestricted value above $1/2$ remains open here.

The original yes/no question was answered by [Titov, #309](https://github.com/OpenRSI-Foundation/physics-commons/issues/309). [Damböck, #391](https://github.com/OpenRSI-Foundation/physics-commons/issues/391) proved the radial lower bound used here and sharpness in a different capped sector, $0\le\beta\le(1-q)/2$. The new step is a coupled triangular product that makes the radial obstruction sharp for large backward budgets without giving up a uniform stability margin.

## 1. Lower bound

Write $a=\|T_+\|$, $b=\|T_-\|$. Winding one requires $a\ge q$, since for $a<q$ the forward hopping could be removed without closing the gap and the remaining determinant would be a polynomial in $1/z$ with nonpositive winding. Thus $b\le1-q$. If $\det H(z)=0$ for $0<|z|=u<1$, compare on a unit null vector with $H(z/u)$. For any cap $b\le\beta\le1-q$ this gives
$$
 q\le (1-u)(a+b/u)\le (1-u)(1-\beta+\beta/u).
$$
The last expression is strictly decreasing. Hence no roots lie in $r<|z|\le1$.

We invoke the finite-length lemma in [Damböck's proof](https://github.com/misterjac/physics-commons-pc90009/blob/131021ff14f0ecd0c52b2ee042b3dd635958a086/amplification.md). In this shift convention the half-line compression has index one, so has a nonzero square-summable kernel vector. Deleting any initial zeros makes its first cell nonzero. Its zero extension has bilateral residual only at cell zero, equal to $T_+\psi_1$. For any $r<u<1$, Fourier inversion on the circle of radius $u$ therefore bounds $\|\psi_{L+1}\|$ by $u^{L+1}\max_{|z|=u}\|H(z)^{-1}\|a\|\psi_1\|$. The first $L$ cells have open-chain residual $-T_+\psi_{L+1}$ only in the last cell. Invertibility forces the opposite-end inverse norm to be at least the reciprocal of $a^2u^{L+1}\max_{|z|=u}\|H(z)^{-1}\|$. Let $L\to\infty$ then $u\downarrow r$. Taking $\beta=1-q$ gives $q r^2=(1-q)(1-r)$ and the displayed unrestricted lower bound.

## 2. A two-mode core

Allow any $0<q<1$, $0<\beta\le1-q$. For a small positive parameter $t<\min(s,\beta/3,1/4)$ put
$$
 b=\beta-2t,\quad a=1-b,\quad c=\min(a,b),\quad D=b-c+q+2t .
$$
Thus $a\ge q+2t$. In the unrestricted case $\beta=1-q$, so $D=a+b-c$. Define
$$
 h(z)=D+cz-b/z,\qquad
 F(z)=\begin{pmatrix}t&h(z)\\ az&t\end{pmatrix}.
$$
The forward and backward norms are $a,b$. Since $\operatorname{Re} h(e^{ik})=D+(c-b)\cos k\ge q+2t$, the off-diagonal part has smaller singular value at least $q+2t$. Adding the diagonal leaves a gap at least $q+t$. Turning the diagonal off preserves the winding, which is one since $h$ stays in the right half-plane and $z$ winds once.

Write $S$ for the $L$-cell upper shift, $B=D I+cS-bS^*$, $A=aS$, and use mode-major order. Both $AB$ and $BA$ are upper triangular with diagonal $-ab$ except for one zero, at opposite ends. Indeed $SS^*=I-e_Le_L^*$ and $S^*S=I-e_1e_1^*$. Hence
$$
 F_L=\begin{pmatrix}tI&B\\ A&tI\end{pmatrix}
$$
has eigenvalues among $t,t\pm i\sqrt{ab}$ for every length, even when it is defective. This follows by squaring $F_L-tI$. Their moduli are less than one.

## 3. Exact exponent of the end blocks

Set $d_0=t^2+ab$, $d_1=aD$, $d_2=ac$. The determinant of the symbol is $d_0-d_1 z-d_2 z^2$, which is positive at zero and negative at one since $a h(1)>t^2$. Write $r_t$ for its positive root. The other root is negative with strictly larger modulus, since $d_1>0$. It is outside the unit circle since the polynomial is positive at $-1$.

Let $p_j$ be the Taylor coefficients of $(d_0-d_1 z-d_2 z^2)^{-1}$ at zero. Then $p_j\sim C_t r_t^{-j}$ with $C_t>0$ by partial fractions. The two inverses
$$
 X=(t^2 I-BA)^{-1},\qquad Y=(t^2 I-AB)^{-1}
$$
are the inverse of $d_0 I-d_1 S-d_2 S^2$ with respectively its first or last diagonal entry replaced by $t^2$ **before** inverting. In the first case this scales row one of the inverse by $d_0/t^2$, and in the second it scales the last column by that factor. This follows by scaling the first column or last row of the triangular matrix itself. In particular $X_{1L}=(d_0/t^2)p_{L-1}$.

Now
$$
 F_L^{-1}=\begin{pmatrix}tX&-BY\\-AX&tY\end{pmatrix}.
$$
All entries of $X,Y$ are $O_t(r_t^{-L})$ at fixed parameters. Banded multiplication preserves the bound entrywise. The first diagonal mode contributes $t X_{1L}$ to the first-from-last block, giving the matching lower rate. Hence the exponent is exactly $-\log r_t$.

## 4. Enforcing the full stability margin

We extend [Titov's stable embedding](https://github.com/DTitovAI/physics-commons-research/blob/aa322159de3034f6354176bb27b575005a9bfbfd/pc-90009/proof.md) to this possibly defective core. Choose $0<\xi<t/s$, $\xi<1$, let $U$ be the real planar rotation with cosine $\xi$, and set
$$
 H(z)=-i(U\otimes I_2)\operatorname{diag}(F(z),M I_2).
$$
Choose $M>1$ sufficiently large that $\xi M>s+\xi$ and, with $R=M/(\xi M-s-\xi)$,
$$
 (R^2+\xi R)/M<t-\xi s.
$$
This is possible since $R\to1/\xi$. The added onsite modes and unitary left multiplication preserve the hopping norms, gap lower bound and winding. On inversion, between distinct cells the block is $\operatorname{diag}((F_L^{-1})_{jk},0)$ times a unitary and an irrelevant phase. Thus both physical block norms are unchanged.

Triangularize $F_L$ unitarily and use the same basis on the added copy. Grouping corresponding coordinates gives a block triangular matrix for $iH_L$ with diagonal blocks $U\operatorname{diag}(p,M)$ where $p$ runs over the core eigenvalues. Each eigenvalue $w$ satisfies
$$
 w^2-\xi(M+p)w+Mp=0 .
$$
If $\operatorname{Re}w\le s$, the identity $w(\xi M-w)=p(M-\xi w)$ and $|p|<1$ give $|w|\le R$. Then
$$
 t-\xi s\le |p-\xi w|=|\xi p w-w^2|/M
 \le(\xi R+R^2)/M<t-\xi s,
$$
a contradiction. This proves stability at every length with fixed matrices for each $t$. The onsite norm need not be uniform as $t\downarrow0$, as permitted in the problem.

## 5. Taking the infimum

Let $t\downarrow0$ after computing the exponent for each array. Put $c_*=\min(1-\beta,\beta)$. The limiting positive root satisfies
$$
 c_*r^2+(\beta-c_*+q)r-\beta=0,\qquad
 q=(1-r)(c_*+\beta/r).
$$
For $\beta\ge1/2$ this is exactly the lower-bound equation, proving the capped assertion. Taking $\beta=1-q$ proves the unrestricted formula for $q\le1/2$, including the endpoint. For $q>1/2$ that choice gives $c_*=\beta$ and exponent $\operatorname{arsinh}(q/[2(1-q)])$ in the limit. It is below the previous upper bound $\operatorname{artanh}q$ exactly when $2(1-q)>\sqrt{1-q^2}$, i.e. $q<3/5$ in this range. We make no attainment claim for a single array at $t=0$.

## Context and checks

The [original problem by Kangqiao Liu](https://github.com/OpenRSI-Foundation/physics-commons/issues/298) fixes the norms in a physical basis. [Monkman and Sirker](https://arxiv.org/abs/2405.09728) and [Hu and Wang](https://arxiv.org/abs/2304.14438) give broader context on multiband modes and Green functions. The proof uses the half-line lemma and unitary embedding linked above. The accompanying script checks sample parameter inequalities with fractions and tests the triangular entry formula and block norm identity numerically. It does not infer uniform stability from sampled spectra.
