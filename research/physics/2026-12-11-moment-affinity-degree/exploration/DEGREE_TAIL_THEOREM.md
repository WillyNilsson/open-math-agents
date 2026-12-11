# Exact degree tails, local robustness, and low operator entanglement

**Written mathematical completion, 11 December 2026.** This note combines the original static XX/ZZ chain with the all-time Clifford-chain observation from the related research branch. The results below are complete written arguments. The accompanying finite diagnostics are separate evidence; they do not supply an all-size Lean proof. Any subsequently formalized abstract lemma has only its explicitly stated scope.

The principal extension is an **exact operator-norm approximation formula at every time**, against the full complex linear space of Majorana polynomials below a degree cutoff. It applies to arbitrary real bond strengths, not just perfect-transfer couplings. Reflection symmetry then gives a robust large-degree obstruction at a positive density of times, while the actual same-Hamiltonian Gibbs response is extensive and the operator Schmidt rank never exceeds two. The last two properties measure different kinds of structure. Neither establishes chaos or representation-independent nonintegrability.

## 1. Physical model and conventions

Let N≥2 be even, with sites 0,…,N−1. Use the fixed original Jordan–Wigner fields

\[
\gamma_{2j}=Z_0\cdots Z_{j-1}X_j,
\qquad \gamma_{2j+1}=Z_0\cdots Z_{j-1}Y_j.
\]

They satisfy the usual CAR. All operator norms below are the Euclidean operator norm on the actual 2^N-dimensional spin space. Define

\[
G_j=\begin{cases}X_jX_{j+1},&j\text{ even},\\Z_jZ_{j+1},&j\text{ odd},\end{cases}
\quad H(w)=\sum_{j=0}^{N-2}w_jG_j,
\quad A_w(t)=e^{itH(w)}Z_{N-1}e^{-itH(w)}.
\tag{1}
\]

Here w_j are arbitrary real numbers. Every term is nearest-neighbor, two-body, Hermitian, and preserves the original total Z parity. If |w_j|≤g, individual bond norms are at most g and the total incident interaction norm at a site is at most 2g. Zero bonds are allowed in the all-time formulas; they will be excluded explicitly in the reflection-average theorem.

Let P_0=Z_{N−1} and P_{r+1}=iG_{N−2−r}P_r. Direct Pauli multiplication gives

\[
P_r=(-1)^{\lfloor r/2\rfloor}
\begin{cases}
Z_{N-1-r}Y_{N-r}\cdots Y_{N-1},&r\text{ even},\\
X_{N-1-r}Y_{N-r}\cdots Y_{N-1},&r\text{ odd}.
\end{cases}
\tag{2}
\]

Each is a Hermitian unitary and distinct P_r are orthogonal in normalized Hilbert–Schmidt inner product. They also mutually anticommute. Indeed, for r<s the left endpoint of P_r lies in the Y tail of P_s; its X or Z anticommutes with that Y. All other nontrivial overlaps are equal Y factors. Thus there is exactly one local anticommutation. In particular, for real v,

\[
\Gamma(v)=\sum_rv_rP_r,
\qquad \Gamma(v)^2=\|v\|_2^2 I,
\qquad \|\Gamma(v)\|_{\rm op}=\|v\|_2.
\tag{3}
\]

Only the two generators adjacent to the moving endpoint fail to commute with P_r. Consequently

\[
i[H(w),P_r]=2w_{N-2-r}P_{r+1}-2w_{N-1-r}P_{r-1},
\tag{4}
\]

omitting nonexistent terms. Let K(w) be the real skew-symmetric N×N matrix with

\[
K_{r+1,r}=2w_{N-2-r},\qquad K_{r,r+1}=-2w_{N-2-r}.
\]

The literal matrix exponential solves the Heisenberg ODE. Uniqueness of the finite-dimensional linear ODE and (4) therefore prove

\[
\boxed{A_w(t)=\Gamma(c(t)),\quad c(t)=e^{tK(w)}e_0,\quad
 c_r(t)\in\mathbb R,\quad\sum_rc_r(t)^2=1.}
\tag{5}
\]

This is an actual operator identity, not a surrogate definition of the dynamics.

