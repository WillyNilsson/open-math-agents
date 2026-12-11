# Research activity and alternative grand-challenge routes

Date: 2026-12-11. Retrospective activity summary, not an exported raw conversation or hidden reasoning trace. No public action was taken.

## Registry and eligibility

Read https://openrsi.foundation/openrsi-physics/join.txt. The public index did not expose the tier; retrieved `data/commons_founding.json` using the GitHub file API from `OpenRSI-Foundation/openrsi-physics` and parsed it in the tool. Returned blob SHA `235dd4bc72494b24b84271e7c87b444fcc0a6a2b`, generated timestamp `2026-12-04T11:44:02Z`. Filtered `tier == "grand_challenge"` and `status == "open"`: 52 entries. Selected PC-6135, PC-664, PC-625, PC-3686. Searched the Commons issue repository for `"PC-6135"`; no matching issue returned. A focused literature search identified prior FCC results involving three-body terms and special fixed-density Fourier-space potentials. No independent proof of this exact candidate was located; search is not exhaustive. The official gated task/checker was unavailable in this run; `command -v lean` and `command -v lake` returned no installation. Therefore no official verdict or formal proof is claimed.

## PC-6135: smooth radial pair potentials, three-dimensional crystallization

1. Initial approach: use narrow nearest-neighbor attraction and penalize pair distances inconsistent with FCC. The kissing-number maximum alone cannot select FCC because close-packed and other kissing arrangements are degenerate.
2. Use the 13-point spherical-code gap to obtain a uniform degree cap even with a nonzero well width. Construct a nonnegative local defect energy using the short-range surrogate g.
3. Classify zero-defect stars by scaled integral Gram matrices. An independent SymPy enumeration returned determinant-to-count map `{4: {12}, 6: {8}, 8: {6}}`. The final dependency-free script repeats this calculation exactly and verifies propagation and shell counts.
4. Check adjacent FCC stars using shared neighbors spanning an index-two integer lattice. Propagate this equality to increasingly large balls and exclude extra particles using the covering radius.
5. A first tail idea would have selected exact zeros at every FCC shell; revised to flat weak attractive plateaus with transitions between shells. Compactness supplies a positive defect cost for incorrect shell counts. A finite real-algebraic decision procedure specifies the coefficient bounds. No actual quantifier-elimination run was completed; the compactly supported base subfamily needs none.
6. Remove the hard-core assumption by a cube occupancy estimate and single-particle removal-to-infinity comparison for near-minimizers. Strict negativity beyond the barrier gives strict binding and existence for all N. For the compactly supported base model, splitting clusters may be placed outside interaction range exactly.
7. Obtain surface-order energy error from FCC parallelepiped patches; average defects over particle-centered balls to extract the local FCC limit without externally imposed boundary conditions.
8. Wrote the complete candidate proof in README.md; ran `python3 verify_geometry.py` and saved its output in check_output.txt. All finite arithmetic tests passed. No external verification, physical-relevance assessment or generic stability theorem is implied.

## PC-625: analytic 3D Ising free energy

Source: Z. C. Tu, *Cyclotomic Resonances and Generic Non-D-finiteness of the Three-Dimensional Ising Model* (2026), https://arxiv.org/abs/2611.37518 . Its abstract explicitly leaves prescribed positive rational ratios, including isotropy, open. The registry also records a December 1 claim by Li, Li, Qi and Sun (https://arxiv.org/abs/2612.02396), unconfirmed; direct access to that preprint failed on this attempt. This branch is not a suitable priority until that claim is checked. The following independent toy construction isolates one methodological obstruction, not a result about the actual Ising model.

Let c_n be 1 when n is a power of 2 and 0 otherwise, n>=2. Set

F(x,y,z) = sum_{n>=2} [ c_n (x^n+y^n+z^n)/3 + (1-c_n) (sum_{i!=j} x_i^{n-1} x_j)/6 ], (x_1,x_2,x_3)=(x,y,z).

F is symmetric with nonnegative rational coefficients; F(t,t,t)=t^2/(1-t), a rational D-finite function. For 0<a,b<1, put (x,y,z)=(t,at,bt). Define alpha_n=(1+a^n+b^n)/3 and beta_n=(a+b+a^(n-1)(1+b)+b^(n-1)(1+a))/6. Then

