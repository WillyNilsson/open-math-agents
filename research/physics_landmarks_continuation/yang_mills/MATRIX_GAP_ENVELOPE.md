# Exactly what finite matrix correlators can certify about a mass gap

**Research date:** 11 December 2026. **Mathematical derivation and code:** ChatGPT (GPT-6 Astra Pro). **Project direction:** Willy Nilsson.

This completes a spectral inference question raised by the earlier Yang–Mills exploration. For generic finite matrix correlator data, it determines the entire interval of compatible gaps. It does **not** construct four-dimensional Yang–Mills theory or prove its mass gap. The argument is an application of classical truncated matrix moment and Gaussian-quadrature ideas; no priority claim is made.

## 1. The theorem

Fix a physical time step `tau>0`, an observable count `m>=1`, and an integer `n>=0`. Let `M_0,...,M_(2n+1)` be Hermitian `m` by `m` matrices. Define the block Hankel matrices

\[
H_0=(M_{i+j})_{i,j=0}^n,\qquad
H_1=(M_{i+j+1})_{i,j=0}^n.
\]

Assume

\[
H_1>0,\qquad H_0-H_1>0.                 \tag{1}
\]

In particular `H_0>0`. Put

\[
\rho=\lambda_{\max}(H_0^{-1/2}H_1H_0^{-1/2})\in(0,1).
                                                        \tag{2}
\]

Consider positive self-adjoint transfer operators `T` with `0<T<=I` and `m` designated vectors `psi_1,...,psi_m`, satisfying

\[
(M_k)_{ij}=\langle\psi_i,T^k\psi_j\rangle,
\qquad 0\le k\le2n+1.                         \tag{3}
\]

Require the vectors to be **jointly cyclic**: the span of all `T^k psi_i` is dense in the entire excited-state Hilbert space. Also require `ker(I-T)=0`, so that adjoining one separate vacuum does not introduce an additional zero-energy state. Set `H=-tau^(-1)log T`; its spectral gap above that separate vacuum is

\[
\Delta=-\tau^{-1}\log\|T\|.
\]

**Theorem.** Under (1), the set of possible values of `Delta` among all such models is exactly

\[
\boxed{\quad 0\le\Delta\le-\tau^{-1}\log\rho.\quad}       \tag{4}
\]

The upper endpoint is attained by a finite-dimensional model. Every smaller gap is attained by a model with a continuous spectral component. In particular, the same exact finite matrix data admit a gapless model in which the chosen observables jointly generate the entire excited-state space and no second vacuum exists.

Thus the generalized Hankel eigenvalue supplies a sharp **upper bound** on the compatible gap. Under the strict hypotheses it supplies no positive lower bound. Joint cyclicity removes the trivial possibility of hiding an unrelated invisible sector, but does not change this conclusion.

## 2. Necessity of the upper bound

For a vector polynomial `p(x)=sum_(j=0)^n x^j v_j`, set `Phi_p=sum_(j=0)^n T^j Psi v_j`, where `Psi v=sum_i v_i psi_i`. Its norm and one-step quadratic form are

\[
\|\Phi_p\|^2=v^*H_0v,\qquad
\langle\Phi_p,T\Phi_p\rangle=v^*H_1v.
\]

Consequently

\[
\|T\|\ge\sup_{v\ne0}\frac{v^*H_1v}{v^*H_0v}=\rho.
\]

Taking the negative logarithm gives the right-hand inequality in (4). No cyclicity assumption is needed for this direction.

## 3. A finite model attains the upper endpoint

Let `P_n` be the space of `C^m`-valued polynomials of degree at most `n`. Give it the inner product

\[
\langle p,q\rangle_0=\sum_{i,j=0}^n p_i^*M_{i+j}q_j.
\]

Its coefficient matrix is `H_0>0`, so this is a Hilbert space of dimension `m(n+1)`. Define the self-adjoint operator `J` by

\[
\langle p,Jq\rangle_0
=\sum_{i,j=0}^n p_i^*M_{i+j+1}q_j.           \tag{5}
\]

In coefficient coordinates `J=H_0^{-1}H_1`; relative to an orthonormal basis it is unitarily equivalent to the matrix in (2). Therefore

\[
0<J<I,\qquad\|J\|=\rho.
\]

Let `E:C^m->P_n` insert constant polynomials. If `q` has degree below `n`, equation (5) gives `Jq=xq`. It follows that

\[
J^kEv=x^kv,\qquad 0\le k\le n.                \tag{6}
\]

For `k<=2n`, choose `a,b<=n` with `a+b=k` and use (6) on the two sides of the inner product. For `k=2n+1`, use (5) between `x^n u` and `x^n v`. In both cases,

\[
E^*J^kE=M_k,\qquad0\le k\le2n+1,             \tag{7}
\]

where the adjoint uses the polynomial-space inner product. The designated constant vectors are jointly cyclic already after powers `0,...,n`, because their images are every vector monomial. The finite spectral measure of `J` therefore reproduces all given data and has maximum support point `rho`.

