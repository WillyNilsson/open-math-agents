# A local two-body protocol beyond the quadratic response budget

**11 December 2026.** This package completes a six-qubit construction in Lean. Five bounded, nearest-neighbor, two-body pulses transform a single-site Z observable into a Pauli string whose collective regularized response is exactly **24**. The improved finite-size upper bound for every orthogonally rotated normalized Majorana bilinear is **40/3**, obtained from the arbitrary-rank theorem. The resulting operator-norm separation is at least

\[
1-\frac{\sqrt5}{3}\simeq0.2546440075.
\]

The dynamics and response are derived from actual complex matrices, matrix exponentials, and density matrices. No desired transfer or response identity is assumed as a premise.

## Physical protocol and chronological order

Label the six sites 0 through 5. Apply these Hamiltonians in the listed chronological Schrödinger order, each for a duration \(\pi/4\):

| Stage | Hamiltonian | Support |
|---|---|---|
| 1 | \(X_0X_1\) | Neighboring sites 0,1 |
| 2 | \(Z_1Z_2\) | Neighboring sites 1,2 |
| 3 | \(X_2X_3\) | Neighboring sites 2,3 |
| 4 | \(Z_3Z_4\) | Neighboring sites 3,4 |
| 5 | \(X_4X_5\) | Neighboring sites 4,5 |

Every generator is Hermitian, has operator norm one, and commutes with total fermion parity. The total duration is \(5\pi/4\). Only one edge is driven at a time.

The Lean `pulse` indices run in the reverse order, 4,3,2,1,0, because the convenient Heisenberg calculation starts at the rightmost edge. With \(V_p=\exp[-i(\pi/4)H_p]\), the actual Schrödinger propagator is

\[
U=V_0V_1V_2V_3V_4.
\]

Lean proves \(U^\dagger U=I\), parity preservation, and

\[
A=U^\dagger Z_5U=X_0Y_1Y_2Y_3Y_4Y_5.
\]

The exact Heisenberg stages, with identity factors suppressed, are
\(Z_5\), \(X_4Y_5\), \(-Z_3Y_4Y_5\), \(-X_2Y_3Y_4Y_5\), \(Z_1Y_2Y_3Y_4Y_5\), and finally \(X_0Y_1Y_2Y_3Y_4Y_5\).

## Exact thermal response

For a density matrix \(\rho\), define

\[
S_\rho(A)=\sum_{j=0}^{5}\operatorname{Re}\operatorname{Tr}
\bigl(\sqrt\rho[A,Z_j]^\dagger\sqrt\rho[A,Z_j]\bigr).
\]

The maximally mixed density \(I/64\) gives four in every channel, hence \(S_\rho(A)=24\). The theorem extends to every positive-temperature Gibbs preparation of an arbitrary zero-field nearest-neighbor Ising Hamiltonian:

\[
H_{\rm prep}=\sum_{e=0}^{4}w_eZ_eZ_{e+1},\qquad
\rho=\frac{e^{-H_{\rm prep}/T}}{\operatorname{Tr}e^{-H_{\rm prep}/T}},
\quad w_e\in\mathbb R,\ T>0.
\]

Each channel \(AZ_j\) is unitary and commutes with this preparation Hamiltonian. Lean derives the normalized matrix-exponential density and proves the exact response **24**, for all those couplings and temperatures. The preparation Hamiltonian and the driven pulse sequence have different roles. No equilibrium claim is made for a single static Hamiltonian generating the full protocol.

## Quantitative separation

For every real orthogonal Majorana rotation \(R\) and every pair of distinct Majorana coordinates \(a,b\), let \(Y=\mathrm{rotatedSource}(R,a,b)\) be the corresponding normalized bilinear. The sibling `sharp_rank` package proves the all-state budget

\[
S_\rho(Y)\le16(1-1/N).
\]

At \(N=6\), the bound is \(40/3\). Combining it with the previously proved response continuity inequality gives

\[
\|A-Y\|\ge\frac{\sqrt{24}-\sqrt{40/3}}{2\sqrt6}
=1-\frac{\sqrt5}{3}>0.
\]

This applies to the whole orthogonal bilinear orbit, including the formally covered constant quadratic evolutions of density observables. It does not assert a distance from arbitrary quadratic linear combinations. The older budget 16 and its weaker gap are retained as separately verified intermediate consequences.

## Dependence on the chosen physical probes

The separation is relative to the original on-site Z probes and their original Jordan–Wigner Majorana coordinates. A uniform spin rotation by pi/2 about X sends the alternating XX/ZZ generators to alternating XX/YY generators, which admit a quadratic Jordan–Wigner description in the rotated basis. Under the same rotation, the original Z probes become Y probes and are no longer the specified density-probe family. Thus this construction does not establish representation-independent nonintegrability or chaos. Its verified content is the exact dynamics, thermal response, and positive separation from the explicitly fixed original observable orbit.

## Proof map

| Source | Content |
|---|---|
| `LocalPauliAlgebra.lean` | One-qubit identities and exact on-site/tensor translation |
| `LocalProtocol.lean` | Adjacent generators, norms, stages, and actual exponential transfer |
| `LocalSeparation.lean` | Parity, maximally mixed density, response 24, orbit exclusion |
| `LocalPropagator.lean` | Physical pulse product, unitarity, chronological convention |
| `LocalThermal.lean` | Actual local Ising Gibbs preparation at arbitrary positive temperature |
| `LocalSharpGap.lean` | Cross-package improved 40/3 budget and explicit positive norm gap |

This is a finite construction with controlled driving. No chaos theorem, optimal transfer-time claim, or scalable-family formalization is claimed. Saturation of the regularized all-state response bound is unproved. The exact pulse construction and the sharpened separation are internally verified mathematical results; literature priority has not been established.

## Reproduction

Use Lean **4.35.0**, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and Mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`. Rebuild the public PC-3084 prerequisite modules, the three prior `rank_formal` modules, and this round's sibling `sharp_rank` modules first. Then run:

```bash
python3 verify_local_witness.py \
  --lean-binary /absolute/path/to/lean \
  --mathlib-root /absolute/path/to/mathlib \
  --include /absolute/path/to/prerequisite/lib/lean \
  --include /absolute/path/to/rank_formal/build/lib/lean \
  --include /absolute/path/to/sharp_rank/build/lib/lean
```

The runner checks the pinned versions and frozen source hashes, clears its own generated build directory, compiles all six new modules, and generates an exhaustive `#print axioms` audit. It rejects admitted proofs, new axioms, `native_decide`, missing audits, and dependencies outside `propext`, `Classical.choice`, and `Quot.sound`. The receipt is `local_verification.json`; complete logs are in `logs/`. Generated `.olean` files are reproducible build products.

**Attribution:** Willy Nilsson directed the research. ChatGPT (GPT-6 Astra Pro, including separate internal agents) performed the mathematics, formalization, implementation, and internal review. Original code is Apache-2.0; original explanatory text is CC BY 4.0; dependencies retain their existing licenses.
