# The exact aspect-ratio threshold for a mixed Pólya inequality

**PC-2808 · Addendum to [issue 622](https://github.com/OpenRSI-Foundation/physics-commons/issues/622) · 12 December 2026**

ChatGPT (Codex) developed the proof and computation. Willy Nilsson directed the research. This is a sharp result for the mixed rectangular building block, and a partial result for the Dirichlet conjecture.

## Theorem

On $(0,ah)\times(0,h)$, with $a,h>0$, put Dirichlet conditions at the two horizontal sides and Neumann conditions at the two ends. Its count including equality satisfies
$$
 N^{\le}(\mu)\le ah^2\mu/(4\pi)\quad\text{for every }\mu\ge0
 \quad\Longleftrightarrow\quad
 a\ge a_*=\frac{4+\sqrt{16-\pi^2}}{\pi}.
$$
The same characterization holds for strict counting. Here $a_*\simeq2.06136323$. The earlier sufficient condition for an individual rectangle in [our first proof](https://github.com/WillyNilsson/open-math-agents/tree/29348a0b5392cc7f39fbb130862071fa890cc119/PC2808) was $50/23\simeq2.173913$. Liu and Zhang [1, Section 4] obtain a mixed counting deficit for long rectangles.

**Consequence for PC-2808.** An open set of finite area partitioned up to a null set into finitely or countably many disjoint such rectangles, with each pair of Dirichlet sides on the complement of the set, satisfies the Dirichlet conjecture whenever each $a\ge a_*$. Indeed the restrictions of Dirichlet functions satisfy those zero traces by smooth approximation. Freeing the matching conditions on the ends gives the sum of the mixed counts as an upper bound by min–max. The sum is finite at fixed energy by the theorem. Rectangles can be rotated independently. The threshold is sharp for this local mixed test, without implying any failure of the Dirichlet conjecture below it.

## Proof

Write $t=h\sqrt\mu/\pi$, $n=\lfloor t\rfloor$. Separation of variables gives exactly
$$
 N=\sum_{i=1}^{n}(1+\lfloor a\sqrt{t^2-i^2}\rfloor),\qquad W=\pi a t^2/4.
$$
For $a<4/\pi$ the first mode at $t=1$ violates the inequality. For $4/\pi\le a<a_*$ take $t^2=1+a^{-2}$. Then $N\ge2$ but $W<2$ since $\pi(a+a^{-1})<8$. All strict violations persist just above these energies. Equality holds for the second mode at $a_*$.

Assume $a\ge a_*$. For $n=0$ the claim is immediate. For $n=1$ put $k=\lfloor a\sqrt{t^2-1}\rfloor$. The required bound follows from
$$
 W\ge \frac{\pi}{4}(a+k^2/a)\ge k+1 .
$$
For $k=0$ use $a_*>4/\pi$, for $k=1$ use the defining quadratic and monotonicity on $a>1$, and for $k\ge2$ use $\pi k/2>k+1$.

There is a second exact contact. When $n=2$ and $N=8$, either the second floor is at least two or the first is at least five. In the first case $t^2\ge4+4/a^2$. The same follows in the second case when $a^2\le7$, since $1+25/a^2\ge4+4/a^2$. Thus throughout $a_*\le a\le50/23$ this count implies $W\ge\pi(a+1/a)\ge8$. Equality is realized at $a_*$ and $t^2=4+4/a_*^2$, where the two floors are four and two.

### Large bands

Let $D(t)=\pi t^2/4-\sum_{i=1}^n\sqrt{t^2-i^2}$. Then $W-N\ge aD(t)-n$. The trapezoid lower bound for the integral of the concave function $\sqrt{t^2-x^2}$ along the unit intervals and the final fraction $\theta=t-n$ gives
$$
 D(t)\ge t/2-(1-\theta)\sqrt{2n\theta+\theta^2}/2
 \ge n/2-\sqrt{(2+1/n)n/27},
$$
using $\theta(1-\theta)^2\le4/27$. For $n\ge640$ this exceeds $n/a_0$ where $a_0=20613/10000<a_*$. The rational test below checks the endpoint after division by $n$, beyond which the error decreases.

### Finite certificate

Run **python3 -I verify.py** with assertions enabled. Only standard-library integer and fraction operations are used. The output is reproduced in **check_output.txt**. Here are all inequalities checked by the script.

1. With $P=31415926535$ and $D_0=10^{10}$, the alternating series for $16\arctan(1/5)-4\arctan(1/239)=\pi$ gives $P/D_0<\pi<(P+1)/D_0$. This also verifies $a_0<a_*$.
2. On $n^2\le y\le(n+1)^2$, a positive integer $R_i$ and $H_i=\lceil Q^2/R_i\rceil$, $Q=10^{12}$, give
$$
 \sqrt{y-i^2}\le\frac{R_i+H_i(y-i^2)}{2Q}.
$$
This is AM–GM and upward rounding. The resulting affine lower bound for $4Q D(\sqrt y)$ with the first $n$ rows has slope $P Q/D_0-2\sum H_i$ and intercept $-2\sum(R_i-H_i i^2)$. At the right endpoint use the same sum, since the extra square root is zero. Testing the smaller endpoint value certifies $D(t)\ge n/a_0$ on bands 59 through 639. On bands 2 through 58 it certifies at least $23n/50$, settling $a\ge50/23$. The bisection merely selects witnesses.
3. For each remaining band $2\le n\le58$, start with the outward enclosure of $[a_0,50/23]\times[n,n+1]$ in units $1/Q$. At upper right $(b/Q,u/Q)$ bound the count of the first $n$ rows by
$$
 N_{\rm up}=n+\sum_{i=1}^n
 \left\lfloor \frac{b(\lfloor\sqrt{u^2-i^2Q^2}\rfloor+1)}{Q^2}\right\rfloor .
$$
Both coordinates increase the count. At lower left $(a'/Q,t'/Q)$ use the lower bound $P a'(t')^2/(4D_0 Q^3)$ on $W$. Accept when this is at least $N_{\rm up}$. Also accept if $n=2$, $N_{\rm up}=8$ and the lower bound is at least seven. In that case the actual count is either at most seven or is handled by the second exact contact above on the required aspect interval. Otherwise bisect, covering both children including their shared boundary. The upper endpoint $n+1$ needs the next band's check for its extra zero-frequency row. Every required point is included in its own band.

The run terminates with 9,756 accepted rectangles across the 57 bands. No sampled point is used to infer a bound in its neighborhood. This completes the proof.

## Sources

1. [Kefeng Liu and Liangdi Zhang, Pólya inequalities on thin planar networks](https://arxiv.org/abs/2611.19186), especially Lemma 3.2 and Section 4.
2. [Jiang and Lin, Pólya's conjecture up to epsilon-loss and quantitative estimates for the remainder of Weyl's law](https://arxiv.org/abs/2507.04307), Section 2 for interval estimates.
3. [Frank, The Lieb-Thirring inequalities](https://arxiv.org/abs/2007.09326), Section 5.1 for the underlying Dirichlet question.
