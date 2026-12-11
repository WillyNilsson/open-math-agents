# The density–swap crossover through a block comparison

11 December 2026. Project direction: Willy Nilsson. Derivation and writing:
ChatGPT. Status: complete written proof, internally cross-audited with exact
computational checks; no full-theorem Lean certificate, mathematical-priority,
external acceptance or PC-911 completion claim.

## Theorem and conventions

Use the same East chain as the previous package: N sites, product Bernoulli(c)
equilibrium, fixed excited boundary at site 0, flips at rates c eta_(i-1)
and q eta_(i-1), q=1-c, and adjacent exchanges at rate epsilon. Baseline
flip clocks are unchanged. Let gamma_N be its full L2 spectral gap.

For every N>=1 and 0<c<=1/2,

\[
\boxed{\epsilon\ge32/c\quad\Longrightarrow\quad
\gamma_N(c,\epsilon)\ge c/288.}\tag{1}
\]

Consequently, for every positive epsilon,

\[
\boxed{\gamma_N(c,\epsilon)\ge
\min\{c/288,\epsilon c^2/9216\}.}\tag{2}
\]

The second statement follows by monotonicity when epsilon>=32/c and by
H_epsilon >= (epsilon c/32) H_(32/c) when epsilon<=32/c.

Combining (2) with the previously proved finite-size count-IAT lower bounds
shows, whenever c<=epsilon, Nc>=4 and 0<c<=1/2,

\[
\frac1{9216}\min(c,\epsilon c^2)\le\gamma_N
\le20\min(c,\epsilon c^2),\tag{3}
\]
\[
\frac1{20}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.\tag{4}
\]

Constants are deliberately conservative. In particular epsilon of order
1/c is sufficient for size-uniform count IAT of order 1/c; the earlier
empty-interval lower bound makes that order necessary in large systems.
The regime epsilon much smaller than c remains outside the matching claim.

All Dirichlet forms below use E(f)=<f,-Lf>, so an unordered reversible
transition contributes once after summing the two directions with a factor
one half. B denotes the adjacent-exchange generator with unit rate.

## 1. An elementary canonical exchange bound

On the uniform k-particle slice of n sites,

\[
\operatorname{Var}_k f\le n^2\langle f,Bf\rangle_k.\tag{5}
\]

Here B is minus the adjacent-swap generator. The trivial slices k=0,n have
zero variance.

First let E_complete be the sum of Dirichlet energies for all transpositions
(i,j), each at unit rate. Induction on n proves

\[
\operatorname{Var}_k f\le(2/n)E_{\rm complete}(f).\tag{6}
\]

For a fixed coordinate j, condition on eta_j. The conditional variances
are bounded inductively by 2/(n-1) times the energy of transpositions not
involving j. Let p=k/n and let m_1,m_0 be the two conditional means. Couple
the eta_j=1 conditional law to the eta_j=0 law by choosing a uniformly random
zero among the other n-k coordinates and swapping it with j. Both marginals
are the required uniform slice laws. If E_cross(j) is the energy of all
transpositions involving j, direct counting gives

\[
E_{\rm cross}(j)=np(1-p)\,\mathbb E[(f(X)-f(Y))^2].
\]

Thus the between-means variance p(1-p)(m_1-m_0)^2 is at most
E_cross(j)/n. Average the conditional variance decomposition over j. Each
transposition occurs in n-2 internal collections and two cross collections,
so the resulting coefficient of E_complete is

\[
\frac{2(n-2)}{n(n-1)}+\frac2{n^2}\le\frac2n.
\]

The one-coordinate base cases are trivial, and this proves (6).

Route a transposition (i,j), d=j-i, through the standard adjacent-swap word
of length 2d-1. Each edge between i and j occurs at most twice. Uniform slice
measure is invariant under every intermediate permutation. Cauchy–Schwarz
therefore gives E_ij <=4d sum_(r=i)^(j-1) E_(r,r+1). For a fixed edge r,

\[
\sum_{i\le r<j}(j-i)=\frac{nr(n-r)}2\le\frac{n^3}8.
\]

Hence E_complete <=(n^3/2) E_adjacent. Combined with (6), this proves (5),
including all factors in the path comparison.

## 2. A closed block conditioned to be nonempty

Consider n>=2 sites with only internal East edges and adjacent exchanges.
There is no reservoir. The empty configuration is absorbing and the
nonempty configurations form one irreducible class when epsilon,c>0.
Use product Bernoulli(c) conditioned on nonemptiness, denoted pi_+.

Let A be minus the internal East generator, P conditional expectation given
K, and Q=I-P. Adjacent exchanges mix each fixed-count slice, so ker B=ran P.

