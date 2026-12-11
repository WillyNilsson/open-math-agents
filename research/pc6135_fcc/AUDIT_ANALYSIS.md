## Continuation status

This report records an earlier audit snapshot. The final manuscript adds the deletion-and-remainder extension proved in DELETION_EXTENSION.md, which removes the earlier separation restriction for o(N)-excess configurations. Formal-verification outcomes are recorded separately by commit; any earlier pending-build statement below is historical.

# Independent analysis audit of the PC-6135 FCC candidate

Date: 2026-12-11. Scope: Sections 3–8 of the recovered candidate, conditional on its geometric Lemmas 1–4. This is a mathematical audit by a separate ChatGPT agent, not an external referee report or a compiled formal proof.

## Verdict

I found no fatal analytic gap in the stated engineered-potential theorem. The separation argument, strict binding induction, surface-order upper bound, and extraction of an FCC limit are valid as written, provided the geometric lemmas and the quoted thirteen-spheres bound are valid. The compactness argument for the tail coefficient also works. The proof does not establish an open class under arbitrary smooth perturbations, conventional Lennard–Jones crystallization, or physical realizability of a particular interaction.

There is a material mismatch with the *scoped checker*: the registry statement asks for a broad sufficient-condition theorem and its positional criterion is the same criterion the candidate proves, but the listed Lean checker scope is specifically the planar 12–6 Lennard–Jones potential. Passing a custom FCC arithmetic check cannot be reported as passing that official checker.

The audit additionally establishes a stronger density statement: at each fixed observation radius and tolerance, all but O(N^(2/3)) particles of an exact minimizer have an FCC-like neighborhood. Separated configurations with o(N) excess energy have o(N) exceptional particles and admit an FCC subsequential limit as well.

## 1. Exact problem checked

Retrieved `data/commons_founding.json` from `OpenRSI-Foundation/openrsi-physics`, blob SHA `235dd4bc72494b24b84271e7c87b444fcc0a6a2b`.

PC-6135 is titled **Zero-temperature crystallization for generic classical pair potentials**. Its statement asks for explicit sufficient conditions for smooth, physically relevant pair potentials beyond existing restricted classes, with every sequence of exact minimizers admitting a particle-centered unscaled local counting-measure limit whose full translation-period group has rank d. It allows d = 2 or 3 and several particles per unit cell.

The entry has `verification: lean`, but its `checker_scope` is: “Particle-centered, full-rank local crystallization of exact free-space minimizers for the planar 12–6 Lennard–Jones potential.” The engineered three-dimensional family is therefore a candidate for expert assessment against the general statement; it does not solve that scoped milestone.

Source: <https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json>.

## 2. Smooth construction and local gap

The displayed V0 is smooth on (0,infinity). The core cutoff vanishes before r = 1, so it leaves the value and derivative at the attractive minimum unchanged. For |t| < 1,

    exp(-t^2/(1-t^2)) <= 1-t^2,

which proves that its negative bump dominates the auxiliary quadratic well from above. The positive selector term dominates P on [b,R1], and is nonnegative elsewhere. At every non-nearest FCC shell V0 vanishes, either because the selector polynomial vanishes or because its support has ended. The explicit upper cutoff ends before sqrt(5), so that shell is also harmless.

For the tail, every h_j is smooth, compactly supported, and takes values in [0,1]. For any fixed derivative order k, all terms with j >= k satisfy epsilon_j ||h_j^(k)|| <= 2^(-j). The finitely many earlier terms are smooth. Thus every derivative series converges uniformly, proving smoothness of the sum. The coefficients also give |tail(r)| <= (1+r)^(-6), and positivity of every epsilon_j plus unbounded support radii makes the tail strictly negative for every r > R0. It is nondecreasing beyond ell because each h_j is nonincreasing there.

The weighted local defect Q_j is unchanged by truncation to the closed ball of radius S_j + R1: every point with positive weight lies strictly inside radius S_j, and all its interacting neighbors lie inside the larger ball. Terms exactly on the interaction boundary have g(R1) = 0.

For each fixed cardinality the separated labeled configurations in that closed ball form a compact set. There are finitely many admissible cardinalities. Q_j is continuous on each such set. The “bad anchor” subset is closed: on its complement no point is in either closed transition interval, and the plateau count is locally constant. A zero of Q_j has zero defects throughout the open ball of radius S_j, so geometric rigidity gives exactly FCC through radius u_j^+. Such an anchor is good. This proves a strictly positive minimum on the bad set.

The quantifier-elimination prescription is a mathematically effective definition of a positive rational lower bound. It has not been numerically executed, so an actual coefficient table is not verified. Existence of the family does not require execution of that computation. Bounds on derivative norms can, if desired, be replaced by explicit conservative bounds for the chosen bump functions to make coefficient selection fully algorithmic.

## 3. Bulk inequality

