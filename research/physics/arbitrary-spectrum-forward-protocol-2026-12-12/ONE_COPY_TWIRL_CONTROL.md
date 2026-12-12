# Constructive one-copy boundary discrimination by quantitative local twirling

Research directed by Willy Nilsson; written derivation and independent numerical checks by ChatGPT, 12 December 2026.

This improves the previous general Lie-basis synthesis upper bound in QUTRIT_CONSTRUCTIVE_UPPER.md. It uses only one retained private ancilla qubit, actual boundary operations, and positive free evolution under the unknown fixed unit-strength qutrit Hamiltonian. No global routing, reset, new system preparation, inverse unknown oracle, or access to the other sites is granted. The theorem is still far from the singly exponential physical lower bound.

## Result

Let H_0,H_theta be the explicit fixed-unit-strength qutrit pair, theta=pi/3, with L>=1 qutrits, physical Hilbert dimension D=2*3^L, and M=2^L. For any target error 0<eta<1/2, a finite common forward-only sequence with one pure private ancilla qubit distinguishes the models with error at most eta, regardless of either initial system density matrix. It can be explicitly computed from the two known candidate descriptions.

The number of boundary interactions is bounded by exp(O(L 2^L + log(1/eta))) and the total unknown free evolution time is bounded by

    exp(O(L 6^L + 3^L log(1/eta))).

The big-O bounds follow from the explicit constants below. This is a doubly exponential upper in L at fixed eta, substantially smaller than the former exp(O(L 3^(7L))) construction. It does not match the physical Omega(3^L) one-ancilla lower bound at infinite temperature. The result is a constructive existence and finite-search theorem, not a practical synthesis or an efficient classical computation claim.

## 1. A direct quantitative system twirl from the local Hamiltonian

Use normalized Hilbert-Schmidt norm ||X||_2=(Tr X^dagger X / D)^(1/2) for system matrices, and ordinary operator norm for bounded multipliers. Put B=L+2, so ||H_a||_op<=B for either model. Let P_X,P_Y,P_Z be the three physical boundary Pauli matrices. For any complex system matrix X, let

    d=max(||[H_a,X]||_2, max_P ||[P,X]||_2).

Let E_j be normalized partial trace over the first j physical sites, lifted back by identity on those sites (site one here is the boundary qubit). These are contractions and orthogonal projections in normalized Hilbert-Schmidt norm. Define e_j=||X-E_j X||_2. The boundary Pauli average gives E_1 X=(X+sum_P P X P)/4, hence e_1<=d.

For j=1,...,L, write E_j X=I_prefix tensor Y on the remaining qutrit tail. Then
||[H_a,E_j X]||_2<=d+2B e_j
by the trace-norm-free elementary multiplier inequalities in normalized HS. Because the Hamiltonian is strictly nearest-neighbor, its terms split into those on the prefix, the identity-on-prefix tail Hamiltonian, and exactly one crossing coupling. The prefix commutes with E_j X. The crossing coupling, up to minus sign and the first boundary phase, has form T tensor S + T^dagger tensor S^dagger, where T is the prefix embedding of F^dagger or |0><2|, and S=|1><0|+|2><1| on the next qutrit. The three prefix matrices I,T,T^dagger are orthogonal in normalized HS: T is traceless and square zero, and its squared normalized HS norm is 1/2 or 1/3. Phases do not change this. Expanding the squared HS norm of the commutator and keeping either crossing coefficient therefore gives
||[S,Y]||_2, ||[S^dagger,Y]||_2 <= sqrt(3)(d+2B e_j),
where the norm on the tail is normalized by its own dimension.

All nine next-site matrix units can be written as E_pq=S^p (S^dagger)^2 S^2 (S^dagger)^q, p,q in {0,1,2}. Each is a product of at most eight factors of norm one, so the Leibniz rule gives commutator norm at most eight times the larger of the preceding two bounds. The single-qutrit normalized partial trace E has
E(Y)=(1/3)sum_pq E_pq Y E_qp,
Y-E(Y)=(1/3)sum_pq [Y,E_pq] E_qp.
Triangle inequality bounds its normalized HS difference by 24 sqrt(3)(d+2B e_j). Use sqrt(3)<=2 and the previous-prefix error to conclude
e_(j+1) <= (1+96B)e_j+48d.
Induction yields e_(L+1)<=K d with K=(49+96B)^L. Since E_(L+1) X=tau(X)I, we have the quantitative rigidity inequality

    ||X-tau(X)I||_2 <= K max(||[H_a,X]||_2,max_P ||[P,X]||_2).       (3)

No assumption about simple many-body spectra or Lie-basis conditioning occurs.

