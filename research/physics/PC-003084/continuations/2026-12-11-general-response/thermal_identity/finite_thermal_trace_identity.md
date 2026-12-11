# Finite fermionic thermal trace identities and collective density-response bounds

**Research continuation, 11 December 2026.** This note contains complete finite-dimensional mathematical proofs, executable numerical checks, and a separately identified Lean result. The Gaussian trace identities, the sharp number-conserving commutator formula, and the Majorana extension are paper proofs; they have **not** been verified in Lean here. `TraceBound.lean` verifies the general matrix-trace upper bound used in those arguments, including its literal density-matrix formulation. The homogeneous-chain asymptotic construction remains a separate research target. No priority claim is made for these standard free-fermion methods or their consequences.

## 1. Conventions and exact scope

Let $V=\mathbb C^N$, with inner product conjugate-linear in its first argument. The full fermionic Fock space is

\[
\mathcal F(V)=\bigoplus_{r=0}^N\Lambda^r V.
\]

It has dimension $2^N$, including the vacuum. Write `tr` for the one-particle trace and `Tr` for the Fock-space trace. In an ordered orthonormal basis, the annihilation operators satisfy

\[
\{c_a,c_b\}=0,\qquad \{c_a,c_b^\dagger\}=\delta_{ab}I.
\]

For an arbitrary complex matrix $K$, define

\[
d\Gamma(K)=\sum_{a,b}K_{ab}c_a^\dagger c_b.
\]

The convention is linear in $K$, with

\[
d\Gamma(K)^\dagger=d\Gamma(K^\dagger),\qquad
[d\Gamma(K),d\Gamma(L)]=d\Gamma([K,L]).                    \tag{1}
\]

The second identity follows by inserting the CAR into the two products; their quartic terms cancel, leaving

\[
[c_a^\dagger c_b,c_c^\dagger c_d]
=\delta_{bc}c_a^\dagger c_d-\delta_{ad}c_c^\dagger c_b.
\]

Let $h=h^\dagger$ be any finite one-particle Hamiltonian. For any **finite real** inverse temperature $\beta$, set

\[
H=d\Gamma(h),\quad Z=\operatorname{Tr}e^{-\beta H}>0,
\quad \rho=Z^{-1}e^{-\beta H},\quad F=(I+e^{\beta h})^{-1}.
\]

No simple spectrum or real hopping is assumed, and neither $h$ nor $\beta$ has to be positive. Negative inverse temperatures are mathematically legitimate in this finite-dimensional statement. The physical homogeneous-chain application uses $\beta=1/T>0$. An additive scalar in $H$ cancels from $\rho$; a chemical potential can be included by replacing $h$ by $h-\mu I$.

**The trace is over the full Fock space.** A fixed particle-number or fixed parity sector generally destroys the product occupation distribution used below. Pairing terms are not part of this first theorem. Section 6 gives a different, state-independent collective bound that does allow pairing.

## 2. A general bilinear identity

For any real $\theta$, define the commuting positive one-particle matrices

\[
A_\theta=F^{1-\theta}(I-F)^\theta,\qquad
B_\theta=F^\theta(I-F)^{1-\theta}.
\]

All real powers exist because $0<F<I$ at finite $\beta$. Let $K,L$ be arbitrary complex matrices and $a,b\in\mathbb C$. Neither observable has to be Hermitian.

### Theorem 1 — affine bilinear thermal trace

\[
\begin{aligned}
&\operatorname{Tr}\!\left[
\rho^\theta(aI+d\Gamma(K))^\dagger
\rho^{1-\theta}(bI+d\Gamma(L))\right]\\
&\quad=
\overline{a+\operatorname{tr}(FK)}
\bigl(b+\operatorname{tr}(FL)\bigr)
+\operatorname{tr}(B_\theta K^\dagger A_\theta L).
\end{aligned}                                                    \tag{2}
\]

In particular, at the symmetric split $\theta=1/2$,

\[
S=\sqrt{F(I-F)}=(2\cosh(\beta h/2))^{-1}
\]

and

\[
\operatorname{Tr}(\rho^{1/2}d\Gamma(K)^\dagger\rho^{1/2}d\Gamma(L))
=\overline{\operatorname{tr}(FK)}\operatorname{tr}(FL)
+\operatorname{tr}(SK^\dagger SL).                              \tag{3}
\]

