# Optimal residue-diagonal gauge budgets and an unrestricted boundary speed limit

Research directed by Willy Nilsson; written derivation by ChatGPT, 12 December 2026.

## 1. A useful qualification to the raw Hamiltonian separation

In the explicit qutrit model, the raw operator-norm distance between H_0 and H_(pi/3) equals g (the boundary coupling strength). But boundary-only protocols are invariant under arbitrary environment-only changes of coordinates. The two models can in fact be made exponentially close in operator norm by such a change of coordinates. This qualifies the earlier interpretation of a nonvanishing raw separation; it is not an invariant operational separation.

Let M=2^L and Q=n_boundary+sum_i 2^(i-1) N_i. The unitary exp(2pi i Q/M) commutes with H_0. Its environment-only part S=exp(2pi i sum_i 2^(i-1)N_i/M) therefore conjugates H_theta into H_(theta-2pi/M). Choose integer k making theta'=pi/3-2pi k/M of minimum absolute value. Since M mod 6 is 2 or 4, |theta'|=2pi/(3M). Thus the pair after an environment-only unitary has raw difference norm

    mu=2g sin(pi/(3M)).

The equality follows because the boundary transfer F^dagger S_1 is a partial isometry with orthogonal domain and range and its adjoint is the reverse link. The Hermitian difference has 2x2 off-diagonal blocks of magnitude g |exp(-i theta')-1|. No other term changes.

This gives a much cleaner unrestricted observation-time lower bound than the earlier Dyson series. It also complements the rare-link gauge, in which the defect has rank two but larger norm lambda=sqrt(3)g.

## 2. Universal time lower bound with arbitrary adaptive boundary instruments

At infinite temperature the two initial system states coincide after the gauge. Permit any finite adaptive boundary protocol, arbitrary private registers, resets and measurements, and worst-branch total unknown free evolution at most T. No access to the unobserved environment or unknown Hamiltonian specification. Then

    D_out <= sin(min(pi/2,mu T)),
    T >= arcsin(1-2epsilon)/mu

for equal-prior discrimination error at most epsilon<1/2. In particular perfect discrimination requires T>=3M/(4g), by sin x<=x.

Proof: purify the common initial joint state and dilate all model-independent instruments to unitaries with explicit record/environment registers. For a finite adaptive decision tree, schedule it in cumulative unknown-evolution time: on each global time interval apply the unknown drift only on active record branches and freeze completed branches; implement the record-conditioned common gates at the corresponding interval boundaries. This controlled evolution is used as a mathematical dilation/relaxation, not an extra physical oracle required by the observer. Each branch has budget <=T, and the difference of the two dilated block-diagonal generators has operator norm <=mu. The common instantaneous gates cancel in relative evolution. The relative pure-state path has projective (Fubini-Study) speed at most mu, since speed is the standard deviation of its Hermitian generator and that is at most its operator norm. Integrating bounds the angle by mu T, capped at pi/2. Pure-state half trace distance is sine of the projective angle. Discarding all but the observer's actual output cannot increase trace distance. The Helstrom formula gives the stated necessary time. The proof covers finite classical randomization by the same dilation or convexity. It does not assume coherent retained-memory restrictions.

At finite real beta, both Hamiltonians are isospectral with common partition function Z. Canonical purifications vec(sqrt(rho_a)) have nonnegative real overlap. Duhamel applied to exp(-beta H/2) and Schatten Hölder with exponents 2/(1-s), infinity, 2/s gives

    ||sqrt(rho_1)-sqrt(rho_0)||_2 <= |beta| mu/2

in unnormalized Schatten HS norm: the product of the two exponential norms in the integrand is sqrt(Z). This holds for negative beta as well. Hence their initial projective angle is at most

    A_beta=min(pi/2,2 arcsin(min(1,|beta| mu/4))).

Use the triangle inequality for projective angles before the preceding unitary path bound; the resulting necessary time is
T >= max(0,arcsin(1-2epsilon)-A_beta)/mu.
This is a finite-temperature extension in the same access model.

For a pure retained coherent memory of dimension a>=2 at beta=0, combine the preceding bound with the rare-rank-two trace-norm angular budget of GEOMETRIC_MEMORY_SPEED_LIMIT.md:

    T >= arcsin(1-2epsilon) max(1/mu,D/(a lambda)), 
    D=2*3^L, lambda=sqrt(3)g.

This strengthens the constant and the large-memory time floor. It does not give a matching physical protocol.

## 3. Exact optimal Ky Fan spectral gauge budget in a specified gauge class

This section determines exactly what can be gained by optimizing over the residue-diagonal environment gauges that leave the bulk Hamiltonian unchanged. It does not optimize over arbitrary entangling environment unitaries or establish a quantum control optimum.

For a qutrit configuration x, let r(x)=sum_i 2^(i-1)d_i mod M. Consider any diagonal environment phase exp(i f(r(x))). Every bulk move preserves r, so only the boundary transfer changes its phase. Conversely, for a diagonal environment unitary to commute with the bulk graph it must be constant on each residue class: directed carries and top discharge reduce every ternary digit list to its unique binary representative (the earlier QutritRoute argument restricted to the bulk digits). The forward boundary transfer connects r to r+1 modulo M. If t_r is the number of such edges at residue r, then t_r>=1, since the binary representative has d_1<=1; and t_(M-1)=1 by the already verified unique maximal residue theorem. All those transfer edges form a matching between distinct boundary-bit sectors. With a-dimensional private memory the positive eigenvalues of the gauge difference consist of 2g |sin(delta_r/2)| each repeated a t_r times, where delta_r is the residual edge phase, plus zeros as needed. The total oriented phase around the charge circle is congruent to -M theta, of principal absolute value Phi=2pi/3.

For any positive integer k not exceeding the joint dimension, let B_k be the sum of the k largest *nonnegative* eigenvalues of this difference, taking positive eigenvalues and padding by zero. Then the exact optimum over these gauges is

    inf B_k = min(a sqrt(3)g, 2g k sin(pi/(3M))).                  (5)

Proof: take all residual phases in [-pi,pi]. Their absolute sum is at least Phi. For a lower bound scale their absolute values down by a common factor to sum Phi; all chords decrease. Conversely any nonnegative allocation of sum Phi, with the common sign of the desired total flux, is realizable by choosing the successive f(r) differences modulo 2pi. Sort the allocations x_1>=...>=x_M>=0 and fix that ordering of the t_r. On this ordered simplex the top-k sum is a nonnegative linear combination of sin(x_i/2), because the selected multiplicities depend only on the order; it is concave. The simplex has vertices with the first s entries Phi/s and all others zero: explicitly any sorted allocation is their convex combination with weights s(x_s-x_(s+1))/Phi. Its minimum is at least the minimum over these vertices. At a vertex the cost is

    2g sin(Phi/(2s)) min(k,a sum_(i<=s)t_i).

If the multiplicity sum times a is <=k, use sum t_i>=s and concavity of sine on [0,pi/2] to obtain cost >=2g a s sin(Phi/(2s))>=a sqrt(3)g. Otherwise use s<=M to obtain cost >=2g k sin(Phi/(2M)). Thus every gauge has cost at least the right side of (5). For attainment, concentrating all flux on the unique rare edge gives cost min(k,a) sqrt(3)g. If the rare endpoint is the smaller expression then k>=a and it attains it. If the uniform endpoint is smaller, k <= a sin(Phi/2)/sin(Phi/(2M)) <=a M <= a sum t_r, so uniform flux realizes the other expression. Equality cases cause no issue. This establishes (5) without assumptions of equal sector multiplicities.

For interpretation, the rank-two and uniform-flux gauges are the two endpoints of the optimal spectral budget; distributing phase over intermediate subsets cannot improve this Ky Fan speed budget within the stated class. Any stronger physical lower bound must use additional dynamical constraints or another gauge class, not merely a better phase allocation in this class. This is not a claim that the spectral budget is attainable by physical boundary control.

## 4. Status

The unique maximal residue and conditional support identities were previously Lean-verified. GaugeSpeed.lean targets the new scalar sine spread inequality and endpoint/combined budget ingredients. The full gauge spectrum, concave simplex argument, pure-state path and adaptive dilation are written mathematical proofs, not fully Lean formalized. No independent review or novelty determination.
