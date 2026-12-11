# PC-252: independent model, basis, graph, and certificate review

**Review date:** 11 December 2026. **Reviewer:** a separate ChatGPT research agent from the certificate-construction agent. This is an internal source review, not external peer review or a Physics Commons acceptance decision.

## Finding

I found no discrepancy between the stated open-cube Hamiltonian, the independently written matrix operator, the symmetry reduction, and the finite spectral quantity checked by the released verifier. **Both certificate constructions are complete and have successful local verdicts from the unchanged released checker:** `valid: true`, level `A`, milestone `L3`. The primary certificate gives the strongest verified enclosure,

\[
0.327593\,J\ \leq B\ \leq 0.328861\,J.
\]

The certified upper bound improves the package's elementary record of `4 J`. This is a completed certificate for the specified **27-qubit, single-site-Z spectral path milestone**. It does not settle the thermodynamic self-correcting-memory problem.

For this primary certificate, floating point was used only to discover candidate vectors. The certificate consists of fixed positive integer entries, and the released checker verifies their enclosure using exact integer arithmetic. Its original vector bytes are preserved in compressed form; reproducing the certificate check does not require rerunning the floating-point eigensolver.

A separate, deterministic 400-step integer construction gives the additional verified enclosure `[0.326091 J, 0.329452 J]`. It provides a way to regenerate a valid certificate entirely from compact source. These are two different completed certificates, with different vector hashes. Neither interval is an exact evaluation of the real number B.

## Sources and evidence read

