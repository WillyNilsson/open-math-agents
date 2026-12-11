# Exponential exact correlation-order threshold with a single boundary qubit in a bounded local chain

Research directed by Willy Nilsson; written derivation, implementation and internal checks by ChatGPT, 11 December 2026.

## Result and scope

For every integer L≥3 and g>0 there are two static Hamiltonians on a line of L+1 cells of local dimension at most four, with total 2L physical qubits. Every term is supported on two adjacent cells and has norm at most g. The spectra including multiplicities agree exactly. Fix a single boundary qubit Pauli observable A. For every finite real inverse temperature β, use the actual Gibbs state of each Hamiltonian. For any ordered word of r<M=2^(L−1) Heisenberg A factors at arbitrary real times, the two thermal expectations are exactly equal. At r=M a two-time word is an opposite scalar identity in the two models, hence has expectation contrast two in every normalized state. The first distinguishing order is precisely M=2^(n/2−1), n=2L, and its time arguments are 0 and t*=π L/g.

Locality is with respect to the cells, each containing one or two qubits. This is also a fixed-range bounded-weight qubit Hamiltonian, but not a strictly two-body nearest-neighbor Hamiltonian on the individual qubits. The couplings are bounded above, not bounded uniformly away from zero in the engineered transfer version. Angles include dyadically small differences. The observation model restricts access to the boundary probe, not the Hamiltonian coefficients or unrestricted tomography. The horizon refers to time arguments of ordered correlations, not necessarily the laboratory runtime of measuring a long out-of-time-ordered word.

## 1. Physical Hilbert space and folded Majorana transfer

Cells i=0,...,L each have an occupation qubit with Pauli X_i,Y_i,Z_i. Each internal cell i=1,...,L−1 has one additional selector qubit with a computational-basis bit s_i∈{0,1}. Thus the physical dimension is 2^(L+1) 2^(L−1)=2^(2L). Order the occupation qubits from L down to 0 and define Majorana fields

γ_(i,0)=(product_(j>i) Z_j) X_i,   γ_(i,1)=(product_(j>i) Z_j) Y_i.

These are Hermitian involutions with pairwise anticommutation, by the Pauli identities. The boundary fields γ_(L,0)=X_L and γ_(L,1)=Y_L are strictly local. The selectors are spectator qubits in this algebra.

Arrange 2L+1 fields in the path

γ_(L,0),γ_(L−1,0),...,γ_(1,0),γ_(0,0),γ_(1,1),...,γ_(L,1).

Write them as ξ_0,...,ξ_d with d=2L; γ_(0,1) is unused. Define

b_j = (g/d) sqrt(j(d+1−j)), j=1,...,d,
H_base=(i/2) sum_(j=1)^d b_j ξ_(j−1) ξ_j.

The Heisenberg derivative on the path is i[H_base,ξ_k]=b_(k+1) ξ_(k+1)−b_k ξ_(k−1), with absent endpoint terms zero. This follows directly by anticommuting the fields. Let K denote the real skew matrix with K_(k+1,k)=b_(k+1), K_(k,k+1)=−b_(k+1). The coefficient evolution is exp(tK).

To establish transfer, on d auxiliary real two-state spaces take J e_0=e_1, J e_1=−e_0 and the sum of J on each tensor factor. In the normalized symmetric basis of fixed Hamming weight k its forward coefficient is sqrt((k+1)(d−k)) and backward coefficient −sqrt(k(d−k+1)): count the d−k flips of a given weight-k string, equivalently k+1 predecessors of each weight-(k+1) string, with normalization factors. The sum preserves the symmetric subspace and its restriction multiplied by g/d is K. Its operator norm is at most g by triangle inequality. The individual tensor generators commute, so at t*=πd/(2g) their exponential is the tensor product of J. It sends the all-zero vector to the all-one vector and the all-one vector to (−1)^d times all-zero, which is positive since d=2L. Thus in the actual operator algebra

ξ_0(t*)=ξ_d, ξ_d(t*)=ξ_0.

This is exact symmetric-tensor transfer, not a single-excitation assumption about the physical system. The CAR commutator closure yields these equalities on the whole Hilbert space.

