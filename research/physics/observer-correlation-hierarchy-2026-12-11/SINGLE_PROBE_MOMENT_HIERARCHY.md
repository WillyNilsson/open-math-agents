# Isospectral single-probe correlation hierarchy and universal finite-order sufficiency

Research directed by Willy Nilsson; derivation, implementation and checks by ChatGPT, 11 December 2026.

This separate construction solves the exact word-order problem even for one physical probe and equal Hamiltonian spectra. Unlike the preceding nearest-neighbor ring, it does not retain bounded-degree spatial locality. It works at every inverse temperature. The explicit proof below is complete written mathematics. ShiftedFourier.lean targets the exact primitive-root quadrature mechanism; WordDimension.lean targets a general finite-dimensional upper bound using actual reachable submodules. The quantum two-level word expansion remains written.

## 1. Statement

For every integer m≥1 and g>0 there exist two Hermitian Hamiltonians H_0,H_1 on the same Hilbert space C² ⊗ C^m ⊗ C² (dimension 4m), with exactly the same spectrum, each of norm g, and the same physical single-qubit observable A=Z ⊗ I ⊗ I, such that:

- For every finite real inverse temperature beta, use each model's actual Gibbs state. For every ordered word A(t_1)...A(t_l) of length l<2m and arbitrary real times, the two thermal expectations are exactly equal.
- A word of length exactly 2m, using only t*=pi/(2g) and 0, has expectations +1 and −1 respectively at every beta.
- Both Hamiltonians are unitarily equivalent to g Z ⊗ I. In particular for m a power of two they are exactly full-Fock quadratic encodable, with one nonzero mode and all other gaps zero. With n=log2(m)+2 physical qubits the minimum distinguishing order is 2m=2^(n−1).

The equality is of ordinary ordered trace words in the specified one-probe observation model, not of all possible observables or arbitrary instruments. The Hamiltonian is a controlled block operator; as a qubit lattice Hamiltonian it can have high interaction order. The earlier uniform ring handles genuine bounded-degree nearest-neighbor locality with a multi-probe family.

## 2. Explicit Hamiltonians

Let a∈{0,1} be the model label, j=0,...,m−1, and sigma=±1. Put theta_(a,j)=pi(2j+a)/m, x_(a,j)=(1+cos theta_(a,j))/2. In each selector block (j,sigma) take the Hamiltonian on the first qubit to be

H_(a,j,sigma)=g( sigma sqrt(x_(a,j)) Z + sqrt(1−x_(a,j)) X).

Let H_a be the direct sum of these blocks using the standard selector basis. The physical A is Z on the first qubit, independent of both selectors. Each H block squares to g² I and has trace zero, so its two eigenvalues are ±g. Thus the Hamiltonians have equal spectra with multiplicity 2m for each sign, including for all Gibbs partition functions. They have norm exactly g.

Choose an energy eigenbasis in each block such that H=gZ and the physical A becomes a Z+b X, with a=sigma sqrt(x), b=sqrt(1−x). This follows by an orthogonal rotation of the two Pauli axes: the component of A along the Hamiltonian axis is a, the perpendicular component has norm b and can be oriented along X by a phase choice. The statement also holds at x=0 or 1. In that eigenbasis A(t) has diagonal part a Z and off-diagonal part b R(t), where R(t)=exp(igt Z) X exp(−igt Z). Both factors depend on the time but only the scalar coefficients a,b depend on the selector. The normalized Gibbs weights on the two levels are exp(∓beta g)/(2 cosh(beta g)), the same for all blocks; selector blocks each have weight 1/(2m).

## 3. All-time word polynomial and exact low-order matching

Expand any ordered length-l product of a Z+b R(t_i) into its 2^l terms. A product with an odd number of off-diagonal factors is off-diagonal, hence has trace zero against the diagonal Gibbs matrix, independent of the order or times. A remaining term with 2u off-diagonal factors has scalar factor a^(l−2u)b^(2u). Average over the two selector signs sigma. If l is odd, every remaining term vanishes. If l=2r, every remaining term is

x^(r−u)(1−x)^u times a coefficient independent of x and sigma.