Taking $L=K$ gives the nonnegative quadratic form

\[
Q_\rho(d\Gamma(K))
=|\operatorname{tr}(FK)|^2+\|S^{1/2}KS^{1/2}\|_{\mathrm{HS}}^2.
                                                                    \tag{4}
\]

### Proof

Diagonalize $h$ by an orthonormal change of one-particle basis. Its exterior powers implement a unitary change of Fock basis, so both sides of (2) transform covariantly. No choice or derivative of eigenvectors is needed. It therefore suffices to take

\[
h=\operatorname{diag}(\epsilon_1,\ldots,\epsilon_N).
\]

For an occupation vector $n\in\{0,1\}^N$,

\[
H|n\rangle=\left(\sum_a\epsilon_a n_a\right)|n\rangle,
\quad
Z=\prod_a(1+e^{-\beta\epsilon_a}),
\quad
p_n=\prod_a f_a^{n_a}(1-f_a)^{1-n_a},
\]

where $f_a=(1+e^{\beta\epsilon_a})^{-1}\in(0,1)$. This proves the independent Bernoulli occupation law directly, including zero and repeated energies.

Put $E_{ab}=c_a^\dagger c_b$,

\[
\ell_a=f_a^{1-\theta}(1-f_a)^\theta,
\qquad r_a=f_a^\theta(1-f_a)^{1-\theta}.
\]

We claim the complete matrix-unit Gram formula

\[
\operatorname{Tr}(\rho^\theta E_{ab}^\dagger\rho^{1-\theta}E_{cd})
=\delta_{ab}\delta_{cd}f_af_c
+\delta_{ac}\delta_{bd}\ell_a r_b.                              \tag{5}
\]

There are three cases.

1. If $a=b$ and $c=d$, both operators are occupation projections. Their product expectation is $f_af_c$ for distinct indices and $f_a$ for equal indices. Since $\ell_a r_a=f_a(1-f_a)$, the right side of (5) has exactly these values.
2. A diagonal occupation projection has zero weighted inner product with an off-diagonal transition. Their nonzero occupation-basis matrix entries never coincide.
3. If both are off diagonal, $E_{ab}$ maps a configuration with $n_a=0,n_b=1$ to one with $n_a=1,n_b=0$. Two such transitions have the same initial and final configurations only when $(a,b)=(c,d)$. Their fermionic signs then multiply to one. For the common transition, the weight is

   \[
   \bigl((1-f_a)f_b\bigr)^\theta
   \bigl(f_a(1-f_b)\bigr)^{1-\theta}
   =\ell_a r_b.
   \]

   All other modes contribute a product of probabilities whose sum is one. This proves the off-diagonal term, including its placement of $\theta$ and $1-\theta$.

Expand $d\Gamma(K)=\sum K_{ab}E_{ab}$ and similarly for $L$. The first term of (5) sums to

\[
\overline{\sum_a f_aK_{aa}}\sum_c f_cL_{cc}.
\]

The second sums to

\[
\sum_{a,b}\ell_a r_b\overline{K_{ab}}L_{ab}
=\operatorname{tr}(B_\theta K^\dagger A_\theta L).
\]

Finally, $\operatorname{Tr}(\rho d\Gamma(K))=\operatorname{tr}(FK)$ and $\operatorname{Tr}\rho=1$ supply the affine terms. This proves (2). The scalar identity

\[
\sqrt{f_a(1-f_a)}=\frac1{2\cosh(\beta\epsilon_a/2)}
\]

proves (3) and (4). The empty one-particle space $N=0$ gives a one-dimensional vacuum space; (2) then reduces to $\bar a b$. ∎

### Checks on the theorem's scope

At $\theta=1$, the covariance term becomes $\operatorname{tr}(F K^\dagger(I-F)L)$, the ordinary thermal ordering. At $\theta=0$, it becomes $\operatorname{tr}((I-F)K^\dagger F L)$. At $\beta=0$, it is $\tfrac14\operatorname{tr}(K^\dagger L)$, and the mean term is $\tfrac14\overline{\operatorname{tr}K}\operatorname{tr}L$. Omitting the mean term is incorrect, even for Hermitian $K$.

