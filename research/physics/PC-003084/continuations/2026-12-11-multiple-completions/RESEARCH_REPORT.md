# Results, interpretation, and boundaries

## 1. Homogeneous transport can realize arbitrarily large fitted rates

Take the ordinary open XX chain

\[
H_N=\frac g2\sum_{j=1}^{N-1}(X_jX_{j+1}+Y_jY_{j+1}),\qquad g>0.
\]

Every bond is fixed and nonzero. Its operator norm and energy width are extensive, and every one-site contraction obeys \(\|[H_N,O_j]\|\le4g\). For any fixed positive temperature and any prescribed positive rate \(\lambda\), the completed paper constructs two bulk Pauli-Z probes whose actual finite-chain regularized Gibbs commutator satisfies

\[
C_N(t)=a_Ne^{\lambda t}(1+o(1)),\qquad a_N=\Theta(N^{-1}),
\]

uniformly on intervals whose duration diverges. No infinite-chain Gibbs state is substituted for the finite-chain state in the final statement.

Let \(\alpha=\operatorname{arsinh}(\lambda/(4g))\), \(v=\operatorname{sech}\alpha\), and \(b=\tanh\alpha\). Eventually the probe separation is

\[
d_N=\left\lfloor\frac{\log N-\log\log N}{2\alpha}\right\rfloor,
\]

the center time is \(vd_N/(2g)\), and the half-width is \(d_N^{1/4}/(4g)\). The paper supplies valid initial-size definitions so that this is a family at every \(N\ge2\), not just an asymptotic prescription. Its explicit prefactor is

\[
a_N=\frac{16s_0^2}{\pi b d_N}e^{-2\alpha d_N},\qquad
s_0=\frac1{2\pi}\int_{-\pi}^{\pi}\frac{dk}{2\cosh(\beta g\cos k)}.
\]

The former analytic gaps are closed: the sine spectrum gives an exact image formula; a complex strip controls thermal and propagation images; integration by parts controls cross kernels; and a contour-shift/Gaussian comparison proves a uniform Debye remainder. Boundary errors are bounded relative to the small signal. Exact rounding identities yield two-sided inverse-size constants.

The same calculation identifies the physical limitation. Throughout the window,

\[
\frac{\log C_N(t)}{\log N}\longrightarrow
-\gamma,\qquad \gamma=1-\frac{\tanh\alpha}{\alpha}\in(0,1).
\]

The exponentially fitted quantity becomes small as the chain grows. These are integrable propagation tails. The result does not establish chaotic or extensive scrambling, and it does not contradict MSS under that theorem's additional hypotheses. It sharpens the diagnosis of the particular quantitative window criterion used by the registered PC-3084 alternative.

The proof also characterizes the admissible fitting width within a fixed-ray profile: \(gW_N=o(\sqrt{d_N})\) suffices for a vanishing uniform relative error and is necessary for vanishing affine-log error there. Necessity follows from second differences, not from differentiating an uncontrolled asymptotic remainder.

The complete argument and primary-source discussion are in [the homogeneous-chain paper](homogeneous_completion/HOMOGENEOUS_CHAIN_THEOREM.md). This is written mathematics. Its 364 numerical assertions and 54 finite-chain convergence samples provide diagnostics, not the proof. The convergence study uses \(N=32d\) to test the local profile; it is deliberately distinguished from the final calibrated \(d_N\) sequence.

## 2. A collective response theorem now covers actual pairing dynamics in Lean

On the full N-mode Fock space, use the concrete Jordan–Wigner Majoranas and on-site densities \(Z_j=i\gamma_{j,0}\gamma_{j,1}\). For any real antisymmetric matrix \(M\), define

\[
H(M)=\frac i4\sum_{a,b}M_{ab}\gamma_a\gamma_b.
\]

This describes general time-independent even quadratic dynamics, including pairing. For every real time, every source site, and every positive semidefinite trace-one matrix \(\rho\), the new Lean theorem proves

\[
\sum_j\operatorname{Re}\operatorname{Tr}
\bigl(\sqrt\rho D_{ij}(t)^\dagger\sqrt\rho D_{ij}(t)\bigr)\le16,
\quad
D_{ij}(t)=[e^{itH(M)}Z_i e^{-itH(M)},Z_j].
\]

The average therefore tends to zero at least as \(16/N\). The state can be pure, singular, non-Gaussian, nonthermal, or nonstationary. No locality assumption or bound on the entries of \(M\) is needed.

The formalization proves the Hamiltonian is Hermitian, computes its actual commutator with each Majorana, proves the exponential evolution formula, and derives orthogonality of \(e^{tM}\). It connects the resulting bilinear to the actual Pauli-Z source. Thus neither the propagator nor the intended response bound is inserted as an assumption.

Four new modules compile. All 64 named declarations are audited, including definitions and abbreviations. Their only axiomatic dependencies are `propext`, `Classical.choice`, and `Quot.sound`. The source files and the complete audit are included.

An additional checked theorem bounds an arbitrary product of k normalized Majorana fields by \(4k^2\), without requiring the directions to be orthogonal. Such an arbitrary product need not be Hermitian; the documented claim is an operator theorem. The Hermitian bilinear needed for physical density evolution is proved separately.

This formal result is limited to constant Hamiltonians and the complete family of density targets. Time-dependent quadratic ODEs, dissipative channels, arbitrary transverse-spin targets, and interacting Hamiltonians are outside its formal scope.

