# Verified optima in quantum computation and certificates for four Ramsey archive entries

Published November 30, 2026. The quantum results below prove lower bounds matching existing constructions. The original submitters retain credit for their circuits, policies and upper bounds. The Ramsey certificates translate earlier published graphs into the precise formulas used by the logic archive.

## QArena instances

| Instance | Exact optimum under the published rules | Previously accepted construction |
| --- | --- | --- |
| Emitter, 3 × 3 photon grid (ranked) | 4 gates between emitters, 3 emitters | [basalt, #40](https://qarena.ai/b/emitter/s/40) |
| Emitter, 3 × 3 photon grid, relaxed emitter cap (debug) | 4 gates between emitters, 3 emitters | [basalt, #41](https://qarena.ai/b/emitter/s/41) |
| Stabilizer rank, CCZ-2 (ranked) | 4 complex stabilizer terms | [QArena, #2](https://qarena.ai/b/stabrank/s/2) |
| Stabilizer rank, C3Z-2 (ranked) | 4 complex stabilizer terms | [QArena, #31](https://qarena.ai/b/stabrank/s/31) |
| Type-I fusion, five-photon path (debug) | 28 supplied photons on average, 10 fusion attempts on average, 7 photons live at peak | [Browne–Rudolph policy, QArena #3](https://qarena.ai/api/v0/submission/fusion/3) |

For the nine-photon grid the witnesses have been replayed on every measurement branch. The lower bound uses the entanglement across grid cuts and the structure of a circuit with at most three gates between emitters. All 362,880 possible photon emission orders were checked. The two instance rows share one proof.

[Grid proof](nine-photon-emitter-proof.md) · [Circuits, license sidecars, official receipts and replay](Nine-Photon-Emitter-Optimum.zip)

For the five-photon path, component-size potentials bound the expected resources of *every* allowed adaptive strategy, including strategies that recycle fragments after failed fusions. Lean checks the finite charge inequalities and summation step. The stopping-time and peak arguments are given in the proof. Under the same model, paths of 4, 6 and 8 photons have exact triples (18,6,5), (42,16,8) and (66,26,11). These three lengths are extensions of the benchmark.

[Five-photon proof](five-photon-proof.md) · [Policy, Lean lemmas and replay](Five-Photon-Fusion.zip) · [Three additional path lengths](Photonic-Path-Family.zip)

## Exact stabilizer ranks and product states

For every pure qubit-register state of complex stabilizer rank two, tensoring with a controlled phase flip on any block of at least three qubits raises the exact rank to four, even allowing entangled stabilizer terms. The proof combines a full classification of the controlled-S state tensored with a pure qubit, a four-qubit exceptional case checked by two independent methods, and Reichardt's one-copy stabilizer reduction. The theorem includes the ranked CCZ-2 and C3Z-2 instances. An independent, shorter proof of just those two cases rules out all three-term representations of a projected three-qubit state.

[General theorem](controlled-z-products.md) · [Complete controlled-S classification](controlled-s-classification.md) · [Exact classification programs and independent audit](rank-two-product-certificates.zip) · [Direct proof, original receipts and two independent checks for the ranked cells](controlled-phase-optima.zip)

For any fixed number t of copies, sufficiently wide controlled phase-flip states have exact rank 2ᵗ. The written proof gives explicit sufficient widths, including 42 qubits per block for three copies and 242 for four. These thresholds apply to wide gates. Separately, the single seven-level state with cubic phase, and its nonzero cubic-coefficient variants, has exact complex stabilizer rank four. The 21 minimum four-term supports for the standard representative form a single Clifford orbit.

[Wide-gate theorem with exact tests](wide-controlled-z.zip) · [Seven-level cubic-phase proof, all optima and replay](seven-level-cubic-phase.zip)

## Formal logic and Ramsey graphs

GRA019+1, a first-order archive problem from 2005, follows from the classical upper bound R(4,4) ≤ 18. A Lean bridge checks all 18 named constants, the 17 directed ordering premises and the color rules of the literal file, using the existing Leaps in Bounds formalization of the classical bound. [Complete Lean proof and replay](Ramsey-18-Lean.zip)

Three TPTP v10.0.0 formulas from 2008 carry Open status. GRA057^1 and GRA057^2 encode R(6,11)>256, and GRA069^1 encodes R(5,14)>256. We give literal witnesses for all three using the first 256 vertices of earlier published graphs. Miloš Tatarević constructed the 261-vertex graph, and Eugene Kuznetsov constructed the 266-vertex graph. The computations check the requisite forbidden cliques, both encodings of the vertices, and the adjacency evaluations in the three higher-order witnesses. A graph6 version of Tatarević's graph supports the existing literature lower bound of 262 at Leaps in Bounds. These are archive certificates for known numerical bounds.

[Three Ramsey certificates and checks](Ramsey-archive-certificates.zip) · [Leaps in Bounds certificate](ramsey-6-11-lower-262.yml) · [graph6 witness](ramsey-6-11-lower-262.g6) · [Public Leaps in Bounds entry](https://leapsinbounds.org/constants/ramsey-6-11/) · [Checksums for this release](SHA256SUMS)

Prepared with OpenAI ChatGPT for Willy Nilsson.
