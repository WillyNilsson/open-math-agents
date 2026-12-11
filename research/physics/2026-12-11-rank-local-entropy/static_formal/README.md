# A bounded static two-body chain with a certified thermal response gap

**11 December 2026.** This package formalizes a fixed six-site, time-independent, nearest-neighbor Hamiltonian. Its actual matrix-exponential evolution carries a single-site Z observable into an extended Pauli string at a known exact time. In the Gibbs state of that same Hamiltonian, the collective regularized response exceeds the universal upper bound for the specified original Majorana-bilinear density orbit.

## Physical theorem

On sites 0 through 5, define

\[
H=\frac{\sqrt5}{3}(X_0X_1+X_4X_5)
 +\frac{2\sqrt2}{3}(Z_1Z_2+Z_3Z_4)+X_2X_3.
\]

Every term acts on adjacent sites and has operator norm at most one. Lean proves Hermiticity and preservation of total fermion parity. For the actual Heisenberg matrix-exponential evolution,

\[
\boxed{e^{iHt_*}Z_5e^{-iHt_*}=X_0Y_1Y_2Y_3Y_4Y_5,
\qquad t_*=\frac{3\pi}{4}.}
\]

Write this evolved observable as \(A(t_*)\). Let

\[
\rho_\beta=\frac{e^{-\beta H}}{\operatorname{Tr}e^{-\beta H}},\qquad
S_{\rho_\beta}(A)=\sum_{j=0}^5\operatorname{Re}\operatorname{Tr}
\bigl(\sqrt{\rho_\beta}[A,Z_j]^\dagger\sqrt{\rho_\beta}[A,Z_j]\bigr).
\]

For every real inverse temperature \(\beta\), the formally checked bounds are

\[
\boxed{8+16\operatorname{sech}(2|\beta|)
\le S_{\rho_\beta}(A(t_*))\le24.}
\]

The density is the actual normalized exponential of the same static Hamiltonian that generates the evolution. Its positivity and trace-one properties are derived. The first two channels have response exactly four; the remaining four use the general thermal-unitary inequality from the preceding formal package.

Every member \(Y\) of the specified orthogonally rotated normalized Majorana-bilinear orbit satisfies the all-state bound \(S_\rho(Y)\le40/3\). Lean proves that the actual static response exceeds this threshold whenever \(|\beta|\le1/2\). At positive temperature, this includes every \(T\ge2\) in the displayed local-energy units. At \(T=2\), the response even exceeds the older upper bound sixteen. Its displayed lower estimate is \(8+16/\cosh1\), approximately 18.37.

In the maximally mixed state, the response of the exact static evolution is 24. The previously checked continuity theorem and improved finite-size budget also give the temperature-independent operator-norm separation

\[
\boxed{\|A(t_*)-Y\|\ge1-\frac{\sqrt5}{3}\simeq0.2546440075.}
\]

A separate temperature-dependent distance estimate follows directly from the same-H Gibbs lower bound. Both versions are formalized with the literal `timeEvolution staticHamiltonian (onSite 6 5 pauliZ) (3*pi/4)` expression in `StaticMain.lean`.

## Exact matrix-exponential proof

The five adjacent-edge generators close under commutation on six explicit Pauli strings. The first string is \(Z_5\); the last is \(X_0Y_1Y_2Y_3Y_4Y_5\). A phase and binomial-weight change of basis converts this adjoint action into an integer-weight spin-5/2 chain. Its six-by-six matrix has off-diagonal entries `1,2,3,4,5` and the reverse entries `5,4,3,2,1`.

The proof supplies a literal integer Krawtchouk diagonalizing matrix, verifies its inverse, and evaluates the actual six-dimensional matrix exponential at the transfer time. The existing general closed-commutator theorem then lifts that matrix exponential to the actual 64-by-64 Heisenberg evolution. This connects the Pauli algebra, transfer calculation, and Gibbs response without assuming the desired endpoint identity.

## Dependence on the original observable family

The comparison class uses the original physical on-site Z probes and original Jordan–Wigner Majorana coordinates. A uniform pi/2 spin rotation about X sends the alternating XX/ZZ interactions to alternating XX/YY interactions, which admit a quadratic Jordan–Wigner description in the rotated basis. Under that same rotation the original Z probes become Y probes, outside the specified density-probe family.

Accordingly, this is a separation from the explicitly fixed original density/bilinear orbit. It is not a proof of representation-independent nonintegrability or chaos. It neither contradicts the rank budget nor establishes a general many-body scrambling criterion. The formal norm gap in this package concerns the specified bilinear orbit. A separate written extension studies distance from the entire quadratic operator space.

The formal result concerns six sites. The related general-size static construction is a separate written exploratory result; no all-size Lean theorem is claimed in this package. No literature-priority claim is made.

## Proof map

| Source | Formal content |
|---|---|
| `SpinFiveTransfer.lean` | Literal integer matrix, Krawtchouk diagonalization, exact exponential endpoint row |
| `StaticClosure.lean` | All generator/stage commutators, actual Hamiltonian and scaled Pauli family |
| `StaticProperties.lean` | Actual local couplings, their norm bounds, Hermiticity and parity |
| `StaticEvolution.lean` | Scaling identities, closed commutator, literal static Heisenberg transfer |
| `StaticThermal.lean` | Same-H Gibbs state, channel bounds, collective lower bound, thermal gap |
| `StaticMain.lean` | Combined physical timeEvolution/Gibbs statements and explicit orbit distance |

## Reproduction

Use Lean 4.35.0, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and Mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. Rebuild the old public prerequisites, the previous round's `rank_formal` and `thermal_matrix` packages, and this round's `sharp_rank` and `local_witness` packages. Then run:

```bash
python3 verify_static_witness.py \
  --lean-binary /absolute/path/to/lean \
  --mathlib-root /absolute/path/to/mathlib \
  --include /absolute/path/to/prerequisite/lib/lean \
  --include /absolute/path/to/rank_formal/build/lib/lean \
  --include /absolute/path/to/thermal_matrix/build/lib/lean \
  --include /absolute/path/to/sharp_rank/build/lib/lean \
  --include /absolute/path/to/local_witness/build/lib/lean
```

The runner enforces the pinned tools and frozen source hashes, clears its own generated build directory, rebuilds all six modules, generates an exhaustive `#print axioms` inventory, and checks every new declaration against `propext`, `Classical.choice`, and `Quot.sound`. It rejects admitted proofs, new axioms, `native_decide`, source drift, and missing audit entries. The final receipt is `static_verification.json`; complete logs are in `logs/`. Scratch experiments and prior failed compilation attempts are not proof sources and are excluded from the manifest.

**Attribution:** Willy Nilsson directed the research. ChatGPT (GPT-6 Astra Pro, including separate internal agents) performed the mathematics, formalization, implementation, and internal reviews. Code is Apache-2.0; original explanatory text is CC BY 4.0; dependencies retain their existing licenses.