Choose a fixed forward wait tau_0=1/B and the five unitaries I,P_X,P_Y,P_Z,U_a=exp(-i H_a tau_0). The common control recipe for the last unitary is just free forward evolution. Let E_a be their equal-weight conjugation average. For every system matrix X, the energy eigenbasis gives
||[U_a,X]||_2^2 = (1/D)sum_rs |exp(-i tau_0 E_r)-exp(-i tau_0 E_s)|^2 |X_rs|^2.
Since |tau_0(E_r-E_s)|<=2, the elementary sine lower bound gives |exp(-ix)-1|>=2|x|/pi on this interval. In particular ||[U_a,X]||_2>=||[H_a,X]||_2/(2B). Each Pauli displacement ||P X P-X||_2 equals its commutator norm. From (3), for traceless X at least one of the four nonidentity primitive conjugations differs from X in norm by at least ||X||_2/(2BK).

The Hilbert-space variance identity for five equally weighted vectors v_i of equal norm r is
||(1/5)sum_i v_i||^2 = r^2-(1/25)sum_(i<j)||v_i-v_j||^2.
This follows by expanding the two squares, also for complex HS. Apply to the five conjugates, retaining the separated pair involving identity. With gamma=1/(100 B^2 K^2), we get

    ||E_a(X)||_2^2 <= (1-gamma)||X||_2^2       if tau(X)=0.

This is a contraction in norm even though the five-point average need not be self-adjoint. Repeating q times gives
||E_a^q(X)-tau(X)I||_2 <= exp(-gamma q/2)||X-tau(X)I||_2.

On a joint ancilla-system matrix use the channel on system only, and the normalized joint HS norm. The same bound on the orthogonal complement of Pi(X)=(id_ancilla tensor tau)(X) tensor I follows by applying the estimate to each ancilla block and summing their squared normalized norms. For a joint matrix with operator norm at most one, the original HS residual is at most one. Converting the final normalized HS norm to operator norm gives an averaging bias bounded by sqrt(2D) exp(-gamma q/2).

## 2. Convert a weak chronological signal into an ancilla generator

From CHRONOLOGICAL_QUTRIT_SIGNAL.md, compute an increasing-time forward controlled-boundary-X word of M gates whose normalized trace contrast at infinite temperature has modulus at least
c=1/(4 D s! Omega^s 12^N), with s=2M, Omega=2B M^2(s+1), N=256s.
All its waits are at most one. The exact finite directional-derivative and interpolation argument guarantees such a choice; log(1/c)=O(L 2^L).

Let V_a denote the entire actual joint unitary of that experiment, without measuring the ancilla. It is block diagonal in the ancilla basis, with branch unitaries U_(0,a), U_(1,a) and W_a=U_(0,a)^dagger U_(1,a) the chronological interaction-picture word. Define the Hermitian involution
K_a=V_a^dagger (X_anc tensor I) V_a
with off-diagonal ancilla blocks W_a,W_a^dagger. Its exponential at any signed simulation angle h is implemented by V_a, the instantaneous ancilla-only exp(-ih X_anc), and V_a^dagger, in that chronological order. Signed waits here are only an intermediate construction; section 4 replaces all inverses by actual forward waits.

Pi(K_a) has off-diagonal entries z_a=tau(W_a), conjugate z_a. Choose one common ancilla phase (or one of two equatorial quadratures) so that real parts mu_a of the new entries have |mu_1-mu_0|>=c/sqrt(2). This is computable from the known candidates and can be chosen with finite precision using the strict slack in the existence estimate. For simplicity use the certified choice and, if necessary, a fixed-factor reduction of c. Conjugate K_a by this phase throughout. Average K_a and its ancilla-X conjugate to remove the imaginary part. After exact system twirling, the resulting generator is simply mu_a X_anc tensor I.

Choose simulated rotation angle t=pi/(2 |mu_1-mu_0|). Acting on ancilla |0>, the two ideal rotations exp(-it mu_a X_anc) give orthogonal states, independently of the system input. Thus it suffices to approximate those two joint unitaries to operator-norm error at most eta.

## 3. Finite shared twirl and Trotter implementation