The symmetric-split identity extends to an arbitrary **gauge-invariant Gaussian state**, including a singular one, by taking its covariance $0\le F\le I$, setting $S=\sqrt{F(I-F)}$, and approximating $F$ by $(1-2\varepsilon)F+\varepsilon I$. The occupation probabilities and matrix square roots are continuous in this finite-dimensional limit. This extension does not say that an arbitrary state is determined by its one-particle covariance.

For example, the maximally mixed state in the one-particle sector of two modes has covariance $F=I/2$, but its total number operator satisfies $N_{\mathrm f}^2=1$ on the support. Its regularized squared number expectation is therefore $1$, whereas applying the Gaussian formula incorrectly gives $1+1/2=3/2$. The canonical restriction is a substantive exclusion.

## 3. Relation to established trace formulas

Klich's finite-dimensional trace formula relates products of exponentials of number-conserving bilinears to a one-particle determinant [1, equation (8), and the extension after equation (12)]. At the symmetric split it gives, near $x=y=0$,

\[
\frac{\operatorname{Tr}
 (e^{-\beta H/2}e^{x d\Gamma(K)^\dagger}
  e^{-\beta H/2}e^{y d\Gamma(L)})}{Z}
=\frac{\det(I+R e^{xK^\dagger}R e^{yL})}{\det(I+R^2)},
\quad R=e^{-\beta h/2}.
\]

The mixed derivative at zero is (3). The product of first derivatives gives the mean term; the mixed derivative of the logarithm gives $\operatorname{tr}(SK^\dagger SL)$, using $R(I+R^2)^{-1}=S$. Thus (3) is a direct consequence of established finite Gaussian trace machinery. The occupation-basis proof above supplies all assumptions, signs, and coefficients without relying on a determinant derivative or on a formal Baker–Campbell–Hausdorff expansion.

Klich's later treatment [2] covers pairing bilinears and non-Hermitian quadratic forms using Majorana trace formulas. Those broader results do not make (2), as written with an $N\times N$ number-conserving $h$, a formula for a paired thermal state. A paired version requires its own Majorana covariance expression.

## 4. Exact regularized density commutator

Let $U(t)=e^{-iht}$, $P_i=|e_i\rangle\langle e_i|$, and

\[
Z_i=I-2c_i^\dagger c_i,
\qquad Z_i(t)=e^{itH}Z_ie^{-itH}.
\]

From (1), or by solving the finite-dimensional linear ODE,

\[
e^{itH}d\Gamma(K)e^{-itH}=d\Gamma(e^{ith}Ke^{-ith}).
\]

Set $u=U(t)^\dagger e_i$, $e=e_j$, $z=\langle u,e\rangle=U(t)_{ij}$, and $p=|z|^2$. Both vectors are unit vectors. Their rank-one commutator is

\[
K=[|u\rangle\langle u|,|e\rangle\langle e|]
=z|u\rangle\langle e|-\bar z|e\rangle\langle u|,
\quad K^\dagger=-K,
\]

so the exact Fock-space commutator is

\[
D_{ij}(t)=[Z_i(t),Z_j]=4d\Gamma(K).                         \tag{6}
\]

Define the half-density regularization

\[
C_{ij}(t)=\operatorname{Tr}(\rho^{1/2}D_{ij}(t)^\dagger
                                      \rho^{1/2}D_{ij}(t)).
\]

Put $q=\langle e,Fu\rangle$, $v=\langle e,Su\rangle$,

\[
a_S=\langle u,Su\rangle=S_{ii},\qquad b_S=\langle e,Se\rangle=S_{jj}.
\]

The equality $a_S=S_{ii}$ uses that $S$ is a function of $h$.

### Corollary 2 — exact finite-temperature correlator

\[
C_{ij}(t)=16\left[4(\operatorname{Im}(zq))^2
+2|z|^2a_Sb_S-2\operatorname{Re}(z^2v^2)\right].             \tag{7}
\]

Indeed, $\operatorname{tr}(FK)=zq-\overline{zq}=2i\operatorname{Im}(zq)$. Expanding the other term in (4) gives

\[
\operatorname{tr}(SK^\dagger SK)
=2|z|^2a_Sb_S-z^2v^2-\overline{z^2v^2}.
\]