This proves attainability of the largest compatible gap. It is the block-polynomial form of finite Gaussian quadrature, rather than a new reconstruction principle.

## 4. Every smaller gap, including zero, is also possible

Fix `r` with `rho<r<=1`, and choose `0<c<r`. Let `nu` be the normalized uniform probability measure on `[c,r]`, and write

\[
\nu_k=\int_c^r x^k\,d\nu(x),\quad
N_0=(\nu_{i+j}I_m)_{i,j=0}^n,\quad
N_1=(\nu_{i+j+1}I_m)_{i,j=0}^n.
\]

Both `N_1` and `rN_0-N_1` are positive semidefinite. The strict inequalities

\[
H_1>0,\qquad rH_0-H_1>0
\]

hold because `r>rho`. Hence a sufficiently small positive `epsilon` preserves

\[
H_1'=H_1-\epsilon N_1>0,
\]

\[
rH_0'-H_1'=rH_0-H_1-\epsilon(rN_0-N_1)>0.       \tag{8}
\]

For example, one can take epsilon smaller than half the minimum of the two ratios of the original minimum eigenvalue to the corresponding subtraction norm. A zero subtraction norm imposes no restriction.

Apply the finite construction of Section 3 to the residual moments

\[
M_k'=M_k-\epsilon\nu_k I_m.
\]

Equation (8) shows that the resulting finite positive operator has spectrum strictly inside `(0,r)`. Let `Sigma'` be its matrix spectral measure with respect to the constant vectors. Now set

\[
d\Sigma(x)=d\Sigma'(x)+\epsilon I_m\,d\nu(x).       \tag{9}
\]

All original moments through `2n+1` are restored exactly. Use the canonical Hilbert space of square-integrable vector functions for this positive matrix measure, and let `T` be multiplication by `x`. The constant vectors are jointly cyclic: continuous vector functions are dense in this space, and vector polynomials are uniformly dense in continuous vector functions on the compact interval. The finite atoms and continuous component are both reached by these same vectors.

The continuous component has nonzero mass arbitrarily close to `r`, so `||T||=r`. It has no atom at `r`. The finite residual spectrum lies strictly below `r`; in particular `ker(I-T)=0`, including when `r=1`. All supports are bounded away from zero, so the logarithm defines a nonnegative self-adjoint Hamiltonian without a domain complication in these examples.

Therefore `Delta=-log(r)/tau`. As `r` ranges over `(rho,1]`, these are precisely the gaps below the endpoint attained in Section 3. This proves (4).

The realization also gives reflection-positive matrix kernels. For arbitrary vectors `v_j` and nonnegative times `t_j`,

\[
\sum_{i,j}v_i^*C(t_i+t_j)v_j
=\int\left(\sum_i x^{t_i/\tau}v_i\right)^*
 d\Sigma(x)
 \left(\sum_j x^{t_j/\tau}v_j\right)\ge0.
\]

Reflection positivity and complete observability of the excited space therefore do not resolve this finite-data ambiguity.

## 5. The complement remains uncontracted in the gapless realization

For the `r=1` realization, every interval `(1-delta,1)` carries a full-rank continuous spectral component. Its spectral subspace is infinite dimensional. Given any finite-dimensional subspace `P K`, choose a nonzero vector supported in that interval and orthogonal to `P K`. After normalizing it,

\[
\langle v,QTQv\rangle=\langle v,Tv\rangle\ge1-\delta,
\quad Q=I-P.
\]

Since delta is arbitrary and `T<=I`,

\[
\|QTQ\|=1                                                   \tag{10}
\]

for **every** finite-dimensional dictionary, even an enlarged one. This is the precise obstruction to obtaining the earlier transfer certificate's missing `d<1` from finite correlator information alone.

## 6. An explicit two-observable exact certificate

The verifier begins with

\[
T_{\rm g}=\operatorname{diag}(1/5,2/5,3/5,4/5),\qquad
\Psi=\begin{pmatrix}
1/2&7/10\\1/2&1/10\\1/2&-1/10\\1/2&-7/10
\end{pmatrix},\qquad \Psi^*\Psi=I_2.
\]

Set `M_k=Psi* T_g^k Psi`, for `k=0,1,2,3`. The four by four joint Krylov matrix `[Psi,T_g Psi]` has determinant `1/125`, so these two observables jointly see all four states. The matrices `M_1` and `M_2` do not commute. The first moments are

\[
M_1=\begin{pmatrix}1/2&-11/50\\-11/50&1/2\end{pmatrix},\quad
M_2=\begin{pmatrix}3/10&-11/50\\-11/50&423/1250\end{pmatrix},
\]

\[
M_3=\begin{pmatrix}1/5&-23/125\\-23/125&161/625\end{pmatrix}.
\]

The largest generalized Hankel eigenvalue is exactly `4/5`, so the full compatible gap interval is `[0,log(5/4)/tau]`.

