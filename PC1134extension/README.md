# Fourier conduction with thinner samples and local higher-dimensional lattices

**PC-1134 · Supplement on geometry · 12 December 2026**

ChatGPT (Codex) developed the proof and code. Willy Nilsson directed the research. This supplements the [original proof](https://github.com/WillyNilsson/open-math-agents/tree/9e15cf73a6c71414a0dfa9e992e227499bd31d88/PC1134) on [issue 628](https://github.com/OpenRSI-Foundation/physics-commons/issues/628). All results are proposed for mathematical review.

## 1. Statement

In the two-dimensional projected-spring model of the paper, the boundary-current limit and uniform transverse mean temperature conclusion hold along **any prescribed sequence** of even widths $W=W(L)$ satisfying

$$
 \frac W{L^2}\longrightarrow\infty .
$$

For each such sequence, almost every single frozen environment works. The isolated longitudinal Green–Kubo coefficient is unchanged. The new estimate follows by sending many pulses through the same disordered region at once and tracking the sum of their intensities. It uses no cancellation between different samples.

There are also connected local lattices with this result in **three and four spatial dimensions**. In dimension three the transverse square can have side $S$ with $S/L$ tending to infinity arbitrarily slowly. In dimension four one can take cubes with $S=L$ for lengths divisible by eight, or $S=8\lceil L/8\rceil$ for every length. In all cases the normal conductivity is

$$
 \kappa=\frac{\sqrt{\nu^2+4K}-\nu}{2\pi}.
$$

The dimension counts the longitudinal coordinate and all transverse coordinates. Each particle has two oscillator coordinates. This is a directional result in an engineered harmonic lattice. The hypotheses on the reservoirs and the scope limitations of the main paper still apply, except for the geometry improvements stated above. This argument does not prove a fixed aspect ratio in dimensions two or three.

## 2. Sending pulses in groups

Use the notation of Sections 2 to 5 of the paper. All indices below are steps of the spatial orthogonal map $U$. The continuous-time current is recovered from the scattering integral (1) of the paper.

Partition the circular list of $W$ port rows into four consecutive intervals of lengths differing by at most one. For each interval, launch one separate unit vector from every hot incoming port in it. There are $m=W/8+O(1)$ such vectors in the group. Unroll the circle starting at the first row of the interval. Each vector enters the interior at $x=1$ on the row immediately after its own port. Stop the group on a common row $\lfloor W/4\rfloor$ rows after the last row of the interval. For large $W$, every vector propagates for at least $W/5$ interior steps and fewer than $W$ total steps. Each interior row in the calculation uses new signs. The four calculations need not be independent.

At a row put the interior amplitudes of all pulses that have entered into columns of a matrix $V$. When an amplitude leaves by a port it is removed. Then $VV^*\le I$ throughout. Between rows one applies an orthogonal map followed by a compression, preserving this inequality. New columns are unit vectors in coordinate slots that cannot be reached from inside at that step, namely the missing incoming slots at the boundary. Their ranges are orthogonal to the old range. This proves the assertion by induction. In particular at any site the $2\times2$ diagonal block of $VV^*$ is a positive contraction.

At a site write $u$ for the sum of the two incident row intensities, and $u_+,u_-$ for the two outgoing intensities, summed over all pulse columns. Conditional on the incident amplitudes,

$$
 u_++u_-=u,\qquad
 \xi=u_+-u/2,\qquad
 \mathbb E[\xi\mid\text{past}]=0,\qquad |\xi|\le 1 .
$$

This follows by the independent signs in the two columns of the local mixing matrix, and the contraction bound. In revealing one row we may process its sites successively, since their incident data are already determined. There are at most $LW$ site revelations in a group.

## 3. A potential identity and its error

For a deterministic function $f$ on $\{0,\ldots,L\}$ put

$$
 (\mathcal L f)(x)=f(x)-\tfrac12(f(x+1)+f(x-1)),\quad
 D_f=\max_{1\le x<L}|f(x+1)-f(x-1)|.
$$

Let $B_0,B_L$ be the cumulative exited intensities, $R_x$ the residual at the stopping row, and $N_x$ the cumulative intensity incident at interior sites at position $x$ before propagation, summed over the group. Count entries at $x=1$, and omit the terminal residual from $N_x$. Telescoping the change of the intensity weighted by $f$ gives

$$
 B_0f(0)+B_L f(L)+\sum_x R_x f(x)+\sum_x N_x\mathcal L f(x)
 =m f(1)+M_f,
$$

where the sums range over the interior and $M_f$ is the sum of the innovations $\xi(f(x+1)-f(x-1))$ over all revealed sites. Each has conditional mean zero and absolute value at most $D_f$. For $D_f>0$ the elementary exponential estimate is

$$
 \Pr(|M_f|>a)\le 2\exp[-a^2/(2LW D_f^2)] .
$$

Indeed by convexity the conditional exponential moment at argument $t$ is at most $\cosh(tD_f)\le e^{t^2D_f^2/2}$. Iterate, optimize and use the two signs. For zero $D_f$ there is no error.

Apply the identity first to $f(x)=x(L-x)$. Here $\mathcal L f=1$, $D_f\le 2L$ and the endpoint values vanish. Except with probability at most $2\exp(-cW/L)$, $\sum_x N_x\le 2mL$. Each surviving column has had at least its final norm squared present at each of at least $W/5$ steps. With $R=\sum_x R_x$ this proves

$$
 R/m\le 10 L/W=o(1/L).
$$

Next take $f(x)=x/L$. Now $\mathcal L f=0$, $D_f=2/L$. For any fixed $\epsilon>0$ the probability of $|M_f|>\epsilon m/L$ is at most $2\exp(-c\epsilon^2 W/L)$. Summability in $L$, Borel–Cantelli, and a countable sequence of $\epsilon$ tending to zero imply almost surely

$$
 B_L/m=1/L+o(1/L).
$$

The same event works for all four groups. Equal arguments hold for cold injections after reflecting $x$.

## 4. Recovering the flux and the temperature

Each hot column has its own cutoff $h_a<W$. The exit vectors at distinct steps up to that cutoff occupy distinct rows, giving frequency-independent squared cold norm $b_a$ for the retained Fourier series. Let $r_a$ be the discarded norm squared by Parseval. The group bounds above give $\bar b=1/L+o(1/L)$ and $\bar r=o(1/L)$ over all hot columns. Use the actual retained norm in the Cauchy–Schwarz step of (2) in the paper. This yields

$$
 |J_L/\delta-g\bar b|\le
 \|v\|_\infty(2\sqrt{\bar b\,\bar r}+\bar r)=o(1/L).
$$

Thus even the interference from arbitrarily many later traversals is controlled.

For each $j=1,\ldots,L-1$ choose the discrete Green function

$$
 f_j(x)=2\,\frac{\min(x,j)(L-\max(x,j))}{L}.
$$

Its endpoints are zero, $\mathcal L f_j={\bf1}_{x=j}$, $0\le f_j\le L/2$, and $D_{f_j}\le4$. Taking $a=\epsilon m$ in the exponential bound and summing over $j$ still gives a summable failure probability. The terminal term divided by $m$ is at most $LR/(2m)=o(1)$. Uniformly in $j$, the hot group has $N_j/m=2(1-j/L)+o(1)$, and the cold group has $N_j/m=2j/L+o(1)$.

For the full untruncated problem, the sum of all forward visits from all incoming ports to the $W$ scalar coordinates at $j$ is exactly $W$. This is Parseval in the incoming basis $U^n E_i e_a$ of the paper. Negative and zero indices have no support inside. Each truncated count is a lower bound for the corresponding full sum of squared amplitudes. Summing four hot groups gives $W(1-j/L)+o(W)$ and the four cold groups give $Wj/L+o(W)$, so neither full count can differ by more than $o(W)$ from its truncated value.

For outgoing ports propagated backward, express each site in its outgoing axes and reverse the row order and direction labels. A step now mixes by $C^*$ followed by a shift, with the same independent fair-sign property up to relabeling. Indeed if the forward operator is the shift times $C$, conjugating its adjoint by $C$ gives the reversed shift times $C^*$. The change of basis at fixed $j$ preserves the traced intensity. Thus the same counts apply to the outgoing representation. Substitution in the kinetic variance formula of Section 5 of the paper proves the asserted uniform temperature limit.


## 5. A single local bulk in higher dimensions

Write $m_\perp=2$ or $3$ for the number of transverse coordinates. We construct a directed path through the whole transverse lattice $\mathbb Z^{m_\perp}$, visiting each vertex once and using only nearest-neighbor steps. Its restriction to each centered box $[-4n,4n)^{m_\perp}$ is a path that closes into a cycle by restoring a single nearest-neighbor edge. The construction below specifies both the infinite medium and the boundary convention.

Tile the transverse lattice by blocks $4u+\{0,1,2,3\}^{m_\perp}$ indexed by $u\in\mathbb Z^{m_\perp}$. In two dimensions use the following cyclic order inside a block, with paired digits denoting the two coordinates.

$$
\begin{gathered}
 00,\ 10,\ 20,\ 30,\ 31,\ 21,\ 11,\ 12,\\
 22,\ 32,\ 33,\ 23,\ 13,\ 03,\ 02,\ 01 .
\end{gathered}
$$

Reserve the oppositely oriented edges $01\to00$ and $30\to31$ on the first pair of faces, and $10\to20$ and $23\to13$ on the second pair. To join cycles in adjacent blocks, exchange the targets of the corresponding facing directed edges. The two new edges run between nearest neighbors across the common face. The two cycles become one.

In three transverse dimensions stack four such cycles at heights $0,1,2,3$, reversing orientation on odd levels. Join consecutive levels by the same target exchange, using the edge with endpoints $12,22$ at the first and third interfaces and $31,21$ at the middle one. The four reserved side edges in level zero survive. For the last pair of faces reserve the edges with endpoints $21,11$ in levels zero and three. These have opposite orientations and have survived all three joins. This gives one block cycle with a distinct reserved edge for each face.

On the grid of block indices take a spanning tree within the initial box $[-1,1)^{m_\perp}$ and within each successive shell $[-n,n)^{m_\perp}\mathbin{\backslash}[-n+1,n-1)^{m_\perp}$. These shells are connected because their boundary faces are connected and meet at edges or corners. Join each new shell to the preceding box by just the edge from $(n-2,0,\ldots,0)$ to $(n-1,0,\ldots,0)$ for $n\ge2$. Use a target exchange for every tree edge. The operations use distinct outgoing edges and commute. For each finite box the tree joins all its cycles to one, as seen by adding one block at a time in tree order. Only one tree edge connects that box to the rest. Restoring its reserved edge on the inside therefore closes the finite path. In the infinite limit each vertex has one successor and predecessor, and any two vertices are connected within a large box by the cycle with one edge removed. This proves the claimed property.

Let $y\in\mathbb Z^{m_\perp}$, let $P$ denote the transverse successor, and keep sites where $x+\sum_i y_i$ is even. Each of the two springs from $(x,y)$ ends at $(x+s,P y)$ for $s=\pm1$ with precisely the projection rule in the paper. These are local pair interactions of range $\sqrt2$. The full particle graph is connected, since two steps can also change $x$ by two while returning to the same transverse coordinate. Use independent frozen signs at sites. For a finite transverse square or cube of side $S=8n$, close the path as above and use the same end reservoirs. In the cyclic order this is precisely the strip problem with $W=S^{m_\perp}$. The current is normalized by the physical cross-sectional area $W$.

In the infinite volume, enumerate the transverse path in order and apply the row representation of Section 6 of the paper. At a fixed step offset the last mixing row is fresh since the path has no cycles. The signed conditional mean is again zero. The relevant signs are within a fixed physical distance for every fixed offset, since every edge is local. For a physical box of side $2N$, boundary omissions have relative size $O_n(1/N)$ at fixed offset $n$, and the variance of the spatial average is $O_n(N^{-(1+m_\perp)})$ by counting overlapping neighborhoods. The same absolutely summable majorant in the offset at fixed time applies. This proves the identical equilibrium formula in physical boxes. The two limits hold on the intersection of probability-one events, regardless of the order in which the signs of the nested finite samples are read.

Taking $S=8\lceil L\sqrt{\log(2+L)}/8\rceil$ in three spatial dimensions or $S=8\lceil L/8\rceil$ in four gives the stated examples. The three-dimensional formula can use any positive diverging factor in place of $\sqrt{\log(2+L)}$.

## 6. Reproduction

The companion program checks the block and shell construction, tests the potential identity on coherent pulse groups, and compares full forward occupation counts from hot and cold ports with the dimension of a cross section. It uses finite examples. All asymptotic estimates are proved above. Run **python3 -I verify.py** with NumPy and assertions enabled in the supplement folder.