Multiplying by the square of the factor four in (6) proves (7). No reality condition on the hopping amplitudes is used. It holds also at $z=0$ and $|z|=1$, where $K=D_{ij}=0$.

For $z\ne0$,

\[
\left|\frac{C_{ij}(t)}{|z|^2}-32S_{ii}S_{jj}\right|
\le64|q|^2+32|v|^2.                                      \tag{8}
\]

If $\|h\|\le R$, then $S\ge s_*I$, where

\[
s_*=[2\cosh(|\beta|R/2)]^{-1}.
\]

In an eigenbasis of $S$,

\[
\operatorname{tr}(SK^\dagger SK)=\sum_{a,b}s_as_b|K_{ab}|^2
\ge s_*^2\operatorname{tr}(K^\dagger K).
\]

The rank-two formula gives $\operatorname{tr}(K^\dagger K)=2p(1-p)$. Therefore

\[
C_{ij}(t)\ge
\frac{8}{\cosh^2(|\beta|R/2)}p(1-p).                       \tag{9}
\]

At infinite temperature, $F=S=I/2$, $\operatorname{tr}K=0$, and the exact result is

\[
C_{ij}(t)=8p(1-p).                                       \tag{10}
\]

In particular, neither a dropped mean term nor a cancellation of thermal cross terms can justify replacing the finite-temperature expression by its infinite-temperature value. Formula (8) provides the correct route to the bulk asymptotic coefficient.

## 5. All-state trace and number-conserving collective bounds

For a density matrix $\sigma\ge0$, $\operatorname{Tr}\sigma=1$, and an arbitrary matrix $D$, write

\[
Q_\sigma(D)=\operatorname{Tr}(\sigma^{1/2}D^\dagger\sigma^{1/2}D).
\]

### Proposition 3 — arbitrary-state upper bound

\[
0\le Q_\sigma(D)\le\|D\|^2.                              \tag{11}
\]

For positivity, $Q_\sigma(D)=\|\sigma^{1/4}D\sigma^{1/4}\|_{\mathrm{HS}}^2$. For the upper bound put $J=\sigma^{1/2}$. Then

\[
\begin{aligned}
Q_\sigma(D)
&=\operatorname{Re}\langle DJ,JD\rangle_{\mathrm{HS}}\\
&\le\tfrac12\bigl(\|DJ\|_{\mathrm{HS}}^2+\|JD\|_{\mathrm{HS}}^2\bigr)
\le\|D\|^2\|J\|_{\mathrm{HS}}^2=\|D\|^2.
\end{aligned}
\]

The first inequality is the nonnegativity of $\|DJ-JD\|_{\mathrm{HS}}^2$; the second follows by applying the operator norm bound to each column, and by taking adjoints for right multiplication. This proof includes singular $\sigma$. More generally it proves

\[
\operatorname{Re}\operatorname{Tr}(JD^\dagger JD)
\le\|D\|^2\operatorname{Tr}(J^2)                           \tag{12}
\]

for every Hermitian $J$, even one with negative eigenvalues. Positivity of the left side in that more general statement is not asserted.

**Lean status.** Equation (12), its normalized Hermitian-factor corollary, and the upper inequality in (11) using the actual canonical `CFC.sqrt σ` are proved in `TraceBound.lean`. All nine lemmas/theorems compile under Lean 4.35.0; their complete axiom audit contains only `propext`, `Classical.choice`, and `Quot.sound`. The proof uses the Euclidean matrix operator norm, not an entrywise norm. The positivity half of (11) is shown mathematically above; it is not a theorem exported by this file.

### Proposition 4 — exact commutator norm and collective response

For the number-conserving evolution in Section 4,

\[
\|D_{ij}(t)\|^2=16p_{ij}(1-p_{ij}),
\qquad p_{ij}=|U(t)_{ij}|^2.                              \tag{13}
\]

If $0<p<1$, write $u=\bar z e+\sqrt{1-p}\,w$, with $w\perp e$ unit. In the two-dimensional span of $e,w$, $K$ has off-diagonal entries of modulus $\sqrt{p(1-p)}$, is skew-Hermitian, and has eigenvalues $\pm i\sqrt{p(1-p)}$. On the orthogonal complement it vanishes. After the corresponding unitary change of fermionic modes, $d\Gamma(K)$ has eigenvalues $0,+i\sqrt{p(1-p)},-i\sqrt{p(1-p)}$: occupation of both nonzero modes cancels their eigenvalues, and all other modes contribute zero. Thus its norm is $\sqrt{p(1-p)}$, proving (13). The cases $p=0,1$ have $K=0$ and follow directly.