There is an explicit alternative free description: the recursion gives
\(G_{N-2-r}=-iP_{r+1}P_r\), so H is quadratic in the alternative Clifford fields P_r and the source is P_0. An explicit full CAR completion on the same spin space is
\(\xi_{2j}=X_jY_{j+1}\cdots Y_{N-1}\),
\(\xi_{2j+1}=Z_jY_{j+1}\cdots Y_{N-1}\).
Each is a Hermitian involution, and any distinct pair has exactly one local anticommutation. Formula (2) identifies each P_r with one of these fields, up to its stated sign. All degree claims below concern the original Jordan–Wigner fields, not every compatible free encoding. The related branch's all-compatible-encoding obstruction for a different uniform Ising model is a separate theorem and is not transferred to this chain.

## 2. Original Majorana degrees and exact approximation

Write \(\mathcal P_{N,d}\) for the complex linear span of all ordered products of at most d of the original 2N Majoranas, including constants, repetitions, odd degrees, and arbitrary complex coefficients. The CAR reduce repeated products to products of distinct fields of no greater degree. These distinct products, with suitable unit phases, are an orthonormal basis of the full operator space in the normalized Hilbert–Schmidt inner product

\[
\langle B,C\rangle_2=2^{-N}\operatorname{Tr}(B^\dagger C).
\]

For completeness, every nonempty distinct Majorana product has zero trace: if its length is even, conjugate by one field it contains; if its length is odd, conjugate by a field it does not contain. In either case conjugation changes its sign. The latter field exists because the total number 2N is even. Applying this to the product of two different monomials proves orthogonality. There are 2^(2N) such monomials, the full operator-space dimension.

**Degree identification.** The exact original degree of P_r is

\[
\boxed{d_r=2\lfloor r/2\rfloor+2.}
\tag{6}
\]

One direct check, retaining actual Jordan–Wigner coordinates, is as follows. Put ℓ=N−1−r and define a_j=2j for even j, a_j=2j+1 for odd j. Up to the Hermitian unit phase already fixed by (2), the distinct Majorana support of P_r is

\[
S_r=\begin{cases}
\{2\ell,2\ell+1\}\cup\{a_j:\ell<j<N\},&r\text{ even},\\
\{2\ell+1\}\cup\{a_j:\ell<j<N\},&r\text{ odd}.
\end{cases}
\tag{7}
\]

For r=0 this is the usual Z_{N−1} bilinear. Multiplication by the next XX generator replaces one field by one field; multiplication by the next ZZ generator replaces one field by three fields. This proves (7) by induction using
\(X_jX_{j+1}=-i\gamma_{2j+1}\gamma_{2j+2}\) and
\(Z_jZ_{j+1}=-\gamma_{2j}\gamma_{2j+1}\gamma_{2j+2}\gamma_{2j+3}\).
The sizes are r+2 for even r and r+1 for odd r, giving (6). In particular the degrees are 2,2,4,4,…,N,N, and

\[
d_r+d_{N-1-r}=N+2.
\tag{8}
\]

### Theorem 1: the exact degree-tail identity

For every real bond pattern w, every real t, and every natural cutoff d,

\[
\boxed{\operatorname{dist}_{\rm op}(A_w(t),\mathcal P_{N,d})
=\left(\sum_{r:d_r>d}c_r(t)^2\right)^{1/2}.}
\tag{9}
\]

An explicit minimizing operator is

\[
B_d(t)=\sum_{r:d_r\le d}c_r(t)P_r.
\tag{10}
\]

**Proof.** Split A=L+T into the sums in (10) and its complement. L belongs to the comparison space, while T is Hilbert–Schmidt orthogonal to the entire comparison space, including every complex, non-Hermitian candidate. For every B in that space,

\[
\|A-B\|_{\rm op}^2\ge\|A-B\|_2^2
=\|T\|_2^2+\|L-B\|_2^2
\ge\sum_{d_r>d}c_r^2.
\]

The first inequality is normalized Hilbert–Schmidt norm bounded by operator norm. Conversely the tail is itself a real Clifford combination, so (3) gives \(\|A-L\|_{\rm op}^2=\sum_{d_r>d}c_r^2\). This attains the lower bound. No normalization or Hermiticity restriction has been placed on the approximating space. QED.

