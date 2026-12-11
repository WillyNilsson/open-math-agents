# Removing separation from the near-ground-state crystallization theorem

## Scope and notation

This argument applies to the engineered FCC potential in the candidate manuscript. It uses only:

1. The repulsive bound V(r) >= 800 for 0 < r <= a, where a > sqrt(3)/2.
2. The negative-interaction cell bound: if each half-unit cube contains at most M particles, then the total negative interaction incident to any particle is at most KM, with K < 363.
3. For every finite a-separated configuration Y, the lower bound

   E(Y) >= |Y| e_* + D(Y)/2,

   where e_* < 0 and D(Y) is the sum of nonnegative local defects.
4. The already proved finite-radius zero-defect rigidity and packing bound B(R).

All configurations below are finite sets of distinct points, so every pair energy is defined. No minimum separation is imposed on the input configuration.

## Lemma 1: a uniformly energy-decreasing deletion is available

Let X be a nonempty finite configuration that has a pair at distance at most a. There is a particle x in X whose incident interaction satisfies

    L_x(X) := sum_(y in X, y != x) V(|x-y|) >= 74.

Proof. Use the fixed partition into half-open cubes of side 1/2 and let M be the largest occupancy of a cube.

If M >= 2, choose any particle in a cube attaining this occupancy. The other M-1 particles in that cube are at distance less than sqrt(3)/2 < a, so each contributes at least 800. The negative-interaction bound, which does not assume separation, gives

    L_x(X) >= 800(M-1)-KM
           > 800(M-1)-363M
           = 437M-800
           >= 74.

If M = 1, choose an endpoint of a pair at distance at most a. Its positive incident contribution from that pair is at least 800, while the sum of all negative contributions is at most K. Thus

    L_x(X) >= 800-K > 437 > 74.

This proves the claim. The estimate is valid for each current configuration, so it remains valid after any earlier deletions. The grid is fixed; its current maximum occupancy is recomputed at each step. No separation of deleted particles, and no separation of the remaining particles before termination, is required.

## Lemma 2: separated remainder with an energy budget

For every finite nonempty X with N particles, there is a nonempty subset Y of X with all mutual distances greater than a such that, writing

    Z = X \ Y,    m = |Z|,

one has

    E(X)-N e_* >= D(Y)/2 + (74-e_*)m.                 (1)

Proof. As long as a pair at distance at most a remains, delete a particle supplied by Lemma 1. Each deletion lowers the energy by at least 74, since for the current configuration X_j,

    E(X_j)-E(X_j \ {x_j}) = L_(x_j)(X_j).

The procedure terminates in at most N-1 steps. It cannot delete the final particle, because a singleton has no offending pair. Its terminal set Y is separated by more than a. Telescoping the deletion energies and applying the separated lower bound gives

    E(X) >= E(Y)+74m
         >= (N-m)e_* + D(Y)/2 +74m
          = N e_* +D(Y)/2 +(74-e_*)m.

This proves (1). In particular, if G(X)=E(X)-N e_*, then

    D(Y) <= 2G(X),
    m <= G(X)/(74-e_*).

The coefficient 74-e_* is positive. For the present family e_* <= -6, so it is at least 80. The argument also proves the full stability bound E(X) >= N e_* directly for arbitrary configurations, without passing through a minimizing sequence.

## A boundary-safe local FCC distance

For R > 0 set

    theta_R(u) = max(0, min(1, R+1-|u|)).

For any finite rooted configuration A containing the origin, let

    mu_R(A) = sum_(u in A) theta_R(u) delta_u,
    Delta_R(A) = inf_(Q in O(3)) ||mu_R(A)-mu_R(Q Lambda)||_BL,

where the bounded-Lipschitz norm is defined using test functions with absolute value and Lipschitz constant at most one. This definition applies even to unseparated finite configurations. The cutoff vanishes at radius R+1, so equality inside the closed ball of radius R+1 implies equality of the weighted measures, with no ambiguity from points on the boundary.

For a separated configuration Y, let S=4(R+2)+4. Compactness and zero-defect rigidity give a constant delta_(R,epsilon) > 0 such that the weighted local defect

    Q_S(y;Y) = sum_(p in Y) max(0,1-|p-y|/S) d_p(Y)

is at least delta_(R,epsilon) whenever Delta_R(Y-y) >= epsilon. Summing this inequality over anchors gives the established estimate

    #Bad_(R,epsilon)(Y) <= B(S)D(Y)/delta_(R,epsilon). (2)

Here Bad_(R,epsilon)(A) denotes the set of particle centers x in A with rho_R(A-x) >= epsilon.