Unitarity gives $\sum_j p_{ij}=1$. Consequently, for every density matrix $\sigma$, thermal or otherwise,

\[
\begin{aligned}
\sum_jQ_\sigma(D_{ij}(t))
&\le\sum_j\|D_{ij}(t)\|^2\\
&=16\left(1-\sum_jp_{ij}^2\right)
\le16\left(1-\frac1N\right)\le16.                         \tag{14}
\end{aligned}
\]

For $N\ge1$, the spatial average is at most $16/N$, at all times. Uniform $p_{ij}=1/N$ saturates the finite-$N$ **sum of operator-norm squares** bound; no assertion is made that one common density matrix simultaneously saturates every regularized term.

The source and all targets here are the selected local density probes $Z_i,Z_j$. This is not a bound for an average over every local spin observable. Transverse spin probes contain Jordan–Wigner strings and are outside this conclusion.

## 6. Extension to pairing and arbitrary time-dependent Gaussian dynamics

The constant $16$ survives without particle-number conservation, by a different argument. Let $\gamma_1,\ldots,\gamma_{2N}$ be Hermitian Majorana operators satisfying

\[
\{\gamma_a,\gamma_b\}=2\delta_{ab}I,
\qquad \gamma(w)=\sum_a w_a\gamma_a\quad(w\in\mathbb R^{2N}).
\]

Then $\gamma(w)^2=\|w\|_2^2I$, so $\|\gamma(w)\|=\|w\|_2$. Put $B_j=i\gamma_{2j-1}\gamma_{2j}$. For real orthonormal vectors $u,v$, let $A=i\gamma(u)\gamma(v)$; it is a Hermitian involution.

### Theorem 5 — collective Majorana-bilinear bound

For every density matrix $\sigma$,

\[
\sum_{j=1}^N Q_\sigma([A,B_j])\le
\sum_{j=1}^N\|[A,B_j]\|^2\le16.                          \tag{15}
\]

To prove it, the CAR give exactly

\[
[\gamma(u),B_j]=2i(u_{2j-1}\gamma_{2j}-u_{2j}\gamma_{2j-1}),
\quad
\|[\gamma(u),B_j]\|=2\sqrt{p_{u,j}},
\]

where $p_{u,j}=u_{2j-1}^2+u_{2j}^2$. The product rule and $\|\gamma(u)\|=\|\gamma(v)\|=1$ imply

\[
\|[A,B_j]\|\le2(\sqrt{p_{u,j}}+\sqrt{p_{v,j}}),
\quad
\|[A,B_j]\|^2\le8(p_{u,j}+p_{v,j}).
\]

Summing and using both vector norms equal to one proves the second inequality in (15). Proposition 3 proves the first. Orthogonality ensures that $A$ is the intended observable; the norm estimate itself only uses the two unit-vector conditions. ∎

For a possibly time-dependent, even quadratic Hamiltonian

\[
H(t)=\frac i4\sum_{a,b}M_{ab}(t)\gamma_a\gamma_b+E_0(t)I,
\quad M(t)\in\mathbb R^{2N\times2N},\quad M(t)^T=-M(t),
\]

with continuous coefficients, Heisenberg evolution satisfies

\[
\frac{d}{dt}\gamma_a(t)=\sum_bM_{ab}(t)\gamma_b(t).
\]

Thus $\gamma(t)=R(t)\gamma(0)$, where $R'=MR$, $R(0)=I$. Differentiating $R^TR$ proves $R(t)^TR(t)=I$; the two rows evolving any source pair remain orthonormal. Theorem 5 therefore applies at every time. Pairing terms, disorder, time dependence, long-range quadratic hopping, and arbitrary non-Gaussian initial density matrices are all allowed. Locality is not needed for this collective bound.

In the common convention $\gamma_{2j-1}=c_j+c_j^\dagger$, $\gamma_{2j}=i(c_j^\dagger-c_j)$, one has $B_j=-Z_j$. The simultaneous source and target sign flips cancel from the commutator, so (15) bounds the same density-probe response. This extension does not give a new formula for a paired **thermal** correlator; it bounds that correlator as one instance of an arbitrary-state expression.

