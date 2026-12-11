# Sharp rapid-swap error uniformly in both size and low density

11 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
research, code and writing: ChatGPT. Complete written model theorem with
the accompanying internal audits; no mathematical-priority, external
acceptance, Lean-formalization or molecular-glass-completion claim.

## 1. Statement

Use the established East-plus-adjacent-excitation-swaps model. Write
q=1-c, v=cq, and

\[
\Delta_N(c,\epsilon)=\tau_N(c,\epsilon)-\frac{1-q^N}{c}.
\]

For every 0<c<=1/2 and epsilon>=64/c,

\[
\boxed{\frac1{8c\sqrt{c\epsilon}}
\le\sup_{N\ge1}\Delta_N(c,\epsilon)
\le\frac{1024}{c\sqrt{c\epsilon}}.}\tag{1}
\]

The constants are universal. This strengthens the earlier fixed-c result by
determining the simultaneous density dependence. The count correlation error
relative to its bulk infinite-swap scale 1/c has order (c epsilon)^(-1/2).

More precisely, for every fixed 0<c<1 and epsilon>0 the lower proof gives

\[
\boxed{\liminf_{N\to\infty}\Delta_N(c,\epsilon)
\ge\frac{q}{c[q+\sqrt{c^2+4c\epsilon}]}.}\tag{2}
\]

For arbitrary sequences 0<c_j<=1/2 and epsilon_j>0,

\[
\boxed{c_j\sup_N\Delta_N(c_j,\epsilon_j)\longrightarrow0
\quad\Longleftrightarrow\quad c_j\epsilon_j\longrightarrow\infty.}\tag{3}
\]

In particular (3) applies when c_j tends to zero. If also N_j c_j tends to
infinity, then c_j tau_(N_j)(c_j,epsilon_j) tends to one whenever
c_j epsilon_j tends to infinity. These statements concern the normalized
equilibrium total-count correlation integral, not full-process convergence.

## 2. A finite-rate version of the exact corrector coefficient

The previous package gives the exact residual identity

\[
Nv\Delta_N=\langle r,(A+\epsilon B)^{-1}r\rangle,
\quad r=f-Au_0,\quad Pr=0,
\]

where P is count projection and ker B=ran P. The singular positive operator
B causes no difficulty because the residual is orthogonal to its kernel.
The variational characterization gives

\[
\langle r,(A+\epsilon B)^{-1}r\rangle
=\sup_h[2\langle r,h\rangle-\langle h,(A+\epsilon B)h\rangle]
\le\epsilon^{-1}\langle r,B^\dagger r\rangle.
\]

Therefore the earlier fixed-size coefficient is also an all-rate upper bound:

\[
\boxed{0\le\Delta_N(c,\epsilon)\le a_N(c)/\epsilon
\quad\text{for every }\epsilon>0.}\tag{4}
\]

For N>=4 the previously proved exact coefficient formula and bounds imply

\[
a_N(c)\le\frac{N-3}{6cq}+\frac2{c^2q}.\tag{5}
\]

Indeed the pair contribution uses F_N<=N/(N-1), while the endpoint Green
matrix has spectral norm G+|J|=(N-1)/2 and its covariance coefficient trace
is at most 4/c. The same endpoint estimate handles N=3; N=2 has
a_2=q^2/2 and N=1 has a_1=0.

## 3. Upper bound with a constant uniform in density

The companion block theorem gives a full spectral gap at least c/288 when
the swap rate is at least 32/c. For epsilon>=64/c, apply this at rate
epsilon/2 and split H_epsilon=H_(epsilon/2)+(epsilon/2)B. Thus the previous
corrector theorem may use

\[
g=c/288,\qquad s=\epsilon/2,\qquad\sqrt{gs}=\sqrt{c\epsilon}/24.
\]

For N>=4 and Nc>=1, the earlier size-refined corrector estimate becomes