## Theorem 3: local FCC order for arbitrary configurations with small bulk excess

For every fixed R > 0 and epsilon > 0, every finite configuration X satisfies

    #Bad_(R,epsilon)(X) <= C_(R,epsilon) [E(X)-|X|e_*], (3)

where one valid constant is

    C_(R,epsilon)
      = 2B(4(R+2)+4)/delta_(R,epsilon)
        + [1+B(R+1)]/(74-e_*).

Proof. Apply Lemma 2 to obtain Y and Z. Deleted particles contribute at most m exceptional anchors. If a retained center y in Y has no deleted particle within distance R+1, its weighted local measures in X and Y are identical. Therefore it is bad in X if and only if it is bad in Y.

For each fixed deleted particle z, the number of retained centers within distance R+1 of z is at most B(R+1), because Y is separated. This packing bound applies to balls centered at arbitrary points, not only to balls centered at retained particles. Consequently

    #Bad_(R,epsilon)(X)
      <= #Bad_(R,epsilon)(Y) + m + m B(R+1).

Use (2), D(Y) <= 2G(X), and m <= G(X)/(74-e_*) to obtain (3). Deleted particles can be arbitrarily close to one another; the argument only uses separation of the retained centers.

In particular, for any sequence of arbitrary configurations with |X_N|=N and

    E(X_N)-e_N = o(N),

the existing upper bound e_N-N e_* = O(N^(2/3)) implies G(X_N)=o(N). Formula (3) gives

    #Bad_(R,epsilon)(X_N) = o(N)

for every fixed R and epsilon, without a separation hypothesis.

## Theorem 4: FCC local limit for arbitrary asymptotically minimizing configurations

Let X_N be arbitrary configurations of N distinct points with E(X_N)-e_N=o(N). There are particle centers x_N in X_N and a subsequence such that the unscaled counting measures of X_N-x_N converge locally weakly to the counting measure of one rotated FCC lattice.

Proof. Apply Lemma 2 to each X_N, obtaining Y_N, Z_N, m_N, and D_N=D(Y_N). Since G(X_N)=o(N),

    m_N=o(N),    D_N=o(N),    n_N:=|Y_N|=N-m_N ~ N.

Put

    q_N = max(D_N+m_N,1)/n_N,
    R_N = q_N^(-1/6).

Then q_N tends to zero and R_N tends to infinity. For a retained center y define the nonnegative score

    F_N(y)
      = sum_(p in Y_N, |p-y|<=R_N) d_p(Y_N)
        + #{z in Z_N : |z-y|<=R_N}.

Summing over y in Y_N and interchanging finite sums gives

    (1/n_N) sum_(y in Y_N) F_N(y)
       <= B(R_N)(D_N+m_N)/n_N
        = O(q_N + sqrt(q_N))
        -> 0.                                             (4)

For defect terms, each p is counted by at most B(R_N) retained centers. For deleted-particle terms, each z is also counted by at most B(R_N) retained centers, irrespective of how close distinct deleted particles may be to one another.

Choose x_N in Y_N with score no larger than the average. For all sufficiently large N its score is less than one. The deleted-particle term is a nonnegative integer, hence it must be exactly zero. Thus X_N-x_N and Y_N-x_N agree throughout the closed ball of radius R_N. Their local defect sum in this ball tends to zero by (4).

The rooted separated configurations Y_N-x_N have a locally weakly convergent subsequence. Its limit is nonempty because it contains the atom at zero. Every limiting particle has zero defect, by nonnegativity of the local defect sums and continuity of the finite-range auxiliary interaction. Geometric rigidity identifies the limit as Q Lambda for a single Q in O(3).

Finally, because R_N tends to infinity and X_N-x_N agrees with Y_N-x_N inside radius R_N, the original configurations have the same local weak limit. No uniform local mass bound for the original uncentered configurations was needed.

## Audit conclusion and integration

The deletion extension is valid. It removes the separation condition from the o(N)-excess theorem and supplies a stronger all-configuration defect/contamination estimate. It supersedes the earlier caution that the supplied proof could only handle separated o(N)-excess sequences: that caution applied to the original single-particle removal-to-infinity argument, whereas the new deletion-and-remainder argument controls the number and spatial influence of the exceptional particles.

The extension concerns robustness to subextensive energy errors in configurations. It does not establish crystallization under arbitrary perturbations of the interaction potential.

The integrated manuscript uses this same plateau cutoff and calls the local distance Delta_R. The original separated-only caution is superseded by Sections 4 and 7 of MANUSCRIPT.md.
