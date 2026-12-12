# A constructive forward-only quantitative upper bound for qutrit discrimination

Research directed by Willy Nilsson; written derivation by ChatGPT, 12 December 2026.

This supplies an explicit but extremely conservative finite synthesis upper bound, strengthening the earlier qualitative simultaneous-controllability theorem in CONTROL.md of the public explicit-qutrit package. It does not close the gap to the new 3^L coherent-memory lower bound. No numerical pulse synthesis of the resulting enormous schedule is claimed.

## 1. Statement

Use the fixed unit-strength family H_0,H_theta of EXPLICIT_QUTRIT_HIERARCHY.md, theta=pi/3, and one private ancilla qubit. Let n=4*3^L be the joint Hilbert dimension per hypothesis. For any target error 0<eta<1/2, a finite common forward-only sequence of free waits and instantaneous ancilla/boundary gates distinguishes the two models with error at most eta, for any initial system states. The proof gives an explicit upper bound on the number of pulses and total free evolution. The constants below are deliberately crude.

Define
m=2(n^2−1), B=3(L+2)+1, W=(2B)^m,
U=m! W^m, C=U^4, S=m C W, t0=pi/2,
N=ceil(8 t0^2 S^2/eta)+1,
R=1/(2B*4^m),
s0=min(R/2, eta R^(m+1)/(32 e m (t0 C+1))),
P=ceil(4^m m (t0 C s0^(−m)+N)),
Q=ceil(16 pi P/eta).

Then at most P primitive pulses (including free evolution pulses) and total physical free-evolution time
**T ≤ 3 P (Q^(2n)+1)**
suffice. In particular for fixed eta this is at most exp(O(n^7 log(Bn))), a double-exponential-in-L upper bound. This is a quantitative existence/synthesis algorithm, not a practical protocol or a tight scaling result. Computational work required to find the Lie basis and search the recurrence is not included in evolution time.

## 2. A finite Lie basis with bounded real coefficients

Work on the paired group SU(n)×SU(n) with norm the maximum of the two matrix operator norms. Use the paired drift generator G_0=(-i(3H_0−I),-i(3H_theta−I)), each tensored with the private ancilla identity. Centering is exact because normalized trace H_a=1/3. Its positive simulated time s is physically a forward wait 3s, up to common scalar phase. Take as common local generators the standard skew-Hermitian traceless 4-by-4 matrix-unit basis on ancilla and boundary (E_ij−E_ji, i(E_ij+E_ji), and i(E_ii−E_44)), tensored with identity on the qutrits in both coordinates. They are realizable with instantaneous control for signed times.

The earlier explicit chain-control proof establishes the joint Lie algebra su(n)⊕su(n) of real dimension m. We use that written theorem as a premise here, not as a Lean-verified claim. Every Lie word can be spanned by nested words built by repeatedly taking a bracket with a primitive generator. Indeed the span of all such words contains the generators and is stable under their adjoints; Jacobi and induction give invariance under brackets with any iterated word, hence it is the generated Lie algebra. The span of words of length at most l cannot plateau before it is the whole algebra (the next span adds precisely the brackets with generators). Its dimension increases by at least one per strict step, starting with positive dimension at l=1. Thus select a real basis X_1,...,X_m among nested words of length ≤m by exact linear algebra over algebraic numbers.

All primitive generator entries are algebraic integers in K=Q(i,sqrt(3)): the phase exp(i pi/3) is a sixth root of unity and the factor three clears the drift's centering. Each of the four embeddings of K into C maps the primitive matrices to matrices of operator norm at most B (it only changes conjugate phases and signs of i). The triangle inequality and submultiplicativity give the bound W on each X_j in every embedding, since a bracket has norm at most twice the product of the two operand norms.

The m real independent skew-Hermitian paired matrices are also complex linearly independent: a complex dependence splits into a skew-Hermitian real linear combination and a Hermitian imaginary linear combination, each zero. Flatten both matrices and select a nonsingular m-by-m minor of the resulting column matrix. Its determinant Delta is a nonzero algebraic integer. Every embedding has determinant magnitude at most U by the permutation expansion. The product over the four embeddings is a nonzero rational integer (field norm), so |Delta|≥U^(−3). The desired generator Y=(0,i Z_ancilla tensor I_system) has entry magnitudes ≤1 and belongs to the real Lie algebra. Solve Y=sum_j c_j X_j using that minor. The coefficients are real by uniqueness in the real basis. Cramer's rule bounds each numerator by U, so |c_j|≤C. All basis selection and coefficient recovery can be performed exactly over K. In particular sum_j ||c_j X_j||≤S.

The target exp(t0 Y) is (I, i Z_ancilla tensor I_system). Starting the private ancilla in |+>, the targets give |+> and i|−>, regardless of system input.

## 3. Constructive approximation of exponentials of nested words

