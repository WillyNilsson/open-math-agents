# Direct boundary synthesis by terminal refocusing and inverse correction

Research directed by Willy Nilsson; written derivation, implementation and independent checks by ChatGPT, 12 December 2026.

This report studies the same explicit unit-strength qutrit chain as EXPLICIT_QUTRIT_HIERARCHY.md. It improves the previous one-copy upper bound and avoids the exponentially weak trace-signal mechanism. It does not claim matching singly exponential forward-only time.

## 1. Main results and access assumptions

One boundary qubit, L genuine qutrits, physical Hilbert dimension D=2*3^L, and one private ancilla qubit. The Hamiltonians H_0,H_theta are those of the explicit chain, theta=pi/3. Only common instantaneous arbitrary gates on boundary and private ancilla, and free unknown evolution, are allowed. No other physical controls, additional private ancillas, fresh preparations, or resets.

For any error 0<eta<1/2, a common constructive forward-only protocol exists, independent of either initial system state, with total unknown evolution time and number of primitive pulses bounded by

    exp(O((L+1)^2 3^L + log(1/eta))).

The implied constants are independent of L and eta. The classical search cost for known candidate descriptions is excluded, as in previous notes. This improves the earlier exp(O(L 6^L+3^L log(1/eta))) forward upper bound. An intermediate protocol with signed drift access has gate and absolute wait budget exp(O((L+1)^2+log(1/eta))). Signed drift is used only in the intermediate synthesis and is replaced by actual positive waits below. The full constructive bound is written mathematics; the finite Lean targets and numerical diagnostics are separate.

The new upper bound is still doubly exponential in L at fixed eta. The actual physical fixed-error lower bound at infinite temperature is singly exponential. Neither a tight physical upper bound nor independent scientific novelty/acceptance is claimed.

## 2. A terminal-only defect in a common coordinate system

Write F=|1><0| on the boundary, S_i=|1><0|+|2><1| on qutrit i, T_i=(S_i^dagger)^2=|0><2|, and P_i=|2><2|. The unit-strength Hamiltonian is H_0=P_L-B-B^dagger, B=F^dagger S_1+sum T_i S_(i+1)+T_L. The model H_theta is its conjugate by exp(i theta n_boundary).

Use the environment-only unitary G_theta=product_i exp(i 2^(i-1) theta N_i), N_i=diag(0,1,2). On conjugating H_theta by G_theta, the phase on F^dagger S_1 cancels, every bulk term stays unchanged, and the top discharge T_L acquires phase z=exp(-i 2^L theta). All boundary/ancilla controls and readout commute with this change of coordinates, and arbitrary input states are simply mapped to other arbitrary input states. Thus the two gauge-coordinate models have identical crossing terms C_j, j=0,...,L-1, and differ only in h_a=P_L-(z_a T_L+conj(z_a)T_L^dagger), z_0=1,z_1=z. Since 2^L mod 6 is 2 or 4, |z-1|=sqrt(3); the terminal difference on the last qutrit has spectrum ±sqrt(3),0.

Group private ancilla and boundary qubit into the initially controlled cell of dimension 4; the other L cells have dimension 3. Let H denote either gauge-coordinate drift and H_c=H-I/3 its centered version (tensored with ancilla identity). The trace is the same in both hypotheses. Physical free waits realize exp(-it H_c) up to a common scalar phase. Treat all mathematical gate representatives as special unitaries; scalar phases of physical gates are irrelevant for the experiment.

For every qutrit define U_i=diag(1,i,-1), so U_i T_i U_i^dagger=-T_i. On the boundary take U_0=Z_boundary, tensored with ancilla identity. For j=0, C_0=(H_c-Ad_(U_0) H_c)/2. For j>=1,

    C_j=(I-Ad_(U_j))(I+Ad_(U_(j-1))) H_c /4.

The preceding average kills the edge to the left of site j, since its factor on j-1 changes sign. It fixes the desired edge because that edge does not touch j-1. The subsequent difference kills all terms not touching j and doubles the desired edge; there is no onsite term at j because j<L. The local conjugations commute. This is an exact signed linear combination of at most four conjugated full drifts, with sum of absolute weights at most one. Every U required lies on a site already controlled when extending the prefix.

There is also a particularly simple **positive refocusing** at the final stage. Let P be the product over all qutrits of diag(1,-1,1). It negates every S_i, fixes every T_i and P_i, and hence negates every crossing term while preserving h_a. Consequently (H+P H P^dagger)/2=h_a, and the analogous centered identity gives h_a-I/3. This final averaging uses only positive drift waits once P is synthesized. The scalar is common and immaterial.