\[
\Delta_N\le\frac{96}{cq\sqrt{c\epsilon}}
\left(1+\frac\pi{Nc}\right)
\le\frac{192(1+\pi)}{c\sqrt{c\epsilon}}.
\tag{6}
\]

For Nc<1 and N>=4, (5), q>=1/2 and (4) give

\[
\Delta_N\le\frac{13}{3c^2\epsilon}
\le\frac{13}{3c\sqrt{c\epsilon}},
\]

since c epsilon>=64>1. The same conservative bound holds for N<=3 by the
explicit endpoint cases. Finally 192(1+pi)<1024, proving the upper half
of (1). No count-sector of small stationary probability has been discarded.

## 4. Exact East energy on harmonic quadratic trials

Let z_ij=z_ji, z_ii=0, with every row sum zero, and set

\[
Q_z(\eta)=\sum_{i<j}z_{ij}\eta_i\eta_j
=\sum_{i<j}z_{ij}(\eta_i-c)(\eta_j-c).
\]

Product orthogonality gives ||Q_z||^2=v^2 sum_(i<j) z_ij^2. The exact
East Dirichlet form is

\[
\boxed{\frac{\mathcal E_{\rm East}(Q_z)}{v^2}
=2c\sum_{i<j}z_{ij}^2
+q\sum_{j>1}z_{1j}^2
+(1-2c)\sum_{i=1}^{N-1}z_{i,i+1}^2.}\tag{7}
\]

To prove it, put xi_i=eta_i-c. The one-coordinate variance is
Var_i(Q_z)=v(sum_(j!=i) z_ij xi_j)^2. For an interior site multiply by its
facilitator eta_(i-1)=c+xi_(i-1), then take expectation. Independence and
E xi^3=v(1-2c) give
c v^2 sum_j z_ij^2+v^2(1-2c)z_i,i-1^2. The boundary has unit facilitator
and contributes v^2 sum_j z_1j^2. Summing proves (7).

The expression is nonnegative because it is a Dirichlet form; in the
low-density regime every displayed term is also nonnegative. It is not
necessary that the harmonic quadratic space be invariant under East flips:
the lower bound uses these functions only as variational tests.

## 5. Thermodynamic variational lower bound

The residual's projection onto harmonic quadratic functions is -theta_N Q_w,
where the preceding exact slice calculation gives theta_N ->1/c at fixed c.
Its binomial summands have a uniform bound, so this limit retains rare sectors.

Take a finitely supported sequence a_d and let z_ij=a_(j-i), then project z
onto the row-zero pair space. The removed additive component has squared norm
O(1); this follows from bounded row sums and the inverse Gram matrix of the
additive subspace, [(N-2)I+11^T]^(-1). At fixed c,epsilon the coefficient
quadratic forms in (7) and the swap pair Laplacian have operator norms bounded
independently of N. The removal therefore changes each relevant energy by
o(N). The first-row contribution in (7) is O(1). The normalized limits are

\[
\langle w,z\rangle/N\to a_1,
\quad \|z\|^2/N\to\sum_{d\ge1}a_d^2,
\quad \sum_i z_{i,i+1}^2/N\to a_1^2,
\]

\[
\langle z,B_2z\rangle/N\to
2\sum_{d\ge1}(a_{d+1}-a_d)^2.
\]

The resolvent variational formula and (7) consequently imply

\[
\liminf_N\Delta_N\ge\frac qc\sup_a\left[
2a_1-2c\sum_{d\ge1}a_d^2-(1-2c)a_1^2
-2\epsilon\sum_{d\ge1}(a_{d+1}-a_d)^2\right].\tag{8}
\]

The quadratic form is a reflected half-line Laplacian with bulk mass 2c,
edge rate 2epsilon, and an additional endpoint mass 1-2c. Its endpoint
diagonal is 1+2epsilon; its bulk diagonal is 2c+4epsilon. Put

\[
R=\sqrt{c^2+4c\epsilon},\qquad
\rho=\frac{c+2\epsilon-R}{2\epsilon},\qquad
t=\frac1{q+R}.
\]

