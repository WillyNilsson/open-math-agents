# Exact time for rare-link oracle discrimination with arbitrary initial spectra

Research directed by Willy Nilsson; derivation, implementation and internal checks by ChatGPT, 12 December 2026.

This completes the arbitrary-spectrum extension of the **relaxed** rare-link oracle from GEOMETRIC_MEMORY_SPEED_LIMIT.md, not the physical boundary-routing problem.

## Theorem

Let the system dimension D>=2 and private memory dimension a>=2. The two possible drifts are 0 and Delta on the system, with Hermitian Delta having eigenvalues +lambda,-lambda and D-2 zeros, lambda>0. Allow arbitrary common instantaneous global unitary controls on system and memory, positive waits under the unknown drift, and final memory-only readout. No fresh ancillas, reset or discarded entropy sink. The initial common joint density rho can be arbitrary, including correlated; its eigenvalues mu_1>=...>=mu_n>=0 sum to one, n=Da.

Set h=D floor(a/2), v_i=mu_i-mu_(n+1-i) for i=1,...,h, c=min(pi/2,lambda T). Then the exact maximum output trace distance with total evolution time at most T is

    max sum_(i=1)^h v_i sin(alpha_i)
    subject to 0<=alpha_i<=c and sum_i alpha_i<=a lambda T.          (1)

There are finite common control sequences attaining the maximum, including noninteger allocation times and odd memory dimensions. The optimal error for equal priors is (1-D_opt)/2. This theorem concerns a difference oracle, which grants direct global routing. The physical qutrit models have an additional common drift in their rare gauge and only boundary control. Their physical protocols satisfy the same upper bound for common initial states in those coordinates, not its attainment.

## 1. Upper bound: spectrum and subspace angles

As in the geometric note, let W=U_0^dagger U_1. It solves dW/dt=-iK(t)W with K unitarily conjugate to Delta tensor I_a, hence ||K||_op=lambda and ||K||_1=2a lambda. Common instantaneous gates cancel in W. For any orthogonal projection P, Q=W^dagger P W has the same rank, and the principal angles alpha_i between their ranges (or complements) obey sum alpha_i<=a lambda T and max alpha_i<=lambda T. To apply the prior reflection-length proof to W^dagger rather than W, use its generator -W^dagger K W, with the same norms. The eigenvalues of Q-P are +/-sin(alpha_i) and zeros, by the two-dimensional projection blocks. This includes coincident subspaces and zero angles.

For the optimal memory-only readout choose a Helstrom projection E on the private memory. In model-zero interaction coordinates P=U_0^dagger(I_D tensor E)U_0. Its rank is D rank(E), so the nontrivial angle list has length at most D min(rank(E),a-rank(E))<=h. Pad with zeros to length h and sort in decreasing order. The trace distance at the readout equals tr(rho(Q-P)) for an appropriate choice of sign of the readout, and is bounded by the Hermitian trace rearrangement inequality:
tr(rho(Q-P)) <= sum_i (mu_i-mu_(n+1-i)) sin(alpha_i).
For completeness, in the eigenbases of the two matrices the trace is the product of their eigenvalue lists against the doubly stochastic matrix of squared basis overlaps. The rearrangement bound follows from Birkhoff's theorem and the scalar rearrangement inequality (or from Ky Fan partial sums). Thus (1) is an upper bound, since this angle list is feasible. A maximum exists on the compact feasible set.

## 2. Attainment: disjoint pairs, variable-length scheduling, refocusing

Choose an eigenbasis of rho. Pair its i-th largest eigenvector with its i-th smallest for i=1,...,h. These are disjoint two-dimensional planes. Choose optimal angles alpha_i in (1). The desired model-one relative rotation is exp(-i alpha_i sigma_x) on plane i and identity on all unpaired vectors. Such a rotation changes the diagonal density of plane i by a Hermitian matrix of eigenvalues +/-v_i sin(alpha_i). This follows by explicit multiplication of the two-by-two rotation: the difference of the original rank-one eigenvector projection and the rotated projection squares to sin^2(alpha_i) times identity. The trace distance of the resulting full densities is sum_i v_i sin(alpha_i).

To realize the rotations, allocate a duration ell_i=alpha_i/lambda to pair i. Each ell_i<=T, and total allocated duration <=aT. Concatenate intervals of lengths ell_i along a line starting at zero, occupying a subset of [0,aT]. Project the intervals modulo T onto the circle of circumference T (T=0 is trivial). A single interval has length at most T, so it never requests the same time twice, except possibly endpoints of measure zero. At each time in [0,T), at most a of the intervals overlap: its preimages in [0,aT) are exactly the a positions t+kT, 0<=k<a, and the original intervals have disjoint interiors. Cut the circle at the finitely many projected endpoints. Each resulting interval has an active set of at most a pairs and each pair is active for exactly ell_i total time. The number of nonempty time pieces is at most 2h+1. This is a preemptive allocation, not an assumption that all durations divide a common batch length.