### Corollary 5.1 — products of finitely many Majorana factors

Let $u_1,\ldots,u_k$ be real unit vectors and let
$A=\eta\gamma(u_1)\cdots\gamma(u_k)$, where $|\eta|=1$.
The vectors need not be orthogonal for the following bound:

\[
\sum_j Q_\sigma([A,B_j])\le\sum_j\|[A,B_j]\|^2\le4k^2.       \tag{16}
\]

Expand the commutator by the product rule. Every untouched Majorana factor
has norm one, so

\[
\|[A,B_j]\|\le2\sum_{\ell=1}^k\sqrt{p_{\ell,j}},
\qquad
\|[A,B_j]\|^2\le4k\sum_{\ell=1}^k p_{\ell,j}.
\]

Summing over $j$, using $\sum_j p_{\ell,j}=1$, proves (16). For $k=0$,
$A$ is a scalar multiple of the identity and the result is immediate.
Orthogonality permits a phase $\eta$ making the product a Hermitian
involution; it is automatic for a Gaussian evolution of a product of
distinct physical density-parity probes.

In particular, a source equal to a product of $r$ distinct local $Z$ probes
has Majorana degree $k=2r$. Under arbitrary even quadratic evolution its
total regularized response to the density-probe family is at most $16r^2$,
and its spatial average is at most $16r^2/N$. For fixed $r$ this vanishes
with system size, and the same follows whenever $r=o(\sqrt N)$. This does
not cover a physical transverse spin probe by a fixed-degree argument:
its Jordan–Wigner representation can have Majorana degree proportional
to its position, and hence to $N$.

## 7. Spin signs and compatibility with the earlier construction

In the conventional occupation-qubit basis, use

\[
c_j=Z^{\otimes(j-1)}\otimes
\begin{pmatrix}0&1\\0&0\end{pmatrix}\otimes I,
\]

so $c_j^\dagger c_j=(I-Z_j)/2$ and nearest-neighbor hopping is $+(X_jX_{j+1}+Y_jY_{j+1})/2$.

The frozen PC-3084 implementation uses the transpose one-qubit ladder matrix $\left(\begin{smallmatrix}0&0\\1&0\end{smallmatrix}\right)$ with the same $Z$-string convention. Its number operator is $(I+Z_j)/2$, and the same algebraic hopping sum becomes $-(X_jX_{j+1}+Y_jY_{j+1})/2$. Accordingly its physical Pauli $Z_j$ is the negative of $I-2c_j^\dagger c_j$. Since both density probes change sign, their commutator and all coefficients in (6)–(15) are unchanged. The one-particle matrix must always be the one used in the actual $d\Gamma(h)$; changing only a displayed spin sign without this convention would be inconsistent.

## 8. What this resolves for the homogeneous-chain candidate

For the path hopping matrix $h_N$ with all bonds $g>0$, $\|h_N\|\le2g$. Formula (7) is now supported by a complete finite-dimensional proof; equation (9) is exactly the claimed $8\operatorname{sech}^2(\beta g)p(1-p)$ lower bound. If the two thermal cross kernels $q,v$ tend uniformly to zero and the diagonal entries of $S$ tend to $s_0>0$, equation (8) gives

\[
C_{ij}(t)=32s_0^2|U(t)_{ij}|^2(1+o(1))
\]

without needing the cross kernels to be small **relative** to the tiny propagation amplitude. They only need to vanish absolutely. This avoids an unnecessary and much harder thermal-kernel estimate.

What remains for a self-contained homogeneous-chain asymptotic theorem is explicit uniform analytic bookkeeping:

1. Prove the finite-path image representation and control every reflected image at times $O(\log N)$, relative to the inverse-polynomial main amplitude.
2. Prove the smooth weighted-kernel integration-by-parts estimate uniformly at a fixed ray outside the ballistic cone, together with the finite-boundary estimates for $F$ and $S$.
3. Supply a uniform large-order Bessel expansion, with the needed remainder on the shrinking family of rays. A pointwise Debye equivalent does not suffice. DLMF §§10.19–10.20 [5] provide the classical formulas; a self-contained proof can use the shifted-contour Gaussian saddle.
4. Combine these estimates with the logarithmic rounding $d_N=\lfloor(\log N-\log\log N)/(2\alpha)\rfloor$, finite-size fallbacks, and the narrow-window tangent estimate. The curve has nonzero logarithmic curvature of order $1/d_N$, so a vanishing uniform affine-log error requires $\Delta_N=o(\sqrt{d_N})/g$ for this mechanism.

