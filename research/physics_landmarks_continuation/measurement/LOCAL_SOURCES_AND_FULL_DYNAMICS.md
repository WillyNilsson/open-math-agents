# Realizable noise sources and the full Hamiltonian dynamics

11 December 2026. Mathematical derivation, writing and code: ChatGPT. Research direction: Willy Nilsson.

## Status and scope

This note extends the measurement branch of Physics_Landmarks_001 in two concrete directions: an implementable family of independent two-site sources attaining simultaneous dephasing optima, and explicit theorems for the full noncommuting Hamiltonian-plus-noise evolution. It supplies complete written finite-dimensional proofs and self-contained checks. It does **not** solve PC-308, select a physical interpretation of quantum trajectories, establish a relativistic collapse model, or report experimental implementation. The underlying covariance-source, quantum-Zeno and unraveling methods have established prior art; novelty of the combined model-specific statements has not been established.

The full-dynamics result exposes a substantive limit of the original approach. Every finite model covered by the hypotheses relaxes to the maximally mixed ensemble. Strong dephasing creates slow record switching, and its leading switching rates depend only on the diagonal covariance. Faster decay of a selected macroscopic coherence therefore does not automatically improve record stability.

## 1. Model and objectives

On n qubits let

\[
H=V(Z_1,\ldots,Z_n)-\sum_{i=1}^n h_iX_i,\qquad h_i\ne0,
\]

where V is any finite diagonal Hermitian matrix and the nonzero h_i are real. For a real positive semidefinite covariance C define

\[
\mathcal D_C(\rho)=-\frac12\sum_{ij}C_{ij}[Z_i,[Z_j,\rho]].
\]

For binary records z,y in {−1,1}^n, set

\[
\gamma_{zy}=\tfrac12(z-y)^TC(z-y),\qquad
\delta=d(C)=\min_{z\ne y}\gamma_{zy},\qquad
 g_{\max}=\max_{z,y}\gamma_{zy}.
\]

Thus D_C acts on the matrix unit |z><y| as multiplication by −gamma_zy. The opposite-record coefficient and worst-state instantaneous energy disturbance are

\[
\Gamma(C)=2\mathbf1^TC\mathbf1,
\qquad \epsilon(C)=2\sum_i|h_i|C_{ii}.
\tag{1}
\]

These are the original report's exact identities. They are dissipator coefficients and an instantaneous supremum over input states.

Independent sources supported on pairs are literal factorizations

\[
C=\sum_\alpha v_\alpha v_\alpha^T,
\quad |\operatorname{supp}v_\alpha|\le2.
\]

Each factor supplies a Hermitian Lindblad operator \(L_\alpha=\sum_i(v_\alpha)_i Z_i\). There is no inference of source locality merely from zeros in C.

## 2. A simultaneous optimum from independent edge sources

### Odd-cycle mixture theorem

Take any finite collection of odd simple cycles A in the allowed source graph, and assign each a positive weight lambda_A. Set

\[
C=\frac12\sum_A\lambda_A\sum_{\{i,j\}\in E(A)}
(e_i+e_j)(e_i+e_j)^T,
\qquad
c_i=\sum_{A\ni i}\lambda_A.
\tag{2}
\]

Then

\[
C_{ii}=c_i,\qquad
\Gamma(C)=4\operatorname{Tr}C,\qquad
\boxed{d(C)=2\min_i c_i.}
\tag{3}
\]

Every source in (2) is independent and supported on one allowed edge. Overlapping cycles simply add source intensities; no cycle-wide source is required.

**Proof.** Write z−y=2s with s in {−1,0,1}^n. On an odd cycle, any nonzero restriction of s obeys

\[
\sum_{\{i,j\}\in E(A)}(s_i+s_j)^2\ge2.
\tag{4}
\]

If the restriction includes both zero and nonzero entries, at least two cycle edges cross between them, each contributing one. If all entries are nonzero, an odd cycle cannot alternate signs on every edge; an equal-sign edge contributes four. This proves (4).