## 3. The written rank-dependent budget is stronger and supplies an interaction witness

Let \(u_1,\ldots,u_k\) be orthonormal real Majorana directions and set

\[
A=i^{k(k-1)/2}\gamma(u_1)\cdots\gamma(u_k).
\]

For every density matrix, the paper proves

\[
S_\rho(A):=\sum_j\operatorname{Tr}
\bigl(\sqrt\rho[A,Z_j]^\dagger\sqrt\rho[A,Z_j]\bigr)
\le4k(2-k/N).
\]

The proof has two parts. The half-density expression is bounded by the squared operator norm. A projection onto the k-dimensional source subspace then allocates a total weight k across the N density planes. An exact two-plane formula and Cauchy–Schwarz give the displayed global budget. There are no Gaussian-state or stationarity assumptions.

For a product of r physical parity operators, \(k=2r\), giving

\[
S_\rho(A)\le16r(1-r/N).
\]

The corresponding sum of squared operator norms attains this bound for every even degree, using a constant-diagonal complex subspace. This sharpness does not assert that a single state saturates every regularized term. In particular, the maximally mixed state gives half of that norm sum in the constructed even-degree case. The bound is not optimal for every odd degree; degree one has the sharper exact sum 4.

The square root of the collective response obeys a norm stability estimate. Consequently, if a measured operator X exceeds the r-parity Gaussian budget, its distance from that particular Gaussian orbit is at least

\[
\frac{\bigl(\sqrt{S_\rho(X)}-\sqrt{16r(1-r/N)}\bigr)_+}{2\sqrt N}.
\]

This is a quantitative obstruction. A value below the threshold is inconclusive. The orbit and target family must be the ones specified in the theorem.

A four-mode example shows that the obstruction can detect an actual interaction. Let \(A=X_1X_2X_3X_4\), \(Z=Z_1\), and \(H=iAZ=Y_1X_2X_3X_4\). This even-parity Hamiltonian is quartic in Majoranas. At the specified time it rotates Z to A up to sign. In its actual Gibbs state, at every finite inverse temperature, the collective response is 16. The degree-two Gaussian threshold at N=4 is 12. The resulting operator-distance lower bound is \(1-\sqrt3/2\).

The paper also gives a Duhamel stability estimate under an added interaction. It depends on the norm of the entire perturbation. It does not imply a thermodynamically uniform guarantee for a fixed-strength perturbation on every bond.

The [full proof](rank_budget/PARITY_RESPONSE_THEOREM.md) has been independently audited internally and is accompanied by 1,945 finite-matrix assertions. Its sharper rank-dependent theorem, sharpness, and interaction witness are not part of the current Lean audit.

## 4. A sharp temperature/commutator inequality controls Gibbs overlap

Let H be any finite-dimensional Hermitian Hamiltonian on a nonzero space, \(\rho=e^{-\beta H}/\operatorname{Tr}(e^{-\beta H})\), and D any operator. Define

\[
Q=\operatorname{Tr}(\sqrt\rho D^\dagger\sqrt\rho D),\quad
R=\tfrac12\operatorname{Tr}\rho(D^\dagger D+DD^\dagger),
\]

\[
V=\tfrac12\operatorname{Tr}\rho
\bigl([H,D]^\dagger[H,D]+[H,D][H,D]^\dagger\bigr).
\]

For nonzero D,

\[
R\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)
\le Q\le R\le\|D\|^2.
\]

The zero-operator case is handled separately. D need not be Hermitian or normal. The symmetrized moments are essential for that generality.

For a unitary U this implies

\[
\operatorname{sech}\!\left(\frac{|\beta|}{2}\|[H,U]\|\right)
\le\operatorname{Tr}(\sqrt\rho U^\dagger\sqrt\rho U)\le1.
\]

The lower bound is optimal using only those parameters: \(H=\kappa Z/2\), \(U=X\) attains it for every \(\kappa\ge0\) and finite \(\beta\).

The proof rewrites Q as an energy-gap average of sech with the same positive weights that define R and V. Convexity of \(y\mapsto\operatorname{sech}(a\sqrt y)\) and Jensen's inequality give the bound. The convexity and equality conditions are proved directly. This is a quantum-affinity expression, not the generally different Uhlmann root fidelity.

This inequality can strengthen thermal constants in the earlier transport arguments. It transfers magnitude bounds when the relevant energy moment is controlled. A bounded multiplicative comparison alone does not transfer a vanishing relative exponential-fit error; the paper states that limitation explicitly.

The [full argument](thermal_overlap/THERMAL_OVERLAP_THEOREM.md) is written mathematics with an independent internal audit and 3,600 diagnostic assertions. The spectral relation is established physics; no priority claim is made for this Jensen consequence.

## Research decisions and next boundaries

The exploration checked current submission threads as well as catalog metadata. Several catalog entries still marked open already had accepted submissions. Their constructions were not repackaged as first solutions. A long-period spectral-engineering idea was also rejected for PC4440 after the exact formal interface required period one and uniform local bounds; rescaling the long schedule would not preserve those bounds.

The work promoted a separate finite-code milestone, PC253, because it admitted a complete exact path/cut certificate with an elementary proof. Its publication is separate from this PC3084 package. It does not settle the parent thermal-memory problem.

The next substantive extensions are clear: formalize the rank-dependent bound, analyze interacting growth using its witness, and investigate genuinely unresolved larger targets only after checking their precise quantifiers. These are future research directions, not results claimed here.
