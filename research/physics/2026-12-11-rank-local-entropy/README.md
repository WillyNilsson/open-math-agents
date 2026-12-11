# Rank bounds, local response witnesses, and spectral entropy

**11 December 2026.** This round completes the arbitrary-degree Majorana
response bound, a nearest-neighbor two-body driven witness with an explicit
distance from the density-bilinear orbit, a static six-site transfer with its
same-Hamiltonian Gibbs response, and a bidirectional spectral-counting and
Rényi-entropy framework. The four completed formal packages contain
**20 new proof modules and 279 distinct named declarations**, including
definitions and supporting lemmas. Each package has a clean source rebuild,
an exhaustive axiom audit and a separate internal source review.

The exploratory continuation also proves in writing a static local family
for every even chain length. Its exact response is extensive at fixed finite
temperature in the Gibbs state of the same Hamiltonian. The status and
assumptions of each result are recorded in the [theorem registry](THEOREM_REGISTRY.md).

## External verification of the submitted targets

All three earlier Commons submissions have now passed their original checkers:

| Target | External result | Exact scope |
|---|---|---|
| [PC-3084](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7616782493) | Valid, A/L3, score 1 | The registered all-size `thermalChaosCounterexample`, with byte-identical private assembly and exact registered definitions |
| [PC-253](https://github.com/OpenRSI-Foundation/physics-commons/issues/501#issuecomment-7616151241) | Accepted by Commons as **Checker-accepted**, A/L3, score 4 | Exact minimum syndrome barrier 4 in the specified finite fifteen-bit model |
| [PC-252](https://github.com/OpenRSI-Foundation/physics-commons/issues/503#issuecomment-7616900268) | Accepted by Commons as **Checker-accepted**, A/L3, score 328861 | The submitted finite 27-qubit spectral enclosure [0.327593J, 0.328861J] |

The venue subsequently reported completed literature and reproduction checks
for all three submissions. PC-252 and PC-253 received a final venue decision
with status **Checker-accepted**; PC-3084 awaits the maintainer decision.
These precise statuses do not imply a separately reported expert endorsement.
[Current venue evidence](evidence/venue_status_2026-12-11.json). The finite memory milestones do not establish asymptotic thermal
self-correction. The PC-3084 result concerns its precise registered
small-signal exponential-window condition.

## 1. The full rank-dependent response theorem

For any N>0, any k orthonormal real Majorana directions, the corresponding
phase-normalized Hermitian unitary A, and any density matrix rho,

\[
\boxed{
S_\rho(A)\le\sum_j\|[A,Z_j]\|^2
\le4k\left(2-\frac{k}{N}\right).
}
\]

The state may be singular or nonthermal. The directions need not be local.
The projection rank k is Majorana degree, rather than the matrix rank of A.
The concrete Clifford reflection, projection identities, operator-norm estimate,
and literal half-density response are all derived in Lean.

For a product of r density-parity probes, k=2r and the bound is
`16r(1-r/N)`. For the previously formalized rotated normalized bilinear,
the bound improves from 16 to `16(1-1/N)`, hence 40/3 at N=6. The even-degree
operator-norm saturation construction remains a written result; these four
modules do not claim formal optimality of the regularized trace bound.

[Proof package](sharp_rank/README.md) · [Separate internal review](review_rank.md)

## 2. A local driven protocol and a larger separation

On six sites, apply `XX(0,1)`, `ZZ(1,2)`, `XX(2,3)`, `ZZ(3,4)`, and
`XX(4,5)` in chronological Schrödinger order, each for pi/4. Every generator
is Hermitian, norm one, and parity preserving. Lean proves the actual
matrix-exponential propagator identity

\[
U^\dagger Z_5U=X_0Y_1Y_2Y_3Y_4Y_5.
\]

The collective regularized Z-response is 24 in the maximally mixed state,
and also at every positive temperature in the actual Gibbs state of any
zero-field nearest-neighbor Ising preparation Hamiltonian with arbitrary
real couplings. This preparation Hamiltonian is distinct from the drive.

Combining 24 with the new 40/3 comparison budget proves

\[
\boxed{\|U^\dagger Z_5U-Y\|\ge1-\sqrt5/3\simeq0.254644}
\]

for every member Y of the specified orthogonal density-bilinear orbit.

[Proof package](local_witness/README.md) · [Separate internal review](review_local.md)

## 3. A spectral/entropy framework in both directions

For arbitrary finite normalized weights p_i>=0, including zeros, define

\[
N(x)=\#\{i:p_i>0,-\log p_i\le x\},\qquad
E_\alpha=\frac{\log\sum_i p_i^\alpha}{1-\alpha}.
\]

For 0<alpha<=1/2, A>=0 and real B, Lean proves

\[
N(x)\le e^{A+B\sqrt x}\ (x\ge0)
\Longrightarrow E_\alpha\le2A+2\log2+B^2/\alpha.
\]

It also proves the two-thirds-power version with
`32B^3/(27alpha^2)`, the exact finite Laplace counting identity, and the
Markov converse. For C>=0 and D>0, optimizing an admissible positive index gives

\[
E_\alpha\le C+D/\alpha\ (0<\alpha\le1/2)
\Longrightarrow N(x)\le e^{C+2D+2\sqrt D\sqrt x}.
\]

The resulting equivalence is formalized uniformly over arbitrary families
whose finite dimensions can vary. This completes a conditional mathematical
framework. The spectral estimate for actual interacting-chain dynamics in
the broader PC-5540 direction remains to be proved. The package does not
construct partial traces or derive the required dynamical spectrum.

[Proof package](entropy_bridge/README.md) · [Separate internal review](review_entropy.md)

## 4. A static six-site Hamiltonian, fully formalized

The time-independent nearest-neighbor Hamiltonian is

\[
H=\frac{\sqrt5}{3}(X_0X_1+X_4X_5)
+\frac{2\sqrt2}{3}(Z_1Z_2+Z_3Z_4)+X_2X_3.
\]

Each bond norm is at most one. Lean proves Hermiticity, parity preservation,
and the actual endpoint identity

\[
e^{iH(3\pi/4)}Z_5e^{-iH(3\pi/4)}=X_0Y_1Y_2Y_3Y_4Y_5.
\]

For the actual Gibbs state of this same H, every real beta satisfies

\[
8+16\operatorname{sech}(2|\beta|)\le S_{\rho_\beta}\le24.
\]

The response exceeds 40/3 whenever |beta|<=1/2, covering physical T>=2.
At T=2 it also exceeds 16. The maximally mixed response is exactly 24, and
the formal operator-norm distance from the specified bilinear orbit is at
least `1-sqrt(5)/3`, independent of temperature. The proof connects the
literal 64-by-64 matrix exponential, exact closed commutator, six-dimensional
transfer calculation, actual Gibbs density and response estimates.

[Proof package](static_formal/README.md) ·
[Separate internal review](review_static_formal.md)

## 5. Static local continuation for arbitrary even length

For even N, choose alternating nearest-neighbor XX and ZZ terms with
`g_j=(2/N)sqrt((j+1)(N-1-j))`. Each bond norm is at most one. The exact
Heisenberg evolution at `t=pi N/8` carries the last-site Z to a full-support
Pauli string. In the actual Gibbs state of this same static Hamiltonian,

\[
\boxed{8+4(N-2)\operatorname{sech}(2|\beta|)\le S_{N,\beta}\le4N.}
\]

The lower bound is extensive for every fixed finite beta. For all even
N>=4 and T>=2, it strictly exceeds the density-bilinear budget. At arbitrary
fixed positive temperature, sufficiently long even chains give an explicit
positive distance from that orbit. Transfer takes time proportional to N;
the couplings are engineered and depend on N.

This universal theorem is a complete written argument. Its finite checks
cover 100 exact Pauli commutators and full-matrix evolution/thermal diagnostics
at N=2,4,6,8. The perfect-transfer coupling profile is established prior work
of Christandl et al., explicitly credited in the note.

[Written theorem and proof](static_exploration/STATIC_CHAIN_THEOREM.md) ·
[Separate internal review](review_static_written.md)

### Exact distance and perturbations: further written consequences

Direct Pauli trace orthogonality strengthens the response-based distance
estimate. For the transferred observable at every even N>=4, its operator-norm
distance from the normalized bilinear orbit is exactly sqrt(2). Its distance
from the entire complex quadratic observable space is exactly one. More
generally, its distance from the span of all Majorana monomials of degree
at most d is exactly one whenever d<N. These statements fix the original
Majorana representation.

The finite-matrix Duhamel estimate bounds the change in the evolved observable
under a Hermitian perturbation V by `2|t| ||V||`. At six sites, strict
separation from the full quadratic space persists for `||V||<2/(3pi)`.
The note gives complete written proofs and identifies the size dependence
of this elementary perturbation estimate. These stronger exact distances
and perturbation statements are not yet Lean-formalized.

[Exact distances, robustness proof and remaining questions](EXPLORATORY_NEXT.md)

### Interpretation of both local constructions

A uniform spin rotation maps XX/ZZ to XX/YY, which has a quadratic
Jordan–Wigner description, while mapping the original Z probes to Y probes.
The results exclude the specified original density-bilinear orbit. They do
not establish representation-independent nonintegrability or chaos.
[Detailed interpretation](static_exploration/MODEL_INTERPRETATION.md).

## Reproduction and provenance

All new formal packages use Lean 4.35.0, compiler commit
`eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and Mathlib
`56a005855ea17e0b0958f73ec801ae140b0a1679`. Their complete axiom audits
accept only `propext`, `Classical.choice` and `Quot.sound`. Proof sources
contain no admitted proofs, newly introduced axioms or `native_decide`.

The [reproduction guide](REPRODUCE.md) supplies one aggregate command.
The [earlier-package Actions evidence](evidence/prior_packages_actions.json)
records a successful fresh hosted rebuild of the prior packages and PC-253.
Its scope predates the new modules here. A subsequent [successful hosted
rebuild](https://github.com/WillyNilsson/open-math-agents/actions/runs/48764459537)
compiled this exact source commit, including all 20 new modules and their
279-declaration audits. [Hosted log and receipt](evidence/round6_hosted.json).

Willy Nilsson directed the research and authorized publication. ChatGPT
(GPT-6 Astra Pro, including separate agents of the same model) performed the
mathematics, implementation, formalization and internal reviews. These
reviews are distinct from external refereeing. Literature priority is not
claimed. Original code: Apache-2.0; explanatory text: CC BY 4.0; dependencies
retain their existing licenses.
