# Sharp geometric time-memory bounds and an exactly solvable rare-link oracle

Research directed by Willy Nilsson; written derivations and independent numerical checks by ChatGPT, 12 December 2026.

## 1. Models, results, and what is not solved

The fixed-alphabet qutrit pair in EXPLICIT_QUTRIT_HIERARCHY.md has D=2*3^L physical states, one observed boundary qubit, and two isospectral Hamiltonians differing in the phase of a boundary bond of strength g. The environment-only gauge in QUTRIT_MEMORY_TIME.md transforms them into H_0 and H_0+Delta, where Delta has exactly two nonzero eigenvalues +lambda,-lambda, lambda=sqrt(3)g. The gauge acts only on unobserved qutrits and therefore preserves all permitted physical boundary controls and memory readout. The gauge follows directly by writing r(x) for the modular qutrit charge; r=M-1 has the unique all-one ternary configuration. Conjugation of the phased model by exp(i pi r/3) cancels the phase except on its unique wrap edge. Its coefficient change has modulus sqrt(3)g.

Here we consider infinite temperature and a finite retained private memory of dimension a>=2. The system starts in I_D/D; the private memory starts in a common density tau. A coherent protocol consists of a finite common schedule of instantaneous model-independent unitaries and free unknown evolution for nonnegative durations, with no reset or discarded uncounted entropy sink. At the end only private memory is measured. The physical protocol permits only boundary-memory unitaries. The new lower bound in section 2 holds for those actual protocols.

For pure private memory and target equal-prior error epsilon in [0,1/2), the physical qutrit protocol must satisfy
T >= arcsin(1-2 epsilon)/lambda * max(1,D/a).
This strengthens the former linear trace-norm bound, including its constant and a dimension-independent speed floor. It also combines with the earlier modular-time lower bound; the latter can dominate at large memory. No upper bound attaining this expression is asserted for the original boundary-only system.

We separately solve the **relaxed rare-link oracle** exactly. In that model the two possible drifts are 0 and Delta on C^D, with Delta Hermitian of spectrum (+lambda,-lambda,0,...,0), and arbitrary common instantaneous unitaries are available on the whole system and memory. This is equivalent to granting direct global routing and exact cancellation of the known reference drift in the rare-gauge coordinates. It is not the physical boundary-only access model, and those common gauge-coordinate global controls need not be common physical controls before the environment gauge. The oracle's exact minimum time for pure memory is the same expression as the lower bound above. For two-eigenvalue mixed memory its exact optimum is given in section 4. Thus the remaining cost is specifically that of implementing routing with the actual restricted boundary access; the previous double-exponential physical control upper bound remains in force. No perfect-discrimination finite protocol for the original chain at this optimal time has been found.

## 2. Subspace geometry and the sharper physical lower bound

Let the two joint unitary histories, in the environment-only gauge, be U_0(t),U_1(t), and W(t)=U_0(t)^dagger U_1(t). Common instantaneous gates cancel in W. During each wait W solves
dW/dt=-i K(t) W, K(t)=U_0(t)^dagger (Delta tensor I_a) U_0(t).
Hence ||K(t)||_op=lambda and ||K(t)||_1=2a lambda, exactly. Here ||.||_1 denotes the unnormalized Schatten trace norm. The same relation holds in the oracle model with its specified common gates. All time integrals are over elapsed unknown evolution, and the paths are continuous and piecewise analytic.

For a projection P of rank r, let Q(t)=W(t)P W(t)^dagger. Let R=2P-I and R_t=2Q(t)-I be the two Hermitian unitary reflections. The unitary S(t)=R_t R starts at I, and
i dot(S) S^dagger=K(t)-R_t K(t) R_t.
Therefore its trace-norm speed is <=4a lambda and its operator-norm speed <=2 lambda.

We use the following finite-dimensional length fact. For any continuous piecewise analytic unitary path S from I, the sum of absolute principal eigenangles of S(T) is at most the integral of ||i dot(S) S^dagger||_1, and the largest absolute principal eigenangle is at most the analogous operator-norm integral. To see it, on each small interval choose a branch of the logarithm avoiding the spectrum, giving a real-analytic Hermitian phase matrix. The finite-dimensional analytic Hermitian diagonalization theorem provides local analytic orthonormal eigenvectors and phase branches. The continuous phase lifts can be joined across intervals and crossings, with initial values zero. Differentiating an eigenpair gives phase derivative equal, up to sign, to the diagonal expectation of i dot(S) S^dagger in that eigenvector. The sum of absolute diagonal expectations of a Hermitian matrix is at most its trace norm (expand in its spectral basis and use the triangle inequality); each expectation is at most its operator norm. Integrating gives the asserted bounds since reducing a lifted phase modulo 2pi to the principal interval can only decrease its magnitude. This is also the standard unitary geodesic distance statement for unitarily invariant norms, as in Antezana, Larotonda and Varela (arXiv:1107.2439 and arXiv:1001.0263).