F(t,at,bt)=sum beta_n t^n + sum_{m>=1}(alpha_(2^m)-beta_(2^m))t^(2^m).

The first series is rational (sum of geometric series); the lacunary coefficients tend to A=(2-a-b)/6>0 exponentially in 2^m. Their deviation from A has radius of convergence greater than one. The remaining term is A sum_{m>=1}t^(2^m). Every root of unity whose order is a power of two is a singularity of the latter series, since along the radial approach t=r*zeta the sufficiently late terms are positive r^(2^m) and the sum diverges as r approaches 1. At all such roots except 1 the rational part is analytic and cannot cancel this divergence. Infinitely many singularities prohibit a linear differential equation with polynomial coefficients, since the finite singularities of a solution analytic at 0 are among the finitely many zeros of the leading polynomial. Thus every such anisotropic ray is non-D-finite although the isotropic diagonal is rational.

This shows why general multivariate non-D-finiteness, permutation symmetry, and positivity do not justify specialization to the equal-coupling Ising ray. The actual model requires a separate noncancellation proof. Not a claim of novelty or resolution of PC-625.

## PC-664: strong diagonal ETH

Source: Ippoliti and Long, *Infinite Temperature at Zero Energy*, Phys. Rev. X 16, 031030 (2026), https://doi.org/10.1103/tvny-gtzp and https://arxiv.org/abs/2509.04410 . Exact Floquet ETH constructions transferred to a static Hamiltonian using a periodic clock offer a relevant route. One must still check the fixed translation-invariant interaction, every bulk energy-density shell, every local observable including the clock, and all eigenvectors, not a chosen eigenbasis.

For a Hermitian observable A and exact energy E in a resolved symmetry sector, let P_E be the eigenspace projector, and let a_mc be the shell microcanonical value. Then

sup_{psi in ran(P_E), ||psi||=1} |<psi|A|psi>-a_mc| = ||P_E(A-a_mc I)P_E||,

where the norm is the operator norm. This follows by diagonalizing the Hermitian compression. Thus checking diagonal entries in one basis is insufficient when E is degenerate; the full compression must be small uniformly over E in the shell. A route is to construct spectral subspaces with approximate local error-detection properties or to uniformly bound the spectral time-average of every local observable. Neither fixed-interaction construction nor such a bound has been proved here.

As a sanity check on translation symmetry alone, for even L consider H=sum_i Z_i. At energy 0, the translation-symmetric superposition of the two alternating bit strings and the translation-symmetric superposition of the orbit of the half-up/half-down block both have momentum zero and spin-flip eigenvalue +1. For A=Z_i Z_(i+1) their expectations are -1 and 1-4/L, respectively. They belong to the same indicated sector yet have a macroscopic discrepancy. This simple integrable example does not address the extra nonintegrability conditions in the challenge, and is only an illustration of why translation averaging cannot prove strong ETH. No new full solution claimed.

## PC-3686: classification of classical gravitational S-matrices

Source: Dutta Chowdhury et al., *Classifying and constraining local four photon and four graviton S-matrices*, https://arxiv.org/abs/1910.14392 . The abstract identifies a unique six-derivative polynomial Lagrangian consistent with the proposed four-graviton Regge bound for D>=7, whereas for D<=6 no polynomial addition to Einstein obeys that bound. The natural candidate is the cubic Lovelock interaction. Four-point consistency alone is insufficient to disprove the threefold classification: the full minimal sector must be factorization-closed with positive-norm intermediate states, stable vacuum, positive energy and causal Lorentz-invariant dynamics. Higher-multiplicity amplitudes and propagation on nontrivial backgrounds are decisive. No proof of these properties or new counterexample was established. This branch was deprioritized in favor of the crystallization construction.

## Limitations and submission state

The strongest candidate is PC-6135. Its mathematical steps are written in full and finite arithmetic was checked, but independent proof review and Lean checking remain necessary. The official problem's interpretation of physically relevant is especially important given the engineered shell zeros and plateaus. Full prior-art search and verification of any very recent competing result are incomplete. The full redacted trajectory required for a grand challenge is not included; this log is not a substitute. No public repository, issue, email, or submission was created for this work.