Thus for every even word of length 2r its sign-averaged thermal trace is a polynomial P(x) of degree at most r, with complex coefficients depending only on the times, beta and g. This is an exact algebraic statement and does not assume time ordering or equilibrium factorization.

A polynomial P((1+cos theta)/2) of degree r is a Laurent trigonometric polynomial with Fourier exponents k between −r and r: substitute cos theta=(e^(i theta)+e^(−i theta))/2 and multiply. For r<m, every nonconstant such Fourier mode has zero average on each of the two shifted angular grids, because

sum_(j=0)^(m−1) exp(i k pi(2j+a)/m)
 = exp(i k pi a/m) sum_j exp(2pi i k j/m)=0

when 0<|k|<m. The constant term has the same average. Hence the two selector averages of P agree exactly, proving equality for all words of length l<2m at every real beta. ShiftedFourier.lean formalizes the finite complex geometric sums and equality of arbitrary low Laurent combinations using primitive roots.

## 4. Maximal witness at exactly order 2m

Take the word W=(A(t*) A(0))^m, t*=pi/(2g). In each energy block the transverse component changes sign, so

A(t*)A=(aZ−bX)(aZ+bX)=(2x−1) I+2iab Y.

Its eigenvalues are complex conjugates of unit modulus with real part 2x−1=cos theta. They are exp(±i theta), up to exchange; this includes the endpoints. Raising to the m-th power gives the scalar matrix (−1)^a_model I since m theta=pi(2j+a_model). Consequently the entire W is +I in model zero and −I in model one. Its contrast is exactly two in every normalized state, not just Gibbs. This proves the matching upper bound and maximality. There is no asymptotic approximation or measurement precision assumption.

## 5. A universal finite-dimensional upper bound

Let two finite quantum models act on Hilbert spaces of dimensions d1,d2. Fix any common alphabet of physical probes with arbitrary continuous time parameters, and a fixed state in each model. Associate each letter a with the pair of matrices (A1(a),A2(a)) in V=M_(d1)(C) ⊕ M_(d2)(C); associate the empty word with v=(I,I). Left multiplication by that pair defines a linear map T_a on V. Let f(X,Y)=Tr(rho1 X)−Tr(rho2 Y). The word expectations differ exactly by f(T_(a1)...T_(al)v). Put W_l=span of all represented words of length at most l, with W_0=span(v). The chain W_0⊆W_1⊆... has ambient dimension D=d1²+d2². Once two consecutive spaces coincide, invariance under all T_a forces every later word into that space. Since dimension increases at least one per strict step, a plateau occurs at or before D (indeed D−1 for v≠0). If f vanishes on all words of length≤D then it vanishes on the plateau and hence every word. Thus agreement through D suffices to establish exact indistinguishability forever within the specified observation alphabet. This is a finite-dimensional algebraic bound, even for an infinite alphabet. It is not a finite *number of experimental queries* bound when the alphabet has continuous times.

WordDimension.lean proves the D upper bound abstractly via the actual submodules spanned by reachable words, their monotonicity, plateau invariance, and the finite dimension argument. This is a standard reachable-space/linear representation principle; no priority claim for it. Together with the explicit isospectral family above it supplies a lower bound exponential in qubit count and a general upper bound quadratic in Hilbert dimension. Closing the gap between these bounds for fully local single-probe Hamiltonians remains open here.

## 6. Reproduction and scope

scripts/single_probe_hierarchy.py verifies the explicit physical block Hamiltonians, exact low-degree quadrature numerically, ordered arbitrary-time products at multiple temperatures and the endpoint operator identities for m up to 16. The exact proof above is analytic; numerical tests are diagnostics. Standard ingredients: two-dimensional Pauli algebra and finite Fourier orthogonality; the construction and interpretation require literature comparison. Earlier ring hierarchy concerns fixed-strength nearest-neighbor qubit Hamiltonians, whereas the isospectral selector model does not. No claim is made to solve a listed Physics Commons landmark problem or to establish chaos. Attribution: Willy Nilsson directed research; ChatGPT performed derivation and implementation.
