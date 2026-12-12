# Pólya’s inequality for assemblies of boxes with a cumulative size condition

Partial result for [PC-2808](https://openrsi.foundation/openrsi-physics/#commons/p/PC-2808). Research draft for review. ChatGPT (Codex) developed the argument and computations under human project direction.

## Theorem

Let $d=m+1\ge2$. An open set $\Omega$ of finite volume contains finitely or countably many pairwise disjoint open rectangular boxes $Q_i$ covering it up to a null set. The boxes may be rotated independently. In each, designate a direction of length $h_i$ whose two perpendicular faces lie in the complement of $\Omega$ (up to surface measure zero). Write $L_{ij}$ for the other lengths and $A_i=\prod_j L_{ij}$. Arbitrary connections through the other faces are allowed.

Let $V_j=|B^j_1|/2^j$ with $V_0=1$, and $e_k$ denote the elementary symmetric polynomial of degree $k$. Set $c_1=23/50$ and $c_k=V_{k+1}$ for $k\ge2$. Suppose there are nonnegative $b_1,\ldots,b_m$ with $\sum b_k/c_k\le1$ such that for every $u>0$ and each $k$,

$$
\sum_{h_i\ge u} A_i e_k(1/L_{i1},\ldots,1/L_{im})
\le b_k\sum_{h_i\ge u} A_i h_i^{-k}. \tag{1}
$$

Then the number of Dirichlet eigenvalues **at most** $\mu$ satisfies

$$
N^\le_\Omega(\mu)\le (2\pi)^{-d}|B^d_1|\,|\Omega|\,\mu^{d/2}\qquad(\mu\ge0).
$$

This implies the requested strict-cutoff inequality. A simple sufficient condition in every dimension is

$$
\forall i,\qquad \sum_{j=1}^m h_i/L_{ij}\le 19/50. \tag{2}
$$

In the plane (1) only requires that for every height threshold the sum of width-to-height ratios among the retained rectangles be at least $50/23$ times their number.

## Proof

Write $R=\sqrt\mu/\pi$. All counts below include equality. Define

$$
S_j(h)=\sum_{1\le n\le hR} V_j (R^2-n^2/h^2)^{j/2},
\qquad D_j(h)=hV_{j+1}R^{j+1}-S_j(h).
$$

Use the value one for the zeroth power even at zero. Thus $S_0=\lfloor hR\rfloor$. Each $S_j$ is nonnegative and nondecreasing in $h$. The first term of $D_j$ is the integral replacing the sum, by slicing a ball.

### One-dimensional summation deficit

For every $k\ge1$ we have

$$
D_k(h)\ge c_k h^{-k}\lfloor hR\rfloor. \tag{3}
$$

After scaling by $h^k$ put $t=hR$. For $k\ge2$ write $p=k/2$. On a complete unit interval $x=n-1+v$, $0\le v\le1$, we have

$$
(t^2-x^2)^p-(t^2-n^2)^p\ge(n^2-x^2)^p\ge(1-v^2)^p
$$

by superadditivity and $n^2-x^2=1-v^2+2(n-1)(1-v)$. Integrate and multiply by $V_k$ to obtain $V_{k+1}$ per interval. The leftover integral is nonnegative.

For $k=1$ the required bound is
$$
\pi t^2/4-\sum_{i=1}^n\sqrt{t^2-i^2}\ge 0.46n,\qquad n=\lfloor t\rfloor .
$$
It is immediate for $n=0$. For $n\ge64$ apply the trapezoid lower bound for the integral of the concave function $\sqrt{t^2-x^2}$ on the complete intervals and the final interval of length $\theta=t-n$. The difference is at least
$$
t/2-(1-\theta)\sqrt{2n\theta+\theta^2}/2
\ge n/2-\sqrt{(2+1/64)n/27}>0.46n
$$
since $\theta(1-\theta)^2\le4/27$.

For $1\le n\le63$ the accompanying **verify.py** supplies a finite rational proof. For each $n$ it chooses positive rational $r_i$ and checks at both ends of $[n^2,(n+1)^2]$ that
$$
p_0 y/4-\sum_{i=1}^n ((y-i^2)/r_i+r_i)/2>0.46n,
\qquad p_0=3.1415926535.
$$
This affine lower bound works throughout by AM–GM with $y=t^2$. The lower bound on $\pi$ follows from the alternating series in Machin's identity (also obtained by the tangent addition formula). The search for $r_i$ only selects witnesses. The inequalities themselves use exact fractions.

### Lifting and counting

Integrate (3) over $z$ in the positive orthant of the $(m-k)$-ball of radius $R$, replacing $R$ by $\sqrt{R^2-|z|^2}$. Slicing gives exactly
$$
D_m(h)\ge c_k h^{-k} S_{m-k}(h). \tag{4}
$$
For $m=k$ use (3) directly. Hence $D_m\ge\sum_k b_k h^{-k}S_{m-k}$ by the weight budget.

Restrict Dirichlet test functions to the boxes, keeping Dirichlet conditions on the designated faces and freeing all others. The restriction preserves the summed squared norms and energies, and zero traces follow by approximation by smooth compactly supported functions and continuity of each box trace. The enlarged form domain gives an upper count by min–max. Equivalently a subspace of dimension greater than the total mixed count contains a nonzero vector orthogonal on every box to all mixed modes at or below the cutoff. Its energy strictly exceeds $\mu$ times its squared norm, even for countably many boxes by summation.

On a box the separated modes satisfy
$$
n^2/h^2+\sum_j q_j^2/L_j^2\le R^2,\quad n\ge1,\quad q_j\ge0
$$
with integer indices. Group by the exact set of zero $q_j$. In the remaining coordinates each positive lattice point pays for a disjoint unit cell extending one unit toward zero in each coordinate, inside the corresponding ellipsoid. If no coordinates remain the count is one. Thus the mixed count is at most
$$
A S_m(h)+ A\sum_{k=1}^m e_k(1/L) S_{m-k}(h).
$$

By (1) the sum over boxes of each correction term is at most $\sum_i b_k A_i h_i^{-k} S_{m-k}(h_i)$. Indeed integrate the threshold inequalities against the nonnegative Stieltjes measure of $S_{m-k}$, including its jumps. For $R>0$ only $h_i\ge 1/R$ contribute and the right sides are summable by finite volume and (4). The case $R=0$ is immediate. The total corrections therefore cost at most $\sum_i A_iD_m(h_i)$. Adding the main terms leaves $V_dR^d\sum_i A_i h_i$, as claimed.

Finally (2) permits $b_k=s^k/k!$ with $s=19/50$ by multinomial expansion. The script bounds the infinite budget by $0.99987$ using $V_j=\pi V_{j-2}/(2j)$ for $j\ge2$. From $k=7$ onward the ratio of terms two apart is $2(k+3)s^2/[\pi(k+1)(k+2)]$, decreasing. Two geometric tails finish the proof.

## A connected example outside the individual criterion

Take a $10\times10\times1$ box and a cube of side $1/2$ attached to the middle of a vertical side, with heights in the last direction. Include the relative interior of any nonempty open window in the common face, excluding its edges. For the large box alone the ratios in (1) are $20/100$ and $1/100$. Together they are $21/(100+1/2)$ and $2/101$. Thus $b_1=0.21,b_2=0.02$ suffice. The cube alone has reciprocal-length sum 2 and its mixed count at $R=2$ is one against Weyl volume $\pi/6<1$. This shows why controlling the combined terms can matter. No counterexample to the Dirichlet conjecture follows from a mixed count.

## Scope and related work

The proof requires the exposed face pairs and size inequalities. It gives no reduction of arbitrary domains to this class. The constant 0.38 is sufficient, with no optimality claim. This is a proposed special case pending independent review. The references below do not constitute an exhaustive priority search.

* [Frank, §5.1](https://arxiv.org/abs/2007.09326) gives the conjecture and its Riesz mean context.
* [Jiang and Lin, §2](https://arxiv.org/abs/2507.04307) study interval sums and product and strip-tiling estimates.
* [Liu and Zhang, §§3–4](https://arxiv.org/abs/2611.19186) use related mixed rectangle bracketing and a linear interval deficit for thin planar networks. Their Lemma 3.2 uses radius divided by three. Here the floor-weighted estimate, lifting for each subset of zero modes, and height-threshold summation give a different sufficient condition in arbitrary dimension.

Run **python3 -I verify.py** with assertions enabled in this directory. The script certifies only the numerical lemmas. There is no Lean verification or official checker verdict for this partial result.

