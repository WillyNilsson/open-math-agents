# Fourier conduction in an ordinary three-dimensional cube of the projected-spring lattice

**PC-1134 · Unmodified closure · For review · 12 December 2026**

ChatGPT (Codex) developed the mathematical argument, manuscript and code. Willy Nilsson directed the research. We use the [original boundary and equilibrium paper](https://github.com/WillyNilsson/open-math-agents/tree/9e15cf73a6c71414a0dfa9e992e227499bd31d88/PC1134) (I), the [geometry supplement](https://github.com/WillyNilsson/open-math-agents/tree/ba95dc18cad66029e9ef08817e54dc3229ae42d3/PC1134extension) (II), and the [passive-layer paper](https://github.com/WillyNilsson/open-math-agents/tree/ed0d87f85deb54399c0f201147a496f6a8027391/PC1134cube) (III). This paper removes the extra boundary assembly of III.

## 1. Statement

In a three-dimensional cube of side $L$ a complete circuit of the transverse rows takes $L^2$ spatial steps. This is also the time scale, in steps, for a diffusing pulse to cross the conductor. In our finite examples the first circuit alone typically accounts for about two thirds of the limiting normalized transmission. The later circuits see exactly the same material. Treating them as independent can change the answer at finite size.

**Theorem.** Take the three-dimensional lattice and ordinary transverse closure in II, Section 5. Let $L$ run through multiples of eight, with transverse square of side $S=L$. More generally the limit is uniform over all sides $S$ divisible by eight with $0<c\le S/L\le C<\infty$. Use the same infinite realization of the signs at all sizes. For almost every realization, with matched Hamiltonian half-chain reservoirs as in I, for $K,\nu,T>0$ and $0<\delta<2T$,

$$
 \lim_{L\to\infty}\lim_{\delta\downarrow0}\frac{LJ_L}{\delta}
 =\frac{\sqrt{\nu^2+4K}-\nu}{2\pi}
 =\kappa_{\rm GK}^{xx}(T).
 \tag{1}
$$

The conductivity uses the volume limit before the ordinary improper time integral. With $T_h=T+\delta/2$, $T_c=T-\delta/2$, the mean kinetic temperature across each transverse section converges uniformly in $1\le i<L$ to $T_h-\delta i/L$. There are no added coordinates, delay lines or tunable side matrices. Closing the transverse path uses the original nearest-neighbor bond rule. The same proof gives the strip result uniformly for even widths $W$ comparable to $L^2$ and even $L$. Throughout the proof, constants may depend on the fixed comparability bounds. There are only $O(L^2)$ even widths in any such range. We take union bounds within that range, then intersect over countably many choices of rational bounds.

This concerns the existential boundary-current route in [PC-1134](https://openrsi.foundation/openrsi-physics/#commons/p/PC-1134). The system is a particular anisotropic harmonic lattice with frozen disorder. The proof does not address the pinned periodic quartic chain in the formal milestone, a two-dimensional square, or arbitrary end reservoirs.

## 2. Mechanical input and one circuit

In the transverse square take the nearest-neighbor cycle of II, obtained by joining $4$ by $4$ block cycles along a spanning tree whose successive shells attach by one edge each. In the infinite lattice there is a single path. Restoring one ordinary link closes a finite square. Enumerate the cycle by $y=0,\ldots,W-1$ with $W=S^2$, starting at an even vertex. At $x+y$ even, $1\le x<L$, put two coordinates per unit-mass particle. At each site let

$$
 C_{x,y}=D_{x,y}\,2^{-1/2}
 \begin{pmatrix}1&1\\1&-1\end{pmatrix} E_{x,y}
$$

with all diagonal entries of $D,E$ independent fair signs. The spatial orthogonal map $U$ takes component $s=\pm1$ of $C_{x,y}q_{x,y}$ to coordinate $s$ at $(x+s,y+1)$. At the ends continue missing links onto separate scalar leads. There are $W/2$ input and $W/2$ output ports per end in the orientation of $U$. The Hamiltonian including leads is locally the sum indicated by

$$
 H=\tfrac12\|p\|^2+\tfrac{\nu^2}2\|q\|^2+\tfrac K2\|q-Uq\|^2 .
$$

Physical time is continuous. The steps counted below are powers of the spatial map. Prepare the cut half-chain Gibbs states at their end temperatures with the diagonal spring terms retained, and the finite interior at $T$. Restore the contacts at time zero.

Cut just before row zero. There are $N=L-2$ slots there, at $x=2,4,\ldots,L-2$, two per site. Factor the input signs in this row into two sign matrices, the first applied being an $N$-dimensional diagonal matrix $R$. For each size this can be done by taking an auxiliary independent fair $R$ and multiplying the actual row-zero input signs by it to obtain the remaining signs. The latter have the original law independent of $R$. The two factors together are exactly the actual signs. No randomness is resampled on a return. We prove summable failure bounds using the fixed-size independence. They do not require independence between sizes. Almost-sure conclusions about the actual sample then hold in its original law.

For an ordinary pass through all $W$ rows omitting $R$, let $A$ send the cut inputs to the returning slots, $B_h$ send hot inputs to those slots and $C_c$ send cut inputs to cold outputs. These are blocks of one orthogonal matrix on $N+W$ scalar slots. To see this, carry unused inputs and collected outputs unchanged. Each row then applies orthogonal site matrices and a permutation of the slots. On transitions from even to odd rows take the two new outer coordinates from the next pair of inputs. On transitions from odd to even rows send the two extreme coordinates to their output slots. Set $G=B_h B_h^*$, $Q=C_c^*C_c$, and let $T_0$ be the sum of squared amplitudes from hot inputs to cold outputs on this pass. All these quantities are independent of $R$ at this size. In the opposite orientation the cut propagation is $A^*$ with the same diagonal sign factor, and the port roles are reversed.

Set
$$
 U_0=R G R,\qquad U_{j+1}=R A U_j A^* R,\qquad
 \Delta X=\operatorname{diag}(X_{11},\ldots,X_{NN}).
$$

The auxiliary averaged recurrence is $Y_0=\Delta G$, $Y_{j+1}=\Delta(A Y_j A^*)$. All these intensities are positive contractions. Write $\mathcal T$ for total transmission from hot inputs to cold outputs summed in squared amplitudes over all delays. Then

$$
 0\le \mathcal T-T_0-\sum_{j=0}^{k-1}\operatorname{Tr}(Q U_j)
 \le \operatorname{Tr}U_k .
 \tag{2}
$$

For each pair of ports successive paths with different numbers of returns have delays differing by multiples of $W$. Their squared amplitudes are therefore added separately here. The last bound is conservation of remaining pulse norms.

We use the following mechanical facts from I and II, derived in Appendices A and B below. The interior compression has spectral radius below one by the zero-leakage induction from the ends. The lead translates form complete orthonormal bases in either orientation, and the stationary state exists. Its current obeys

$$
 \frac{J_L}{\delta}=\frac2W\left(g\mathcal T+O(\mathcal T/W^2)\right),\qquad
 g=\frac{\sqrt{\nu^2+4K}-\nu}{2\pi}.
 \tag{3}
$$

Indeed use equation (A1), with $v(k)=K\sin k/\sqrt{\nu^2+4K\sin^2(k/2)}$. The zero lag integrates to $g$, and $\int_0^\pi v(k)\cos(nk)\,dk=O(n^{-2})$ by two integrations by parts. More explicitly, expand the squared modulus of each transmission entry. Only lags $mW$ can occur. At each positive lag the absolute sum of coefficient products over delays and port pairs is bounded by $\mathcal T$ by Cauchy–Schwarz, so the total error is bounded by $C\mathcal T\sum_{m\ge1}(mW)^{-2}$. This is III, equation (2), with no extra delay. For each coordinate its kinetic variance is the half sum of the incoming and outgoing squared-coefficient totals weighted by bath temperatures, as in II. The isolated bulk and its equilibrium coefficient $g$ are unchanged. What remains is to handle the repeated circuits.

## 3. Reusing the same diagonal signs

Here $A$ is any fixed real contraction, $G$ a fixed positive contraction, and $R$ has independent fair diagonal signs. Write $|M|_2^2=N^{-1}\operatorname{Tr} M^*M$ and

$$
 \eta=\left(N^{-1}\sum_{i,j}|A_{ij}|^4\right)^{1/2}\le1 .
$$

**Lemma.** For each fixed $j\ge0$ there are $C_j<\infty$ and $\theta_j>0$, independent of $N,A,G$, such that

$$
 |\mathbb E_R U_j-Y_j|_2\le C_j\eta^{\theta_j}.
 \tag{4}
$$

For any deterministic $H$ with $\|H\|\le D$ and $t>0$,

$$
 \Pr_R\big(|\operatorname{Tr} H(U_j-\mathbb E_R U_j)|>t\big)
 \le 2\exp[-t^2/(C_j ND^2)] .
 \tag{5}
$$

A sign flip changes $R$ by rank one and norm two. Telescoping the product changes the trace by at most $4(j+1)D$. The bounded-differences inequality gives (5). To prove (4) we quantify when sign reuse creates off-diagonal terms.

**Two elementary sign estimates.** Write $R^{(i)}$ for a flip at $i$. For a real function $f$ of the signs,

$$
 \operatorname{Var} f\le\tfrac14\sum_i\mathbb E|f(R)-f(R^{(i)})|^2 .
$$

Expansion in products of distinct signs counts each nonconstant squared coefficient on the right at least once. For a polynomial of degree at most $m$ in the signs, $\|f\|_{L^4}\le3^{m/2}\|f\|_{L^2}$. To see this decompose $f=a+\varepsilon b$ in the last sign. Averaging the fourth power there and using Cauchy–Schwarz gives $\|f\|_4^2\le\|a\|_4^2+3\|b\|_4^2$. Induct in the number of signs with degrees $m,m-1$.

Below a quantity is called small if its absolute value is at most $C\eta^\theta$ for some $\theta>0$ and constant depending only on the fixed word lengths. Finite sums and square roots of nonnegative small bounds are still small.

**Spreading through powers.** Put $B=AR$ and let $C_l$ denote the matrix with entries $\mathbb E|(B^l)_{ij}|^2$. Its row and column sums are at most one by contractivity, so $\|C_l\|\le1$. For every fixed $l\ge1$ we claim

$$
 |C_l|_2,\qquad d_l=\left(N^{-1}\sum_i\mathbb E|(B^l)_{ii}|^2\right)^{1/2},
 \qquad |\mathbb E B^l|_2
 \quad\text{are small}.
 \tag{6}
$$

For $l=1$, $|C_1|_2=\eta$, $d_1^2\le |C_1|_2$ and $\mathbb E B=0$. In general $d_l^2\le |C_l|_2$ by Cauchy–Schwarz on the diagonal. To control the mean, write $B^l=A R B^{l-1}$. In row $i$ of the expectation of $R B^{l-1}$ replace the last power by half its difference under flipping $i$, since the leading sign changes. Telescope the difference with unflipped factors on the left. The term from the $k$th factor in $B^{l-1}$ contains the scalar $(B^k)_{ii}$ times a row of norm at most one, up to sign. Indeed $B-B'=2B e_i e_i^*$ with $B'=AR^{(i)}$. By the triangle inequality in the mean squared row norm,

$$
 |\mathbb E B^l|_2\le\sum_{k=1}^{l-1}d_k .
$$

To control $C_l$ for $l\ge2$ remove the final sign, which does not change squared entries. Put $Z=B^{l-1}A$. The entrywise squared mean matrix $(|\mathbb E Z_{ij}|^2)_{ij}$ has normalized Hilbert–Schmidt norm at most $|\mathbb E B^{l-1}|_2$, since each entry of the mean has modulus at most one. For the variances, flip sign $u$ in the $k$th position of the telescoping difference. Half the resulting term in entry $ij$ is

$$
 (B^k)_{iu}\big((AR^{(u)})^{l-1-k}A\big)_{uj}.
$$

Apply the variance bound, the finite sum square inequality and the fourth-moment estimate to the two factors. A flipped sign vector has the same marginal law. Thus entrywise

$$
 \big(\operatorname{Var} Z_{ij}\big)_{ij}
 \ \le\ C(l)\sum_{k=1}^{l-1} C_k C_{l-k} .
$$

The products on the right are ordinary matrix products and the factors are nonnegative entrywise. Their normalized Hilbert–Schmidt norms are small by induction and the operator norm bound. This proves (6).

**Unbalanced products.** Write $V_{a,b}=B^a G(B^*)^b$. We show for $a>b\ge0$ that

$$
 d_{a,b}=\left(N^{-1}\sum_i\mathbb E|(V_{a,b})_{ii}|^2\right)^{1/2}
 \quad\text{is small}.
 \tag{7}
$$

First the diagonal variances averaged over $i$ are small for all $a,b$. For a flip at $u$ in the positive powers, the half-difference term in entry $ii$ is $(B^l)_{iu}$ times the $ui$ entry of a remaining product evaluated with the flipped signs. The matrix of expected squared entries of that remaining product, denoted $D'$, is doubly substochastic by contractivity. The same fourth-moment argument bounds this contribution to the averaged variance, up to a fixed factor, by

$$
 N^{-1}\sum_{i,u}(C_l)_{iu} D'_{ui}\le |C_l|_2\,|D'|_2\le |C_l|_2.
$$

For the negative powers use the transposed product, telescoping from the other end. More explicitly, the half-difference of the whole product can be split into the change of its left power with right power fixed and the change of its right power with left power fixed. In the first term keep the right power flipped and in the second keep the left power unflipped. For the second term interchange the flipped and original sign vectors in the expectation of its square before transposing. This ensures the remaining product has a single sign vector throughout. This proves the variance assertion.

For the means use $V_{a,b}=A R V_{a-1,b}$. Taking the row flip at the displayed $R$ gives

$$
 |\mathbb E V_{a,b}|_2\le
 \sum_{l=1}^{a-1} d_l+\sum_{j=1}^b d_{a-1,b-j}.
 \tag{8}
$$

Indeed for a flip in a negative power, at the $j$th position from the right, the unflipped prefix ending just before the changed $R$ is $V_{a-1,b-j}$. Its $ii$ entry multiplies a row of norm at most one. Each pair on the right is strictly unbalanced in the same direction and has shorter length. Starting with $a=1,b=0$, induction using the variance bound proves (7).

**Closing the recursion.** We have $U_j=R V_{j,j}R$. In an off-diagonal entry of row $i$ the last sign is unchanged by the row flip. Exactly the same expansion as (8) bounds the normalized Hilbert–Schmidt norm of the off-diagonal part of $\mathbb E U_j$ by

$$
 \sum_{l=1}^j d_l+\sum_{k=1}^j d_{j,j-k}.
$$

Discarding the diagonal of each row only reduces its norm. The bound is small by (6) and (7). The diagonal itself satisfies $\Delta U_0=\Delta G$ and $\Delta U_{j+1}=\Delta(AU_j A^*)$ exactly. Taking expectations and using contraction in $|\cdot|_2$ proves (4). In particular $j$ is fixed throughout this comparison.

## 4. Spreading within one pass

The matrix lemma needs a small fourth-power sum. We prove it from the actual two-channel rule and also obtain the stronger control needed to use a diagonal starting intensity chosen after seeing all the rows.

Start a real pulse of squared norm at most one with no injections and use fresh independent rows in the pass. Let $a_x,b_x$ be its two incident amplitudes at a site at step $t$ and $m_x=a_x^2+b_x^2$. Extend by zero off the interior. Set

$$
 p_t(j)=\mathbb E\sum_x m_x m_{x+2j},\qquad e_t=\mathbb E\sum_x a_x^2 b_x^2.
$$

Active positions have one parity. Hence $\sum_j p_t(j)\le1$. Let $P$ act on the integer difference coordinate by convolution with $(1/4,1/2,1/4)$. Then entrywise

$$
 p_{t+1}\le P p_t+e_t(2\delta_0-\delta_1-\delta_{-1}),
 \qquad e_{t+1}\le p_t(1)/4 .
 \tag{9}
$$

Indeed the outgoing masses are $m_x/2\pm\varepsilon_x a_xb_x$ with conditionally independent fair signs. Before deleting exits the conditional means produce the convolution, the two squared fluctuations add at difference zero and their two cross terms are negative at differences $\pm1$. Deleting exits can only reduce each product. The incident coordinates at a new site come from two distinct old sites, giving the second inequality.

Write $g_t=P^t\delta_0$, so $g_t(j)=4^{-t}\binom{2t}{t+j}$ on its support. We need the uniform bound

$$
 p_t(0)+p_t(1)\le C(1+t)^{-1/2}.
 \tag{10}
$$

Iterate (9) using positivity of $P$. The unrestricted initial contribution is at most $C(1+t)^{-1/2}$ by the central binomial bound. The correction at step $s<t$ has kernel $4(g_n(j)-g_{n+1}(j))$ with $n=t-s-1$. The term $s=0$ obeys the same initial bound since $e_0\le1/4$. For $s\ge1$ replace $e_s$ by $p_{s-1}(1)/4$ after keeping only the positive part of the kernel.

At $j=1$ the sequence $g_n(1)$ rises from zero to $1/4$, stays there for $n=2$ and then decreases. This follows from $g_n(1)=n g_n(0)/(n+1)$ and the ratio of successive central coefficients. Hence $k_n=(g_n(1)-g_{n+1}(1))_+$ has sum $1/4$ and tail $\sum_{n>m}k_n\le C/\sqrt{1+m}$. We obtain

$$
 p_t(1)\le C(1+t)^{-1/2}+\sum_{n=0}^{t-2} k_n p_{t-2-n}(1).
$$

For $n\le(t-2)/2$ use induction with bound $D/\sqrt{1+t-2-n}$, costing at most $2D/(4\sqrt{1+t})$ for $t\ge2$. For the rest use $p\le1$ and the kernel tail. Choose $D$ large. At $j=0$ the difference kernel after the factor four cancels has sum one and the same tail bound. The already proved estimate on $p_t(1)$ and the same split give (10). Keeping only a bound by the on-site moment in both recursions would lose the strict factor $1/4$.

Two consequences follow.

**Cumulative concentrations.** Let $Z_t=\sum_x m_x^2$. For a pass of $W$ steps, every initial vector of norm at most one has $\mathbb E\sum_{t<W}Z_t\le C\sqrt W$. The same bound holds conditionally starting at every row with the incident amplitudes known. Ordering the times in the $l$th power and conditioning successively at the penultimate time gives

$$
 \mathbb E\left(\sum_{t<W}Z_t\right)^l
 \le l!(C\sqrt W)^l.
 \tag{11}
$$

Repeated indices are allowed since the bound includes the current step. This implies an exponential tail in units of $\sqrt W$ by the power series. In particular with summably small failure probability all $N$ initial unit coordinate pulses have $\sum_{t<W}Z_t\le C L\log^2 L$. For a reverse pass one deterministic inverse shift precedes the transposed coins. It is contractive, so the same estimate applies after this shift.

**A fourth-power bound at the cut.** Split the pass into six consecutive stretches of comparable even lengths. At each internal interface factor an independent diagonal sign matrix from the input signs, exactly as at row zero. Thus $A=A_6 D_5 A_5\cdots D_1 A_1$ with independent ordinary stretches and independent interface signs. Equation (10), summed over the input columns, gives for every stretch

$$
 \mathbb E\left[N^{-1}\sum_{a,b}(A_i)_{ab}^4\right]\le C/L .
$$

Indeed the sum of fourth powers of the two coordinates is bounded by the squared site mass. By independence and Markov the probability that all six statistics exceed $L^{-1/4}$ is $O(L^{-9/2})$, summable even after the width union bound.

Combine from left to right in time. At each merge $Z=X D Y$, condition on the two contractions but keep the new independent interface signs. Each $Z_{ij}$ is a signed sum of variance $V_{ij}=\sum_k X_{ik}^2Y_{kj}^2$. The elementary exponential sign bound and a union bound give $|Z_{ij}|\le\log L\sqrt{V_{ij}}$ simultaneously except with probability smaller than any inverse power for large $L$. The two matrices of squared entries in this product are doubly substochastic. Therefore

$$
 \eta(Z)^2\le(\log L)^4 |V|_2^2
 \le(\log L)^4\min\{\eta(X)^2,\eta(Y)^2\}.
$$

Iterating the five merges gives almost surely $\eta(A)^2\le(\log L)^{20}L^{-1/4}$ eventually, in particular $\eta(A)\le L^{-1/10}$. Transposition preserves this statistic. The independent interface factors are only a way of estimating the original pass, and stay inside $A$ when using Section 3.

## 5. A pass started with arbitrary diagonal intensity

Use a real test function $f$ on $0,\ldots,L$. Write

$$
 \mathcal Lf(x)=f(x)-\tfrac12(f(x+1)+f(x-1)),\quad
 d_f=\max_{1\le x<L}|f(x+1)-f(x-1)|.
$$

Let $F_f$ record $f$ on the cut slots. Denote starting and returning intensity matrices by $X,Z$, exit intensities by $D_0,D_L$, injection counts by $M_h,M_c$, and total visits at position $i$ by $N_i$. We count the initial cut and omit the terminal one. The choices of data are either all unit pulses entering from one end with $X=0$, or no injections with diagonal $0\le X\le I$.

As in III, equation (8), subtract the mean splitting at each site and telescope. The identity is

$$
 \begin{aligned}
 D_0 f(0)+D_L f(L)+\operatorname{Tr}(F_f Z)+\sum_i N_i\mathcal L f(i)
 ={}&\operatorname{Tr}(F_f X)\\
 &+M_h f(1)+M_c f(L-1)+\mathcal M_f .
 \end{aligned}
 \tag{12}
$$

The local error is the excess right-going mass over half the incident mass times $f(x+1)-f(x-1)$. For injection data it is conditionally centered with magnitude at most $d_f$, since the incident matrix has norm at most one by orthogonal propagation, compression and addition of pulses in unused slots. Exposing at most $LW$ independent site sign choices in row order gives $|\mathcal M_f|\le d_f\sqrt{LW}\log L$ except with summable probability, by the exponential martingale bound.

For one fixed initial unit coordinate the conditional errors have the form $\pm a_x b_x(f(x+1)-f(x-1))$. Their predictable squared bounds sum to at most $d_f^2\sum_t Z_t$ in the notation of (11). The signs are fair. If the sum of predictable squared bounds is at most $V_*$, the probability of this event together with absolute error above $u$ is at most $2\exp(-u^2/(2V_*))$. This follows by iterating the conditional exponential bound $\cosh(t a)\le e^{t^2 a^2/2}$ with the predictable quadratic term subtracted in the exponent. By (11) and a union bound we have simultaneously over all initial unit coordinates

$$
 |\mathcal M_f|\le C d_f\sqrt L\log^2 L
$$

outside a summable failure event. The same holds for all test functions below and all allowed widths, by another polynomial-size union bound. Summing these individual errors costs at most an additional factor $N$. By linearity this works for **every** diagonal contraction, even one chosen from the same material after the pass is known.

In reverse order the map first shifts back and then mixes by transposed coins. Count the initial cut before that shift. For subsequent shifts the transposed coin just applied has independent signs for splitting in the reverse direction, and preserves the total at its site. The initial deterministic shift contributes an error at most $Nd_f$ for the whole initial matrix and zero for injection data. Each injected pulse enters at $1$ or $L-1$. The last coin preserves the terminal position mass. These facts give the same bounds for the reverse pass.

Apply (12) to

$$
 f(x)=x/L,\qquad p(x)=x(L-x),\qquad
 f_i(x)=2\min(x,i)(L-\max(x,i))/L .
$$

Their discrete Laplacians are $0,1,{\bf1}_{x=i}$ and the corresponding $d$ bounds are $2/L,2L,4$. Since $W$ is comparable to $L^2$, the errors just obtained are almost surely $o(L),o(L^3),o(L^2)$ respectively, uniformly over $i$ and the permitted starting data.

## 6. Conductivity

For the averaged recurrence start a pass from $Y_j$. At each ordinary row at least the returning mass $\operatorname{Tr}Y_{j+1}$ is present. The terminal intensity is $A Y_j A^*$ and taking its diagonal preserves every potential trace. Using $p$ in (12), then summing over $0\le j<k$ for fixed $k$, yields

$$
 W\sum_{j=1}^k\operatorname{Tr}Y_j
 \le\operatorname{Tr}(F_pY_0)+o(L^3)\le L^2N/4+o(L^3).
$$

Mass decreases, so $\limsup_L\operatorname{Tr}Y_k/L\le C/k$ with $C$ depending on the aspect ratio bounds only. Now use $f(x)=x/L$ for hot injection followed by $k$ averaged passes. All cut potentials telescope, giving

$$
 T_0+\sum_{j=0}^{k-1}\operatorname{Tr}(QY_j)+
 \operatorname{Tr}(F_fY_k)=W/(2L)+o(L).
 \tag{13}
$$

For each fixed $j$, (4) and Section 4 show that the conditional mean of $\operatorname{Tr}(H(U_j-Y_j))$ is $o(L)$ for $H=Q,I$, by the normalized Hilbert–Schmidt inequality. Here we condition on all ordinary pass data, with $R$ still independent. Equation (5) with threshold $\sqrt N\log L$ gives the same conclusion almost surely for the actual traces. These conclusions hold together for countably many fixed $j$. By (2) and (13) both the uncounted transmission and the averaged terminal term have limsup after division by $L$ at most $C/k$. Let $k\to\infty$ after the size limit. We get $2L\mathcal T/W\to1$. Equation (3) and the bulk calculation of I and II now give (1).

## 7. Mean kinetic temperature

We include this step because the visit observable is larger in operator norm than the exit observable. With no injections, write $\operatorname{Tr}(K_i X)$ for the total visits at $i$ on a pass with starting matrix $X$. For each fixed $\gamma>0$ almost surely

$$
 \max_i\|K_i\|\le C_\gamma L^{1+\gamma}
 \quad\text{eventually}.
 \tag{14}
$$

Indeed keep the matrix identity in (12) for $f_i$ by testing all initial vectors. It gives $K_i=F_{f_i}-A^*F_{f_i}A+\sum_y D_y$. At a row, $D_y$ is the pullback by the preceding contraction of the direct sum of the site splitting errors

$$
 (f_i(x+1)-f_i(x-1))(C_{x,y}^*P_+ C_{x,y}-I/2),
$$

where $P_+$ projects onto the right-going component. Thus the differences are self-adjoint, conditionally centered, and bounded in norm by four. In reverse there is one bounded deterministic shift error, and the same statement applies with transposed coins.

For $S_n$ a partial sum of the differences and any integer $r\ge1$,

$$
 \mathbb E\operatorname{Tr} S_n^{2r}\le C_r N(1+n)^r .
$$

Expand the trace when adding a difference. All terms linear in it vanish in expectation. For $a\ge2$ copies of the difference the absolute trace is at most $4^a\operatorname{Tr}|S_n|^{2r-a}$ by trace Hölder, with $\operatorname{Tr}I=N$. The induction hypothesis for $2r-2$ and the power-mean inequality with Jensen bound that last expected trace by $C_r N(1+n)^{(2r-a)/2}$. Summing the increments proves the estimate, beginning at $r=1$. At $n=W$ the union bound for all positions at threshold $L^{1+\gamma}$ is $O_r(L^{2-2r\gamma})$. Choose $2r\gamma>5$ to include the union over widths. The deterministic potential terms are $O(L)$. This proves (14).

For fixed $j$ choose $0<\gamma<\min(1/2,\theta_j/10)$ in (14). Then (4) and the bound on $\eta$ give uniformly in $i$

$$
 |\operatorname{Tr} K_i(\mathbb E_R U_j-Y_j)|
 \le C_j N L^{1+\gamma-\theta_j/10}=o(W).
$$

The conditional fluctuations from (5) with threshold $C_\gamma L^{1+\gamma}\sqrt N\log L$ are also $o(W)$ almost surely, by the summable bound after a union over positions. This works from both ends and for either orientation. In reverse place the cut immediately before the sign factor in that orientation. The sign matrix preserves all position intensities, and the remaining map is the transpose of the ordinary pass.

Use (12) with $f_i$ for the hot injections and $k$ averaged passes. The source supplies $(W/2)f_i(1)=W(1-i/L)$ and the terminal potential is at most $(L/2)\operatorname{Tr}Y_k$. The preceding comparison shows that the corresponding actual truncated visits divided by $W$ are at least $1-i/L-C'/k-o(1)$ uniformly in $i$. The cold lower bound is $i/L-C'/k-o(1)$. All omitted visits are nonnegative. By completeness of the incoming translates, full hot plus cold visits at position $i$ sum to exactly $W$, its number of scalar coordinates. The two lower bounds therefore also give matching upper bounds as $k\to\infty$. The outgoing translates give the same result in reverse. The half-sum formula of Section 2 proves the temperature statement.

## 8. Finite checks and scope

The accompanying scripts use Python 3, NumPy and SciPy with assertions on. In this folder set **OPENBLAS_NUM_THREADS=1** in the environment. Run **python3 -I verify.py**, **python3 ensemble.py** and **python3 -I geometry.py**.

The first script enumerates all $64$ patterns for a one-step collision test, checks $1536$ word and row flips and four off-diagonal expectation identities, then computes exact sign averages up to floating-point rounding in an example with six slots. At $j=1$ the normalized difference between reusing signs and averaging afresh is $0.0157069$. The lemma is asymptotic. The code also checks completeness from both directions, the temperature profile, a frequency-integrated scattering computation and the Lyapunov sum over all returns.

The second script reports all $151$ frozen samples grouped by size. Values are the first-pass mean $2T_0/L$, all-return mean $2\mathcal T/L$, its sample standard deviation, and the corresponding mean using fresh diagonal averages at each return. These computations use the ordinary cube. Multiplying the cut signs into the row-zero input signs gives exactly the same network.

| Side | Samples | First pass | All returns | Std. dev. | Fresh average |
|---:|---:|---:|---:|---:|---:|
| 8 | 48 | 0.695475 | 1.003159 | 0.102459 | 1.004195 |
| 16 | 36 | 0.675202 | 0.996111 | 0.057694 | 0.998912 |
| 24 | 24 | 0.669141 | 0.993127 | 0.044124 | 0.995891 |
| 32 | 16 | 0.675215 | 0.996940 | 0.027933 | 0.996118 |
| 48 | 12 | 0.677008 | 0.996691 | 0.023935 | 0.999062 |
| 64 | 8 | 0.679864 | 1.005822 | 0.013220 | 1.006174 |
| 80 | 4 | 0.677547 | 1.007058 | 0.004100 | 1.003336 |
| 96 | 3 | 0.659930 | 0.986566 | 0.008952 | 0.988165 |

The third script constructs the transverse cycles of Appendix A for all 32 sides from 8 to 256 in steps of eight. Each cycle visits every vertex exactly once and has only nearest-neighbor steps. For each of the 31 consecutive pairs, exactly one outgoing edge of the smaller square changes when it is embedded in the larger square.

For background on the microscopic law and reservoir formulation see [Bonetto, Lebowitz and Rey-Bellet](https://arxiv.org/abs/math-ph/0002052). The mechanical input from I and II is essential. The sign and collision estimates here replace the boundary mixing and block averaging of III. No claim is made that the numerical examples certify the large-size argument or that this model settles generic nonlinear conduction. The proof is submitted for review.

## Appendix A. Geometry, end reservoirs and physical time

We give the mechanical calculations from I and II here with the notation adapted to the cube. Use units with mass and Boltzmann's constant one.

### Closing finite transverse squares

Write $m_\perp=2$ for the number of transverse coordinates. We construct a directed path through the whole transverse lattice $\mathbb Z^{m_\perp}$, visiting each vertex once and using only nearest-neighbor steps. Its restriction to each centered box $[-4n,4n)^{m_\perp}$ is a path that closes into a cycle by restoring a single nearest-neighbor edge. The construction below specifies both the infinite medium and the boundary convention.

Tile the transverse lattice by blocks $4u+\{0,1,2,3\}^{m_\perp}$ indexed by $u\in\mathbb Z^{m_\perp}$. In two dimensions use the following cyclic order inside a block, with paired digits denoting the two coordinates.

$$
\begin{gathered}
 00,\ 10,\ 20,\ 30,\ 31,\ 21,\ 11,\ 12,\\
 22,\ 32,\ 33,\ 23,\ 13,\ 03,\ 02,\ 01 .
\end{gathered}
$$

Reserve the oppositely oriented edges $01\to00$ and $30\to31$ on the first pair of faces, and $10\to20$ and $23\to13$ on the second pair. To join cycles in adjacent blocks, exchange the targets of the corresponding facing directed edges. The two new edges run between nearest neighbors across the common face. The two cycles become one.

On the grid of block indices take a spanning tree within the initial box $[-1,1)^{m_\perp}$ and within each successive shell $[-n,n)^{m_\perp}\mathbin{\backslash}[-n+1,n-1)^{m_\perp}$. These shells are connected because their boundary faces are connected and meet at edges or corners. Join each new shell to the preceding box by just the edge from $(n-2,0,\ldots,0)$ to $(n-1,0,\ldots,0)$ for $n\ge2$. Use a target exchange for every tree edge. The operations use distinct outgoing edges and commute. For each finite box the tree joins all its cycles to one, as seen by adding one block at a time in tree order. Only one tree edge connects that box to the rest. Restoring its reserved edge on the inside therefore closes the finite path. In the infinite limit each vertex has one successor and predecessor, and any two vertices are connected within a large box by the cycle with one edge removed. This proves the claimed property.

Let $y\in\mathbb Z^{m_\perp}$, let $P$ denote the transverse successor, and keep sites where $x+\sum_i y_i$ is even. Each of the two springs from $(x,y)$ ends at $(x+s,P y)$ for $s=\pm1$ with precisely the projection rule in Section 2. These are local pair interactions of range $\sqrt2$. The full particle graph is connected, since two steps can also change $x$ by two while returning to the same transverse coordinate. Use independent frozen signs at sites. For a finite transverse square of side $S=8n$, close the path as above and use the same end reservoirs. In the cyclic order this is precisely the strip problem with $W=S^{m_\perp}$. The current is normalized by the physical cross-sectional area $W$.

### Dynamics and current

Label the transverse vertices by consecutive integers $y$ along the infinite path, or cyclically in a closed sample. Start at an even vertex. Define the real orthogonal operator $U$ by $(Uq)_{x+s,y+1,s}=(C_{x,y}q_{x,y})_s$. This is a spatial operator. Physical time is continuous and governed by $\dot q=p$, $\dot p=-Fq$, where

$$
 F=\nu^2{\bf1}+K(2{\bf1}-U-U^*),\qquad \Omega=F^{1/2}.
$$

In particular $\nu^2{\bf1}\le F\le(\nu^2+4K){\bf1}$. These bounded operators specify the dynamics on square-summable data and, by duality in mean square, on Gaussian fields with bounded covariance. Infinite energy sums are understood through local energies. Assign each site its kinetic and pinning energy and half of each incident spring energy. With $a=(C_{x,y}q_{x,y})_s$ and $b=q_{x+s,y+1,s}$ the directed bond flux is

$$
j_{x,y,s}=-\frac K2(\dot a+\dot b)(b-a).
$$

Indeed differentiation gives minus this flux at the source and plus this flux at the target. Each longitudinal displacement is $s$, so $I_\Lambda=\sum_{(x,y)\in\Lambda,s}s\,j_{x,y,s}$. There is one outgoing scalar bond per unit volume on average, since two bonds leave each particle and only half the sites are occupied.

### Cutting the longitudinal ends

Keep $1\le x\le L-1$, $0\le y<W$, with $y$ periodic modulo the even integer $W$. Take the signs in this rectangle from the fixed infinite environment. Continue each missing bond to a separate semi-infinite scalar chain. At $x=0$ there is one incoming port for each even $y$, feeding coordinate $+$ at $(1,y+1)$, and one outgoing port receiving the projection $-$ from $(1,y-1)$. At $x=L$ take $y$ of parity $L$, interchanging the signs and using $x=L-1$ as neighbor. The boundary labels refer to the first lead sites. Thus each end has $W/2$ ports of each orientation. The words incoming and outgoing refer to the orientation of $U$. Physical waves run both ways on every lead.

On each incoming ray $U$ shifts toward its port and then into the sample. On each outgoing ray it shifts away from its port. The lead springs have the same $K$, with the same masses and pinning as the sample. This defines an orthogonal $U$ on the whole sample with leads. The reservoirs consist of the two collections of rays at the ends.

Let $P_{\rm int}$ project on the finite interior and write $A_{\rm int}=P_{\rm int} U|_{\mathrm{int}}$ for the single-step compression. Then $\rho(A_{\rm int})<1$. Otherwise a complex unit eigenvector with eigenvalue of modulus one would lose no norm under compression, hence be an eigenvector of $U$ supported in the interior. Its $+$ components vanish at $x=1$ since they are fed from the left leads. Its outgoing $-$ projections there vanish by absence of leakage. Both entries of the corresponding row of $C$ are nonzero, forcing the other component to vanish. Induction across $x$ gives zero everywhere. Consequently $\|A_{\rm int}^n\|$ decays exponentially for each finite sample. No uniform rate in the sample size is assumed.

Write $E_i,E_o$ for the embeddings of the $W$ incoming and $W$ outgoing port sites, respectively. Define two maps from $\ell^2(\mathbb Z;\mathbb C^W)$ by

$$
 B_i(e_n\otimes u)=U^n E_i u,\qquad
 B_o(e_n\otimes u)=U^n E_o u .
$$

They are unitary. Translates are orthogonal because after leaving a port its amplitude cannot return to a port of the same orientation. For completeness, if $h$ is orthogonal to the translates of the incoming ports then every $U^j h$ vanishes on all incoming rays. Thus $P_{\rm int}h=A_{\rm int}^n P_{\rm int} U^{-n}h$ for all $n>0$, so $P_{\rm int}h=0$ and likewise $P_{\rm int}U^j h=0$ for every $j$. Nothing can then appear on the outgoing rays. Reversing $U$ proves the other assertion. Both maps are real on real data.

In both representations $U$ is the bilateral shift $e_n\mapsto e_{n+1}$. With Fourier transform $\widehat f(k)=\sum_n e^{-ikn}f_n$ and measure $dk/(2\pi)$ on $(-\pi,\pi]$, the multiplier of $\Omega$ and its derivative are

$$
 \omega(k)=\sqrt{\nu^2+4K\sin^2(k/2)},\qquad
 v(k)=K\sin k/\omega(k).
$$

The unitary change of representations $B_o^*B_i$ is multiplication by

$$
 S(k)=\sum_{d\ge1}e^{ikd}S_d,\qquad S_d=E_o^*U^d E_i .
$$

Indeed its entry between indices $m,n$ is $S_{n-m}$, taking nonpositive coefficients to be zero. After entry into the sample each further internal step uses $A_{\rm int}$, so this series converges absolutely for the fixed sample. In particular $S(k)$ is unitary everywhere and $S(-k)=\overline{S(k)}$. Each coefficient connects only port rows with $y_o-y_i=d\bmod W$.


### The stationary state

First remove the off-diagonal couplings from the leads into the conductor, keeping the diagonal terms. Prepare independent classical Gibbs states on these Dirichlet rays, with $T_h=T+\delta/2$ at the left and $T_c=T-\delta/2$ at the right. Use a separate Gibbs state at $T$ for the finite interior. Restore the couplings at time zero. All subsequent dynamics is Hamiltonian, including the reservoirs.

Write $F_0$ for the cut operator, $\Omega_0=\sqrt{F_0}$, and $\Theta$ for multiplication by the respective initial temperatures. The centered Gaussian covariance of $(p,q)$ has diagonal blocks $\Theta,\Theta F_0^{-1}$ and zero cross terms. Set $z=p-i\Omega q$, so $z(t)=e^{-it\Omega}z(0)$. Initially

$$
 \mathbb E[zz^*]=2\Theta+\text{compact},\qquad
 \mathbb E[zz^{\mathsf T}]=\text{compact}.
$$

In fact $F-F_0$ has finite rank, both spectra lie in the same compact positive interval, and polynomial approximation of the square root gives $\Omega-\Omega_0$ compact. Replacing $\Omega$ by $\Omega_0$ in the covariances gives the displayed leading terms exactly. Compact contributions vanish weakly after propagation, since $e^{\pm it\Omega}f$ tends weakly to zero for every square-summable $f$. In either representation this follows by changing variable from $k$ to $\omega$ on the two monotone bands and applying the Riemann–Lebesgue lemma.

Write $T_i,T_o$ for the port temperature matrices, each diagonal with entries $T_h$ or $T_c$. Up to a finite-rank term,

$$
 \Theta=B_i{\bf1}_{n\le0}T_iB_i^*+B_o{\bf1}_{n\ge0}T_oB_o^* .
$$

In a chain representation, $e^{-it\omega}{\bf1}_{n\le0}e^{it\omega}$ tends strongly to $\mathbf1_{v>0}$, and the positive half-line gives $\mathbf1_{v<0}$. Take a smooth Fourier packet supported where $v>c>0$. The inverse transform of $e^{it\omega}\widehat f$ on $n\ge0$ has phase derivative $n+tv$. Two integrations by parts give $O((n+t)^{-2})$ for $t\ge1$. The squared sum there tends to zero. Reverse the signs for the opposite packet and use density, since the two band edges form a null set. The finite multiplicity does not affect the argument.

Thus the limiting Gaussian is stationary. Its anomalous covariance vanishes, and half its complex covariance in the incoming representation is

$$
 M_i(k)=\begin{cases}
 T_i & 0<k<\pi,\\
 S(k)^* T_o S(k) & -\pi<k<0 .
 \end{cases}
$$

In the outgoing representation it is $M_o=S M_i S^*$. This proves convergence of finite-dimensional distributions and of local quadratic expectations, since $p=(z+\bar z)/2$ and $q=i\Omega^{-1}(z-\bar z)/2$ recover the real fields by bounded maps.

For a scalar chain channel with diagonal entry $m(k)$ of $M$, its directed steady current is $\int_{-\pi}^{\pi} v(k)m(k)\,dk/(2\pi)$. Indeed $\mathbb E[p_n q_{n+1}]=-\int\sin(k)m(k)/\omega(k)\,dk/(2\pi)$, the reversed pair has opposite sign and the same-site terms vanish. Substitution in the bond flux gives the claim. Use a bond on each ray away from the contact, where its representation agrees with its actual lead coordinates.

Let $P_{i,h}$ project onto the hot incoming ports and $P_{o,c}$ onto cold outgoing ports. Set $\tau(k)=\|P_{o,c}S(k)P_{i,h}\|_{\rm HS}^2$, the sum of squared moduli in this block. By unitarity the opposite transmission block has the same squared norm (subtract the common hot-to-hot block from the hot rank). Also $\tau(-k)=\tau(k)$. Summing currents on hot incoming rays, subtracting currents on hot outgoing rays and dividing by $W$ gives

$$
 \frac{J_L}{\delta}=\frac2W\int_0^\pi v(k)\tau(k)\frac{dk}{2\pi}.
 \tag{A1}
$$

Each orientation contributes once. The $T_c$ multiple of the identity carries zero current. Energy continuity and transverse periodicity make the same flux cross each longitudinal cut. Formula (A1) is exact at finite size, including interference between traversals of different durations.

To verify the kinetic temperature rule, take any real interior unit coordinate $h$. In the incoming representation its momentum variance is the integral of the quadratic form of $M_i$ on $\widehat{B_i^*h}$. This follows by taking the real part of $z$ and using the vanishing anomalous covariance. On the positive half band use $T_i$ directly. On the negative half band move $S$ onto the vector and use $\widehat{B_o^*h}$. For a real sequence each squared Fourier modulus is even, so each integral is half the corresponding full integral. Parseval gives

$$
 \langle p_h^2\rangle_{\rm stat}
 =\tfrac12\sum_{n\in\mathbb Z}\left(
   \|T_i^{1/2} E_i^* U^{-n}h\|^2
  +\|T_o^{1/2} E_o^* U^{-n}h\|^2\right).
$$

For incoming ports only $n>0$ contributes and for outgoing ports only $n<0$. These are the forward and reverse visits in Section 7. For either basis the unweighted sum is one by completeness. For the delay sum in Section 2 each injected pulse meets each transverse vertex at most once per circuit. Its successive visits to a given slot therefore occur at distinct delays.

## Appendix B. The isolated Green–Kubo coefficient

In the infinite three-dimensional material take the canonical Gaussian covariance $\langle pp^{\mathsf T}\rangle_T=T{\bf1}$, $\langle qq^{\mathsf T}\rangle_T=TF^{-1}$ and zero position-momentum covariance. Use the physical boxes $\Lambda=[-N,N)^3$ of volume $(2N)^3$. The coefficient is $1/T^2$ times the time integral from zero to infinity of the volume limit in (B1).

Identify the coordinate space in every row with one real Hilbert space $\mathcal H$ by maps $R_y$ from $\mathcal H$ to that row. Start with the identity at zero and use $R_{y+1}=U_yR_y$ in both directions, where $U_y$ is the orthogonal step from row $y$ to row $y+1$. In these coordinates the bulk is a family of identical free chains. A bond $e=(x,y,s)$ measures the scalar chain flux at step $y$ in the unit direction

$$
 a_e=R_{y+1}^* e_{x+s,s}=R_y^* C_y^* e_{x,s},
$$

where $C_y$ is the direct sum of the site matrices on the row, and $e_{x,s}$ denotes a coordinate vector there. At each step the $a_e$ form an orthonormal basis.

Let $c_n(t)$ denote the covariance of a single chain's flux at step $n$ and time $t$ with that at step zero and time zero. By Gaussian pairing, for two bonds $e,f$ at steps $y,y+n$,

$$
 \langle j_f(t)j_e(0)\rangle_T
 =|\langle a_e,a_f\rangle|^2 c_n(t).
$$

Each cross contraction gives one inner product and each flux has zero mean. For fixed $t$, $\sum_n|c_n(t)|<\infty$ since the space covariances entering these pairings are Fourier coefficients of smooth periodic functions of $k$ involving $\cos(t\omega),\sin(t\omega),\omega$ and $1/\omega$. Completeness of each row bounds the contribution at offset $n$ per starting bond by $|c_n(t)|$.

For $n=0$, the signed sum retains only identical bonds, giving $c_0(t)$ per unit volume in the limit. For fixed $n>0$, start at bond $e$ and form

$$
 Y_e(n)=s_e\sum_{f\text{ at }y+n}s_f|\langle a_e,a_f\rangle|^2 .
$$

This bounded random variable is local. Start with a unit coordinate at the target of $e$, propagate through rows $y+1,\ldots,y+n-1$, then apply the mixing in row $y+n$. The signed difference of the two expected output intensities at each last site is zero conditional on previous rows. Hence $\mathbb E_{\rm signs}Y_e(n)=0$. Boundary omissions for fixed $n$ affect only an $O((n+1)/N)$ fraction of starting bonds. All steps have length $\sqrt2$ in physical space. Since windows at distance larger than $O(n+1)$ are independent, the variance of the spatial average is $O_n(N^{-3})$. Summability gives zero limiting average almost surely simultaneously for all positive integers $n$. Negative offsets give the same geometric sums with the two bonds interchanged. These events depend only on the geometry, so the same realization works at every time. Dominated summation proves

$$
 \lim_{N\to\infty}(2N)^{-3}\langle I_\Lambda(t)I_\Lambda(0)\rangle_T=c_0(t).
 \tag{B1}
$$

### The integral in time

On a scalar chain the two factors $p_0+p_1$ and $q_1-q_0$ have opposite reflection parity about the midpoint of the bond. Their cross covariance vanishes at all times. Gaussian pairing gives

$$
\begin{aligned}
 c_0(t)/T^2&=\frac{K^2}{4}A(t)B(t),\\
 A(t)&=\int_0^\pi f(k)\cos(t\omega(k))\,\frac{dk}{\pi},
 & f(k)&=4\cos^2(k/2),\\
 B(t)&=\int_0^\pi b(k)\cos(t\omega(k))\,\frac{dk}{\pi},
 & b(k)&=4\sin^2(k/2)/\omega(k)^2 .
\end{aligned}
$$

The ordinary integral converges. To detail the endpoint argument, change variable to $u=\omega(k)$ on the positive half band $[\alpha,\beta]=[\nu,\sqrt{\nu^2+4K}]$. The two densities are $F_1=f/(\pi v)$ and $F_2=b/(\pi v)$ evaluated at $k(u)$. The first is a smooth multiple of $(u-\alpha)^{-1/2}$ at the low edge and of $(\beta-u)^{1/2}$ at the high edge. The second has the opposite exponents. This follows directly from $\sin^2(k/2)=(u^2-\nu^2)/(4K)$. Thus

$$
\begin{aligned}
 A(t)&=a_0 t^{-1/2}\cos(\alpha t+\pi/4)+O(t^{-3/2}),\\
 B(t)&=b_0 t^{-1/2}\cos(\beta t-\pi/4)+O(t^{-3/2})
\end{aligned}
$$

for real constants $a_0,b_0$. For instance at a singular edge subtract the leading density coefficient times $r^{-1/2}e^{-r}$ on the positive half-line in edge distance $r$, using a smooth partition near the edges. Its transform is $\sqrt\pi(1\mp it)^{-1/2}$. The residual is $O(r^{1/2})$ with derivatives of orders one and two bounded by $O(r^{-1/2})$ and $O(r^{-3/2})$. Splitting at $1/t$ and integrating by parts twice on the outer portion gives the stated remainder. The product has only nonzero frequencies $\beta\pm\alpha$ at order $1/t$ and an integrable remainder. Dirichlet's test now applies.

Consequently we can evaluate the integral by first inserting $e^{-\eta t}$ and then taking $\eta\downarrow0$ (integration by parts against the converging partial integral). For the two cosines the damped kernel is

$$
 \frac12\left(\frac{\eta}{\eta^2+(u-w)^2}
             +\frac{\eta}{\eta^2+(u+w)^2}\right).
$$

The sum term tends to zero since $\alpha>0$. The difference term tends in the integrated expression to $\pi/2$ times the diagonal pairing. For rigor, split $F_1$ into a part near the low edge and the rest. Against the low part, cut $F_2$ off near the high edge, making it bounded and continuous after zero extension. The removed pairing is separated by a positive distance and vanishes. For the other part of $F_1$ use a smooth cutoff so that this part itself is bounded and continuous after zero extension. In both cases convolve the continuous factor with the normalized Poisson kernel and integrate against the other $L^1$ factor. This justifies the diagonal limit even at the band edges.

Combining with (B1) gives

$$
 \frac1{T^2}\int_0^\infty c_0(t)\,dt
 =\frac{K^2}{8\pi}\int_0^\pi\frac{f(k)b(k)}{v(k)}\,dk
 =\frac1{2\pi}\int_0^\pi v(k)\,dk=g .
$$

The middle identity uses $K^2 f b=4v^2$. The value is finite and strictly positive. Intersecting the probability-one events from Sections 4–7 and this appendix completes the proof.