For c,epsilon>0, 0<rho<1. The geometric sequence a_d=t rho^(d-1) solves

\[
(1+2\epsilon)a_1-2\epsilon a_2=1,
\]
\[
(2c+4\epsilon)a_d-2\epsilon(a_{d-1}+a_{d+1})=0\quad(d\ge2).
\]

The endpoint resolvent equals t. Finite truncations converge in both the
square and energy norms, so they are legitimate finitely supported tests
in (8). This proves (2). For c>1/2 the extra endpoint mass is negative, but
the full diagonal mass is a_1^2+2c sum_(d>=2) a_d^2 and remains positive.
Statement (1) only uses c<=1/2 where all terms in (8) are positive.

When 0<c<=1/2 and x=c epsilon>=1, q>=1/2,
q+sqrt(c^2+4x)<=1+sqrt(5x)<=4sqrt(x). Thus (2) is at least
1/[8c sqrt(c epsilon)], proving the lower half of (1).

## 6. The exact joint-limit criterion

If c_j epsilon_j tends to infinity, eventually the upper bound in (1)
applies and c_j sup_N Delta_N tends to zero.

Conversely, if c_j epsilon_j does not tend to infinity, it has a bounded
subsequence. Along that subsequence (2), q_j>=1/2 and c_j<=1/2 give a strictly
positive lower bound on c_j sup_N Delta_N. Hence convergence to zero is
impossible. This proves both directions of (3).

To recover the bulk normalized value one also needs N_j c_j ->infinity,
which gives q_j^(N_j)<=1/(1+N_j c_j)->0. Then
c_j tau_(N_j) =1-q_j^(N_j)+c_j Delta_(N_j)->1.

## 7. A sharp finite-size envelope at every density

An independent useful exact comparison is

\[
\boxed{\tau_N(c,\epsilon)\le
N+\frac{(N-1)(2N-1)}{6\epsilon},\qquad 0<c<1.}\tag{9}
\]

Delete every interior East flip, retaining only the left reservoir and
swaps. Dirichlet monotonicity increases the count IAT. The resulting
generator preserves linear functions of eta_i-c. Its Poisson solution has
coefficients

\[
t_i=N+\frac{(i-1)(2N-i)}{2\epsilon},
\]

which solve the one-particle killed-walk equation. Product covariances make
its normalized count IAT exactly N^(-1) sum_i t_i, the right side of (9),
independent of c. The earlier c-down-to-zero limit attains this envelope
as a limit. Thus

\[
\boxed{\sup_{0<c<1}\tau_N(c,\epsilon)
=N+\frac{(N-1)(2N-1)}{6\epsilon}.}\tag{10}
\]

No density monotonicity is assumed or required.

## Scope and reproducibility

The upper proof uses the companion block gap and the previously checked
corrector identities. The lower proof supplies a new exact quadratic energy
calculation and explicit half-line variational solution. The companion
checker verifies those identities by exact rational enumeration and symbolic
substitution, separately from any numerical diagnostics.

This settles the joint rapid-swap order for the total-count equilibrium
correlation integral in the stated kinetic model. It does not provide an
exact crossover scaling function, establish a molecular-liquid mechanism,
or claim mathematical novelty without a broader prior-art assessment.

The earlier residual identity, coefficient formula and size-refined upper
bound are explicitly proved in the [preceding corrector note](https://github.com/WillyNilsson/open-math-agents/blob/2301a66637f5cc364c0886d9de4a173b5a3a2e6a/research/finite_swap_relaxation/glass_corrector/UNIFORM_FAST_SWAP_CORRECTOR.md).
The new spectral input is the companion `JOINT_CROSSOVER_BLOCK_PROOF.md`.
Established tools include reversible Poisson variational methods and
harmonic decompositions on slices; see [Kipnis and Varadhan](https://www.numdam.org/article/AST_1985__132__65_0.pdf)
and [Filmus and Mossel](https://arxiv.org/abs/1507.02713). All new quantitative
estimates needed for the joint density dependence are written above.
