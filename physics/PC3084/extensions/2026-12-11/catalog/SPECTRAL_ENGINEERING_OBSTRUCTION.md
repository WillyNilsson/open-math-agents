# A local-control obstruction to inferring ETH from phase spacings

## Status and scope

This is an original written derivation of a general construction, using standard gate and spectral-distribution ingredients. It is not a novelty or priority claim. It is not Lean-checked and it has not been run against the PC-4440 checker. The statements below apply to **piecewise constant nearest-neighbor drives whose period and control schedule may grow with the number of qubits**. A fixed-period, uniformly bounded Hamiltonian family is outside this result.

The relevant public entry is [PC-004440](https://openrsi.foundation/openrsi-physics/#commons/p/PC-4440), titled “Does Wigner–Dyson eigenphase repulsion imply weak diagonal Floquet ETH?”. Its full public metadata can be located by ID in the [pinned first-party catalog](https://raw.githubusercontent.com/OpenRSI-Foundation/openrsi-physics/ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5/data/commons_founding.json). Its public statement bounds range and strength but does not expressly make the period size-independent. Its checker scope specifies the even spin-parity sector of open qubit chains. The exact private formalization has not been inspected.

## Theorem: arbitrary gap laws with completely nonthermal eigenstates

Let μ be a probability distribution on positive real numbers with mean one, and suppose first that its cumulative distribution function is continuous and strictly increasing on its support. There exists, for every N ≥ 2, a piecewise constant periodic Hamiltonian H_N(t) on an open chain of N qubits such that:

1. At every instant, at most one one-site or nearest-neighbor two-site term acts; its operator norm is at most one.
2. Every instantaneous Hamiltonian commutes with the global parity P = Z₁⋯Z_N.
3. In the even-parity sector, of dimension D_N = 2^(N−1), the one-period unitary has a simple spectrum. The empirical distribution of its circular nearest-neighbor eigenphase gaps, normalized by 2π/D_N, tends to μ.
4. Every eigenstate in that sector has expectation +1 or −1 for the fixed one-site observable Z₁. The normalized sector trace of Z₁ is zero. Consequently, for every 0 < ε < 1, the fraction of eigenstates whose diagonal expectation differs from the thermal reference by more than ε is exactly one, for every N.
5. If desired, the only linear operators commuting with **all instantaneous Hamiltonians** can be made the span of I and P, without changing the one-period unitary.

The construction uses a period bounded above by C N²2^N for an absolute constant C, after a straightforward gate decomposition. It does not assert a period bounded independently of N. The control schedule is size-dependent and need not be translation invariant. The stroboscopic unitary commutes with each Z_j, despite statement 5; these are distinct symmetry notions.

## 1. Prescribing a gap distribution

Write Q(u) for the quantile function of μ, for 0 < u < 1. For D = D_N set

\[
q_{D,j}=Q((j+1/2)/D),\quad
m_D=\frac1D\sum_{j=0}^{D-1}q_{D,j},\quad
g_{D,j}=q_{D,j}/m_D.
\]

All q and g are strictly positive. The g's have exact average one. Their empirical law tends to μ, in fact in Wasserstein distance of order one.

Here is the integrability detail that prevents a hidden bounded-support assumption. The step function Q_D, constant at the midpoint quantile on each of the D equal subintervals, converges almost everywhere to Q. It converges in L¹ on every interval bounded away from 1 because Q is monotone and bounded there. Its upper tail is uniformly integrable: on each bin, the midpoint value times the whole bin width is at most twice the integral of Q on that bin's right half. The remaining tail is therefore bounded by twice an integral of Q over a tail interval. Since ∫₀¹ Q = 1, this tends to zero as the tail shrinks. Thus ‖Q_D−Q‖₁ → 0 and m_D → 1. Moreover,

\[
\|Q_D/m_D-Q\|_1
\leq |1-m_D|+\|Q_D-Q\|_1\longrightarrow0.
\]

Set θ₀ = 0 and, for 1 ≤ j ≤ D,

\[
\theta_j=\frac{2\pi}{D}\sum_{r=0}^{j-1}g_{D,r}.
\]

Then 0 = θ₀ < θ₁ < ⋯ < θ_D = 2π. The phases exp(iθ₀), …, exp(iθ_{D−1}) are distinct, and the normalized consecutive gaps, **including the wraparound gap**, are exactly g_D.

No random draw is needed. This is a deterministic sequence. A general measure with atoms can also be handled by quantile approximation; continuity is convenient for the computability statement below, not for the basic spectral-engineering idea.

### Explicit and computable CUE specialization

Take μ to be the unit-mean limiting CUE nearest-neighbor spacing law. The bulk sine-kernel determinant provides its gap probability. In the normalization of unit mean spacing,

\[
E(s)=\det(1-K_s),\qquad
K(x,y)=\frac{\sin\pi(x-y)}{\pi(x-y)},\qquad
F(s)=1+E'(s).
\]

Equivalently the spacing density is E''(s). This is the genuine limiting law, **not the Wigner surmise approximation**. The determinant representation and the relation to circular-unitary gaps are discussed in Ben Arous and Bourgade, [arXiv:1010.1294](https://arxiv.org/abs/1010.1294), introductory discussion; see also Bornemann, [arXiv:0804.2543](https://arxiv.org/abs/0804.2543), for effective numerical evaluation of analytic-kernel Fredholm determinants.

Computability does not require an unproved numerical extrapolation. Expand the determinant in its Fredholm series. On a bounded interval, K is a computable analytic positive-definite kernel with K(x,x)=1. Its finite Gram determinants lie between zero and one. The k-th determinant-series term is bounded by s^k/k!, and the differentiated series for E' has the tail majorant ∑ s^(k−1)/(k−1)!. Finite-dimensional integrals of the analytic kernel are computably approximable, while the exponential-series tail is explicit. Thus F is computable at positive rational s. The strictly increasing CUE spacing CDF allows quantiles to be bracketed effectively.

For an entirely rational phase specification, replace each q_D,j by a positive rational r_D,j within D^(−3) (or a comparable vanishing error), and renormalize the r's to mean one. The additional Wasserstein error tends to zero. All gaps are then positive rational numbers, and all θ_j are rational multiples of 2π. The one-period eigenvalues are roots of unity. This makes the control angles computable and algebraic at the unitary-gate level. It does not produce a size-independent finite gate alphabet, and no such claim is needed for the theorem stated here.

## 2. Encoding inside the even-parity sector

Let n=N−1. Identify a logical bit string x=(x₁,…,x_n) with the physical computational-basis state

\[
|x_1,\ldots,x_n, x_1\oplus\cdots\oplus x_n\rangle.
\]

These are exactly the even-parity states. On this subspace use logical Pauli operators

\[
\overline Z_j=Z_j,\qquad \overline X_j=X_jX_N.
\]

They satisfy the usual logical Pauli relations and preserve parity. They are physical one- or two-qubit operators, although the two qubits may initially be distant.

Logical single-qubit rotations follow from rotations about these X and Z operators. In particular a logical Hadamard can be composed from three quarter-turn X/Z rotations, up to a global phase. A logical controlled-Z is

\[
\overline{CZ}_{jk}
=\exp\left(\frac{i\pi}{4}(I-Z_j)(I-Z_k)\right).
\]

Since the terms commute, this factors into a global phase, one-site Z rotations, and a Z_j Z_k rotation. Conjugating this gate by a logical Hadamard on its target gives logical CNOT. The **ZZ rotation is essential**: this construction does not rely on a false claim that Gaussian matchgates alone are universal.

For background on exact decomposition into one-qubit gates and CNOT, see Barenco et al., [arXiv:quant-ph/9503016](https://arxiv.org/abs/quant-ph/9503016). We only need the explicit diagonal synthesis in the next section, not a black-box universality claim.

## 3. Nearest-neighbor realization with bounded Hamiltonians

Any required pair of physical qubits can be brought adjacent using neighboring SWAP gates and restored afterward. A SWAP S is generated exactly by

\[
G=(I-S)/2,\quad \|G\|=1,\quad e^{-i\pi G}=S.
\]

The generator is supported on that neighboring pair and commutes with its two-qubit parity. One-site Z, adjacent XX, and adjacent ZZ pulse generators also have norm one and preserve global parity. Signs can be changed without affecting their norms. Therefore all logical gates above are finite sequences of one-site or nearest-neighbor, norm-at-most-one, parity-preserving Hamiltonian pulses. A distant gate costs O(N) such pulses under the simple routing scheme.

This also clarifies the resource tradeoff. Rescaling the whole drive to a fixed period multiplies its Hamiltonian strength by the growing time-compression factor, so it would violate the uniform strength bound. One cannot remove the growing period by changing units.

## 4. Exact diagonal synthesis

Assign the D phases θ_j to logical computational-basis strings x in any fixed computable order. The real diagonal operator with this phase table has its Walsh expansion

\[
D_\theta=\sum_{S\subseteq\{1,\ldots,n\}}c_S\prod_{j\in S}\overline Z_j,
\qquad
c_S=2^{-n}\sum_x\theta_x(-1)^{\sum_{j\in S}x_j}.
\]

The terms commute, |c_S|≤2π, and exp(iD_θ) is exactly the desired diagonal unitary. For nonempty S choose j∈S. A product C of logical CNOTs with the other elements of S as controls and j as target obeys

\[
C\overline Z_j C^\dagger=\prod_{k\in S}\overline Z_k.
\]

Consequently each factor exp(ic_S∏_S Z_k) is C exp(ic_S Z_j) C†. The empty-set term is a harmless global phase, or can be implemented with a one-site identity pulse if exact equality is wanted. At most O(N) logical CNOTs per subset, each with O(N) physical routing cost, gives O(N²2^N) bounded pulses and time. The resulting drive may be extended periodically with that period.

## 5. Exact failure of weak diagonal ETH

The even-sector spectrum is simple, so every normalized eigenvector is a phase multiple of one of its physical computational-basis vectors. For N≥2 exactly half of these have first bit zero and half have first bit one. Hence

\[
\frac{\operatorname{Tr}(P_{\rm even}Z_1)}{D_N}=0,
\qquad
|\langle\psi|Z_1|\psi\rangle|=1
\]

for every eigenstate ψ. Weak ETH fails for any fixed tolerance ε<1, with violating fraction exactly one. This is much stronger than a vanishing density of scarred states. The target spectral law does not alter this conclusion because it only changes eigenvalues.

## 6. Which symmetry assumption is actually removed?

Append, for every site j, a Z_j pulse followed by its inverse, and for every neighboring pair an X_jX_(j+1) pulse followed by its inverse. Each loop has one-period product I and therefore changes neither the spectrum nor the eigenvectors.

An operator commuting with every Hamiltonian in these loops must commute with every Z_j, so it is diagonal in the computational basis. Commuting also with every adjacent pair flip X_jX_(j+1) forces its diagonal entries to be equal on configurations related by such flips. The adjacent pair flips generate all even bit flips on a connected chain. Their two orbits are exactly the parity classes. The simultaneous commutant is therefore span{I,P}.

This is a statement about **common instantaneous conserved operators**. It is deliberately not a statement that the final Floquet unitary has no local conserved quantities: our final unitary commutes with each Z_j. Indeed every unitary has a spectral commutant, so “resolve all unitary symmetries” is not a useful definition unless the intended physical class is specified. If the task separately prohibits simple stroboscopic charges, this particular construction is excluded. It also establishes only the requested nearest-neighbor spacing law, not eigenvector random-matrix statistics, all higher spectral correlations, or genericity within a symmetry class.

## What this establishes, and what it leaves open

The theorem establishes a precise obstruction: **spatial locality and bounded instantaneous strength alone, without a uniform bound on the allowed evolution time or an equivalent complexity restriction, cannot make a phase-gap histogram imply local eigenvector thermalization.** This remains true with fixed onsite dimension two and only global parity as a common instantaneous symmetry.

It does not establish a counterexample for fixed-period local Floquet families, uniform finite-depth circuits, translation-invariant rules, fixed finite gate alphabets, or a symmetry convention requiring each stroboscopic local charge to be resolved. Those are material restrictions rather than cosmetic formal details. The current result should be compared against the authorized formal definition before claiming any PC-4440 resolution.

The likely next mathematical question is whether a fixed-period condition plus an explicit exclusion of stroboscopic local charges suffices, or whether one can construct a bounded-period family with a positive density of nonthermal eigenstates and provably limiting CUE spacings. The construction above does not answer that harder question.