### The averaged count gap

The averaged birth–death rates, for 1<=k<=n, are

\[
b_k=\frac{c k(n-k)}n,\qquad d_k=\frac{q k(k-1)}n.\tag{7}
\]

The stationary count distribution is Bin(n,c) conditioned on K>0. Its gap
is at least c/3. To verify this directly, transfer the count generator to
gradients z_k=u(k+1)-u(k), k=1,...,n-1. Taking gradients identifies functions
modulo constants with the entire (n-1)-dimensional gradient space, so every
nonzero count eigenvalue is covered. The negative gradient operator has
diagonal b_k+d_(k+1), upper entry -b_(k+1), lower entry -d_k. With positive
weights h_k=1/[k(k+1)], its weighted row quotient is

\[
\frac{c(n+1)k}{n(k+2)}\quad(k\ge2),
\qquad \frac{c(n+1)}{3n}+\frac{2q}n\quad(k=1).\tag{8}
\]

At the top endpoint the b_n term is zero. Every quotient is at least c/3.
The weighted maximum principle bounds every nonzero count eigenvalue by
that value from below. Thus

\[
\langle u,Au\rangle_{\pi_+}\ge(c/3)\operatorname{Var}_{\pi_+}u
\quad(u=Pu).\tag{9}
\]

### The exchange corrector for an arbitrary count function

The key estimate is

\[
\boxed{\langle QAu,B^\dagger QAu\rangle_{\pi_+}
\le\tfrac43 n\langle u,Au\rangle_{\pi_+}.}\tag{10}
\]

The pseudoinverse is on the complement of count functions. This estimate
is for every count function u, not just the earlier harmonic Poisson solution.

Write z_(k-1)=u(k)-u(k-1), z_k=u(k+1)-u(k); unused endpoint gradients may
be assigned zero. In sector K=k let

\[
a_k=qz_{k-1}+cz_k,\qquad b_k'=cz_k,\qquad
\lambda_k=(k-1)/(n-2).
\]

Let P_adj=sum_i eta_i eta_(i+1). The enabled birth count is
k-eta_n-P_adj, so Au=a_k P_adj+b_k' eta_n-c k z_k. The established harmonic
pair decomposition gives, for n>=3,