Choose any i with s_i nonzero. Every cycle containing i has a nonzero restriction, so

\[
s^TCs\ge\sum_{A\ni i}\lambda_A=c_i\ge\min_jc_j.
\]

A vector supported only at a vertex of minimum c_i attains equality. Multiplying by two proves the worst-pair statement. Each edge factor has trace two and squared sum of entries four, giving Gamma=4Tr C. The diagonal identity is immediate from the two cycle edges meeting each vertex. QED.

### Balanced coverage gives both optima

Suppose every vertex has the same positive cycle load c_i=c. The construction has

\[
 d(C)=2c,\quad \Gamma(C)=4nc,\quad
 \epsilon(C)=2c\sum_i|h_i|.
\]

It follows that

\[
\boxed{\frac{d(C)}{\epsilon(C)}=\frac1{\sum_i|h_i|}},
\qquad
\boxed{\frac{\Gamma(C)}{\epsilon(C)}=\frac{2n}{\sum_i|h_i|}}.
\tag{5}
\]

The first ratio is the absolute optimum over all covariance matrices: singleton record differences give d(C)≤2 min_i C_ii, and the weighted diagonal sum in (1) gives the bound.

For equal |h_i|=h, the second ratio is 2/h, the absolute optimum over all independent sources of support at most two. Indeed, each source obeys (sum_i v_i)^2≤2 sum_i v_i^2, so Gamma≤4Tr C. Both objectives are therefore attained simultaneously by a physically specified source architecture.

For unequal fields the same second ratio is optimal **among two-site-source designs that retain the absolute worst-pair/energy optimum**. Attaining the first bound forces all C_ii to equal c, since every |h_i| is positive. Then Gamma≤4nc gives precisely (5). This conditional quantifier is essential; without it, a selected-coherence optimum can concentrate on low-field sites.

Examples include every odd ring, K4 using its four triangles with equal cycle weights, and arbitrary Cartesian products of odd rings. In the last example each vertex lies on one coordinate cycle in each direction; equal weights on those cycles give balanced coverage. Rectangular side lengths and the number of directions may be arbitrary, provided every side length is odd and at least three. The analytic proof does not depend on enumerating a fixed number of spins.

### Why geometry still matters: the bow-tie optimum

Let the allowed graph consist of triangles (0,1,2) and (0,3,4), sharing vertex 0. Normalize Tr C=1 and require Gamma=4, with independent sources of support at most two on graph edges. Then

\[
\boxed{\max d(C)=\frac13<\frac25.}
\tag{6}
\]

Equality Gamma=4 forces equality in the two-site Cauchy inequality for every nonzero source. Hence each factor is proportional to e_i+e_j on an edge, and C=sum_e w_e(e_i+e_j)(e_i+e_j)^T with w_e≥0.

Average over graph symmetries. This preserves all constraints and cannot decrease d(C), the minimum of linear functions of C. The four center-to-outer edges then have weight b and the two outer-to-outer edges weight a, with 8b+4a=1. A singleton outer vertex gives quadratic value a+b; opposite signs on the two outer vertices of one triangle give value 2b. Therefore

\[
 d(C)\le2\min(a+b,2b)
 =2\min(\tfrac14-b,2b)\le\frac13.
\]

Uniform edge weights a=b=1/12 attain the bound. This is (2) with cycle weights 1/6 on each triangle, so the exact worst-pair coefficient is twice the minimum vertex load, 1/3. Thus having odd cycles somewhere in the graph is insufficient to attain the balanced optimum. At the opposite extreme, a wholly bipartite graph at Gamma=4 always has a dark record pair: choose s=+1 and −1 on its two parts, making every plus-edge factor vanish.

## 3. Full finite dynamics: a unique mixed stationary state

Now include the Hamiltonian and a positive noise-strength parameter kappa:

\[
\mathcal L_\kappa=\kappa\mathcal D_C+\mathcal K,
\qquad \mathcal K=-i[H,\cdot].
\]

Assume delta=d(C)>0. Then every finite model has the unique stationary density matrix