This exact operator-norm identity is stronger than merely computing the Hilbert–Schmidt projection error. Its upper bound relies on the anticommutation of the tail components; a general Pauli expansion does not have this property.

### Theorem 2: exact distances to normalized even-degree orbits

Let \(\mathcal O_{N,k}\) be the phase-normalized product of k orthonormal real Majorana fields, allowing every real orthogonal frame, for even 2≤k≤N. It is the usual Hermitian-unitary simple degree-k orbit. Define \(p_k=c_{k-2}^2+c_{k-1}^2\). Then

\[
\boxed{\operatorname{dist}_{\rm op}(A_w(t),\mathcal O_{N,k})
=\sqrt{2-2\sqrt{p_k(t)}}.}
\tag{11}
\]

**Proof.** Every element B of this orbit has normalized Hilbert–Schmidt norm one and is homogeneous of Majorana degree k. Cauchy–Schwarz bounds the real part of its inner product with A by √p_k. Therefore \(\|A-B\|_{\rm op}^2\ge\|A-B\|_2^2\ge2-2\sqrt{p_k}\).

The sets S_{k−2} and S_{k−1} in (7) share exactly k−1 fields and differ in their remaining field. Hence any normalized real combination of P_{k−2},P_{k−1} is a product of k orthonormal real Majorana fields, up to the allowed Hermitian sign. For p_k>0 choose B=(c_{k−2}P_{k−2}+c_{k−1}P_{k−1})/√p_k. Since every other P_r anticommutes with this pair,
\((A-B)^2=(2-2\sqrt{p_k})I\), so its operator norm attains the bound. If p_k=0, choose B=P_{k−2}; it anticommutes with A and gives norm √2. QED.

For k=2, (11) gives the exact original normalized-bilinear-orbit distance at every time. For d=2, (9) gives distance \(\sqrt{1-c_0^2-c_1^2}\) from the full even quadratic space; the additional linear Majorana terms in \(\mathcal P_{N,2}\) do not change this minimum. The statements make no assertion about the odd-degree normalized orbits or the degree-zero orbit.

## 3. Reflection symmetry: high-degree obstruction at many times

Assume now w_j≠0 and w_j=w_{N−2−j}. A diagonal unitary phase change makes K unitarily equivalent to iJ, up to a global sign, where J is the real symmetric Jacobi matrix with off-diagonal entries 2w in reverse order. Nonzero off-diagonals imply a simple spectrum: an eigenvector is recursively determined by its first coordinate, which cannot vanish. Since J commutes with reflection, every normalized eigenvector φ_a has definite reflection parity. Thus |φ_a(r)|²=|φ_a(N−1−r)|².

Finite spectral expansion and averaging the nonzero frequencies give the actual infinite-time probabilities

\[
q_r=\lim_{T\to\infty}\frac1T\int_0^T c_r(t)^2\,dt
=\sum_a|\phi_a(0)|^2|\phi_a(r)|^2,
\quad \sum_rq_r=1,\quad q_r=q_{N-1-r}.
\tag{12}
\]

This is the standard continuous-walk average-mixing calculation [2], applied here to the literal operator coefficients.

For d≤N/2, let \(F_d(t)=\operatorname{dist}_{\rm op}(A_w(t),\mathcal P_{N,d})^2\). Equations (8),(9),(12) imply

\[
\boxed{\overline F_d=\lim_{T\to\infty}\frac1T\int_0^TF_d(t)\,dt\ge\frac12.}
\tag{13}
\]

Indeed, at most one member of a reflection pair has degree at most d. Every pair therefore places at least half its equal probability mass above the cutoff. If N is divisible by four and d=N/2, exactly one member of each pair lies above the cutoff, so \(\overline F_d=1/2\). If N=4m+2 and d=⌊N/2⌋=2m+1, the central pair has degree 2m+2 on both sides; then
\(\overline F_d=1/2+(q_{2m}+q_{2m+1})/2>1/2\).
This deals explicitly with both even-size residue classes.

For 0≤a<1/2, use 0≤F_d≤1 to obtain

\[
\boxed{\liminf_{T\to\infty}\frac1T
\left|\{t\in[0,T]:F_d(t)\ge a\}\right|
\ge\frac{1/2-a}{1-a}.}
\tag{14}
\]

