# Independent internal review: static six-site transfer and same-Hamiltonian Gibbs response

**11 December 2026. Reviewer:** a separate ChatGPT agent from the package's author. Willy Nilsson directed the research. This is an internal mathematical and formal-statement review, not external referee acceptance.

**Finding:** no mathematical gap or mismatch between the claimed physical quantities and the formal statements was found. The six frozen proof sources, combined physical statements, reproduction runner, final fresh-build receipt, and exhaustive axiom audit have been reviewed. Source, log, and compiled-output hashes were independently compared with the receipt and all matched.

## Scope and physical definitions

The construction acts on the actual six-qubit Hilbert space, of dimension 64. Its five generators are the adjacent physical Pauli products XX, ZZ, XX, ZZ, XX along the chain, with real couplings sqrt(5)/3, 2sqrt(2)/3, 1, 2sqrt(2)/3, sqrt(5)/3. The code indexes these generators from the right edge; the symmetric coupling profile makes this the same Hamiltonian as the usual left-to-right description.

Each generator's nearest-neighbor support, Hermiticity, square equal to the identity, L2 operator norm one, and preservation of total Z parity are established in the imported local-witness package. The new properties module proves that each scaled local term has norm at most one, and that the actual static sum is Hermitian and parity preserving. Relevant norm statements consistently use `Matrix.Norms.L2Operator`.

The initial observable is the literal last-site Pauli Z. `timeEvolution` is the previously proved finite-matrix expression exp(+itH) A exp(-itH), not an assumed solution of an abstract transport equation. I read that definition and the full imported closed-commutator exponential identity.

## Closed commutators and exact transfer

The closure module proves all 30 commutators between the five actual Pauli generators and the six displayed Pauli strings. I independently checked the forward and backward signs: the forward commutator is -2i times the next string and the backward one is +2i times the preceding string. The displayed signs of the intermediate strings are consistent with the ordered Pauli products.

The scaled basis multiplies those strings by 1, -i sqrt(5), -sqrt(10), i sqrt(10), sqrt(5), -i. In this basis the adjoint action of the physical Hamiltonian is (2/3) times the literal six-dimensional integer matrix `integerChain`. Its first off-diagonal row entry is one; the next lower entry is five. This orientation agrees with the row-vector convention used by the imported closed-commutator evolution theorem.

The transfer module proves the literal Krawtchouk matrix square equals 32 times the identity and uses its explicit inverse for the similarity diagonalization. No orthogonality or unitarity of this non-normalized change of basis is assumed. The diagonal eigenvalues are 5, 3, 1, -1, -3, -5. Exact scalar exponential identities at pi/2 prove the transfer matrix's endpoint row has value i at column five and zero elsewhere.

At the physical time 3pi/4, the factors (2/3) and the sign in the closed-commutator convention produce exactly that pi/2 transfer exponential. Its endpoint coefficient i multiplies the final scaled string -i times the output, leaving positive output. Thus the advertised final Pauli string is X0 Y1 Y2 Y3 Y4 Y5, with no missing minus sign.

## Actual equilibrium state and response

`staticDensity beta` is explicitly the normalized exponential exp(-beta H)/tr exp(-beta H) of the very same static Hamiltonian generating the transfer. Positivity and trace one are derived from that construction. The beta parameter is inverse temperature in the fixed local energy units; beta=1/2 corresponds to temperature two. The formal Gibbs statements also cover negative real beta, which is mathematically valid for this finite-dimensional bounded spectrum.

The final output anticommutes with each physical Zj. Each commutator therefore equals twice `output * Zj`, and that product is a unitary channel. It is anti-Hermitian, which creates no problem because the imported thermal inequality requires unitarity rather than Hermiticity.

I checked the exact channel commutators. The first two channels commute with H. For each other channel, only the first physical XX edge and the XX edge on that channel's site pair can contribute. Their commutator norm is at most four, by the already established unit local-term bounds. The proof uses the actual matrix commutator norm and does not assume a spectral bandwidth constraint.

The imported Gibbs unitary theorem bounds each channel affinity below by sech(|beta| times its commutator norm divided by two) and above by one. The first two affinities consequently equal one. Each of the other four is at least sech(2|beta|). Since each physical response term equals four times its affinity, this gives

\[
8+16\operatorname{sech}(2|\beta|)\le S_{\rho_\beta}(A)\le24.
\]

The factors eight and sixteen are correct. At beta zero, the two bounds coincide and give exactly 24.

## Comparison class and operator-norm separation