For a primitive generator G use P_G(s)=exp(sG). If X=[G,X'] is a nested word of length l≥2, define
P_X(s)=exp(sG) P_X'(s) exp(−sG) P_X'(s)^(−1).
It uses at most 4^l signed primitive exponentials. Its analytic expansion begins
P_X(s)=I+s^l X+O(s^(l+1)).
Induction proves this: if P_X'=I+s^(l−1)X'+O(s^l), conjugation by exp(sG) changes P_X' by s^l[G,X']+O(s^(l+1)), then multiplication by its inverse preserves this leading term. All factors, including inverses, are entire products of exponentials in the complex variable s.

On |s|=R, the operator norm of the pulse product is at most exp(B*4^m R)≤e. Also ||exp(s^l X)||≤exp(R^l(2B)^l)≤e. The difference has zero Taylor coefficients through degree l. Cauchy's coefficient bound in finite matrices (integrate in operator norm) gives for real 0≤s≤R/2
||P_X(s)−exp(s^l X)|| ≤ 4e (s/R)^(l+1).
The same estimate holds for inverses at real s because all factors are unitary.

To simulate exp(t X) for real t not zero, let K=ceil(|t|/s0^l) and s=(|t|/K)^(1/l)≤s0. Repeat P_X(s) or its inverse K times according to the sign of t. Unitariy telescoping bounds the error by
4e K (s/R)^(l+1) =4e |t| s R^(−l−1)≤4e |t| s0 R^(−m−1).
This uses at most 4^m (|t| s0^(−m)+1) primitive factors. For t=0 omit the word.

## 4. Assemble the target

Approximate exp(t0 sum_j c_j X_j) by N Lie-Trotter slices of the ordered product prod_j exp((t0/N)c_j X_j). For bounded skew-Hermitian A,B, the one-step first-order splitting error is at most (h^2/2)||[A,B]||. It follows by differentiating exp((h−s)(A+B)) exp(sA) exp(sB), expressing the conjugation difference of B as an integral of its commutator with A, and integrating the norm over s from zero to h. Induct over the factors and telescope the N unitary slices. With h=t0/N and sum_j||c_j X_j||≤S, the total error is at most t0^2 S^2/(2N)≤eta/16.

Replace each nested-word exponential by the construction of section 3. The sum of |t| over all slices and words is t0 sum_j|c_j|≤t0 m C, so their accumulated error is ≤4e t0 m C s0 R^(−m−1)≤eta/8. The total signed primitive count is at most 4^m m (t0 C s0^(−m)+N)≤P. Every primitive duration in the commutator products has magnitude ≤s0<1.

## 5. Replace all inverse drift waits by actual forward waits

The joint drift generator has at most 2n real angular frequencies omega_j (eigenvalues i omega_j). For any integer Q≥1, partition the 2n-dimensional unit cube into Q^(2n) equal boxes. The Q^(2n)+1 points (r omega_j/(2pi) mod 1)_j with integer r=0,...,Q^(2n) contain two in the same box. Their positive integer difference q satisfies 1≤q≤Q^(2n) and ||exp(q G_0)−I||≤2pi/Q by the spectral theorem and |e^(ix)−1|≤|x|. This is Dirichlet simultaneous approximation in a directly finite form.

For every negative drift pulse exp(−s G_0) with 0<s≤s0<1, implement the forward wait exp((q−s)G_0) instead. The extra operator error is ≤2pi/Q. One can find a suitable recurrence by enumerating the finite integer range with certified eigenvalue/exponential approximations: the exact pigeonhole estimate has a factor-two slack relative to the required tolerance eta/(4P). Signed local gates need no replacement. The total extra error is ≤2pi P/Q≤eta/8. All implemented drift waits have physical duration at most 3(Q^(2n)+1), because G_0 is the tripled centered drift. Hence total free evolution satisfies the stated bound.

The resulting actual pair of unitaries is within eta of the target in operator norm (in fact the displayed errors sum to less than eta). A unitary norm error eta bounds the induced half trace distance on any common input by eta via the elementary two-term decomposition. The ancilla X readout therefore has error at most eta for either hypothesis, even if the system inputs differ. This is a genuine constructive upper bound without assuming inverse or controlled access to the unknown Hamiltonian; only common instantaneous boundary/ancilla gates and actual forward drift waits are used.

## 6. Size estimate and remaining gap

log U=O(m^2 log(Bm)); log C and log N are O(m^2 log(Bm)+log(1/eta)); log(1/s0) is O(m^2 log(Bm)+log(1/eta)); log P is O(m^3 log(Bm)+m log(1/eta)); finally log T is O(n m^3 log(Bm)+n m log(1/eta))=O(n^7 log(Bn)+n^3 log(1/eta)). These estimates follow by the displayed explicit choices, not a claim of optimality.

At infinite temperature the memory-sensitive lower bound of QUTRIT_MEMORY_TIME.md implies T≥(1−2eta)3^L/(2 sqrt(3)) for one pure ancilla qubit. The upper bound here is enormously larger. Reducing the control cost to singly exponential (or establishing a matching 3^L scale) remains open in this investigation. This proof assumes the prior complete written simultaneous-control theorem, and uses standard Cauchy estimates, Lie-Trotter, field norms and compact recurrence; no priority is claimed for those tools. The physical synthesis theorem is not fully Lean formalized.