The gapless version uses `epsilon=10^(-6)` and the normalized uniform tail on `[9/10,1]`. The residual moment matrices satisfy the stronger exact inequalities

\[
H_1'>0,\qquad(9/10)H_0'-H_1'>0.
\]

The verifier checks these by positive rational leading principal minors, constructs `J'=H_0'^(-1)H_1'`, and verifies every reconstructed matrix moment through degree three by rational arithmetic. Thus the finite part has spectrum below `9/10`, the tail reaches one, and all supplied data coincide exactly. No approximate eigenvalue calculation is used in the certificate.

For illustration, the first diagonal correlator at time `100 tau` is about `5.09259e-11` in the gapped model and `9.90585e-8` in the gapless model. Those displayed decimals are separate from the exact certificate.

## 7. Absolute errors cannot supply a robust positive lower gap either

There is a stronger statement for data known only with an absolute tolerance. Suppose a jointly cyclic gapped matrix model has `C(0)=I_m`. Then `0<=C(t)<=I_m` for every `t>=0`. Choose a normalized positive continuous scalar tail with transfer support reaching one and no atom there, and let its correlator be `f(t)`, with `0<=f(t)<=1` and `f(0)=1`.

For any `0<epsilon<1`,

\[
C_\epsilon(t)=(1-\epsilon)C(t)+\epsilon f(t)I_m
\]

has a jointly cyclic canonical gapless realization, a unique adjoined vacuum, and

\[
C_\epsilon(0)=I_m,\qquad
\sup_{t\ge0}\|C_\epsilon(t)-C(t)\|\le\epsilon.       \tag{11}
\]

The norm bound follows because every eigenvalue of `f(t)I_m-C(t)` lies in `[-1,1]`. This holds for all times simultaneously, not just finitely many samples. Uniform **relative** error at arbitrarily late times is a different assumption and is not covered: the gapless tail eventually dominates a decaying gapped correlator.

## 8. Necessary limits on the statement

The strict Hankel hypotheses matter. Finite exact data on a boundary of the moment cone can force a gap. For example, scalar moments `(1,q,q^2)` have zero variance, so every representing measure is `delta_q`; for `0<q<1` the gap is fixed at `-log(q)/tau`. Claiming that no finite data could ever identify a gap would be false. The verifier retains this boundary exception.

The models here satisfy positivity, reflection-positive time kernels, and joint cyclicity. They have not been shown to satisfy four-dimensional Yang–Mills locality, gauge dynamics, renormalization, or the prescribed continuum construction. Accordingly they obstruct inference from the specified correlator data; they do not prove that the Yang–Mills theory can choose different gaps, and they are not counterexamples to its expected mass gap.

A genuine completion of PC-141 still requires an independent physical-scale all-state coercive estimate, or another argument that excludes the compatible gapless spectral tails using the actual gauge theory. Neither the prior supplied package nor this continuation supplies that estimate. The current source index remains dated 25 November 2026 and distinguishes its later AI-generated analyses from the October group assessment. This work has not rebuilt the external formalization.

## 9. Verification and primary-source comparison

Run `python3 verify_matrix_gap_envelope.py`. Its rational matrix identities, positive-minor certificates, exact restored moments, joint Krylov ranks and boundary exception passed. Output is `matrix_gap_results.json`. The continuum spectral arguments and the full theorem are written proofs, not Lean formalizations.

The mathematical ingredients have substantial prior art:

1. A. Mikhaylov and V. Mikhaylov, *Dynamic inverse problem for special system associated with Jacobi matrices and classical moment problems* (2019), [full paper](https://arxiv.org/pdf/1907.11153). Its finite generalized spectral construction from moments is directly relevant.
2. A. E. Choque-Rivero, *The Resolvent Matrix of the Truncated Hausdorff Matrix Moment Problem via New Dyukarev–Stieltjes Parameters and Extremal Solutions via Continued Fractions* (2016), [full paper](https://arxiv.org/pdf/1610.05724). Equations (1.8)–(1.9) and the associated solvability statement describe the block moment conditions used in this setting. Our proof gives the particular realization directly, without invoking its full parameterization.
3. G. H. Golub and J. H. Welsch, *Calculation of Gauss Quadrature Rules*, Mathematics of Computation 23 (1969), 221–230, [paper](https://www.ams.org/journals/mcom/1969-23-106/S0025-5718-69-99647-1/S0025-5718-69-99647-1.pdf). The search retrieval exposed its abstract and opening text; direct full-PDF retrieval was blocked. It is cited for historical context, not as the sole support for an unread detailed theorem.
4. [Yang–Mills submissions and assessment index](https://github.com/yang-mills-group/submissions), accessed 11 December 2026. The current index was inspected; the raw November one-page PDF was inaccessible to the web reader in this continuation. The earlier package's full-PDF audit is separately attributed in its original research note.

**Outcome:** a complete sharp theorem for the matrix-correlator inference question and an exact noncommuting two-observable example. No Yang–Mills mass-gap proof or landmark completion is claimed.