\[
QAu=a_k Q_w-a_k\lambda_k e_1+(b_k'-a_k\lambda_k)e_n,\tag{11}
\]

where e_i=eta_i-k/n, w_ij=1_(j=i+1)-(t_i+t_j)/(n-2), with t_i=1 at
interior sites and zero at endpoints. The pair row sums vanish. The exact
slice factors are

\[
\sigma_1=\frac{k(n-k)}{n(n-1)},\qquad
\sigma_2=\frac{k(k-1)(n-k)(n-k-1)}{n(n-1)(n-2)(n-3)}.
\]

The harmonic pair and linear spaces are orthogonal and invariant under B.
The previous exact corrector gives pair energy (n-1)(n-3)/6. Therefore its
contribution in this sector is

\[
a_k^2\frac{k(k-1)(n-k)(n-k-1)}{6n(n-2)}.\tag{12}
\]

Use a_k^2<=2q^2 z_(k-1)^2+2c^2 z_k^2. The coefficient of the former,
divided by the downward count conductance d_k, is at most qn/3. The
coefficient of the latter, divided by upward conductance b_k, is at most
cn/3. Summing over the stationary count law, both directional count energies
equal <u,Au>. Hence (12) contributes at most n<u,Au>/3.

For the linear term the endpoint Green matrix is [[G,J],[J,G]], where

\[
G=\frac{(n-1)(2n-1)}{6n},\qquad
J=-\frac{n^2-1}{6n},\qquad G+|J|=(n-1)/2.
\]

The two endpoint coefficients satisfy
ell_1^2+ell_n^2 <=3a_k^2 lambda_k^2+2(b_k')^2. Their sector energy is
therefore at most

\[
(n-1)\sigma_1[3q^2\lambda_k^2 z_{k-1}^2
+c^2(3\lambda_k^2+1)z_k^2].\tag{13}
\]

In the following divisions only nonzero conductances are used; zero endpoint
terms are omitted. Dividing the downward coefficient by d_k yields
3q(n-k)(k-1)/(n-2)^2<=3q. Dividing the upward coefficient by b_k yields
c(3lambda_k^2+1)<=4c. Consequently the linear contribution is at most
(3q+4c)<u,Au><=4<u,Au>. For n>=4, n/3+4<=4n/3 proves (10).
For n=3 the harmonic pair space is zero and the linear estimate alone is
4=4n/3. For n=2 direct calculation gives a ratio at most c/4, also sufficient.

### The closed-block gap

Write f=u+v, u=Pf, v=Qf. The cross term is bounded using (10):

\[
|\langle Au,v\rangle|\le
\sqrt{\tfrac43 n\langle u,Au\rangle\langle v,Bv\rangle}.
\]

Discard the nonnegative <v,Av> and apply 2sqrt(xy)<=x/2+2y. If
epsilon>=16n/3, then

\[
\langle f,(A+\epsilon B)f\rangle
\ge\tfrac12\langle u,Au\rangle+\tfrac\epsilon2\langle v,Bv\rangle.
\]

Using (5) and (9), the active-sector gap is at least
min(c/6,epsilon/(2n^2)). In particular

\[
\boxed{\epsilon\ge16n/3,\quad nc\le16
\quad\Longrightarrow\quad \gamma_{\rm closed,+}\ge c/6.}\tag{14}
\]

In the ordinary symmetric tensor-product representation, this is the
operator inequality H_closed >=(c/6)(I-P_ground), where the full two-dimensional
ground space is span{|0^n>,|psi^n>}, psi=(sqrt(q),sqrt(c)).

## 3. A reservoir block

Keep only swaps and one heat-bath reservoir at the left endpoint of an
n-site block. For every density, the gap satisfies

\[
\gamma_{\rm reservoir}\ge
\frac1{2n(1+2n/\epsilon)}.\tag{15}
\]

Here is a direct product-measure comparison. Tensorization gives
Var(f)<=sum_i E_i(f), the sum of unconstrained heat-bath energies. To resample
coordinate i, move its value to site 1 using i-1 adjacent swaps, resample at
site 1, then undo the swaps. Every intermediate law is product Bernoulli(c).
Weighted Cauchy–Schwarz assigns resistance one to the reservoir step and
1/epsilon to each swap. E_swap below denotes a unit-rate swap Dirichlet
energy. Thus, with R_i=1+2(i-1)/epsilon,

\[
E_i(f)\le R_i[E_1(f)+2\epsilon\sum_{r<i}E_{r,r+1}^{\rm swap}(f)].
\]

Summing and bounding every coefficient by 2n(1+2n/epsilon) gives (15).
Adding the discarded internal East flips can only increase the gap.

## 4. Inhomogeneous coarse projector gap

For a path of coarse qubits j, choose 0<q_j<=1/2 and psi_j=(sqrt(q_j),sqrt(1-q_j)).
Let P_(j,j+1) project orthogonally off
span{|00>,psi_j tensor psi_(j+1)}, and Q_1=I-|psi_1><psi_1|. Then

\[
\operatorname{gap}\left(Q_1+\sum_jP_{j,j+1}\right)\ge1/24.\tag{16}
\]

After the reversible transform, each pair projector resamples a nonempty
edge from its inhomogeneous product equilibrium conditioned nonempty. Put
c_i=1-q_i and s=1-q_iq_j. For a cut edge i in A,j outside A, its empty-set
generator is

\[
L D_A=R(D_{A\cup j}-D_A)+r(D_{A\setminus i}-D_A),
\quad R=c_i/s,\quad r=q_i c_j/s.
\]

Product means cancel. The centered empty-set functions form a complete
centered basis. With weights w_A=product_(i in A) sqrt(q_i), the cut row sum
is exactly

\[
R\sqrt{q_j}+r/\sqrt{q_i}-(R+r)
=-\frac{(1-\sqrt{q_i})(1-\sqrt{q_j})}{1+\sqrt{q_iq_j}}
\le-1/24.\tag{17}
\]

The final inequality uses sqrt(q_i)<=3/4, sqrt(q_j)<=3/4 and
sqrt(q_iq_j)<=1/2. Singleton deletions omit positive entries and improve the
row bound. A reservoir row contributes at most -(1-sqrt(q_1))<=-1/4.
Every nonempty proper subset has a cut edge; the full set contains the
reservoir. The weighted maximum principle proves (16).

The same estimate holds if each coarse site has a larger Hilbert space,
and its distinguished two-dimensional subspace is span{|0_block>,|psi_block>}.
All edge ground spaces lie in the tensor products of those subspaces.
Their orthogonal complements are invariant; a sector with any block outside
its distinguished subspace receives identity from an incident edge (or the
reservoir if there is only one block), so its energy is at least one.
On the all-distinguished sector, (16) applies exactly.

## 5. Assemble physical blocks

Let m=ceil(1/c). Since c<=1/2, 1<=mc<=1+c<=3/2.

First suppose N>=2m. Partition into m-site blocks, adding the remainder to
the last block. Every block has length between m and 2m-1; the first has
length m. Every adjacent union has length n<3m, hence nc<=9/2<16. The
assumption epsilon>=32/c implies epsilon>=16n/3, so each adjacent-union
closed Hamiltonian dominates (c/6) times the projector off its two ground
vectors, by (14).

The first-block reservoir Hamiltonian has gap at least c/6: (15), m<=3/(2c),
and epsilon>=32/c give the stronger bound 32c/105.

Sum that first-block operator and all adjacent-union operators. Each physical
edge is counted at most twice, and the reservoir once. Therefore

\[
H_{N,c,\epsilon}\ge\frac c{12}
\left[Q_{\rm first\ block}+\sum_{\rm adjacent\ blocks}P_{\rm union}\right].
\]

The distinguished block vectors have squared overlap q_j=q^(block length).
The elementary Bernoulli inequality gives
q^m<=(1+mc)^(-1)<=1/2. Thus (16) applies, proving gap>=c/(12*24)=c/288.

If N<2m, remove all interior East flips and apply (15) directly. Here
Nc<3 and 2N/epsilon<3/16, so the gap is at least 8c/57, stronger than c/288.
This includes N=1 and completes (1).

## 6. Matching the existing variational bounds

The prior exact fast-limit bound gives tau_N >= [1-q^N]/c. When Nc>=4,
q^N<=(1+Nc)^(-1)<=1/5, so tau_N>=4/(5c).
The prior empty-interval witness gives tau_N>=1/[10c^2(c+epsilon)], hence
tau_N>=1/(20epsilon c^2) when epsilon>=c.
Combining those two lower bounds with tau_N<=1/gamma_N and (2) proves (3)–(4).

The finite-size lower witness also gives c tau>=1/[10(c^2+c epsilon)]
whenever Nc>=4. Thus if c tends to zero and c epsilon tends to zero,
c tau diverges even without assuming that a thermodynamic limit exists.
Conversely (2) bounds c tau whenever c epsilon stays bounded away from zero.
For sequences with c tending to zero and Nc>=4, eventual boundedness of
c tau is therefore equivalent to c epsilon having a positive lower bound.
The proof does not identify an exact crossover prefactor or a scaling
function.

## Verification plan and provenance

The proof reuses the already-derived exact harmonic pair and endpoint
pseudoinverse identities from the previous corrector note. The new checker
constructs closed-block generators and count projections independently,
verifies their averaged rates and matrix cross inequalities with rational
arithmetic, checks the inhomogeneous empty-set identities, and verifies
the reservoir Poisson calculation. Finite checks are implementation evidence;
the arbitrary-size theorem is the argument above.

The methods include established reversible Dirichlet comparison, variance
decomposition, exchange paths and empty-set duality. No new-process or
priority claim is made. The result is a theorem for the stipulated kinetic
model, not a derivation of molecular glass formation.

## Primary prior work and explicit dependencies

- N. Cancrini, F. Martinelli, C. Roberto and C. Toninelli, *Kinetically
  Constrained Lattice Gases*, Communications in Mathematical Physics 297
  (2010), 299–344, [DOI](https://doi.org/10.1007/s00220-010-1038-3),
  [author PDF](https://www.ceremade.dauphine.fr/~toninelli/cmp.pdf).
  Section 4 describes comparison of Glauber updates with reservoir/exchange
  paths and subsequent coarse graining. Those general methods are prior
  art; the present argument supplies its model-specific estimates directly.
- I. Hartarsky, F. Martinelli and C. Toninelli, *Coalescing and branching
  simple symmetric exclusion process*, [arXiv:2006.01426](https://arxiv.org/abs/2006.01426).
  This is prior work for the comparator and its dual structure. The present
  coarse projector proof explicitly derives the heterogeneous probabilities
  and reservoir convention needed here.
- The exact slice factors, pair-distance pseudoinverse and endpoint Green
  entries used in section 2 are proved in the [preceding corrector note](https://github.com/WillyNilsson/open-math-agents/blob/2301a66637f5cc364c0886d9de4a173b5a3a2e6a/research/finite_swap_relaxation/glass_corrector/UNIFORM_FAST_SWAP_CORRECTOR.md).
  The matching upper/lower witnesses are in the [preceding finite-rate note](https://github.com/WillyNilsson/open-math-agents/blob/2301a66637f5cc364c0886d9de4a173b5a3a2e6a/research/finite_swap_relaxation/glass_numerics/FINITE_RATE_WITNESS_AND_NUMERICS.md).

This focused comparison does not establish priority for the resulting
crossover theorem.