\[
\rho_\infty=I/2^n,
\qquad
 e^{t\mathcal L_\kappa}\rho_0\longrightarrow I/2^n.
\tag{7}
\]

**Proof.** Use the Hilbert–Schmidt inner product. D_C is self-adjoint and nonpositive, with kernel exactly the diagonal matrices when delta>0. K is skew-adjoint. If L_kappa R=i omega R, taking the real part of its inner product with R forces R to be diagonal. KR then has only off-diagonal entries, so the eigenvalue equation forces omega=0 and [H,R]=0. Since all h_i are nonzero, H connects every neighboring pair of vertices of the binary hypercube. A diagonal R commuting with H must therefore have the same entry at every vertex, hence is scalar. On the trace-zero invariant space every eigenvalue has negative real part. Finite-dimensional spectral theory gives (7). No thermodynamic-limit assertion is made.

### An explicit spectral bound

Let h_*=min_i |h_i| and choose any k≥||K||_(2→2); k=2||H||_op is sufficient. Every nonzero eigenvalue lambda of L_kappa satisfies

\[
\boxed{\operatorname{Re}\lambda\le
-\frac{\kappa\delta h_*^2}{(\kappa g_{\max}+k)^2+h_*^2}.}
\tag{8}
\]

To prove it, let P project onto diagonal matrices, Q=I−P, and write a trace-zero eigenvector R=p+q with norm one. The dissipation identity gives

\[
-\operatorname{Re}\lambda\ge\kappa\delta\|q\|_2^2.
\]

For a diagonal trace-zero p, the elementary hypercube Poincare identity gives

\[
\|Q\mathcal K Pp\|_2^2
=\sum_{z,i}h_i^2|p(z^i)-p(z)|^2
\ge4h_*^2\|p\|_2^2.
\tag{9}
\]

For completeness, the Walsh functions product_(i in S) z_i diagonalize the quadratic form, with eigenvalues 4 sum_(i in S) h_i^2; the empty set is excluded by trace zero.

The Q block of the eigenvalue equation yields

\[
\|Q\mathcal K Pp\|_2
\le (|\lambda|+\kappa g_{\max}+k)\|q\|_2
\le2(\kappa g_{\max}+k)\|q\|_2,
\]

using |lambda|≤||L_kappa||≤kappa g_max+k. Consequently

\[
\|q\|_2^2\ge
\frac{h_*^2}{(\kappa g_{\max}+k)^2+h_*^2},
\]

which proves (8). This is a conservative **spectral-abscissa bound**. It is not asserted to be an operator-norm contraction bound with prefactor one; nonnormality and possible Jordan factors require the usual distinction. Its constants depend on the finite system.

## 4. A quantitative strong-noise limit

Let p_kappa(s)=P exp(kappa s L_kappa) rho_0. Thus the physical time is t=kappa s. On diagonal matrices define the classical generator

\[
(\mathcal A p)(z)=\sum_i\frac{h_i^2}{C_{ii}}[p(z^i)-p(z)].
\tag{10}
\]

For kappa≥2k/delta and any 0≤s≤T,

\[
\boxed{
\|p_\kappa(s)-e^{s\mathcal A}P\rho_0\|_2
\le\frac{3k}{\kappa\delta}
\left(1+\frac{Tk^2}{\delta}\right)\|\rho_0\|_2.}
\tag{11}
\]

The complete matrix obeys

\[
\boxed{
\|e^{\kappa s\mathcal L_\kappa}\rho_0
-e^{s\mathcal A}P\rho_0\|_2
\le e^{-\kappa^2\delta s}\|Q\rho_0\|_2
+\frac{k}{\kappa\delta}
\left(4+\frac{3Tk^2}{\delta}\right)\|\rho_0\|_2.}
\tag{12}
\]

These are finite-dimensional uniform estimates on a bounded slow-time interval. They establish an ensemble population limit, not convergence of a chosen stochastic trajectory law.

### Proof of the effective generator