For a separated configuration, the good-anchor equality H_j = M_j and the bad-anchor inequalities H_j <= B(u_j^+), Q_j >= delta_j imply

    H_j(x) <= M_j + B(u_j^+) Q_j(x)/delta_j.

Nonnegative defects and packing then give

    sum_x Q_j(x) <= B(S_j) D(X).

All infinite sums converge absolutely under the stated caps. There is no missing factor of two: H_j counts ordered incidences, whereas the energy counts unordered pairs. Consequently the claimed inequality

    E(X) >= |X| e_* + D(X)/2

is valid. This is the point at which shell-flatness of the attraction matters. The proof would not be justified by merely asserting that a general smooth attractive tail is “small.”

## 4. Separation without a hard core

For a near minimizer with E(X) <= e_N + 1, move a particle x to infinity. The limiting competitor energy is E(X) - L_x, so

    e_N <= E(X) - L_x,
    L_x <= E(X) - e_N <= 1.

This does not assume attainment of e_N. For fixed N, e_N is finite already from the pointwise lower bound V >= -1.

The cell sum is valid. For shell index k >= 4, minimum distance is at least (k-1)/2 > b, and

    (1+r)^(-6) <= 64/(k+1)^6 <= 64/k^6.

There are 24k^2 + 2 cells in that sup-norm shell. The 343 near cells and the integral estimates give K < 363. If M is maximum cell occupancy, a particle in such a cell obeys

    L_x >= 800(M-1) - KM.

For M >= 2 this exceeds 1. Thus every cell contains at most one particle. A remaining pair at distance at most a would give L_x >= 800-K > 1, another contradiction. Hence all near minimizers within absolute energy 1 of the infimum are a-separated.

Applying the bulk inequality to a minimizing sequence gives e_N >= N e_*. It then follows for every configuration, separated or not, that E(X) >= N e_*. This is a legitimate stability proof and is not circular.

## 5. Existence and binding

At the induction step N, all smaller infima are attained. Separating two smaller minimizers far enough makes every cross-pair distance exceed R0. Every cross interaction is then strictly negative. Hence

    e_N < e_k + e_(N-k),  1 <= k < N.

A minimizing sequence has a subsequence along which every pair distance has a finite limit or diverges. Bounded-distance components are equivalence classes. If there are several classes, cross energies tend to zero and the limiting energy is at least the sum of the component infima. Ordinary subadditivity implies that this sum is at least e_k + e_(N-k) for some nontrivial split, contradicting strict binding. Thus diameters stay bounded after translation. Uniform separation excludes collisions and continuity gives an attained minimizer.

For the finite-range variant, the separate argument is also valid: if components escape, all component infima are attained by induction and can be placed beyond interaction range, attaining the sum. Strict binding is not needed for finite-range attainment.

## 6. Surface upper bound and local limit

The missing-pair bound m^2 ||k||_1 for a displacement in an m by m by m lattice patch is valid even when some |k_i| >= m. On FCC shells all interactions are nonpositive. The weighted lattice series sum_p (1+|p|)|V(|p|)| converges because the ambient dimension is three and the tail decays as r^(-6). Therefore the missing interaction cost is O(m^2).

Adding O(m^2) more lattice points for arbitrary N never increases energy, and converting m^3 e_* to N e_* costs O(N^(2/3)). This proves

    0 <= e_N - N e_* <= C N^(2/3),
    D(X_N) <= 2C N^(2/3)

for exact minimizers.

With R_N = N^(1/12), packing and averaging give a particle-centered local defect sum O(N^(-1/12)). The rooted, uniformly separated counting measures are locally precompact. Their limit contains the atom at zero and is a separated counting measure. Continuity of finite-range g makes every limiting point defect-free. Geometric rigidity identifies the entire limit with one oriented FCC lattice. This argument handles a moving local boundary by using local weak convergence and g(R1) = 0.

## 7. Stronger theorem: almost every fixed-radius neighborhood is FCC-like

This subsection proves a strengthening beyond extracting one suitable center.

For R > 0 define the radial cutoff

    chi_R(y) = max(0, 1 - |y|/(R+1)).

For a rooted separated configuration Y containing 0, define the finite weighted measure

    mu_R(Y) = sum_(y in Y) chi_R(y) delta_y.

For finite signed measures supported in the closed ball of radius R+1, use the bounded-Lipschitz norm

    ||nu||_BL = sup {|integral f dnu| : ||f||_infinity <= 1, Lip(f) <= 1}.

Set

    rho_R(Y) = inf_(Q in O(3)) ||mu_R(Y) - mu_R(Q Lambda)||_BL.

This is a boundary-safe local distance. The cutoff vanishes at the observation boundary. On the compact family of separated configurations with bounded local mass, local weak convergence implies convergence in this bounded-Lipschitz norm. The infimum over compact O(3) is continuous; continuity follows uniformly from the triangle inequality, and Q -> mu_R(Q Lambda) is continuous. Thus rho_R does not acquire spurious jumps merely because a particle crosses a sharp observation boundary.