The comparison class is the existing `rotatedSource` definition: a normalized bilinear formed from two distinct coordinates of a real orthogonal Majorana frame, in the specified original Jordan-Wigner representation. The rank package proves the response upper bound 40/3 for this class in every positive semidefinite trace-one state. It therefore applies to the very same static Gibbs state used above.

For |beta|<=1/2, the elementary estimate cosh(1)<2 makes the lower response strictly greater than sixteen, and hence strictly greater than 40/3. The positivity and non-equality statements therefore use a strict established margin.

The displayed thermal distance expression follows from the previously proved response-continuity estimate with six norm-one Pauli probes. Its denominator is 2sqrt(6), as required by that estimate. The all-beta distance inequality is valid even when its lower bound is negative; positivity is separately proved under |beta|<=1/2. This separation is from the stated normalized-bilinear orbit, not from arbitrary sums of quadratic operators.

The aggregate module also proves a stronger temperature-independent norm separation. The exact static evolved observable equals the output of the already checked local protocol. In the maximally mixed state that output has response 24, so the rank comparison and continuity estimate give

\[
\|e^{iHt_*}Z_5e^{-iHt_*}-Y\|\ge1-\frac{\sqrt5}{3}\simeq0.2546440075.
\]

This operator norm has no state parameter. Deriving its lower bound using the mixed state therefore establishes the operator distance regardless of the equilibrium temperature. The same-H Gibbs response inequality remains a separate statement about the physical thermal state. The formal wrapper statements contain the literal static `timeEvolution` expression in each case, so the exact-transfer bridge is part of the dependency graph.

## Interpretation and limits

A uniform spin rotation by pi/2 about the X axis maps the XX/ZZ generators to XX/YY generators, while mapping the original physical Z probes to Y probes up to sign. The rotated Hamiltonian is quadratic in an appropriate standard Jordan-Wigner representation. Consequently this construction does not establish chaos or representation-independent nonintegrability. Its precise result is large response and quantitative separation for the fixed original physical density observables and their specified bilinear comparison orbit.

The exact transfer mechanism is an engineered solvable chain. The formal package concerns six sites. The separate arbitrary-even-size written proof and finite numerical diagnostics have their own review and do not acquire a universal Lean verification from this finite package.

## Verification evidence

The six frozen proof-source hashes were independently compared with `source_manifest.json`, and all matched. A separate scan found 67 named declarations, including definitions and instances, across those modules. No source contains an admitted proof, a new axiom, `native_decide`, or a residual debug `trace_state`. The reproduction script was read in full: it uses an exact source allowlist, checks the toolchain and source hashes, removes its own previous build directory, generates an audit for every declaration, checks the complete audit output, and checks source immutability after compiling. Its Lean import path contains the new build plus explicit prerequisite builds and Mathlib; it does not fall back to this package's source-folder compilation products.

The completed receipt reports a fresh build using Lean 4.35.0, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. All six proof modules and the generated audit module exited successfully with zero warnings. The six proof-module logs are empty. The audit log contains the expected 67 declaration reports. I independently parsed that log and confirmed that every declaration is present and that its dependencies are confined to `propext`, `Classical.choice`, and `Quot.sound`; there are no unexpected axioms. I checked all seven source hashes, all seven log hashes, and all seven compiled-output hashes against the final receipt.

This is inspection and validation of the package's fresh-build evidence, together with an independent source review. It does not claim a second separate compiler run by this reviewer, an arbitrary-size Lean theorem, or external acceptance.

- `static_verification.json` SHA-256: `cb47a74a6a7d5dd8edb973039218ef58c6a15f76feef8aadc95fcaec222eb019`.
- `source_manifest.json` SHA-256: `dadce327d0af55142daf161cd2e37be3cc583fa494af10534da896c420c33a79`.

| Reviewed proof source | SHA-256 |
|---|---|
| `SpinFiveTransfer.lean` | `5249fbb761b70a718f84e10affe93a4980b9469ff51039325c98f41d9d975121` |
| `StaticClosure.lean` | `192912939348fae80c35fc0f0aaf117e1c530748ef7713b905377e392b3b1176` |
| `StaticProperties.lean` | `5bccafcc4a3c5f4d598f65a873ced2f469965c1ce7b7adf97b73836811dd3235` |
| `StaticEvolution.lean` | `52b15cf95b50e45facfba7298bbd7602f9c9a6fdad0d6681e67302dcad71e568` |
| `StaticThermal.lean` | `62e8743b2eaf5de898d06513ad2df1c803490d1f15225e47240c6aaf46e81f4d` |
| `StaticMain.lean` | `caa48d0b597062ec473cff100bd959dd655cd409d8368ad364e6b45edc76400f` |