On an interval with b<=a active pairs, map their sigma_x eigenvectors to b positive and b negative eigenvectors of Delta tensor I_a. Complete to a common global unitary by assigning the remaining eigenvectors to orthonormal vectors in the complement of the active pairs. This represents the drift as lambda sigma_x on each active plane and a diagonal operator V on the complement, with a-b positive and a-b negative eigenvalues and all remaining eigenvalues zero. If b<a, do NOT assume the inactive pairs fit in the zero eigenspace. Instead split the interval into two equal halves: use this conjugated drift on the first half, and reverse all its complement signs on the second half by exchanging the unused positive and negative eigenvectors. The active rotations stay unchanged. These two generators commute (they act as identical generators on active planes and opposite diagonal generators on the disjoint complement); their product is exactly the active rotation and identity elsewhere. This refocuses all unused capacity even if no spare zero subspace exists, at no extra evolution time. Model zero acts as identity during both conjugated waits. All routing and undoing operations are common, instantaneous unitaries.

At the end the desired rotations have been performed exactly, because active-plane rotations commute and accumulate their specified durations. Finally choose a common global unitary mapping the positive eigenspace of the difference of the two joint states into the system tensor the first floor(a/2) memory basis vectors, and the negative eigenspace into its orthogonal complement. Each has rank at most h, and both target spaces have dimension at least h. Such a unitary exists by mapping orthonormal bases and completing arbitrarily on the kernel. A measurement of that memory projection attains the full joint trace distance. This proves equality in (1). The final alignment depends on the known candidate models and initial density, not on the unknown model label.

## 3. Arbitrary mixed private memory at infinite temperature

For rho=I_D/D tensor tau, tau has sorted eigenvalues t_1>=...>=t_a and m=floor(a/2). Each joint eigenvalue t_j/D occurs D times. Thus the weights in (1) group into D identical copies of (t_j-t_(a+1-j))/D. Concavity of sine on [0,pi/2] shows replacing the D angles in each group by their mean cannot decrease the objective and leaves the budget and bounds unchanged. Therefore the exact optimum reduces to

    max sum_(j=1)^m w_j sin(theta_j),
    w_j=t_j-t_(a+1-j),
    0<=theta_j<=min(pi/2,lambda T),
    sum_j theta_j<=a lambda T/D.                                     (2)

The previously derived pure and two-level mixed formulas are special cases of (2). The simple physical proof can realize the rotations directly on each identical memory pair for every system basis label. The final state is I_D/D tensor rotated tau, so final sign alignment need only be on the memory for this product case.

A scalar common price yields an explicit solution to (1) or (2). For positive weight v, the maximizer of v sin(alpha)-price*alpha on [0,c] is zero if price>=v, otherwise min(c, arccos(price/v)). Zero-weight entries may be set to zero. If all positive-weight entries at c fit the budget, take price zero. Otherwise the sum of these angles is a continuous nonincreasing function of price>=0, running from the saturated sum to zero. Choose the price so the budget is tight, by bisection. The pointwise optimality inequalities sum to the global optimality inequality, using the budget and complementary slackness. Thus this is a finite-dimensional concave allocation problem with a single scalar search. It is an exact characterization; no limiting random protocol is necessary.

For the physical qutrit pair at finite beta, after the environment-only gauge the initial states differ. Apply the same trace-distance upper bound with rho=the model-zero Gibbs state tensor tau and then add the initial distance bound sqrt(3)g |beta| p_beta from QUTRIT_MEMORY_TIME.md, by a hybrid triangle inequality; cap the result at one. This is a rigorous additional finite-temperature lower-resource constraint, not a matching finite-temperature physical protocol.

## 4. Verification

An independent numerical diagnostic on 72 arbitrary private density spectra (including odd memory dimensions, nonidentical eigenvalues and arbitrary time budgets) compared the scalar-price optimization with a generic constrained optimizer, implemented the exact variable-length schedule and both half-interval refocusing matrices, and checked final memory contrast. Maximum discrepancy 4.774e-15. An additional 36 cases with arbitrary joint initial spectra checked full sign-space alignment, maximum discrepancy 1.555e-15. The reproduction scripts are in the public package. These finite numerical diagnostics are not proofs of the universal theorem.

MixedAllocation.lean targets the actual finite concavity grouping, budget preservation and scalar certificate. VariableRouting.lean targets integer within-job injection, slot/lane capacity and the exact noncommutative refocusing product. The real preemptive scheduling and spectral/geometric physical assembly are written. No independent review or novelty determination. Established tools include Hermitian trace rearrangement (e.g. Tie, Cai and Lin, Linear Algebra and its Applications 434 (2011), 443-456, doi:10.1016/j.laa.2010.08.043), principal angles and unitarily invariant unitary path metrics. No claim is made to solve a registered Physics Commons problem or to attain the oracle bound through the original physical boundary control.