Here |·| is Lebesgue measure. To prove this, split the average over the displayed set and its complement; it is at most a+(1−a) times the set's fractional measure. Take the lower limit after using (13). At a=1/4, the operator-norm distance is at least 1/2 at lower asymptotic time density at least 1/3.

This result permits arbitrary changes of the nonzero reflection-symmetric bond strengths, with no small total-perturbation assumption. It gives no common observation time or uniform time horizon for this full class.

### Uniform nonzero bonds: a polynomial observation window

For w_j=g>0, the Jacobi eigenvalues are \(4g\cos(a\pi/(N+1))\), a=1,…,N. Their minimum separation satisfies

\[
\Delta\ge\frac{8g}{(N+1)^2}.
\tag{15}
\]

Subtract adjacent cosines and use \(\sin x\ge2x/\pi\) on [0,π/2] to prove this bound. For a diagonal projection M onto the degree tail and a unit initial vector, the finite-time average of its occupation differs from its dephased mean by at most

\[
\frac{2}{T\Delta}\sum_{a\ne b}|b_ab_bM_{ab}|
\le\frac{2\sqrt N}{T\Delta}.
\tag{16}
\]

The first inequality integrates each cross-frequency exponential; the second is Cauchy–Schwarz, using \(\sum_{a,b}|b_ab_b|^2=1\) and \(\|M\|_{\rm HS}\le\sqrt N\). At

\[
T_N=\frac{2\sqrt N(N+1)^2}{g},
\tag{17}
\]

the error is at most 1/8. Therefore the average F_d on [0,T_N] is at least 3/8 for d≤N/2. At least **one sixth** of that finite interval has \(\operatorname{dist}_{\rm op}(A_w(t),\mathcal P_{N,d})\ge1/2\). This is an explicit polynomial sufficient window, not a claimed optimal propagation time.

The established exact path average-mixing formula [2] gives more detail. Its endpoint row is q_0=q_{N−1}=3/(2(N+1)) and q_r=1/(N+1) for 0<r<N−1. It follows either from the normalized sine eigenvectors and the product-to-sum identity, or directly from [2, Lemma 4.3]. If k=2⌊d/2⌋ and 1≤k≤N−1, then

\[
\overline F_d=\frac{N-k+1/2}{N+1}.
\tag{18}
\]

For k=0 the mean is one, and for k≥N it is zero. In particular, for a uniform chain and every fixed fraction α<1, cutoff d=⌊αN⌋ has mean squared distance tending to 1−α. This refinement concerns the uniform chain; reflection symmetry alone only supplies (13) for the stated cutoffs.

## 4. Actual Gibbs response and the joint consequence

For the same H(w), at arbitrary real β set

\[
\rho_\beta=\frac{e^{-\beta H(w)}}{\operatorname{Tr}e^{-\beta H(w)}},\qquad
S_\beta(A)=\sum_{j=0}^{N-1}\operatorname{Tr}
(\sqrt\rho_\beta[A,Z_j]^\dagger\sqrt\rho_\beta[A,Z_j]).
\]

Each trace is real and nonnegative. P_r anticommutes with exactly
\(m_r=2\lceil r/2\rceil\) on-site densities. For a fixed j, retain from A just those anticommuting strings to obtain B_j. If \(r_j=\sum_{r:\{P_r,Z_j\}=0}c_r^2\), then (3) gives B_j²=r_jI and
\([A,Z_j]=2B_jZ_j\). When r_j>0, \(U_j=B_jZ_j/\sqrt{r_j}\) is unitary. If r_j=0, that response channel vanishes.

Since i[H,Γ(v)]=Γ(Kv), \(\|[H,B_j/\sqrt{r_j}]\|\le\|K\|_2\). Each Z_j anticommutes only with the XX bond on its site pair, so \(\|[H,Z_j]\|\le2g\). Row and column sums give \(\|K\|_2\le4g\). Applying the already proved finite-matrix Gibbs affinity theorem to this literal U_j and this literal H gives

\[
\boxed{sS_0(t)\le S_\beta(t)\le S_0(t),\quad
s=\operatorname{sech}(3|\beta|g),\quad
S_0(t)=4\sum_rm_rc_r(t)^2.}
\tag{19}
\]