The earlier note derives these estimates and records diagnostics; this finite-identity note does not promote that outline to a Lean-verified Hamiltonian theorem. The new general matrix-trace proof is independent of these asymptotic obligations.

## 9. Executable verification and limitations

Run the numerical diagnostics with

```bash
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python check_finite_identity.py
```

They construct Fock operators independently by bit-occupation transitions and diagonalize the one-particle and Fock Hamiltonians separately. The cases include general, Hermitian, and skew-Hermitian $K$; independent complex $L$; affine constants; complex hopping; zero and degenerate spectra; positive, negative, and zero inverse temperature; and real split exponents both inside and outside $[0,1]$.

The completed run contains 1,350 affine bilinear checks and 729 complete matrix-unit Gram checks. The largest scaled bilinear error is $1.20\times10^{-14}$. The 189 direct finite-Fock correlator checks agree with (7) within $1.00\times10^{-14}$ absolute error. Additional checks cover exact pointwise norms, the thermal lower bound, basis/uniform/random source vectors, pure/singular/mixed arbitrary states, and actual quadratic Hamiltonians with nonzero pairing. The Majorana evolution checks agree within $5.08\times10^{-14}$ in matrix Frobenius norm. Every specified numerical assertion passes at the recorded scaled tolerance $2\times10^{-10}$.

`finite_identity_checks.json` contains the individual results; `numerical_verification_receipt.json` records versions, counts, errors, and SHA256 hashes. A finite list of floating-point checks does not prove any universal statement; the proofs are supplied above.

Run `verify_lean.py` with the Lean binary and Mathlib dependency root appropriate to the local installation to reproduce the **separate** matrix-trace proof. `lean_verification_receipt.json` and the axiom audit document exactly its nine proved declarations. This continuation has not been run as a new official Physics Commons target and makes no new official-acceptance claim.

## References and provenance

1. I. Klich, [*Full Counting Statistics: An elementary derivation of Levitov's formula*](https://arxiv.org/abs/cond-mat/0209642), arXiv:cond-mat/0209642 (2002), especially the finite-dimensional trace identity (8) and its multi-exponential extension. The symmetric thermal identity here is a differentiated consequence of this established formula.
2. I. Klich, [*A note on the Full Counting Statistics of paired fermions*](https://arxiv.org/abs/1403.7824), arXiv:1403.7824 (2014), especially Sections II–III on Majorana bilinears, trace formulas, and canonical transformations. The pairing framework used in Section 6 is standard.
3. A. Lucas, [*Operator size at finite temperature and Planckian bounds on quantum dynamics*](https://arxiv.org/abs/1809.07769), Phys. Rev. Lett. **122**, 216601 (2019), Section 4. This already distinguishes individual free-fermion OTOCs from a summed operator-size measure and discusses integrability. Equations (14)–(15) are explicit density-probe bounds in the stated normalization, not a discovery of that distinction.
4. C.-J. Lin and O. I. Motrunich, [*Out-of-time-ordered correlators in quantum Ising chain*](https://arxiv.org/abs/1801.01636), Phys. Rev. B **97**, 144304 (2018). Their separation between fermion-local and fermion-nonlocal spin probes is directly relevant to the scope of the collective bounds. Their lack of a broad Lyapunov-growth window around the front is not contradicted by a narrow local tangent fit ahead of the cone.
5. NIST Digital Library of Mathematical Functions, [§10.19, Debye expansions](https://dlmf.nist.gov/10.19), and [§10.20, uniform asymptotic expansions](https://dlmf.nist.gov/10.20). These are the classical analytic inputs for the separate homogeneous-chain proposal.

The useful outcome is precise, reusable proof coverage: a fully specified finite thermal calculation, explicit response bounds for a chosen probe family, and a kernel-checked general matrix inequality. It does not establish interacting chaos or alter the MSS theorem under its own assumptions.