Set delta=eta/(8(t+1)),
q=ceil((2/gamma) log(4 sqrt(2D)/delta)),
S=ceil(64D/delta^2),
N_T=ceil(8t^2/eta)+1.
A random length-q sequence of the five primitive unitaries (applied with the corresponding model's free evolution) has average conjugation equal to E_a^q. Choose S independent such sequences, with the same sequence labels for the two hypotheses. The squared normalized HS error of the empirical average of R K_a R^dagger about its expectation has mean at most 1/S: subtract the expectation, expand the squared norm and use independence to cancel cross terms. Summing the two model errors gives mean at most 2/S. Therefore some common sample set has sum of squared HS errors at most 2/S. For each model its operator-norm empirical error is at most 2 sqrt(D/S)<=delta/4. The contraction bias is at most delta/4 by q. Thus a common finite list of sequences exists with error at most delta/2 to the exact system projection for both models. It can be found by finite exhaustive enumeration and certified numerical estimates until error <=delta is certified, using the strict slack. No uncontrolled randomness or model-dependent adaptation is necessary.

For each model let bar K_a be the average of these S conjugates and their ancilla-X conjugates (2S terms of operator norm one). The common phase choice is already incorporated. Then ||bar K_a-mu_a X_anc tensor I||<=delta. The unitary Duhamel estimate gives error at most t delta<=eta/8 when exponentiating for angle t. Use N_T first-order Lie-Trotter slices of the 2S signed exponentials, each with angle t/(2S N_T). The unitary splitting estimate follows by differentiation and a commutator integral; since the sum of the weighted generator norms is <=1, the total error is at most t^2/N_T<=eta/8. Each term is implementable with the sampled system word and its inverse, the controlled experiment V_a and its inverse, and instantaneous ancilla gates. This is a deterministic common signed pulse sequence.

The number of primitive drift waits, and separately the number of boundary operations, is bounded by

    P = 4 N_T S (q+M+1).

Every signed drift duration has magnitude <=1 (the long simulated angle is an instantaneous ancilla rotation divided into slices, not a long unknown wait).

## 4. Actual forward-only implementation

Both physical candidate Hamiltonians are isospectral on dimension D. For any integer Q>=2, the Q^D+1 integer-time spectral phase vectors of the common eigenvalue list modulo 2pi lie in Q^D boxes of side 2pi/Q. Two share a box, so their positive difference j satisfies 1<=j<=Q^D and ||exp(-ij H_a)-I||<=2pi/Q for both models. This is elementary finite Dirichlet simultaneous approximation. A suitable j can be found by enumerating the finite integer range with certified matrix exponential or eigenvalue approximations; allow a factor-two tolerance slack.

Take Q=ceil(32 pi P/eta). Replace each signed inverse exp(+is H_a), 0<=s<=1, by the actual forward exp(-i(j-s)H_a), with j-s>=0. The additional operator-norm error is <=2pi/Q per wait (or <=4pi/Q with the certified search slack). Telescoping products of unitaries bounds all replacement error by <=eta/8. All signed local gates and ancilla gates already have exact model-independent inverses available. The final unitary error sums to less than eta, indeed at most 3eta/8 with the displayed conservative estimates.

Thus one common actual forward-only boundary sequence approximates the two desired ancilla-only rotations. For any initial system states, model-dependent or not, operator-norm error bounds half trace distance of the output density by the same error via the two-term unitary product inequality. Read out the ancilla in the known orthogonal target basis. The probability of error is <=eta for each hypothesis. This is a one-copy theorem without an assumed pure system state.

The number of primitive waits and boundary gates is <=P, and total elapsed physical free evolution time is <= P(Q^D+1). From the explicit constants,
log K=O(L log(L+2)), log(1/c)=O(L 2^L),
log P=O(L 2^L+log(1/eta)),
log [P(Q^D+1)]=O(3^L (L2^L+log(1/eta))).
These are the announced bounds. In particular the simultaneous Lie-algebra basis with enormous coefficient bounds is no longer needed for this quantitative upper. Recurrence replacement is still a major cost. No tighter asymptotic upper, efficient classical search, or pulse-noise guarantee is asserted.

## 5. Checks and status

Independent actual physical matrices for L=1 and 2 verified the five-unitary channel's second singular values 0.9928601747 and 0.9991526996 respectively (the analytical lower gap is very conservative); iterated the actual system conjugation channel on the chronological word; verified the averaged model-dependent ancilla generators, orthogonal target readout from a random pure system input, and finite signed-product Trotter error. At 10,000 channel steps the larger residual word operator error was approximately 6.1e-12; the reduced ancilla distances in those averaged-Hamiltonian checks were one to floating-point precision. These are diagnostics of the mixing and rotation mechanisms, not execution of the enormous full deterministic sample list or forward recurrence schedule.

TwirlBudget.lean targets the finite rigidity recurrence, actual noncommutative commutator-word estimate, pair variance identity and scalar contraction consequence. The full physical matrix rigidity, random sample existence and synthesis proof are written. Established tools include Pauli/conditional expectation twirling, HS variance, Lie-Trotter splitting, and Dirichlet approximation; the quantitative chain-specific rigidity and their combination with the explicit trace signal warrant independent review. No external acceptance, discovery priority, or named Physics Commons problem resolution is claimed.