Fix R > 0 and epsilon > 0. Put S = 4(R+2)+4 and define

    Q_S(x;X) = sum_(p in X) max(0, 1-|p-x|/S) d_p(X).

There is delta_(R,epsilon) > 0 such that

    rho_R(X-x) >= epsilon  implies  Q_S(x;X) >= delta_(R,epsilon).

Proof: truncate at radius S+R1 and use the same compact finite-union argument as in Lemma 5. The bad set {rho_R >= epsilon} is closed. If Q_S = 0, all defects vanish in the open ball of radius S. Geometric Lemma 4 identifies X with FCC through radius R+1, so rho_R = 0. Hence the continuous nonnegative Q_S has positive minimum on the bad compact set. If the set is empty, choose any positive delta.

Let Bad_(R,epsilon)(X) be the anchors with rho_R(X-x) >= epsilon. Summing Q_S over anchors and using packing yields the exact bound

    #Bad_(R,epsilon)(X)
       <= B(S) D(X)/delta_(R,epsilon)
       <= [2B(S)/delta_(R,epsilon)] [E(X)-|X|e_*].

This holds for every finite a-separated X. In particular, for exact minimizers,

    #Bad_(R,epsilon)(X_N) = O_(R,epsilon)(N^(2/3)).

Equivalently, a uniformly selected particle has an FCC-like neighborhood, in this local metric, with probability 1-O_(R,epsilon)(N^(-1/3)). The orientation may depend on the center. This does not prove that the entire finite sample is a single oriented crystal.

## 8. Extension to asymptotically minimizing configurations

Suppose X_N is a-separated and

    E(X_N)-e_N = o(N).

The upper bound for e_N gives E(X_N)-N e_* = o(N). Therefore D(X_N) = o(N), and the previous bound gives

    #Bad_(R,epsilon)(X_N) = o(N)

for every fixed R,epsilon.

There is also a particle-centered FCC subsequential limit. Write q_N = max(D(X_N),1)/N, which tends to zero, and choose R_N = q_N^(-1/6). Then R_N tends to infinity and

    B(R_N) D(X_N)/N = O(q_N^(1/2) + q_N) -> 0.

Averaging and local compactness now repeat Section 7 of the candidate, giving the FCC limit.

The separation hypothesis here is essential to the proof supplied. It is automatic for E(X_N)-e_N <= 1, including exact minimizers. For a general o(N) excess that can grow unboundedly, the original one-particle argument does not imply global a-separation. No such unqualified extension is claimed.

## 9. Robustness and its limits

### A rigorously allowed perturbation class

If W is smooth, nonnegative, supported below R0, and vanishes at every FCC shell (including r=1), then V+W has the same lattice energy and satisfies the same bulk lower bound. It preserves the repulsive lower bound, cannot increase the negative interaction estimate, and leaves the strictly negative tail unchanged. Every conclusion and the stronger density theorem therefore survives. Arbitrary positive rescaling and a change of length unit yield further families after rescaling the constants.

This is a substantial infinite-dimensional cone, but is not an open neighborhood in the unrestricted smooth-potential topology.

### Why arbitrary small perturbations need a new argument

All shell derivatives of the constructed V vanish. For the energy per particle of a uniformly dilated FCC lattice,

    e(lambda) = (1/2) sum_(p in Lambda\{0}) V(lambda |p|),

we have e'(1) = 0. Differentiation is legitimate: above ell, for derivative order k and sufficiently large j, only the upper transition in the j-th radial gap can contribute and epsilon_j ||h_j^(k)|| <= 2^(-j). Since those gaps have radii of order sqrt(j), the derivative tails decay faster than any power. The remaining finitely many terms cause no problem.

Choose a smooth bump W supported in a tiny interval about r=1, with W(1)=0 and W'(1)=1. Then for V_t = V+tW,

    e_t(1) = e(1),
    e_t'(1) = 6t.

For every nonzero sufficiently small t, a nearby dilation has lower bulk energy than the unit-spaced FCC lattice. The perturbation can be made arbitrarily small in any prescribed finite collection of smooth seminorms, leaves the far tail and the core unchanged, and preserves a repulsive core and an attractive well. Thus the original exact bulk comparison with the *same unit-spaced lattice* cannot hold on an unrestricted open neighborhood.

This observation does not rule out crystallization to a rescaled FCC lattice under generic small perturbations. Proving that would require additional elastic/coercive control beyond the zero-defect certificate here. The present argument does not establish it.

## 10. Reporting recommendation

Report the engineered-family theorem as a written candidate that passed separate mathematical audits, with the finite computations and any Lean sublemmas listed precisely. The stronger fixed-radius density statement is a genuine theorem-level addition within the same assumptions. Keep the physical-relevance, prior-art, and scoped-checker questions explicit. Do not equate any finite arithmetic certificate or a Lean formalization of supporting lemmas with formal verification of the full analytic theorem.