On the off-diagonal subspace D_Q is invertible, with norm of its inverse at most 1/delta. Put

\[
 B=P\mathcal KQ,\quad J=Q\mathcal KP=-B^*,\quad F=Q\mathcal KQ.
\]

Since P K P=0, the effective generator is

\[
\mathcal A=-B D_Q^{-1}J=B D_Q^{-1}B^*.
\tag{13}
\]

It is self-adjoint and nonpositive. K applied to a diagonal p creates only single-spin-flip coherences. Such a coherence has dephasing rate 2C_ii. Applying the second commutator gives the population rate 2h_i^2/(2C_ii)=h_i^2/C_ii, proving (10). The diagonal interaction V commutes with p and therefore does not enter (13).

### Proof of the error bound

Write rho(s)=exp(kappa s L_kappa)rho_0, p=P rho and q=Q rho. Then

\[
p'=\kappa Bq,\qquad
q'=\kappa Jp+(\kappa^2D_Q+\kappa F)q.
\]

The full evolution is Hilbert–Schmidt contractive, so ||p(s)||≤||rho_0||. Introduce the corrected fast variable

\[
r=q+\kappa^{-1}D_Q^{-1}Jp.
\]

Direct differentiation gives

\[
p'=\mathcal A p+\kappa Br,
\]

\[
r'=Mr+Gp,
\]

with

\[
M=\kappa^2D_Q+\kappa F+D_Q^{-1}JB,
\qquad
G=-F D_Q^{-1}J+\kappa^{-1}D_Q^{-1}J\mathcal A.
\]

Here ||B||,||J||,||F||≤k, ||A||≤k^2/delta, and

\[
\|G\|\le\frac{k^2}{\delta}
\left(1+\frac{k}{\kappa\delta}\right).
\]

The Hermitian part of M is bounded above by −alpha I, where

\[
\alpha=\kappa^2\delta-k^2/\delta
\ge\kappa^2\delta/2
\quad\text{when}\quad\kappa\ge2k/\delta.
\]

Thus

\[
\|r(s)\|\le e^{-\alpha s}\|r(0)\|
+\alpha^{-1}\|G\|\|\rho_0\|,
\qquad
\|r(0)\|\le
\left(1+\frac{k}{\kappa\delta}\right)\|\rho_0\|.
\]

Duhamel's formula for p, contractivity of exp(s A), and k/(kappa delta)≤1/2 give (11). Independently, the homogeneous q generator kappa^2 D_Q+kappa F contracts at rate kappa^2 delta, so variation of constants yields

\[
\|q(s)\|\le e^{-\kappa^2\delta s}\|Q\rho_0\|
+\frac{k}{\kappa\delta}\|\rho_0\|.
\]

Adding this to (11) gives (12). QED.

### Consequence for covariance optimization

Covariances with identical diagonals have the **same leading classical record-switching generator** (10). Independent site noise, independent triangle/odd-cycle edge sources and a stronger selected-coherence covariance can therefore have identical leading switching rates while their selected dephasing coefficients differ.

This statement is asymptotic in strong noise. Finite-noise correlations can affect the complete evolution, through the eliminated coherences and higher-order terms. The included three-spin calculation gives a population-vector difference about 0.00282332 between independent site noise and independent triangle-edge noise at kappa=2 and physical time t=2, despite their identical diagonals. At kappa=128, the full Hilbert–Schmidt errors at slow time 0.6 are approximately 0.0046641 for a record-state input, while population errors are approximately 3.1–3.5 times 10^−5. These are floating diagnostics, not interval certificates.

The physical single-flip rate is h_i^2/(kappa C_ii) to leading order, so stronger noise makes switching slower. Nevertheless, for every fixed finite kappa, the long-time ensemble limit is still (7). The fixed-time strong-noise limit and the infinite-time limit need not commute.

## 5. Why the outcome-account gap remains