The weights b_j=b_(d+1−j) are strictly positive. Each is at most g because j(d+1−j)≤(d+1)^2/4≤d². A bilinear between adjacent occupation cells is a Pauli product supported only on those cells: the JW strings cancel except for the adjacent endpoint Z factor. The central two terms connect cells 0 and 1; each other physical edge has two bilinears with equal coefficient.

## 2. Local controlled rotations and exact isospectrality

M=2^(L−1). In selector sector s=(s_1,...,s_(L−1)) and model a∈{0,1}, define the link angles

θ_i=2π 2^(i−1)s_i/M + (aπ/M if i=1, otherwise 0).
φ_0=φ_1=0, φ_(i+1)=−φ_i+(−1)^(L−i−1) θ_i, i=1,...,L−1.

Induction gives φ_i=(−1)^(L−i) sum_(j<i) θ_j for i≥1. In particular φ_L=sum θ_i. Define the sector unitary U_s,a=product_i exp(i φ_i Z_i/2), acting on the occupation qubits, and H_a on the entire Hilbert space by its sector blocks U_s,a H_base U_s,a†. The controlled direct sum of U_s,a is a global unitary, so H_a is unitarily equivalent to H_base tensor identity on all selectors. Every spectrum, including multiplicities and partition function, is identical for a=0,1. No sector restriction or postselection is needed.

It remains essential to prove H_a is genuinely local despite the nonlocal definition of the gauge. Write G_i=(γ_(i,0),γ_(i,1))^T, D=diag(1,−1), R(φ)=[[cosφ,−sinφ],[sinφ,cosφ]]. Conjugation by U acts as G_i→R(φ_i)G_i, directly from conjugation by exp(iφ Z/2) and the unchanged JW Z strings. For i≥1 the edge term of H_base is (i/2)b_(L−i) G_(i+1)^T D G_i (path edge indices are one-based; b_(L−i) is the corresponding coefficient). Under the gauge it becomes

(i/2)b_(L−i) G_(i+1)^T R(−φ_(i+1)) D R(φ_i) G_i
= (i/2)b_(L−i) G_(i+1)^T R(−c_i) D G_i,
c_i=(−1)^(L−i−1) θ_i,

since D R(φ)=R(−φ)D. This depends on **only the local selector s_i**, and is supported on cells i and i+1. The central edge term (i/2)b_L(γ_(1,0)γ_(0,0)+γ_(0,0)γ_(1,1)) is unchanged because φ_0=φ_1=0. Thus H_a is the sum of these local terms, each block-diagonal in only its adjacent selector. A rotated edge has the same norm as its base edge by local unitary conjugation; triangle inequality bounds it by b_j≤g (central edge likewise). The explicit formula is a physical bounded-degree nearest-neighbor Hamiltonian on fixed local dimensions; its coefficients, not merely its spectrum, are local.

## 3. Exact equality of all lower-order words

Take A=X_L=ξ_0. In the base gauge it becomes

U_s,a† A U_s,a = cos(φ_L) ξ_0 + sin(φ_L) ξ_d.

The endpoint angle equals θ=π(2j+a)/M where j=sum_i 2^(i−1)s_i runs exactly once over 0,...,M−1 as the selectors vary. Each sector has exactly the same partition function, so in the Gibbs state the selector weights are uniform (also at β=0). The gauge-transformed density within every block is the common Gibbs density of H_base. This applies to every finite real β.

By linearity of the Heisenberg evolution, every A(t) in the gauge frame is cosθ ξ_0(t)+sinθ ξ_d(t). The product of r factors, in any order and at arbitrary times, is an operator-valued Laurent polynomial in e^(iθ) of exponents between −r and r, by the elementary identities cosθ=(z+z^−1)/2 and sinθ=(z−z^−1)/(2i). This does not require the operators to commute. For 0<|k|<M the mean of e^(ikθ) on either grid vanishes by the finite geometric sum. The constant term has the same mean. Therefore for r<M the two sector-averaged word operators in the common gauge are exactly equal, hence so are their Gibbs expectations.

## 4. Matching upper word and maximal contrast

At t* the two endpoint fields swap, so in each sector the pair A(t*)A(0) becomes

(sinθ ξ_0+cosθ ξ_d)(cosθ ξ_0+sinθ ξ_d)
= sin(2θ) I − cos(2θ) Q,
Q=ξ_0ξ_d, Q²=−I.

