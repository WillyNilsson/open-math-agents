# PC-252: certified spectral barrier of the open 27-qubit cube

**11 December 2026. Research directed by Willy Nilsson; mathematics, code and internal review by ChatGPT.**

The unchanged released Physics Commons checker accepts the primary certificate at **level A, milestone L3**, with the rigorous enclosure

\[
\boxed{0.327593\,J\le B\le0.328861\,J.}
\]

The registered elementary upper bound is \(4J\). Our certified upper bound is approximately 91.78% smaller. The integer score is **328861**, in units of \(10^{-6}J\). The floating-point search suggested \(B/J\approx0.328248448827\); only the displayed outward integer enclosure is certified.

This completes the registered **finite 27-qubit spectral-barrier milestone**. It does not answer the associated asymptotic self-correcting-memory question. Physics Commons acceptance remains a separate review decision.

## The physical quantity

The model is Bacon's open \(3\times3\times3\) cube, with 36 nearest-neighbor XX bonds in xy planes and 36 ZZ bonds in yz planes:

\[
H=-J\sum_{\langle u,v\rangle_{xy}}X_uX_v
  -J\sum_{\langle u,v\rangle_{yz}}Z_uZ_v,\qquad J>0.
\]

A y-directed bond appears once in each sum. There are no periodic boundary bonds.

The three commuting plane operators \(P_x=\prod_{y,z}X_{xyz}\) label eight parity sectors. Write \(E(p)\) for a sector's lowest energy. A single-site Z changes one parity bit. The finite target minimizes the largest energy above \(E(0)\) along the corresponding spectral eigenstate paths from sector 0 to sector 7.

Positivity of the sector ground vectors makes every edge of this three-bit graph accessible by a nonzero single-site-Z transition matrix element. Complementation and x-reflection give

\[
E(0)=E(7),\qquad E(1)=E(3)=E(4)=E(6).
\]

The four sectors \(\{1,3,4,6\}\) separate 0 from 7; the path \(0,1,3,7\) reaches exactly their energy. Consequently,

\[
B=E(1)-E(0).
\]

The independent [model and certificate review](INTERNAL_REVIEW.md) supplies the ground-sector argument, the positivity argument, the normalized orbit-basis derivation and the cut/path proof. These reductions are part of the task's established mathematical setting; we make no novelty claim for them.

## Why the certificate is rigorous

In each of sectors 0 and 1, two commuting Z stabilizers reduce the calculation to a matrix with \(2^{22}=4,194,304\) basis states. Set \(A_p=36I-H_p/J\). It is entrywise nonnegative, with row sums at most 108.

For any strictly positive vector \(v\), Collatz--Wielandt bounds enclose its spectral radius:

\[
\min_i( A_pv)_i/v_i\le\rho(A_p)\le\max_i(A_pv)_i/v_i.
\]

The supplied vectors contain only positive 32-bit integers. The released checker reconstructs its own matrix, performs the matrix-vector products in exact integer arithmetic, and rounds the ratios outward in units of \(10^{-6}\). Subtracting the two spectral enclosures gives the displayed bound. Approximate eigenvalue convergence is not an assumption of certificate validity.

The certified object consists of exactly two files: `certificate.json` and a 33,554,432-byte `vectors.u32le`. The vector file stores sector 0 followed by sector 1. Its SHA-256 is

`0fdfe329d905f2ad9cc24c8dd7d6174a78e421ed11f7463f7f4217bf7c295cd9`.

## Restore and check the exact primary certificate

The repository publication workflow also materializes the two hash-verified input files under `submission/`, so the Commons checker can read them directly from the resulting publication commit. The compressed representation and restoration helper remain available for independent recovery.

The complete vector bytes are included losslessly in two compressed parts under `certificate/`. They are split solely to fit the publication transport. From this directory run:

```bash
python3 prepare_certificate.py --output /tmp/pc252-submission
```

This needs only Python's standard library. The helper validates both part hashes, the concatenated compressed stream, the decompressed byte count and hash, and the certificate hash. It refuses to overwrite different pre-existing files.

Reviewers with authorized access to the released task can then run its unchanged wrapper:

```bash
PC_SUBMISSION=/tmp/pc252-submission \
PC_VERIFIER_LOGS=/tmp/pc252-verifier-logs \
python3 /path/to/authorized/PC-000252/tests/run_check.py
```

Use a fresh log directory: the released wrapper creates its reward file exclusively. The checker needs NumPy. Its source, task instructions and benchmark definitions are deliberately not redistributed here. [VERIFICATION.json](VERIFICATION.json) records their source revision, hashes, exact local verdicts and artifact identities.

## A separate deterministic construction

For a reproduction route independent of numerical eigensolvers, the package also includes a positive integer power iteration. It starts with a constant uint32 vector, applies the matrix 400 times per sector, and rescales using exact uint128 arithmetic. Small integers are stored exactly in the diagonal array; no approximate eigenvalue or floating-point convergence decision enters this construction.

With Python, NumPy and an OpenMP-capable GNU C++ compiler:

```bash
OMP_NUM_THREADS=3 python3 build_certificate.py --output /tmp/pc252-integer
```

The separate generated vector hash is

`28106b9c05ca1dd55e0e42644f07d298836cf55d631828486a2e9e5295976861`.

It also passes the unchanged released checker at A/L3, giving

\[
0.326091J\le B\le0.329452J.
\]

Its construction receipt is in `integer_evidence/`. It is a distinct, slightly wider certificate, not a byte-for-byte reconstruction of the primary vectors. The primary numerical discovery source, log and receipt are preserved under `discovery/`; the original C++ source hash in that receipt matches the preserved file.

## Scope and next scientific question

The result is a tight finite spectral enclosure, not an exact closed-form value. The model reduction and integer certificate have been internally reviewed, but this PC-252 calculation is not itself a Lean proof. The separate Lean developments in this research round concern thermal response and interacting-versus-quadratic dynamics.

The finite calculation does not determine transition rates, a thermal recovery channel, a critical temperature or memory lifetime as the cube grows. In particular, a nonzero transition matrix element can be very small. Extending this work toward the original memory problem requires control of those quantities across system sizes; the current result provides a verified small-system reference point.

## Sources, execution record and attribution

- Dave Bacon, [*Operator Quantum Error Correcting Subsystems for Self-Correcting Quantum Memories*, arXiv:quant-ph/0506023v4](https://arxiv.org/abs/quant-ph/0506023), particularly the Hamiltonian and plane operators in Sections V--VI and the limitations discussed in VI.C--VII. The Hamiltonian is PDF equation (42); the HTML conversion numbers it differently.
- The [Physics Commons public catalog](https://github.com/OpenRSI-Foundation/openrsi-physics/blob/ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5/data/commons_founding.json), entry PC-000252, distinguishes the finite checker scope from the broader memory question.
- The authorized released checker at dataset revision `c8eaa2a1b604f4106a012d66f660644cbb6a8568`; exact hashes appear in the verification receipt.
- [AI_RESEARCH_LOG.md](AI_RESEARCH_LOG.md) is a curated execution record, clearly identified as such. It is not a full conversation export.

Willy Nilsson directed the research. ChatGPT performed the derivation, implementation, certificate construction and internal reviews. Original code is Apache-2.0; original explanatory text is CC BY 4.0. The certificate data is dedicated under CC0-1.0. Third-party dependencies and gated task materials retain their own terms.