Let h=min(r,Da-r). The principal angles between Ran(P) and Ran(Q(T)), or between their complements when r>Da/2, are alpha_1,...,alpha_h in [0,pi/2], including zeros. An SVD of the overlap between orthonormal bases gives orthogonal two-dimensional planes with P and Q represented by
P=[[1,0],[0,0]], Q=[[cos^2(alpha),cos(alpha)sin(alpha)],[cos(alpha)sin(alpha),sin^2(alpha)]].
For zero angles use identical subspaces, and for right angles use orthogonal vectors. Any leftover common or orthogonal-complement directions contribute zero. Direct multiplication in each plane shows that P-Q has eigenvalues +/-sin(alpha), and that (2Q-I)(2P-I) is a rotation through 2alpha, with eigenangles +/-2alpha. Passing to complements leaves the reflection product unchanged and negates P-Q, so the same conclusions apply to h above.

Consequently
||P-Q(T)||_1/2 = sum_j sin(alpha_j),
sum_j alpha_j <= a lambda T,
max_j alpha_j <= lambda T.
The sum bound follows by dividing the reflection's trace-norm length bound by four (the two eigenangles in every plane have total absolute size 4alpha). The max bound divides by two. Concavity of sin on [0,pi/2] and its monotonicity on that interval yield
||P-Q(T)||_1/2 <= h sin(min(pi/2,lambda T,a lambda T/h)) for h>0.
For h=0 the difference is zero. This argument is valid for arbitrary finite common unitary controls in the rare-gauge coordinates; it does not assume that those controls are attainable locally.

With pure memory, the common initial joint state is P/D of rank D, and h=D since a>=2. By unitary invariance, the joint output trace distance is ||P-Q||_1/(2D); taking only the private memory cannot increase trace distance. The Helstrom formula for equal priors requires memory trace distance at least 1-2epsilon. We get
T >= arcsin(1-2epsilon)/lambda * max(1,D/a).
For a=2 and perfect discrimination in the physical qutrit model, this is T>=pi 3^L/(2 sqrt(3)g). A maximally mixed system and pure memory are essential to this simple rank-D statement. At finite beta the earlier Gibbs bound still applies; no replacement of the actual Gibbs state by a uniform projection is made.

## 3. General mixed private memory: a purity-sensitive bound

Write tau's eigenvalues t_1>=...>=t_a>=0, sum t_j=1, and t_{a+1}=0. Let P_j be the joint projection onto the system times the first j memory eigenvectors. The common initial density is exactly
rho=(1/D) sum_{j=1}^a (t_j-t_{j+1}) P_j.
Each P_j has rank Dj. Set m_j=min(j,a-j). Applying section 2 to each P_j and using the triangle inequality gives the following general bound on the observer output trace distance:
D_out <= sum_{j=1}^{a-1} (t_j-t_{j+1}) m_j
      * sin(min(pi/2,lambda T,a lambda T/(D m_j))).
This applies to the actual physical qutrit protocol at beta=0 and to the relaxed oracle. It is an upper bound for arbitrary spectra, not claimed attained for every spectrum. The geometric proof does not use a spectral decomposition of the Hamiltonian other than the two nonzero defect eigenvalues.

In particular, at every T,
D_out <= sum_{j=1}^{floor(a/2)} t_j - sum_{j=a-floor(a/2)+1}^a t_j.
This follows by telescoping the preceding expression after replacing sin by 1. A maximally mixed private register yields exactly zero information under coherent unitary evolution, regardless of its dimension, because the whole initial state is identity divided by dimension. A private qubit with Bloch-vector length r has cap r; the bound becomes
D_out <= r sin(min(pi/2,lambda T,2 lambda T/D)).
Thus imperfect initial purity cannot be compensated merely by longer coherent evolution. An observer with fresh pure ancillas, reset or discarded environment registers has a different resource budget.

## 4. Exact optimal oracle protocol, including mixed memories with two eigenvalues

The oracle has drifts 0 and Delta, with global common instantaneous controls. Suppose the private density has two levels p>=q with multiplicities r and a-r, where 0<r<a and r p+(a-r)q=1. Put m=min(r,a-r). Pure memory is the case r=1,p=1,q=0. Section 3 reduces to
D_out <= m(p-q) sin(min(pi/2,lambda T,a lambda T/(D m))).
We now attain this expression for every T (if the maximum is reached before T, idle or decouple at the end). When p=q the states are identical and the attainable contrast is zero.

