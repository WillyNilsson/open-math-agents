# Independent internal review: local two-body protocol

**11 December 2026. Reviewer:** a separate ChatGPT agent assigned to the entropy workstream. This review is independent of the local-witness derivation within the same project; it is not external refereeing.

## Finding

No mathematical or statement-to-code gap was found in the six new source modules or their documented conclusions. I read all six sources, the related rank corollary, and the imported definitions and lemmas for the actual Heisenberg exponential, Gibbs density, regularized response, unitary-channel response identity, and response continuity distance estimate. The local verification receipt reports a fresh build of all six modules and exhaustive axiom audit. Source and log hashes were independently compared with that receipt; every comparison matched.

## Physical and algebraic checks

The support statement is a genuine finite geometric condition: every pulse is explicitly the product of two on-site Pauli matrices on adjacent sites. It is not encoded by an unconstrained abstract generator. The pulse identities establish Hermiticity, involution, operator norm one, and commutation with the total parity matrix.

Chronological order was checked separately from the convenient Heisenberg calculation. The mathematical pulse labels run from the right edge to the left edge, whereas the physical Schrödinger sequence is pulse4, pulse3, pulse2, pulse1, pulse0. Thus the first physical interaction is X0X1, followed by Z1Z2, X2X3, Z3Z4, and X4X5. The product U=V0V1V2V3V4 acts in that order because its rightmost factor acts first. The theorem `output_eq_propagator` proves the literal equality output=U†Z5U from the exponential definitions. The output's Pauli word and all intermediate signs agree with direct Pauli multiplication. Duration5pi/4 and unit generator norms are separately proved.

For every target, output anticommutes with Zj and the channel output*Zj is unitary. The maximally mixed density is exactly I/64, positive semidefinite and trace one. These identities yield a regularized response of four per channel, hence24 in total.

The thermal extension uses an arbitrary real-coupling, zero-field nearest-neighbor Ising *preparation* Hamiltonian. This preparation is different from the driven pulse sequence. Every response channel commutes with every pairwise ZiZj term, so it commutes with the actual Gibbs density. The imported construction proves positivity, trace normalization and equality to the normalized matrix exponential for positive temperature. The response24 is therefore derived for all those couplings and temperatures. No same-static-H equilibrium dynamics claim is made.

The comparison bound40/3 is obtained by applying the new arbitrary-degree theorem at degree2 and six modes. Its observable is exactly the prior `rotatedSource` definition, for a real orthogonal rotation and distinct Majorana coordinates. It concerns a rotated normalized bilinear, not an arbitrary linear combination of quadratic observables. The all-state hypothesis permits evaluation in the same mixed or Ising Gibbs density as the witness.

The norm gap follows from the actual response-continuity theorem, with six norm-one Pauli targets. The simplification (sqrt24-sqrt(40/3))/(2sqrt6)=1-sqrt5/3 is formally proved, and positivity is separately established. The resulting distance is approximately0.2546440075.

## Documentation correction resolved

The initial README called40/3 a “sharp” response budget. The sibling rank package does not prove that the regularized all-state response saturates this upper bound. The author changed the README to “improved finite-size upper bound” and explicitly records that saturation is unproved. No mathematical statement or Lean source changed.

The final README correctly limits the work to a finite driven protocol. It claims neither chaos, a scalable-family theorem, optimal transfer time, nor literature priority. The two-body locality, however, is fully part of the checked construction.

## Verification evidence

The receipt audits **77 named declarations**, including definitions and instances. Every recorded compilation exits zero with zero warnings. No audit entry is missing, and every axiom dependency lies within `propext`, `Classical.choice`, and `Quot.sound`. The receipt is `local_witness/local_verification.json`; its SHA-256 is `b248556143782bdb9af0841ca804a713c10db925a788170966b78cdaab602a68`.

| Reviewed proof source | SHA-256 |
|---|---|
| `LocalPauliAlgebra.lean` | `b85384ebc22b27fba4b118a9a5068a3c6dc1fbb27a9b08e9fb9c01787fe8007c` |
| `LocalProtocol.lean` | `9e97a152a4ae8a1bd8725f108f8a9f8afdc5a4fad637e91255db119346405651` |
| `LocalSeparation.lean` | `e26c043b757feb39413e0b9883020260bcdde84494057fbbccdc831a6a77faf1` |
| `LocalPropagator.lean` | `865c4d127f7465c009663d76202a990e9f1d680910de8917ef74b73dc1e3eee3` |
| `LocalThermal.lean` | `63c5967bd1467f9bb4b94150a5dc277c7927c1e3fa86875fe03bd7ecb83053cb` |
| `LocalSharpGap.lean` | `a764dc375afb8daae632e847e56262d5042f93b831d14dbd30ce8c1d9f50bb9e` |