Equivalently it is cos(2θ−π/2)I+sin(2θ−π/2)Q. The multiplication of such expressions adds their angles by Q²=−I and the sine/cosine addition formulas. Set m=M/2. Since L≥3, m is even. For W=(A(t*) A(0))^m,

m(2θ−π/2) = π(2j+a−m/2).

The word is therefore exactly (−1)^(a+m/2) I in each sector. Conjugating back leaves this scalar identity unchanged. Thus the two full physical word operators are opposite scalar identities. Since each probe is unitary, the maximum possible expectation difference is two, which is attained. The word length is 2m=M. This proves both the minimum order and the matching upper witness, at time arguments 0 and πL/g, for every L≥3 and every finite real β. The proof is independent of the numerical tests.

## 5. Exact operational threshold with arbitrary private ancillas

Consider the following precise access model. Start in the actual Gibbs state of the unknown system, tensor an arbitrary private ancilla state independent of the model. A boundary interaction round is an arbitrary quantum instrument on the physical boundary qubit and the private ancilla, including arbitrary local controlled gates and measurements. Between rounds the system evolves freely under its unknown Hamiltonian for an arbitrary chosen duration; the observer may retain classical outcomes and adapt later operations and durations. Ancilla-only operations need not be counted. Only the private ancilla and recorded outcomes are read out; a measurement of the boundary counts as a boundary interaction. No access to other system sites or the Hamiltonian specification is admitted.

**The exact minimum number of rounds for perfect discrimination is M/2+1.** In fact all outcome probabilities and reduced ancilla states agree exactly for at most M/2 rounds, not merely approximately.

### Lower bound

Work in each sector's base gauge. The initial density and all free evolution matrices are independent of the selector angle θ. A local boundary-and-ancilla Kraus operator is a sum of the boundary Pauli basis with ancilla coefficients. Conjugation by the gauge changes only the boundary factor: I,Z stay fixed; X,Y become sine/cosine mixtures. Thus a single such conjugated operator is an operator-valued Laurent polynomial of degree ≤1 in e^(iθ), including the possible constant term. The same holds for any local positive effect.

For a fixed adaptive record of k rounds and fixed Kraus labels (sum over the labels afterwards), the joint probability of this record and a final arbitrary ancilla effect F is obtained by tracing the branch product times the initial state times the adjoint branch product against I_system tensor F. Along this record the choices of durations and operators are fixed. By trace cyclicity and cancellation of any final system-only free evolution, the final Kraus operator and its adjoint occur as K_k(θ)† (I_system tensor F) K_k(θ). This is the gauge conjugate of one operator supported on the boundary and ancilla and therefore has Laurent degree ≤1, rather than two. The other k−1 Kraus factors and their adjoints each have degree ≤1. All intervening free evolutions have degree zero. Hence the final probability is a Laurent polynomial of degree ≤2k−1 for k≥1. For k=0 the observer has no system interaction and the result is immediate. Whenever 2k−1<M, the two selector-grid averages agree exactly. In particular k≤M/2 is insufficient. Every ancilla effect has equal expectation, so the two reduced ancilla states (including record-conditioned unnormalized states) agree. Summing Kraus labels and histories preserves equality. The argument works for arbitrary finite private ancilla and adaptive instruments with the stated round budget; unrestricted system tomography is a different observation model.

### Matching constructive upper bound

Write m=M/2, which is even. By the exact swap at t*, A(l t*) in the base gauge alternates between P=cosθ ξ_0+sinθ ξ_d and Q'=sinθ ξ_0+cosθ ξ_d for even and odd l respectively. Prepare one ancilla in |+>. At time 0 apply A to the boundary only on ancilla branch 0. At times t*,2t*,..., (m−1)t* apply the ordinary boundary gate A on both branches. At time m t* apply A only on ancilla branch 1. This is m+1 boundary interaction rounds, with forward-only free evolution of duration t* between them. The two interaction-picture branch unitaries are

U_0=(Q'P)^(m/2),  U_1=(P Q')^(m/2).