## 3. Fixed-dimensional signed local control

We show that signed simulation of each isolated crossing, together with control of its left cell, gives any two-cell special unitary in bounded signed time and bounded number of local factors, with constants independent of chain length.

In the first pair the left dimension p=4, and in every subsequent pair p=3. In either case the crossing is, up to sign, T tensor S+T^dagger tensor S^dagger with independent traceless T,T^dagger. For p=4 the left factor is the boundary lowering tensored with ancilla identity; for p=3 it is |0><2|. Work in the complexified Lie algebra. The adjoint action of sl_p on itself is irreducible by simplicity, so Burnside's theorem permits arbitrary linear maps on the traceless prefix factors by linear combinations of repeated adjoint operations. Isolate X tensor S and X tensor S^dagger for every X in sl_p, by maps sending one of T,T^dagger to X and the other to zero. Since p>=3, for three distinct indices [E_ij tensor A,E_jk tensor B]=E_ik tensor AB. The ideal generated by E_ik under sl_p is all sl_p. Starting from I,S,S^dagger, this gives sl_p tensor every 3x3 matrix: (S^dagger)^2 S^2=E_00 and S^i E_00 (S^dagger)^j=E_ij. For X=diag(1,-1,0,...), [X tensor A,X tensor B]=X^2 tensor [A,B]. Subtract the known traceless left part to get (2/p) I tensor [A,B]. Matrix commutators span sl_3. Thus the complexification equals sl_(3p), and the real compact Lie algebra equals su(3p). The proof requires the initial private ancilla for p=4; we do not assume that the 2-by-3 crossing alone with su(2) control has full Lie rank (the diagnostic gives rank 21 rather than 35).

For completeness, uniform bounded signed local decomposition follows from this Lie calculation and compactness in *fixed* dimensions 9 and 12. The linear span of conjugates of the generators by finite signed words equals the full Lie algebra: it contains the generators, is invariant under their flows, and differentiation gives the adjoint brackets. Select a finite basis of such conjugates. Their ordered exponential product has surjective differential at zero, and hence contains an identity neighborhood by the inverse function theorem. Fixed conjugating words and their inverses are allowed at this signed intermediate stage. A smaller symmetric neighborhood generates the connected compact group; finitely many powers cover it by compactness, or divide a bounded-norm special-unitary logarithm into sufficiently many small increments. Therefore there exists a uniform constant C0 bounding the number and absolute durations of the factors, and all left-cell gates are chosen from the available local SU(p). This constant is computable in principle: choose rational/computable conjugating words until a full-rank derivative is certified by a nonzero minor; a derivative inverse bound and a uniform second-derivative bound give a certified local neighborhood. Then cover the fixed group by small increments. To find approximate decompositions one may search rational approximations to pulse parameters and local gates with the uniform bounds and certify the required accuracy, using strict slack. No efficient classical computation is asserted.

Inductively an arbitrary local gate on site j is a two-site target identity on site j-1 and the desired gate on j, synthesized using the preceding crossing. Thus the first two-site synthesis controls the first qutrit, and so on. It is not necessary to control the rest of the prefix simultaneously in this recursion.

## 4. High-order splitting and quantitative signed local synthesis

We record the precision dependence, since a first-order product formula at each recursive level could make the signed cost unnecessarily large. Put B0=L+3, an upper bound on ||H_c||. Each isolated crossing is a sum of at most four signed conjugates of H_c with absolute coefficient sum <=1.

Use the symmetric second-order splitting of a sum of bounded skew-Hermitian generators, followed by the standard Suzuki recursion: at order 2p concatenate two copies of the previous symmetric formula at scaled time s_p, one at 1-4s_p, and two at s_p, where s_p=(4-4^(1/(2p-1)))^(-1), p>=2. Symmetry and cancellation of the order-(2p-1) logarithm coefficient give order 2p. This is the established high-order Suzuki product formula, not a new identity; see Suzuki, Phys. Lett. A 146 (1990), 319-323, doi:10.1016/0375-9601(90)90962-N, and Berry et al., Commun. Math. Phys. 270 (2007), 359-371, arXiv:quant-ph/0508139. Each time coefficient has absolute value <=1; the count is O(5^p). For a direct norm estimate, on the complex time circle of radius R=(C B0 5^p)^(-1) both this product and the exact sum exponential have norm <=e, for a universal C. Their Taylor coefficients agree through order 2p. Cauchy's estimate gives remainder <=4e (|t|/R)^(2p+1) for |t|<=R/2. For a requested fixed bounded time t (|t|<=C0), repeat r slices, with r>=2|t|/R and r^(2p)>=4e(|t|/R)^(2p+1)/error. The count obeys

    log(count) <= C1(log(B0+1)+p+(x+log(B0+1))/(2p)+1)