For every factorization \(C=\sum_\alpha v_\alpha v_\alpha^T\), let \(L_\alpha=\sum_i(v_\alpha)_i Z_i\). This section takes kappa=1; replacing every \(L_\alpha\) by \(\sqrt{\kappa}L_\alpha\) gives any positive noise strength. The stochastic unitary equation

\[
d\psi=\left[-iHdt-\frac12\sum_\alpha L_\alpha^2dt
-i\sum_\alpha L_\alpha dW_\alpha\right]\psi
\tag{14}
\]

has the same averaged master equation as the real diffusive state-update equation

\[
d\psi=\left[-iHdt-
\frac12\sum_\alpha(L_\alpha-\langle L_\alpha\rangle)^2dt
+\sum_\alpha(L_\alpha-\langle L_\alpha\rangle)dW_\alpha\right]\psi.
\tag{15}
\]

These are established unraveling constructions. They assign different conditioned trajectories while reproducing the same ensemble.

When H=0, equation (14) preserves every record probability. Under (15), the probabilities p_z are bounded martingales. For delta>0, the entropy calculation gives

\[
\frac{d}{dt}\mathbb E\left[-\sum_zp_z\log p_z\right]
=-\mathbb E\sum_{z,y}p_zp_y\|l_z-l_y\|^2
\le-2\delta\,\mathbb E(1-\sum_zp_z^2),
\]

where l_z is the vector of all L_alpha eigenvalues at record z. Thus the time integral of 1−sum p_z^2 is finite almost surely. Martingale convergence then forces a pure record limit, with its probability fixed by the initial p_z. Boundary zeros are handled by restriction to the initially occupied support or the usual stopped entropy argument.

This proves Born statistics for the **chosen** state-update law. It does not derive that law from the density matrix dynamics or show that nature chooses it. For nonzero transverse H, probabilities cease to be these simple martingales, and the finite ensemble relaxes as proved above. The construction therefore supplies operational noise designs and a controlled dynamical analysis, while the landmark's physical account of definite outcomes remains unresolved.

## 6. Verification and primary-source comparison

Run the self-contained scripts in this directory:

```
python3 verify_local_sources.py
python3 verify_full_dynamics.py
```

The first uses only integer and Fraction arithmetic. It checks the cycle lemma for lengths 3, 5, 7 and 9; all ternary record differences for a five-cycle, K4, a 3-by-3 periodic grid and the bow-tie; and the sharp bow-tie witness. The all-size proofs above do not rely on extrapolation from those cases.

The second checks the effective-generator and hypercube quadratic-form identities exactly with SymPy for a noncommuting three-spin Hamiltonian and two covariances. It separately performs floating matrix-exponential and spectral diagnostics at multiple noise strengths and tests the displayed estimates. The checks do not formalize the full analytic theorem or verify a fundamental measurement theory.

Primary papers opened during this continuation:

1. Salman Beigi and Marc-Olivier Renou, *Covariance Decomposition as a Universal Limit on Correlations in Networks*, IEEE Transactions on Information Theory 68 (2022), 384–394, https://arxiv.org/html/2103.14840v2. Independent-source covariance decompositions are established prior structure; our pair factors are a concrete subclass.
2. Michel Bauer, Denis Bernard and Antoine Tilloy, *Computing the Rates of Measurement-Induced Quantum Jumps*, J. Phys. A 48 (2015), 25FT02, https://arxiv.org/pdf/1410.7231. Strong-measurement classical limits and jump-rate calculations are established. Their trajectory-level statements are stronger in a different direction; our estimate concerns the unconditioned finite model and gives explicit conservative bounds.
3. H. M. Wiseman and L. Diosi, *Complete parameterization, and invariance, of diffusive quantum trajectories for Markovian open systems*, Chemical Physics 268 (2001), 91–104, https://arxiv.org/pdf/quant-ph/0012016. Nonuniqueness of diffusive unravelings and their monitoring interpretations are established.

The odd-cycle mixture formula, bow-tie optimum and their combination with this exact energy normalization and explicit full-H bounds are the precise candidate synthesis for further comparison. No first-discovery claim or claim of solving PC-308 follows from the targeted search.