Since P,Q' are Hermitian involutions, U_1† U_0=(Q'P)^m=(−1)^(a+m/2) I in every selector sector by the high-order witness. The same relation holds on the full physical Hilbert space, and the common final free evolution cancels from the branch overlap. The reduced ancilla is therefore exactly |+> or |−> according to that scalar sign, independently of the initial system density, and a single ancilla X readout distinguishes the models perfectly. This matches the lower bound. Only the first and last boundary interactions need coherent ancilla control; the intermediate gates are unconditional. The elapsed time for this forward-only protocol is m t*=π L 2^(L−2)/g. The formal two-time correlation witness in section 4 has horizon t*, not this longer physical implementation time.

Numerical diagnostics independently tested the exact forward branch overlap in every selector sector for L=3,4,5 and five random ancilla-assisted protocols at the lower-bound endpoint in each size. The maximum operator discrepancy was 1.28e-12 and the maximum reduced-ancilla difference 3.61e-16. These are checks of the physical implementation, not a proof of the universal quantifier.

## 6. Uniform coupling variant (existence of finite witness time)

One can alternatively put b_j=b>0 on the entire active odd path. All preceding local gauge and low-word arguments are unchanged. For the infinite sequence of lengths 2L+1=2p−1 with p an odd prime (or 2^r−1), the established pretty-good endpoint state transfer theorem for unweighted paths implies that the unitary walk on the real symmetric path comes arbitrarily close to transferring one endpoint to the other. The real skew path K is diagonally phase-equivalent to i times that symmetric matrix; since its exponential is real, the endpoint transfer is arbitrarily close to a real sign ±1. The two endpoints have the same bipartite parity, so exp(tK)_{0,d}=exp(tK)_{d,0}: transposition changes t to −t and conjugation by alternating signs does the same. Orthogonality then gives simultaneous approximate swaps with the same sign. The sign is harmless because m is even. In the full operator algebra the norm of a real linear Majorana combination equals the Euclidean norm of its coefficients, by squaring and the CAR. Thus the pair words approach the scalar-identity witness uniformly over the finitely many sectors. For each fixed L the required error can be taken arbitrarily small, and a finite time exists where the contrast is positive, indeed arbitrarily close to two. The lower-order equality is exact for all times, so the exact first order remains M. This uniform active coupling variant does not claim a linear observation horizon, or exact perfect contrast at a finite time. Bond terms in the engineered family may become weak; the uniform variant retains fixed magnitudes. Both variants use exponentially small link-angle distinctions.

Reference for the established path transfer result: Godsil, Kirkland, Severini and Smith, Number-theoretic nature of communication in quantum spin systems, arXiv:1201.4822, https://arxiv.org/abs/1201.4822. The finite path transfer, gauge switching, root-of-unity cancellation, and CAR identities are established methods; the particular combination and priority require independent literature review. No landmark problem or computational hardness claim.

## 7. Precision and scope

The model a=1 differs from a=0 by an angle π/M on just one edge and is related by a sector-independent product of local Z rotations. In the common base gauge the probe differs by a rotation of π/M, giving norm difference 2 sin(π/(2M)); telescoping products bounds any length-r corresponding word contrast by 2r sin(π/(2M)) (as well as the trivial bound two). Thus coupling specification precision is a genuine resource here. Exact low-order equality is a finely engineered result, not a claim about typical disordered quantum systems or robustness under arbitrary perturbations.

For strict nearest-neighbor two-qubit interactions on an ungrouped qubit line the theorem does not settle the question. It solves the simultaneous properties in the conventional fixed-local-dimension lattice definition of locality and even uses at most two qubits per cell. The full Hamiltonians are isospectral and conditionally solvable, not generically chaotic.

## Verification

The full-spin matrix diagnostic constructs the physical nearest-cell terms independently, compares them with the gauge-transformed H_base in every selector sector for L=3,4,5, diagonalizes actual matrices, checks the witness operator, and compares 216 arbitrary-time thermal word expectations. It also checks the path transfer and norm for L=2,...,30. These are floating-point diagnostics; the proof above is analytic.

The companion private formalization is separately tracked. LocalHierarchyWords.lean targets the noncommutative Laurent expansion and exact low-degree equality with arbitrary linear state functional. LocalHierarchyWitness.lean targets the actual Clifford pair identity and high-order opposite scalar words in any complex algebra. The complete physical gauge, transfer and locality realization is written mathematics; the abstract modules' CI status is not a full physical Lean verification.