In the memory eigenbasis pair m of the p-eigenvectors with m of the q-eigenvectors; keep unpaired memory vectors as spectators. For each of the D orthonormal system labels, this supplies m mutually orthogonal two-state planes, a total J=Dm disjoint joint planes. Choose a target rotation exp(-i alpha sigma_x) on each plane, with the same alpha in [0,pi/2]. The same memory rotation is applied independently for every system label. A direct 2x2 calculation for diag(p,q) shows half trace-norm distance after this rotation is (p-q) sin(alpha). The final reduced memory trace distance is therefore m(p-q) sin(alpha), because its blocks are disjoint.

Each interval of unknown evolution can rotate b=min(J,a) such planes simultaneously. The nonzero +lambda and -lambda eigenspaces of Delta tensor I_a have dimensions a and a. For each active plane, map its two sigma_x eigenvectors to one eigenvector of each sign. Map the two vectors of every inactive plane to the zero eigenspace; when J>=a its dimension (D-2)a is at least 2(J-a), because 2J<=Da. When J<a no inactive planes remain. Extend this orthonormal assignment with the spectator vectors to a full common unitary C. Apply C, wait t, then C^dagger. Model zero acts as the identity. Model one rotates every active plane by lambda t, fixes every inactive plane, and acts diagonally by phases on the remaining spectator vectors, which does not change their diagonal density. All operations are common except the unknown free evolution. No controlled unknown Hamiltonian, negative waits, resets, or measurement of the system is required.

Take a cyclic schedule with J starts s=0,...,J-1; the active planes are s,...,s+b-1 modulo J. They are distinct in every batch and every plane occurs exactly b times. Give every batch the same nonnegative duration alpha/(b lambda). The rotations on distinct planes commute and the angles on each accumulate exactly to alpha. Total time is
T=J alpha/(b lambda)=max(1,Dm/a) alpha/lambda.
This does not require that a divide D, that a be even, or that r divide a. The global final state is I_D/D tensor the same rotated memory density; private-memory readout is sufficient. Choose
alpha=min(pi/2,lambda T,a lambda T/(D m)).
This attains the upper bound. In particular for pure memory, exact optimal time for equal-prior error epsilon is
T_min = arcsin(1-2epsilon)/lambda * max(1,D/a).
For mixed two-level memory, a target contrast delta<=m(p-q) is attainable in exact optimal time
T_min = arcsin(delta/[m(p-q)])/lambda * max(1,Dm/a);
if delta exceeds the cap it is impossible. The completely mixed case has only delta=0 attainable.

In the physical rare-gauge pair H_0,H_0+Delta, the routing above and exact reference cancellation are additional operations; they are not freely available to the actual boundary observer. If one grants arbitrary global instantaneous controls in these coordinates, rapid interleaving with known inverse reference gates approximates the difference-oracle dynamics in the same unknown-evolution time, by the finite-dimensional Trotter formula. Exact oracle equalities are stated for drifts 0,Delta or exact reference cancellation. They are not a claim of exact finite-pulse saturation for the pair retaining H_0. In particular the physical modular charge bound still forces exponential time at unlimited memory, unlike the relaxed oracle.

## 5. Scope, evidence, and related work

Independent finite-matrix diagnostics tested 60 random unitary paths with the rank-two generator, the exact projection/reflection angle identities, and both geometric length estimates. They tested 36 explicit flag protocols including mixed private qubits and 114 cyclic direct-routing protocols including odd dimensions and general two-level memory spectra. All passed, with maximal relaxed-protocol contrast error 2.56e-15. These are floating-point diagnostics of the formulas, not the proof. The public reproduction script is check_geometric_budget.py.

GeometricBudget.lean targets the finite Jensen/arcsin angle inequality and its combined scalar resource implication. BalancedRouting.lean targets injectivity and equal visit counts for the finite cyclic schedule. ReflectionPair.lean targets the actual two-dimensional projection and reflection identities. The full principal-angle SVD, length metric, Schatten norms and quantum control assembly are written proofs, not claimed wholly Lean formalized.

Established related work: Antezana, Larotonda and Varela, *Optimal paths for symmetric actions in the unitary group*, arXiv:1107.2439, and *Short paths for symmetric norms in the unitary group*, arXiv:1001.0263; Albeverio and Motovilov, *Optimal bounds on the speed of subspace evolution*, arXiv:2111.05677. The use of a trace-norm angular budget to obtain the exact finite-memory oracle optimum and the physical rare-link application are the statements studied here. Novelty priority and independent expert review remain outstanding. This does not resolve a registered Physics Commons problem.