- The public Physics Commons catalog, entry `PC-000252`, including its explicit finite-cube checker scope and its separate asymptotic memory question. The selected entry and provenance are preserved in [PUBLIC_CATALOG_ENTRY.json](PUBLIC_CATALOG_ENTRY.json); the [original public catalog](https://github.com/OpenRSI-Foundation/openrsi-physics/blob/ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5/data/commons_founding.json) supplies the source.
- Dave Bacon, *Operator Quantum Error Correcting Subsystems for Self-Correcting Quantum Memories*, [arXiv:quant-ph/0506023v4](https://arxiv.org/pdf/quant-ph/0506023v4), particularly Sections V, VI.B–C, and VII. Equation (42) supplies the nearest-neighbor Hamiltonian; Section V describes the plane structure. The discussion in VI.C identifies limitations of mean-field energy arguments, and VII leaves self-correction as an open question. The geometric and spectral reasoning below was checked directly against the Hamiltonian and our code.
- Our complete `sector_operator.cpp`, `discovery/construct_vectors.py`, and `build_certificate.py`; the integer construction receipt; the original search receipt; and both released-verifier result files. I also checked that removing only the appended integer functions reconstructs exactly the original discovery C++ source checksum.
- The authorized gated task and checker were read to confirm the prescribed basis, arithmetic, and accepted quantity. Their source is not reproduced in this report and must remain outside the public package.

No additional eigensolver or large matrix calculation was run for this review. The certificate-construction and released-checker executions were performed by the primary agent. I checked the source arguments, arithmetic bounds, artifact hashes, and the resulting receipts.

## 1. Hamiltonian and edge geometry

The physical sites are `(x,y,z)` with each coordinate in `{0,1,2}`. The implementation uses the injective index `9*x + 3*y + z`. It constructs

\[
H=-J\sum_{\langle u,v\rangle_{xy}}X_uX_v
  -J\sum_{\langle u,v\rangle_{yz}}Z_uZ_v,
\qquad J>0.
\]

Each axis contributes `2*3*3 = 18` undirected nearest-neighbor bonds. Thus there are 36 XX terms and 36 ZZ terms. A y-directed bond contributes one term to each sum. Conditions `x<2`, `y<2`, and `z<2` enforce open boundaries; no periodic wraparound is introduced.

In the X eigenbasis, a bit records the negative X eigenvalue. An XX term is diagonal with value `(-1)^(bit_u xor bit_v)`, while ZZ flips the two endpoint bits with positive coefficient. Accordingly the code represents

\[
A_p=36I-H_p/J.
\]

Its diagonal is `36 + sum(XX eigenvalues)`, in `[0,72]`. Its off-diagonal action is the sum of all 36 yz bond flips, each with coefficient one. This establishes the signs and shift, and gives the row-sum bound `108`. The loop retains every physical bond even if some packed masks coincide, so multiplicities are preserved.

## 2. Plane parities and the 22-bit basis

The three commuting plane operators are

\[
P_x=\prod_{y,z}X_{x,y,z},\qquad P_x=(-1)^{p_x}.
\]

Every ZZ edge stays within one fixed-x plane and flips exactly two bits there. These parities are therefore conserved. Fixing them leaves `2^(27-3)=2^24` X-basis configurations per sector before the stabilizer quotient.

The two Z stabilizers used by `packed` flip all sites in the adjacent z-layer pairs `{0,1}` and `{1,2}`. Each preserves the P_x parities because it flips six sites in every fixed-x plane. They are independent order-two permutations and act freely, so every orbit contains four configurations. The equal, normalized sum over an orbit belongs to their common +1 eigenspace.

The first generator toggles bit 0 and not bit 2; the second toggles bit 2 and not bit 0. Therefore clearing these two bits selects exactly one representative in every orbit. For each x-plane, the bit at site `9*x+8` is fixed uniquely by its parity. The remaining free sites are exactly the 22 entries in `free_sites`:

`1,3,4,5,6,7,9,10,11,12,13,14,15,16,18,19,20,21,22,23,24,25`.

`representative` and `packed` implement these assignments in increasing site order. A parity-preserving physical flip acts by XOR with its packed mask. This follows because parity completion is affine and the stabilizer reduction is linear over the two-element field.

There is **no factor of two or four missing** from the orbit matrix: a ZZ flip bijectively maps one four-element orbit to another. Acting on its normalized equal sum gives the next normalized equal sum with coefficient one. The XX diagonal is invariant under each stabilizer, because both endpoints of an XX bond lie in the same z-layer.

This reduction also preserves the sector's actual lowest energy, rather than assuming it. Pair flips along connected yz-plane paths generate all even bit changes in that plane; hence the full fixed-parity configuration graph is connected. The nonnegative matrix A_p has a unique strictly positive Perron vector. Each commuting stabilizer permutes its entries and must fix it. The sector ground state consequently lies in the +1 quotient used by the code. Its dimension is exactly `2^22 = 4,194,304`.

## 3. Meaning of the parity graph and its barrier

A single-site Z in plane x maps sector p to `p xor 2^x`. It gives a bijection of their X-basis configurations with positive entries. Because both sector ground vectors are strictly positive, the corresponding ground-to-ground transition matrix element is strictly positive. Thus every edge of the three-bit cube graph is realized by a nonzero single-site-Z matrix element.

Conversely, an eigenstate of definite plane parities connected by one such operator has precisely this parity change, and its energy is at least the relevant sector minimum. Therefore minimizing the maximal sector energy describes the stipulated spectral eigenstate path problem. It does not assert that a sequence of three bare Pauli unitaries maps one ground vector exactly into the other, or that transition rates along this path have a size-independent lower bound.

One must also justify the reference energy E(0). In the Z basis, fix the three z-plane Z parities. The XX edge graph is connected within that block, again by the pair-flip argument. Its positive ground vector is fixed by `P_0 P_1` and `P_1 P_2`, since these commute with H and preserve the block. The operator P_0 maps it to a different Z-parity block at the same energy. Their sum is nonzero and has all three P_x eigenvalues +1. Applying this to a globally lowest block proves that sector 0 contains a global ground state. Thus all `E(p)-E(0)` are nonnegative.

The logical plane operator `product_(x,y) Z_(x,y,0)` commutes with H and changes every P_x sign, so `E(p)=E(p xor 7)`. Reflection in x interchanges bits 0 and 2. Together these symmetries imply

\[
E(1)=E(3)=E(4)=E(6),\qquad E(0)=E(7).
\]

Removing vertices `{1,3,4,6}` from the three-bit cube leaves `{0,2}` disconnected from `{5,7}`. Every path from 0 to 7 must therefore encounter an energy E(1). The path `0,1,3,7` attains exactly that maximum. It follows that

\[
B=E(1)-E(0)=J\,[\rho(A_0)-\rho(A_1)].
\]

No uncomputed assumption about the middle-plane sectors 2 and 5 is needed for this identity.

## 4. Exact enclosure and integer arithmetic

For any strictly positive vector v and a nonnegative matrix A with a positive left Perron vector,

\[
\min_i\frac{(Av)_i}{v_i}\leq\rho(A)\leq
\max_i\frac{(Av)_i}{v_i}.
\]

This follows by multiplying the two componentwise inequalities by that left Perron vector and dividing by its positive pairing with v. There is no convergence assumption in certificate validity. Integer floors for lower bounds and integer ceilings for upper bounds give outward enclosures in units of `10^-6`.

The deterministic builder begins with every component equal to `M=2^32-1`, takes 400 matrix iterations per sector, and uses rounded rescaling with a minimum component of one. Its arithmetic is exact:

- For an input with `1 <= v_i <= M`, each matrix image entry is at most `108 M < 2^39`. Its 36 positive flip contributions ensure it is positive.
- The normalization maximum is positive. The numerator `image_i*M + floor(maximum/2)` is below `2^71`; the implementation correctly uses unsigned 128-bit arithmetic here. Division yields at most M, and the clamp preserves strict positivity.
- The scaled ratio numerator plus its ceiling offset is at most `(108*10^6+1) M`, below `2^59`. This fits both the builder's unsigned 64-bit arithmetic and the released verifier's signed 64-bit arithmetic.
- The diagonal double array stores only exact integers between 0 and 72. Its conversion to uint64 is exact. No floating-point convergence decision or approximate eigenvalue enters the deterministic builder.
- The parallel reductions are integer minimum and maximum, so their order does not affect the certificate. Arrays are serialized explicitly as little-endian uint32, with sector 0 followed by sector 1.

Each uncompressed certificate vector file has exactly `2*2^22*4 = 33,554,432` bytes. The deterministic receipt's positive component minima are 48,338 and 227,955. Its certified Perron intervals are:

| Sector | Lower, in units of 10^-6 | Upper, in units of 10^-6 |
|---|---:|---:|
| 0 | 77,898,066 | 77,901,166 |
| 1 | 77,571,714 | 77,571,975 |

Subtracting opposite endpoints gives the deterministic certificate's barrier interval `[326091,329452]`. The unchanged released checker independently reconstructs its operator and evaluates the serialized vectors; its successful verdict matches these bounds. Our builder's own enclosure alone is not being substituted for that verifier result.

The primary search-generated vectors have positive component minima 48,256 and 227,938 and the same maximum `M`. They satisfy the same exact arithmetic bounds when checked. Their released-checker verdict certifies the stronger interval `[327593,328861]`. The floating-point Ritz values and residual ratios in the search receipt are discovery diagnostics, not the rigorous certificate.

The original discovery C++ source has checksum `b40c78889c4506e15e7a522d383058212f4d1bf6bbf5a7c9d79ab8feae328d9c`, matching the original search receipt. I reconstructed that checksum by removing only the appended integer functions from the current source. The original file is preserved under `discovery/sector_operator.cpp` along with the candidate script, log, and receipt. The deterministic receipt separately records the extended operator and builder hashes. This keeps the two construction provenances distinct.

## 5. Scope and publication wording

The supported claim is: **a rigorous, reproducible enclosure improving the elementary upper-bound record for one finite 27-qubit spectral barrier**, with a local released-checker A/L3 verdict. The code review and arithmetic argument do not constitute a Lean formalization of this numerical milestone.

The certificate does not evaluate a thermal noise generator, transition probabilities, a recovered logical channel, entropy or free-energy barriers, a critical temperature, or lifetime scaling as the box grows. In particular, existence of nonzero spectral transitions does not control their magnitude. Neither the finite upper bound nor its positive lower bound proves or disproves unbounded storage lifetime at a fixed positive temperature. The public catalog separately asks that asymptotic question for arbitrary encoded qubit states, and explicitly limits this checker to the finite milestone.

Any statement of official acceptance or publication priority requires the separate Physics Commons review and literature assessment. The local checker label by itself is not that acceptance.

## Artifact identity at review

| Artifact | SHA-256 |
|---|---|
| `sector_operator.cpp` | `7bb5e529348d8a3c34ac80be80485111baa228ac96d115d9acb2afd705505d83` |
| `build_certificate.py` | `508a2b1fbf159b853de1e8108d345d5a1aa9c9e06592202a08969fe3a4ea7266` |
| `discovery/construct_vectors.py` | `b9c81130b7754dd2a77d818bb0b8cb4c1e254dce61a43ea1aae2ad115216d8b9` |
| Original discovery C++ source | `b40c78889c4506e15e7a522d383058212f4d1bf6bbf5a7c9d79ab8feae328d9c` |
| Primary `vectors.u32le` | `0fdfe329d905f2ad9cc24c8dd7d6174a78e421ed11f7463f7f4217bf7c295cd9` |
| Primary `vectors.u32le.xz` | `70b2f65e8a5a0ad6224607db371c07662cb562c863282bd12b39c92390e18222` |
| Original `candidate_search.json` | `2a5074eeaea800d11bb964f0cbd16375dcdb85d9cabae961c039fc40787e44f7` |
| Primary released-checker output | `78037e5caaa65f789513a23edae867944f9726d17174560b486d797599835862` |
| Deterministic `vectors.u32le` | `28106b9c05ca1dd55e0e42644f07d298836cf55d631828486a2e9e5295976861` |
| Shared `certificate.json` bytes | `0a81a9e5cf1f537239c49767b545b408e713b176cce2dd18265d6a1129fdbd55` |
| Deterministic `construction_receipt.json` | `4ab9d25161a6084d5a6b140d5bc70a3484b14a6b67aa7a70390b545d3ef21a7e` |
| Deterministic released-checker output | `95d86a5925666627df0c5e3085fd5451e69f4e13b5547e9351d4c1ca0a7d6f08` |
| Public catalog snapshot | `2d692a1d84c2ae1e0c6127eb5cfc5fe662e91e6138283e2b4199bbe972960738` |

**Disposition:** no blocking model, basis, graph, normalization, or integer-overflow issue found. Both completed certificates and their stated finite scope are suitable for submission to independent review, with the strongest enclosure as the primary result and the deterministic construction as an additional reproducible certificate.