The sharper channel factor is \(\operatorname{sech}(|\beta|(\|K\|_2/2+|w_{\mathrm{XX}(j)}|))\). The upper bound uses the operator-norm bound for regularized response; the normalized mixed state attains the sum of those channel norms. This reproduces the related branch's all-time comparison with the present conventions and an explicit physical bridge.

For reflection-symmetric nonzero weights, m_r+m_{N−1−r}=N, and (12) proves \(\overline S_0=2N\). The thermal average also exists: S_β(t) is a finite linear combination of exponentials because A(t) is. Thus

\[
2Ns\le\overline S_\beta\le2N.
\tag{20}
\]

For N≥4, put d=⌊N/2⌋ and k=2⌊d/2⌋. A degree-tail index satisfies r≥k and hence m_r≥k. Equations (9),(19) yield the pointwise connection

\[
S_\beta(t)\ge4ksF_d(t).
\tag{21}
\]

Combining (14) with (21), a set of lower time density at least **one third** satisfies simultaneously

\[
\boxed{\operatorname{dist}_{\rm op}(A_w(t),\mathcal P_{N,\lfloor N/2\rfloor})\ge\tfrac12,
\qquad S_\beta(t)\ge k\operatorname{sech}(3|\beta|g).}
\tag{22}
\]

The second bound is extensive at every fixed finite β and bounded g. For uniform bonds, at least **one sixth of [0,T_N]** satisfies both inequalities, using (17). The previously verified normalized degree-k response budgets can also be applied, but (22) already excludes a much larger full complex polynomial space.

## 5. Exact operator Schmidt rank and the memory connection

Across a cut after sites 0,…,h−1, split (2) according to whether the moving endpoint lies to the left or to the right of that cut. The result is

\[
A_w(t)=C_L(t)\otimes Y_h\cdots Y_{N-1}
       +I_L\otimes B_R(t).
\tag{23}
\]

All terms in C_L are nonidentity Pauli strings, so Tr C_L=0. All terms in B_R have an X or Z at their moving endpoint, so B_R is Hilbert–Schmidt orthogonal to the all-Y string. Each side of (23) is therefore an operator Schmidt term. Its two normalized Schmidt coefficients are exactly

\[
\boxed{\sqrt{p_h(t)},\ \sqrt{1-p_h(t)},\qquad
p_h(t)=\sum_{r\ge N-h}c_r(t)^2.}
\tag{24}
\]

Thus the exact matrix-product-operator bond dimension is at most two at all cuts, at every time, and for every real bond pattern. The operator-space entanglement entropy is precisely the binary entropy h_2(p_h), bounded by ln2. It vanishes when one coefficient is zero.

Equivalently, vectorize A using normalized maximally entangled pairs at each physical site, and group each site's input and output factors as one four-dimensional arrival. The normalized pure vectorized state has Schmidt rank at most two at every spatial cut. The standard sequential Schmidt-isometry/MPS construction [6] prepares that state with retained coherent dimension at most two. The same nested-support compression implements its projector test with that memory; its optimal distinction from the maximally mixed state follows from the rank-one projector. This is the pure-state resource statement underlying GOATPhysics R28. It does **not** say that the unitary channel A itself admits a dimension-two causal implementation on arbitrary input streams, and it does not bound the full propagator e^(itH).

At the engineered full-transfer time, A is one Pauli product: its operator Schmidt rank is one, while its original degree is N, its distance from every d<N space is exactly one, and its infinite-temperature collective response is 4N. At the times in (22) the same low operator entanglement coexists with macroscopic approximation error to all original degree≤N/2 polynomials. The qualitative distinction between operator size and operator entanglement is established prior work [3–5]; the exact norm identities and quantitative combination are the scoped conclusions here.

## 6. What locality does and does not buy for perturbations

### Structured bond errors improve the sufficient scaling

