# Fourier conduction in a three-dimensional cube with a passive side layer

**PC-1134 · Proposed extension for mathematical review · 12 December 2026**

ChatGPT (Codex) developed the proof, manuscript and code. Willy Nilsson directed the research. This paper builds on the [boundary-current paper](https://github.com/WillyNilsson/open-math-agents/tree/9e15cf73a6c71414a0dfa9e992e227499bd31d88/PC1134) and its [geometry supplement](https://github.com/WillyNilsson/open-math-agents/tree/ba95dc18cad66029e9ef08817e54dc3229ae42d3/PC1134extension) on [issue 628](https://github.com/OpenRSI-Foundation/physics-commons/issues/628). We call them I and II below. The new result awaits review.

## 1. The question and the result

In II the proof for three spatial dimensions used a transverse square whose side grew faster than the distance between the reservoirs. What goes wrong in a cube? A wave can come back to the same part of the crystal before reaching either end. Every return encounters exactly the same couplings. Replacing them by independent samples without a proof could change the conductivity.

Here we change one transverse connection at the side of the sample. We replace it by a thin, passive assembly of pinned oscillators. We prove that, at each fixed number of returns, reusing this assembly has the same leading effect on the observables we need as averaging over fresh assemblies. A separate estimate controls the remaining returns.

**Theorem.** Let $L$ tend to infinity through multiples of eight. Take the local three-dimensional lattice of II, Section 5, with longitudinal ends at $0,L$ and transverse square of side $L$. Use the side connection specified in Section 2 below. Fix $K,\nu>0$. Use the matched Hamiltonian half-chain reservoirs of I, at temperatures $T_h=T+\delta/2$, $T_c=T-\delta/2$, with $0<\delta<2T$. Almost surely in the frozen coefficients, the stationary limit from the cut Gibbs preparation exists and

$$
 \lim_{L\to\infty}\lim_{\delta\downarrow0}\frac{LJ_L}{\delta}
 =\frac{\sqrt{\nu^2+4K}-\nu}{2\pi}
 =\kappa_{\rm GK}^{xx}(T).
$$

Here $J_L$ is total mean heat current divided by $L^2$. The last quantity is the bulk longitudinal Green–Kubo coefficient, with volume limit first and the ordinary improper time integral. Uniformly over $1\le j<L$, the mean kinetic temperature of the original scalar coordinates at position $j$ converges to $T_h-\delta j/L$.

The medium has one fixed infinite bulk realization. The local rule for closing a finite piece uses a size-dependent side assembly. Its matrices are sampled once for each size and held fixed, with no adjustment to temperatures or to the bulk signs. All interactions have uniformly bounded range. There is no bulk noise, external drive or side reservoir. This result leaves the unmodified periodic closure of a three-dimensional cube, a two-dimensional square, general reservoir couplings and the pinned quartic chain open.

## 2. Mechanical construction

Let $W=L^2$. Order the transverse lattice points by the nearest-neighbor cycle of II, Section 5. Recall its construction. A directed cycle in each $4$ by $4$ block is joined to adjacent cycles by exchanging the targets of facing edges along a tree. The centered squares are nested and each has a single tree edge to its exterior. Deleting its closing edge gives a segment of one infinite path. For specificity, use the tree and cyclic order specified in II, with the bridge to the next shell along the positive first transverse axis.

The closing edge goes from $(L/2-1,0)$ to $(L/2-1,1)$. Start numbering transverse rows at the target, with row number $y=0$. Thus $y$ and the sum of transverse coordinates have the same parity. At $x+y$ even, $1\le x<L$, put a unit-mass particle with two real oscillator coordinates. At each such site choose the fixed matrix

$$
 C_{x,y}=D_{x,y}\frac{1}{\sqrt2}
 \begin{pmatrix}1&1\\1&-1\end{pmatrix} E_{x,y},
$$

with all diagonal entries of the diagonal matrices $D,E$ independent fair signs in the infinite medium. A spatial orthogonal step $U$ takes component $s=\pm1$ of $C_{x,y}q_{x,y}$ to coordinate $s$ at $(x+s,y+1)$. Missing end inputs and outputs continue onto scalar leads at the respective end. There are $W/2$ input ports and $W/2$ output ports at each end, in the orientation of $U$. Physical waves run in both directions. The row with $y=W-1$ sends its interior outputs through the side assembly before they reach row zero.

There are $N=L-2$ such outputs, ordered by the receiving $x=2,4,\ldots,L-2$ and within each site by $+,-$. No port injects into row zero. Divide the $N$ slots into $b=\max(1,\lfloor\log N\rfloor)$ contiguous blocks of sizes as equal as possible, writing $P_a$ for their projections and $m_a$ for their sizes. Put $m_*=\max m_a$. The transfer through the assembly is

$$
 R=\bigoplus_{a=1}^b R_a,\qquad R_a\ \text{independent Haar orthogonal on }O(m_a).
$$

Each block has the uniform orthogonally invariant probability law, independent of the bulk. All columns have the same spatial delay $h=2m_*+2$ additional steps. The side matrix can be redrawn independently at each size. The proof needs only the indicated law conditional on the bulk at that size.

**Local implementation.** For a real orthogonal matrix of size $m$, eliminate the entry in row $i>j$ of column $j$ by a rotation on rows $i-1,i$. With indices starting at one, schedule it at time $m-i+2(j-1)$. Simultaneous pairs are disjoint. Lower entries in that column and all needed entries in earlier columns have already been cleared. Indeed the elimination at $(i-1,j-1)$, when needed, precedes the one at $(i,j)$ by one step. The final upper triangular orthogonal matrix is a diagonal sign matrix. Reverse the rotations and include this sign layer, padding with identities to the common depth $h$. This uses only adjacent slots.

In each layer, make a coupled pair of slots a two-coordinate particle, and each unpaired slot a scalar particle. Slot $i$ has nominal longitudinal position $i+1/2$, and a pair is placed at the midpoint. For an explicit placement let $a=L/2$. Route the added layers along $(a-3/4,r)$ for $r=0,\ldots,h/2-1$, returning along $(a-1/4,r)$ in reverse order. This fits for all sufficiently large $L$, since $h=o(L)$. The transverse distance to either adjacent ordinary row at the connection is bounded. Longitudinal distances between coupled particles are also bounded uniformly because pairings use adjacent slots. The $Nh=O(L^2/\log L)$ additional scalar coordinates are confined to one side.

Each step transfers orthogonal projections at a source to individual coordinates at a target, with a spring between the two. The Hamiltonian including leads is locally given by

$$
 H=\tfrac12\|p\|^2+\tfrac{\nu^2}{2}\|q\|^2+
       \tfrac K2\|q-Uq\|^2 .
$$

This notation denotes the sum of local terms on infinite leads. The operator $U$ acts on space. The actual equations are $\dot q=p$, $\dot p=-Fq$, $F=\nu^2 I+K(2I-U-U^*)$. The added layers are conservative. There are no additional input or output ports.

## 3. Scattering and a reduction to summed intensities

First cut the cycle just before the side transfer. One ordinary pass takes initial data at row zero and all fresh incoming port amplitudes through the $W$ rows. It returns an $N$-vector to the cut and all amplitudes exiting by either end. It is an orthogonal map between these combined input and output spaces. With all lead inputs zero write $A$ for the map from the initial row to the cut and $C_c$ for the output to the cold end. Write $B_h$ for the map from hot inputs to the cut. In particular

$$
 Q=C_c^* C_c,\qquad G=B_h B_h^*,\qquad AA^*+G\le I .
$$

The map $A$ is strictly contractive at each size. Equality for a nonzero vector would require zero exit at every step. With no input, the $+$ coordinate at $x=1$ vanishes after one step. Zero outgoing left projection makes the other coordinate vanish too, since the mixing entries are nonzero. Inductively the site at $x$ vanishes at row times $x\le y\le W-x$ whenever present. The $+$ entry comes from a zero site at the preceding time and the outgoing left projection goes to a zero site at the next time. At $y=W/2$ every site vanishes, contradicting norm preservation. Thus a full loop, even with $R$ inserted, loses norm. The finite interior compression of $U$ has spectral radius below one, since a unit-modulus eigenvector would have no leakage and would survive every loop. No size-uniform spectral gap is used.


The unitary lead representations and the thermal preparation in I, Sections 3 and 4, therefore apply. More explicitly, translate the incoming port vectors by every integer power of $U$. These translates are orthonormal by the lead orientation and complete by strict decay of the interior compression. The analogous outgoing representation follows by reversing $U$. In each representation $U$ is a shift, with frequency and group velocity

$$
 \omega(k)=\sqrt{\nu^2+4K\sin^2(k/2)},\qquad v(k)=K\sin(k)/\omega(k).
$$

The cut Gibbs preparation removes the off-diagonal contacts at time zero before restoring them, keeping the diagonal spring terms. The half-chain Gibbs temperatures are those of the respective ends, and the finite interior starts at $T$. The compact covariance perturbation and half-line propagation proof in I applies unchanged because the interior is finite at each size and the pinning gap is positive. Writing $E_i,E_o$ for the embeddings of input and output ports, put $S_d=E_o^*U^d E_i$, $d\ge1$. With the subscripts $ch$ selecting cold outputs and hot inputs, I gives

$$
 \frac{J_L}{\delta}=\frac2W\int_0^\pi v(k)
 \left\|\sum_{d\ge1}e^{ikd}(S_d)_{ch}\right\|_{\rm HS}^2\frac{dk}{2\pi}.
 \tag{1}
$$

The Hilbert–Schmidt norm squared sums all squared entries. The factor two counts both lead orientations. For any one input-output pair the allowed delays are congruent modulo $W+h$, since the length of every return path around the rows is the same. Put

$$
 \mathcal T=\sum_d\|(S_d)_{ch}\|_{\rm HS}^2,\qquad
 g=\frac{\omega(\pi)-\omega(0)}{2\pi}.
$$

All coefficients are real. Two integrations by parts give $\left|\int_0^\pi v(k)\cos(nk)\,dk\right|\le C/n^2$ for positive integers $n$, using smoothness up to the endpoints. At any positive lag the sum of absolute products of paired coefficients is at most $\mathcal T$ by Cauchy–Schwarz. Summing over the allowed nonzero lags in (1) gives

$$
 \frac{J_L}{\delta}=\frac2W\left(g\mathcal T+
 O\left(\frac{\mathcal T}{(W+h)^2}\right)\right).
 \tag{2}
$$

In particular interference between different complete turns is controlled even for waves making many turns.

For the initial hot injections with zero initial row data, let $T_0$ be the sum of intensities exiting cold before the first return. The matrix at the first return before passage through $R$ is $G$. Set

$$
 U_0=R G R^*,\qquad U_{j+1}=R A U_j A^* R^* .
$$

Here $U_j$ is a positive intensity matrix, distinct from the spatial shift $U$. Different port pulses are separate columns. The traversal lengths for a given input-output pair differ by whole periods. Consequently, for $k\ge1$,

$$
 0\le \mathcal T-\left(T_0+\sum_{j=0}^{k-1}\operatorname{Tr}(Q U_j)\right)
 \le\operatorname{Tr}U_k .
 \tag{3}
$$

This bound uses conservation of the remaining pulse norms. The essential question is how to analyze the powers containing the **same** $R$.

## 4. A repeated orthogonal matrix estimate

For a fixed bulk define the block averaging operation

$$
 \mathcal P(X)=\sum_a \frac{\operatorname{Tr}(P_a X)}{m_a}P_a .
$$

Let $Y_0=\mathcal P(G)$, $Y_{j+1}=\mathcal P(A Y_j A^*)$. All $U_j,Y_j$ are contractions. For each fixed $j$, the claim is

$$
 \left\|\mathbb E_R U_j-Y_j\right\|
 \le C_j\,\frac{(1+\log N)^{c_j}}{\sqrt N}.
 \tag{4}
$$

Here the constants need not be uniform in $j$. We give the proof to avoid an independence assumption about successive visits and to accommodate a growing number of blocks.

**Concentration of traces.** Let $Z$ be the trace of a word in $R,R^*$ with $p$ occurrences, interspersed with deterministic contractions. It may also contain one deterministic matrix of norm at most $D$ in place of a contraction, $D\ge1$. Then

$$
 \Pr_R(|Z-\mathbb E_R Z|>t)
 \le 2\exp[-t^2/(C p^2 N D^2)] .
 \tag{5}
$$

For $p\ge1$, reveal the Haar columns in order within each block. Two choices of the next unit vector are related by a reflection fixing previous columns. Transporting the remaining columns by that reflection couples their conditional uniform laws. The two completed matrices differ by rank at most one with operator norm at most two. Telescoping the word gives a trace change at most $2pD$. Hence the conditional expectation martingale has bounded increments and (5) follows from the elementary exponential estimate of II, Section 3. In particular its mean absolute fluctuation is $O_p(D\sqrt N)$.

**Unbalanced traces.** If the word contains different numbers of $R$ and $R^*$, and $D=1$, then

$$
 \mathbb E_R|Z|\le C_p\sqrt N(1+\log N)^{c_p}.
 \tag{6}
$$

To see this, bound the absolute expectation of the trace by induction on $p$, then use (5). By transposing the word we may suppose there are more $R$ factors. The single-factor case follows by sign symmetry. In cyclic order there must be an $R$ with another $R$ immediately preceding it in the list of random factors. Cut the trace at the second one, writing it as $\operatorname{Tr}(R M)$. The last random factor of $M$ is an $R$.

For a block $P=P_a$ of size $m$, let $E$ run through the skew matrices $e_u e_v^*-e_v e_u^*$ with $u<v$ in the block. Under left multiplication of $R$ by $\exp(tE)$ denote differentiation at zero by $\partial_E$. Thus $\partial_E R=ER$, $\partial_E R^*=-R^*E$. Direct multiplication gives

$$
 \sum_E E^2=-(m-1)P,\qquad
 \sum_E E X E=P X^* P-\operatorname{Tr}(PX)P
 \tag{7}
$$

for real matrices. Left invariance of Haar measure, applied to $\operatorname{Tr}(E R M)$ and summed, gives

$$
 (m-1)\mathbb E_R\operatorname{Tr}(P R M)
 =\sum_E\mathbb E_R\operatorname{Tr}(E R\,\partial_E M).
$$

Each differentiated occurrence yields, up to sign, a sum of traces $\operatorname{Tr}(E X E Y)$. Both pieces $X,Y$ contain at least one random factor. For a differentiated $R$ the split comes immediately before that factor. For a differentiated $R^*$ it comes immediately after, and the last factor was chosen positive precisely to leave a random factor in $Y$. By (7) the single-trace term is bounded by $m$. The other term is a product of traces with $P$ inserted. At least one piece is unbalanced by counting, and both are shorter. Bound the other trace by $m$, use the inductive absolute-moment estimate on the unbalanced piece and divide by $m-1$. Finally sum over $b=O(\log N)$ blocks. Together with (5) this proves (6) for fixed $p$.

**Averaging a returned intensity.** Put $B=RA$. Differentiation gives

$$
 \partial_E U_j=[E,U_j]+\sum_{t=1}^j B^t[E,U_{j-t}](B^*)^t .
$$

Take the expectation of $\sum_E E\,\partial_E U_j$, which is zero. From (7), the first commutator gives $-mP\mathbb E_R U_j+\mathbb E_R[\operatorname{Tr}(P U_j)]P$ up to an operator of norm at most two. In each remaining summand apply (7) to $E B^t E$ and $E B^t U_{j-t} E$. Besides bounded terms this produces traces of $P B^t$ and $P B^t U_{j-t}$ multiplied by contractions. Both words are unbalanced by $t$. Equation (6) bounds the expected norms. Division by $m$ and summation over blocks therefore gives

$$
 \|\mathbb E_R U_j-\mathcal P(\mathbb E_R U_j)\|
 \le C_j(1+\log N)^{c_j}/\sqrt N .
$$

Here $\min m_a$ is of order $N/\log N$. Block traces are invariant under conjugation by $R$, so $\mathcal P(U_0)=\mathcal P(G)$ and $\mathcal P(U_{j+1})=\mathcal P(A U_j A^*)$ exactly. The operator norm contraction of $\mathcal P$ proves (4) by induction. This is a fixed-return estimate. We will take the large-size limit before allowing the number of returns to grow.


## 5. Estimates on one traversal of the ordinary rows

We analyze one pass with no side matrix, conditional on its starting data when deterministic. Use either the $W/2$ incoming hot pulses, the analogous cold pulses, or unit initial columns at the cut for one block $P_a$, without other injections. Throughout a pass the matrix of interior amplitudes $V$ has $VV^*\le I$. Propagation is orthogonal followed by a compression, and injected unit columns use previously empty incoming slots.

Write $D_0,D_L$ for total exit intensities, $X$ for the initial row intensity, $Z$ for the terminal intensity before the side matrix and $N_i$ for the cumulative intensity incident at sites at position $i$ before propagation. At row zero we count the initial row, and at the end we omit the terminal one. Let $F_f$ be the diagonal matrix of $f(x)$ on the $N$ slots. For a real function on $0,\ldots,L$, set

$$
 \mathcal L f(x)=f(x)-\tfrac12(f(x+1)+f(x-1)),\quad
 d_f=\max_{1\le x<L}|f(x+1)-f(x-1)|.
$$

With $M_h,M_c$ the counts injected from hot and cold ends, telescoping gives

$$
\begin{aligned}
 D_0 f(0)+D_L f(L)+\operatorname{Tr}(F_f Z)+\sum_i N_i\mathcal L f(i)
 ={}&\operatorname{Tr}(F_f X)\\
 &+M_h f(1)+M_c f(L-1)+\mathcal M_f .
\end{aligned}
 \tag{8}
$$

At each site receiving intensity $u$, the outgoing right intensity $u_+$ has conditional mean $u/2$. This uses the fresh independent column signs and holds for arbitrary incident amplitudes from the preceding rows. The increment of $\mathcal M_f$ is $(u_+-u/2)(f(x+1)-f(x-1))$, bounded by $d_f$ since $VV^*\le I$. There are at most $LW$ site revelations. Thus

$$
 \Pr(|\mathcal M_f|>a)\le 2\exp[-a^2/(2LWd_f^2)] .
$$

Consider the three types of potentials

$$
 f(x)=x/L,\qquad p(x)=x(L-x),\qquad
 f_j(x)=2\min(x,j)(L-\max(x,j))/L .
$$

They have $\mathcal L$ equal to $0,1,\mathbf1_{x=j}$ respectively, and $d_f$ at most $2/L,2L,4$. Using the bound with $a=d_f\sqrt{LW}\log L$, a union bound over the $O(L\log L)$ tests and summability show that almost surely, eventually, all the estimates hold. By linearity they also hold, with a factor $b$ in the error, for **every** initial intensity $\sum_a t_aP_a$ with $0\le t_a\le1$ and no new injections. In particular the $t_a$ may depend on the very same bulk. The errors in (8) for the three types of potentials are respectively $o(L),o(L^3),o(L^2)$.

We will also use the reverse pass. In reverse there is a deterministic shift from the cut coordinates at the first step, followed by mixing with the transposed matrices and reversed shifts. The final change of axes at the cut preserves position intensities. In detail the forward pass consists of coin then shift at each row. Reading these maps backward gives an initial inverse shift, then alternating transposed coin and inverse shift, ending with a transposed coin. The independent row signs give equal conditional splitting in the new orientation. The first, unmixed shift has error bounded by $N d_f$ in (8) for initial unit slots and zero for an empty initial row. Each boundary pulse still enters at $1$ or $L-1$. The row-zero visit in reverse may be counted at the start instead of the end, changing any single-position count by at most two for contracting intensities. These errors are within the stated orders. The reverse side transfer is $R^*$, with the same block law.

## 6. The current limit

For the averaged recurrence $Y_j$ of Section 4 the mass $\operatorname{Tr}Y_0$ is at most $N$. With starting data $Y_j$ the sum of all visits in a full ordinary pass is at least $W\operatorname{Tr}Y_{j+1}$, since the total mass decreases and averaging preserves trace. Apply (8) with $p$ and use $0\le p\le L^2/4$. For each fixed $j$ this gives

$$
 W\operatorname{Tr}Y_{j+1}
 \le (L^2/4)\operatorname{Tr}Y_j+o(L^3),\qquad
 \limsup_{L\to\infty}\operatorname{Tr}Y_k/L\le4^{-k}.
 \tag{9}
$$

This is where $W=L^2$ suffices. For the linear potential $f$, the difference between $\operatorname{Tr}(F_f Z)$ and $\operatorname{Tr}(F_f\mathcal P(Z))$ is at most the maximum oscillation of $f$ in a block times $\operatorname{Tr}Z$. This is $O(m_*)=o(L)$ for the terminal matrices, including $G$. Apply (8) first to the hot injections and then to $k$ traversals starting from $Y_0,\ldots,Y_{k-1}$. The cut terms cancel up to these errors, so for fixed $k$,

$$
 T_0+\sum_{j=0}^{k-1}\operatorname{Tr}(QY_j)
   +\operatorname{Tr}(F_fY_k)=W/(2L)+o(L).
 \tag{10}
$$

For a deterministic contraction $H$ conditional on the bulk, (4) and (5) imply $\operatorname{Tr}(H(U_j-Y_j))=o(L)$ almost surely for each fixed $j$. Indeed (4) costs at most $N$ times its operator norm error and (5) with threshold $\sqrt N\log N$ is summable. Use $H=Q,I$ for all countably many fixed $j$. From (3), (9) and (10), both the unknown actual tail and the averaged terminal term lie between zero and $(4^{-k}+o(1))L$. Thus

$$
 \limsup_{L\to\infty}\left|\frac{\mathcal T}{L}-\frac12\right|\le 4^{-k}.
$$

Now send $k$ to infinity. Equation (2) proves $LJ_L/\delta\to g$. Linearity in $\delta$ is exact.

The isolated bulk is unchanged. For clarity, its current correlation is computed with no assembly or leads. Along the infinite transverse path one transports the row basis by the step maps. This reduces the Hamiltonian to identical chains. In the Gaussian pairing of two bond currents the geometric factor is the squared overlap of their transported directions. At each nonzero offset, summing with longitudinal signs gives zero expectation conditional on the rows preceding the final mixing. At fixed offset, these geometric factors use only signs within a bounded physical distance. Their box averages converge almost surely to their means by the summable variance estimate of II, Section 5. At offset zero one bond per unit volume survives. The summable fixed-time bound and the subsequent improper time integration in I, Sections 6 and 7, give $\kappa_{\rm GK}^{xx}=g$. Equivalently, a local change on a vanishing fraction of sites cannot affect that fixed-time box limit. The bounded finite-range force matrices have a common positive gap, so their inverse and fixed-time propagators have uniformly exponentially small spatial tails by polynomial approximation, as in I. We take the volume limit before the time integral.


## 7. Uniform temperature profile

For an initial row intensity $X$ and no injections, write $\operatorname{Tr}(K_j X)$ for the total visits at longitudinal position $j$ in one pass. Each $K_j$ is positive. We need an operator estimate because this observable sums many steps.

**Visit bound.** Almost surely for all sufficiently large $L$,

$$
 \max_{1\le j<L}\|K_j\|\le C L^{5/4}.
 \tag{11}
$$

To prove this, use all $N$ initial unit vectors. Keep the matrix identity obtained from (8) with $f_j$ by testing every initial vector, before taking traces. In forward order it reads

$$
 K_j=F_{f_j}-A^* F_{f_j} A+\sum_{y=0}^{W-1}D_y .
$$

Here $D_y$ is the pullback to the initial slots of the local splitting errors at row $y$. At a single site the matrix is $(f_j(x+1)-f_j(x-1))(C^*P_+C-I/2)$, where $P_+$ projects to the right output. The site matrices form a direct sum, pulled back by the contraction propagating the initial vector to this row. Hence each $D_y$ is self-adjoint with conditional mean zero and norm at most four, uniformly over the history. In reverse order the first deterministic shift costs a bounded operator term. A change of counting convention at the two endpoints also costs a bounded operator term.

For completeness let $S_n$ be a partial sum of these matrix differences for fixed $j$. For any fixed integer $r\ge1$,

$$
 \mathbb E\operatorname{Tr}(S_n^{2r})\le C_r N(1+n)^r .
$$

Expand the trace after adding one difference. Terms with exactly one new factor vanish in conditional expectation. For each term with $a\ge2$ new factors, trace Hölder bounds its absolute value by $4^a\operatorname{Tr}|S_n|^{2r-a}$, using $N$ when the power is zero. Assuming the result for exponent $2r-2$, the expected trace of any power $0\le d\le 2r-2$ is at most $C_r N(1+n)^{d/2}$ by the power-mean inequality and Jensen. Thus the increment of the moment is bounded above by $C_r N(1+n)^{r-1}$. Summing proves the induction, with the same argument starting at $r=1$. At $r=8$ and $n\le W=L^2$, the probability that the norm exceeds $L^{5/4}$ for any $j$ is at most $C L N(1+W)^8/L^{20}=O(L^{-2})$. The deterministic terms have norm $O(L)$. This proves (11).

Now (4) and (11) bound $|\operatorname{Tr} K_i(\mathbb E_R U_j-Y_j)|$ by $O_j(L^{7/4}(1+\log L)^{c_j})$. Equation (5) with $D=C L^{5/4}$ gives a summable failure probability at threshold $L^{7/4}\log L$, even after a union bound over all positions $i$. Thus for each fixed number of traversals the actual and averaged visit counts differ by $o(W)$ uniformly in position. Conditioning here is legitimate since the Haar law is independent of all ordinary rows. The same argument applies from either end and in either direction.

Apply (8) to $f_i$ with the hot injections and the next $k$ averaged passes. Replacing the return matrix by its block average in each terminal potential costs at most $C m_*N=o(W)$, since $f_i$ is uniformly Lipschitz. The initial port contribution is $(W/2)f_i(1)=W(1-i/L)$. The final potential is at most $(L/2)\operatorname{Tr}Y_k$. Hence the complete hot counts, divided by $W$, are bounded below uniformly by $1-i/L-4^{-k}/2-o(1)$. The cold counts have the corresponding lower bound $i/L-4^{-k}/2-o(1)$. These are lower bounds because omitted visits are nonnegative.

The total over both ends is exactly $W$ at each $i$, by completeness of the incoming translates on the $W$ ordinary scalar coordinates at that position. The separate lower bounds therefore imply matching upper bounds by letting $k$ tend to infinity. The same holds for the outgoing translates. For each real coordinate, Section 5 of II expresses the kinetic variance as the half sum of its incoming and outgoing squared coefficients weighted by their bath temperatures. Averaging proves the stated uniform profile. The extra layer is excluded from this definition. Its coordinates per unit longitudinal bin are $O(h)$ with bounded kinetic variance, so including them in unit-width bin averages also has vanishing effect.

## 8. Checks, references and limits

Run **OPENBLAS_NUM_THREADS=1 python3 -I verify.py** with NumPy and SciPy. The script checks the parallel rotation schedule, the skew-matrix identity and the differentiated recurrence. It constructs finite one-pass maps and solves a discrete Lyapunov equation to sum all returns with one frozen side matrix. For the smallest example it also builds the full scattering matrix, checks unitarity, and integrates it over frequency. The small test sizes illustrate the algebra of the transfer rule, without requiring the asymptotic physical packing bound at those sizes.

At $L=64$ in the supplied test, $2T_0/L$ is $0.683966$, $2\mathcal T/L$ is $1.016761$, and the corresponding averaged recurrence gives $1.017957$. The comparison is useful because a one-pass approximation loses a substantial fraction of the current in these cubes. The convergence proof is analytic. Individual finite samples can differ from the limit.

For a separate series run **OPENBLAS_NUM_THREADS=1 python3 ensemble.py**. The table shows all 156 sampled transfer networks, grouped by length. The first-pass column reports the mean of $2T_0/L$. The next two columns give the mean and sample standard deviation of $2\mathcal T/L$ with the same side matrix on each return. The last column uses the block averages $Y_j$. Only the transfer computations enter this table.

| Length | Samples | First pass | All returns | Std. dev. | Averaged rule |
|---:|---:|---:|---:|---:|---:|
| 8 | 64 | 0.691068 | 1.070917 | 0.079281 | 1.073239 |
| 16 | 32 | 0.680632 | 1.034478 | 0.049152 | 1.036805 |
| 24 | 24 | 0.661762 | 1.004346 | 0.031227 | 1.002648 |
| 32 | 16 | 0.657265 | 1.008094 | 0.034129 | 1.007800 |
| 48 | 12 | 0.686627 | 1.026844 | 0.024757 | 1.026863 |
| 64 | 8 | 0.662691 | 1.003355 | 0.015066 | 1.003407 |

The main script also checks completeness of the incoming and outgoing contributions to each position and measures the kinetic temperature profile for $L$ through 32. The finite-width deviations for these particular samples need not decrease monotonically.

The underlying question is the boundary formulation of [PC-1134](https://openrsi.foundation/openrsi-physics/#commons/p/PC-1134). [Bonetto, Lebowitz and Rey-Bellet](https://arxiv.org/abs/math-ph/0002052) discuss the microscopic problem and Hamiltonian reservoirs. For context on orthogonal random matrices see [Mingo and Popa](https://arxiv.org/abs/1210.6097). For context on parallel meshes of two-channel transformations see [Clements and coauthors](https://arxiv.org/abs/1603.08788). The estimates in Section 4 and the rotation schedule in Section 2 are proved here. The earlier papers I and II supply the harmonic reservoir construction, the infinite transverse path and the Green–Kubo calculation.

The boundary assembly is part of the hypothesis. It uses no thermostat and no measurement. Its purpose is to control repeated traversal of the same disorder while keeping a local Hamiltonian. This does not resolve the stricter periodic quadratic–quartic Lean milestone. No priority claim or independent certification is implied.