at target error exp(-x), with x>=1. Choose p=ceil(sqrt(x+log(B0+1)+1)). Thus the log count is O(log(B0+1)+sqrt(x+1)). Every primitive signed H_c wait can be split into pieces of absolute duration <=1 with at most a fixed-factor overhead, since the total requested time of a single splitting factor is bounded by C0.

An isolated crossing simulation uses earlier local gates and their inverses in each conjugation. Use reverse signed sequences for those inverses. In a bounded-length local decomposition from section 3, allocate total error by unitary telescoping, so each requested earlier local gate needs precision exp(-x') with

    x' <= x+C2(log(B0+1)+sqrt(x+1)).

At every recursive level the log number of primitive factors (outside the earlier gate synthesis) is bounded by the same increment. Let y=sqrt(x+1+log^2(B0+1)). Increasing x by at most C3 y increases y by at most C3. Iterating over L levels and summing their log counts yields a uniform signed implementation cost

    F_L(x) <= exp(C4[(L+1)^2+(L+1)log(B0+1)+(L+1)sqrt(x+1)]).       (4)

This counts primitive waits and instantaneous boundary/ancilla gates; absolute signed time is at most that count. It applies to arbitrary local one-site and adjacent two-site target unitaries, represented in the common terminal gauge. It is an upper bound, not a claim that the resulting enormous recursion is practical. The same proof includes extra fixed polynomial factors in L and accuracy allocations across polynomially many target gates.

## 5. Direct terminal discriminator in the signed intermediate model

Given the ability to synthesize all adjacent gates by (4), simulate h_a with positive Trotter averaging of H and Ad_P H, using synthesized P gates. The model-independent inverse of the *known onsite* h_0 is an ordinary local gate, so alternate it with h_a to simulate the difference h_a-h_0. There are only bounded 3x3 matrices involved in this latter splitting. The ideal difference is zero or a qutrit Hermitian with eigenvalues ±lambda,0, lambda=sqrt(3).

To discriminate independent of the input density, use the three orthogonal two-state planes spanned by |j>_terminal tensor |0>, |j>_terminal tensor |1>, j=0,1,2. In each of three intervals activate two consecutive planes cyclically, using a common gate that maps their sigma_x eigenvectors to the positive and negative eigenspaces of the defect tensored with ancilla identity. The inactive plane fits in the zero eigenspace. Give each interval duration pi/(4 lambda); each plane is active twice, so it rotates through pi/2. The resulting ideal unitaries are I and -i I_terminal tensor X_ancilla (up to common scalar). Thus the observer initialized at ancilla |0> gets orthogonal flags regardless of the initial system state. Every needed joint gate on ancilla and terminal qutrit can be implemented by common qutrit swaps moving the terminal site to site 1, an arbitrary SU(12) target acting trivially on the boundary, and reverse swaps. These are all adjacent gates synthesized by (4); the private ancilla never leaves the controlled cell.

For a concrete quantitative error allocation, first-order Trotter with O(poly(B0,L)/eta) slices suffices for the bounded total terminal evolution and difference simulation; nesting a second first-order formula for h_a and allocating individual tolerance inverse polynomial in L,B0,eta still gives only polynomially many calls. Each local gate accuracy requirement has negative log O(log(L+2)+log(1/eta)). One can use the preceding high-order formula instead, but it is unnecessary here. Split signed waits to magnitude <=1. Equation (4) and product telescoping give a common signed primitive schedule of length P_sig with

    log P_sig = O((L+1)^2 + log(1/eta)).

Here the term (L+1)sqrt(log(1/eta)+log(L+2)+1) is absorbed using 2uv<=u^2+v^2. The signed schedule approximates the two ideal flag operations to, say, eta/4 in operator norm. This is already a much smaller synthesis than using the weak order-2^L correlation and twirling it. It is not a physically forward-only bound until the next section.

## 6. Coarse recurrence and an Eulerian inverse factory

We improve the precision dependence of the initial positive recurrence. The inverse correction is closely related to the generalized-Pauli self-correction in Bouland and Giurgica-Tiron, *Efficient Universal Quantum Compilation: An Inverse-free Solovay-Kitaev Algorithm*, arXiv:2112.02040, lemmas 4.2 and 4.3. We use a direct Eulerian word with an explicit polynomial-in-dimension remainder bound. The novelty of the general inverse-correction idea is not claimed.

Let n=2D=4*3^L. Let X,Z be the n-dimensional cyclic shift and clock, with phase factors chosen to lie in SU(n). Their projective classes generate Z_n x Z_n, and conjugation by its n^2 Weyl representatives averages every traceless matrix to zero: on the matrix-unit basis clock averaging kills off-diagonal entries and shift averaging makes the diagonal constant. Consider an Eulerian cycle of the directed Cayley graph of Z_n^2 with the two positive edges X,Z at every vertex. Such a cycle exists since the graph is strongly connected with equal indegree/outdegree; it can be found by the standard finite Euler trail construction. Rotate its labels so the last letter is Z. Repeat it n times. The word length is Nw=2n^3; its exact ideal product is identity, since one cycle gives a scalar special unitary, whose nth power is one.

Suppose A,B are SU(n) approximations to X,Z at error <=e0, and V_inv approximates V^dagger for some V in SU(n) at the same error. Substitute B'=B V_inv V for every Z letter and A for every X letter. The distance of B' from Z is <=2e0. If e0<=1/(4Nw), the two right-multiplicative principal logarithmic errors E_A,E_B have norms <=4e0 and trace zero: their eigenangles have absolute sum <2pi and the determinant is one. Factor the ideal word to the left, conjugating each error by its ideal suffix. For either letter type the suffixes cover all projective Weyl elements equally often, because each directed edge in the cycle occurs exactly once. Their conjugations therefore sum to zero. This is true separately for the two different logarithmic errors, even when they are unrelated. Expand the product of exponentials. With total norm b<=4Nw e0<=1, its constant and linear terms are I and zero; all remaining terms have norm <=exp(b)-1-b<=e*b^2/2<=32 Nw^2 e0^2. The last substituted letter ends in V. Removing that last V gives a positive word in A,B,V_inv,V, approximating V^dagger to error C_n e0^2 with C_n=32Nw^2. Its length is at most 3Nw in the four components. The same sequence works for a pair of models provided the component approximations satisfy the bounds in each model, with the same ideal X,Z targets. No exact inverse gate is needed in this correction step.

### Implementing the Weyl seed targets without nonlocal gates

The global clock Z factorizes into onsite diagonal gates in mixed radix (4,3,...,3). The global shift X can be obtained by a mixed-radix discrete Fourier transform Q, a product clock in the reversed digit convention, and Q^dagger. To see the circuit explicitly, use digits x_j, radix d_j, and D_j=prod_(i<j) d_i. The input integer is x=sum x_j D_j and the output integer in the reversed convention is y=sum y_j n/D_(j+1). The Fourier kernel exp(2pi i xy/n)/sqrt(n) factors into local Fourier gates and controlled diagonal phases. Process sites j in decreasing order, apply F_(d_j) to site j and then a phase exp(2pi i x_i D_i y_j/D_(j+1)) between each lower untouched digit i<j and the just transformed digit j. Terms with i>j are integer phases and equal one. This produces the exact Fourier kernel in that output convention, with O(L^2) two-site gates. All qutrits have equal dimension, so nonadjacent pairs can be made adjacent by qutrit swaps; if the first dimension-four cell is involved, bring the qutrit to site 1. Overhead O(L), no extra ancilla. Adjust each local gate by a scalar to special unitary and track the resulting global scalar of X,Z; any SU(n) lifts of their projective classes work in the Eulerian proof.

Thus both Weyl targets admit a common signed boundary synthesis at precision exp(-x), with log primitive count O((L+1)^2+(L+1)sqrt(x+1)), by (4) and division of the error among polynomially many adjacent targets.

### Bootstrap the inverse of each actual short drift wait

Write x_j=(3/2)^j x_0 and e_j=exp(-x_j), where x_0=C5(L+1)^2 for a sufficiently large universal constant. At level j maintain common forward sequences for the two Weyl targets at error <=e_j, and for the inverse of any centered drift wait V=exp(-is H_c), 0<=s<=1, at error <=e_j. Costs are uniform over s. The seed uses a single coarse simultaneous recurrence. The two centered drifts are isospectral on dimension D (the ancilla just duplicates the spectrum). Dirichlet's finite box argument gives an integer q, 1<=q<=Q^D, with ||exp(-iq H_c)-I||<=2pi/Q for both models. Approximate exp(+is H_c) by exp(-i(q-s)H_c), a genuine forward wait. Choose Q to make this replacement error at most e_0/(2P_0), where P_0 is the signed count for the two seed Weyl approximations at tolerance e_0/2. The recurrence and Weyl synthesis therefore cost at most exp(O(D(L+1)^2)), uniformly. A finite certified search of the recurrence can use a fixed factor of slack. The use of a coarse recurrence is essential: this proof does not eliminate all recurrence.

At level j, use the Eulerian inverse factory with the level-j Weyl gates and inverse approximation to V. It yields the improved inverse error <=C_n e_j^2. To synthesize Weyls for level j+1, compute the signed local synthesis at tolerance e_(j+1)/2 and replace each signed inverse by this improved forward word. Let P_j be its primitive count. By choosing C5 sufficiently large in x_0, the bound in (4), the polynomial extra Weyl compilation count, and log C_n=O(L+1) ensure, for every j>=0,

    P_j C_n <= (1/2) exp(x_j/2),
    C_n e_j^2 <= e_(j+1),
    e_j <= 1/(4 Nw).

Indeed log(P_j C_n)=O((L+1)^2+(L+1)sqrt(x_j+1)), whereas x_j/2 is eventually larger uniformly once x_0 is a sufficiently large multiple of (L+1)^2. Telescoping gives the required level-(j+1) Weyl error; the new inverse approximation is the inverse-factory word itself. This is an inductive forward-only construction; the high-precision signed synthesis is never executed using a new high-precision long recurrence.

If C_j^cost is a common upper bound on elapsed time and primitive count at level j, then C_(j+1)^cost <= O(Nw P_j)(C_j^cost+1). Hence reaching negative log error x (take the first x_j>=x) costs at most

    log C^cost <= O(D(L+1)^2 + (L+1)^2 log(2+x) + (L+1)sqrt(x+1)).

This follows from summing the log counts; the square roots of x_j form a geometric progression, and the number of levels is O(log(2+x)). When x<=x_0 use the seed directly.

Finally replace the negative primitive waits of the direct signed discriminator of section 5 at error <=eta/(4P_sig). Then x=O((L+1)^2+log(1/eta)). The log total forward time is at most log P_sig plus the preceding log inverse cost. The inequalities (L+1)sqrt(x+1)<=O((L+1)^2+x) and (L+1)^2 log(2+x)<=O((L+1)^2 log(L+2)+x) yield the stated exp(O((L+1)^2 3^L+log(1/eta))) upper bound. The final unitary error is less than eta, so for any system state the ancilla flag readout fails with probability at most eta by the elementary unitary trace-distance bound. All pulses are common and the only unknown evolution is forward. Signed waiting is entirely an intermediate calculation. Known gates on unobserved sites were not assumed to be available: their synthesis is precisely sections 3-4.

## 7. A limitation of naive boundary-only refocusing

For L>=1 the normalized partial trace over the controlled dimension-four cell maps H_c to a nonzero centered qutrit-tail operator. Every instantaneous unitary on the controlled cell preserves this partial trace, and so does every convex combination of such conjugated drifts. It follows that no first-order average of positive waits and *only instantaneous boundary/ancilla conjugations* can equal -H_c. The same argument excludes direct isolation of a crossing from a purely positive boundary average if the untouched tail term is nonzero. This is an obstruction to simple first-order echo, not a no-go theorem for arbitrary finite positive control sequences. Our method uses recursive local synthesis with an intermediate signed drift, then corrects inverses. Reducing the seed cost to singly exponential in L remains unresolved.

## 8. Verification and limits

The independent script check_routing.py checks actual physical terminal-gauge and crossing identities at L=1,...,4, the fixed local Lie ranks modulo 1009 (80/80 at p=3; 143/143 at p=4; 21 at p=2), second/fourth/sixth-order splitting on the actual isolated edge at L=1,2,3, mixed-radix Fourier and shift identities through dimension 108, Eulerian inverse-factory quadratically bounded errors at n=2,3,4,6,9,12, and the terminal flag discrimination by finite Trotter simulation. All diagnostics passed. They do not execute the full recursive boundary synthesis, seed recurrence or complete forward-only schedule, and no experimental feasibility, matching upper bound, or efficient classical compilation is asserted.

LocalRefocusing.lean targets actual finite local parity/phase identities, signed linear isolation and the invariant-average obstruction. InverseBootstrap.lean targets the noncommutative quadratic product bound and scalar recursion. GaugeSpeed.lean targets the independent distributed-phase bound in GAUGE_SPEED_LIMIT.md. The high-order product formula, physical tensor identities, Lie submersion and complete inverse-bootstrap synthesis are written arguments, not full Lean conclusions. Independent expert review and priority determination remain outstanding.