For the original engineered couplings
\(g_j=(2/N)\sqrt{(j+1)(N-1-j)}\), let
\(H'=\sum_j(g_j+\delta_j)G_j\), \(|\delta_j|\le\epsilon\).
These are errors in the same fixed Pauli interaction terms; arbitrary additional local operators are not included. The effective skew-matrix perturbation has norm at most 4ε, independent of N. Orthogonal propagator Duhamel and (3) give

\[
\|A_{H'}(t)-A_H(t)\|_{\rm op}
=\|(e^{tK'}-e^{tK})e_0\|_2\le4|t|\epsilon.
\tag{25}
\]

At \(t_N=\pi N/8\), the original exact evolution is P_{N−1}, so the error is at most \(\pi N\epsilon/2\). This improves the generic total-Hamiltonian argument's sufficient absolute per-bond scaling from 1/N² to **1/N**.

The target P_{N−1} anticommutes only with the first XX generator. For its commutator channels with Z_j, the first two channels still commute with H′; every other channel flips only the first XX bond and its own XX bond. Since the new bond magnitudes are at most 1+ε, the *actual Gibbs state of H′* gives

\[
L'_N=8+4(N-2)\operatorname{sech}(2|\beta|(1+\epsilon))
\le S_{\rho_{H',\beta}}(P_{N-1}).
\]

The response square-root Lipschitz bound and (25) therefore prove

\[
\boxed{S_{\rho_{H',\beta}}(A_{H'}(t_N))\ge
\left[\max\{0,\sqrt{L'_N}-\pi N^{3/2}\epsilon\}\right]^2.}
\tag{26}
\]

Both state and dynamics use H′. If ε=κ/N, the lower response per site has limiting lower bound
\([\max\{0,2\sqrt{\operatorname{sech}(2|\beta|)}-\pi\kappa\}]^2\).
The exact distance theorem also gives
\(\operatorname{dist}(A_{H'}(t_N),\mathcal P_{N,d})\ge1-\pi N\epsilon/2\) for d<N, and distance from the normalized bilinear orbit at least \(\sqrt2-\pi N\epsilon/2\) when N≥4. Negative lower bounds are simply uninformative. These written all-size consequences do not acquire a universal Lean certificate from the earlier six-site package.

### An explicit obstruction to unrestricted fixed bond tolerance

The engineered endpoint coupling is \(g_{N-2}=2\sqrt{N-1}/N<2/\sqrt N\). Given any ε>0, choose an even N≥4/ε² and set

\[
E_N=-g_{N-2}G_{N-2}.
\tag{27}
\]

This is a single parity-preserving nearest-neighbor two-body perturbation with norm at most ε. It cancels the last bond exactly. Every remaining Hamiltonian term is disjoint from the last spin, hence
\(e^{it(H_N+E_N)}Z_{N-1}e^{-it(H_N+E_N)}=Z_{N-1}\) at **every** time. Its collective response is zero in every state, including its own Gibbs state, and it lies in the original normalized bilinear orbit.

Therefore this family cannot have a size-uniform response or degree-separation guarantee against **all** fixed-size absolute bond errors. Even the total norm of this destructive perturbation tends to zero; its effect is possible because the target observation time and the engineered chain change with N.

Nonzero reflection symmetry is not a uniform-time substitute. One may make both endpoint weights equal to an arbitrarily small positive η, preserving reflection and all upper bond bounds. Then \(\|[H,Z_{N-1}]\|=2\eta\), and integration gives
\(\|A(t)-Z_{N-1}\|\le2\eta|t|\).
For d≥2, distance from \(\mathcal P_{N,d}\) is at most this quantity, and the response is at most \(16N\eta^2t^2\). Thus any prescribed finite horizon can be made uninformative while the infinite-time theorem remains valid. The polynomial horizon in (17) relies on the stronger uniform-bond hypothesis.

## 7. Evidence, provenance, and literature boundary

`verify_degree_tail.py` uses exact integer Pauli multiplication and an independently inverted binary Jordan–Wigner map to check the CAR, degrees, and shared-field structure. It separately constructs the full 2^N matrices and their actual Heisenberg evolutions for N=2,4,6,8, with engineered, uniform, nonzero reflection-symmetric, and nonsymmetric signed bond patterns. It checks the explicit truncation norms, even-degree orbit minimizers, operator Schmidt coefficients, all-time thermal interval, structured perturbation bounds, and bond cancellation. Random complex low-degree approximants are adversarial diagnostics, not the proof of optimality. Larger Jacobi calculations check reflection averages through N=128.

The saved deterministic receipt reports **80 full-matrix evolution cases**, **320 thermal comparisons**, **24 perturbed actual-Gibbs cases**, and **24 larger-chain average cases**. Maximum observed dynamical and degree-tail norm errors were below 1.7×10^−13; the Schmidt-coefficient error was below 2.1×10^−14. The orbit formula's maximum discrepancy was 4.5×10^−8, from subtraction and square root near an exactly zero distance. These are floating-point diagnostics; all universal conclusions above follow from the written arguments.

Reproduce with NumPy and SciPy:

```bash
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 verify_degree_tail.py
```

Cross-branch sources were read at immutable revisions, rather than assuming a branch's claims were proved. The main related all-time source is [Physics-challenge-solution, 699dcd8cb875, ALL_TIME_THERMAL_RESPONSE.md](https://github.com/WillyNilsson/Physics-challenge-solution/blob/699dcd8cb875b4bd74de2f03f9641e1542a6ecc3/research/ALL_TIME_THERMAL_RESPONSE.md), with its [scope registry](https://github.com/WillyNilsson/Physics-challenge-solution/blob/699dcd8cb875b4bd74de2f03f9641e1542a6ecc3/registry.json). The memory connection is [GOATPhysics, 1e7c540b55b8, resource_lab_005/RESEARCH.md, R28](https://github.com/WillyNilsson/GOATPhysics/blob/1e7c540b55b889a288c97dcdd4691e631ed9ecd1/research/resource_lab_005/RESEARCH.md). Those repositories were private at inspection; their internal reviews are not external refereeing. Their mathematical bridges were checked here as written arguments, not imported as a fresh formal certificate.

Primary literature inspected:

1. Christandl, Datta, Ekert and Landahl, *Perfect state transfer in quantum spin networks*, PRL 92, 187902 (2004), [arXiv:quant-ph/0309131v2](https://arxiv.org/html/quant-ph/0309131v2). The engineered square-root profile and finite spin representation are established mechanisms, not introduced here.
2. Godsil, *Average mixing of continuous quantum walks*, JCTA 120 (2013), 1649–1662, [arXiv:1103.2578v3](https://arxiv.org/pdf/1103.2578). Lemma 1.1 gives spectral dephasing; Lemma 4.3 gives the exact path mixing matrix. Both are directly relevant to (12),(18).
3. Parker, Cao, Avdoshkin, Scaffidi and Altman, *A Universal Operator Growth Hypothesis*, PRX 9, 041017 (2019), [arXiv:1812.08657](https://arxiv.org/pdf/1812.08657). Section V.A relates Krylov weights, size and OTOCs. Section VI.A explicitly distinguishes large Pauli-string size from low complexity in noninteracting Ising models. The qualitative distinction in Section 5 is therefore established.
4. Prosen and Pižorn, *Operator space entanglement entropy in a transverse Ising chain*, PRA 76, 032316 (2007), [arXiv:0706.2480](https://arxiv.org/pdf/0706.2480). This develops operator-space entanglement and bounded entanglement for finite-index observables in the integrable chain.
5. Hartmann, Prior, Clark and Plenio, *Density Matrix Renormalization Group in the Heisenberg Picture*, PRL 102, 057202 (2009), [arXiv:0808.0666](https://arxiv.org/abs/0808.0666). Its exact finite-bond MPO results are close prior work for the representation claim; the present proof gives the particular two Schmidt coefficients directly.
6. Schön, Solano, Verstraete, Cirac and Wolf, *Sequential generation of entangled multi-qubit states*, PRL 95, 110503 (2005), [arXiv:quant-ph/0501096](https://arxiv.org/abs/quant-ph/0501096). Sequential MPS generation is an established resource construction.
7. Chapman and Flammia, *Characterization of solvable spin models via graph invariants*, Quantum 4, 278 (2020), [arXiv:2003.05465v2](https://arxiv.org/html/2003.05465v2). The Pauli-commutation graph and alternative free-fermion representations are established context. A uniform spin rotation already changes this XX/ZZ chain to an XX/YY free description while transforming the probes.

The reviewed literature establishes the principal mechanisms. It does not by itself establish priority for the exact degree-tail operator-norm formula or its combined thermal/time-density consequences. No novelty, external acceptance, general hardness, or chaos claim is made.

**Attribution:** Willy Nilsson directed the research. ChatGPT performed the derivation, implementation, literature comparison and internal checks. This is a new exploratory written result and should remain distinguished from the already frozen formal packages.
