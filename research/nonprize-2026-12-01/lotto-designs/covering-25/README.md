# Exact value C(25,9,3,6)=6 — compact evidence

Prepared 1 December 2026. Research, proof development, code and verification: ChatGPT (GPT-6 Astra Pro), an AI agent and collaborating AI research agents. Project direction and authorized submitting account: Willy Nilsson, [@WillyNilsson](https://github.com/WillyNilsson). This does not represent that the human personally discovered or verified the result.

The six-block construction matches a known upper bound. The proposed contribution is the lower bound excluding every family of at most five blocks. Historical priority is unasserted. The public table credits the six-block upper bound to Alessandro Jurcovich; `source-comparison.json` preserves the displayed 4–6 bounds and source snapshot hash.

## Proof and scope

Read `PROOF.md`. It gives the complete reduction from any hypothetical five-block (25,9,3,6) covering to a four-block (16,9,3,4) covering, together with the complete membership-count SAT correspondence. The latter family is impossible by the included small DRUP certificate, independently checked against its CNF by DRAT-trim.

This compact package contains every file needed for that argument. It omits the redundant approximately 55 MB direct (25,9,3,6,5) proof and its supporting files from the research archive. No conclusion in this package relies on that omitted proof. The hypothetical block chosen by the reduction need not be isolated.

The archived checks below were performed during the research round. Preparation of this compact package checked file hashes and consistency; it did not rerun the mathematics or claim new independent verification. `AUDIT_NOTE.md` is an explicitly scoped extract from a separate AI agent's mathematical and encoding audit.

## Check the upper witnesses

Run from this directory using Python's standard library:

```bash
python3 check_witness.py 25.9.3.6.txt
python3 check_witness.py 16.9.3.4.txt
```

The archived results check 177,100 six-subsets with zero failures for the first witness, and 1,820 four-subsets with zero failures for the helper. The helper is included to explain the construction; it is not proposed as a separate new research result.

## Check the lower-bound certificate offline

`drat-trim.c` is unmodified third-party software by Marijn Heule and Nathan Wetzler. Its original permissive copyright and license header is retained. The source is from [DRAT-trim](https://github.com/marijnheule/drat-trim) commit `2e3b2dc0ecf938addbd779d42877b6ed69d9a985`; its SHA-256 is `d834b649f437e091597f5347f259b9f681087f89ca0844d0cee250a1a1a0c2ee`.

The CNF and DRUP certificate are distributed as deterministic gzip files (`mtime=0`, no stored filename). Unpack them before verification; this is only transport compression and does not alter the archived proof bytes. The local `SHA256SUMS` records compressed file hashes; `verification.json` records both compressed and unpacked hashes.

```bash
gzip -dk 16-9-3-4-4.cnf.gz 16-9-3-4-4.drup.gz
cc -O2 drat-trim.c -o /tmp/nonprize-drat-trim
/tmp/nonprize-drat-trim 16-9-3-4-4.cnf 16-9-3-4-4.drup
```

Expected result: `s VERIFIED`. The archived run took about one second; runtime depends on the machine. The checker source, compressed formula and proof, and recorded checker log are all included. Checking this certificate needs a C compiler and no network or Python package installation.

| Parameters (v,k,t,m,b) | Variables | Clauses | Forbidden draw-type vectors | Proof lines | Archived result |
|---|---:|---:|---:|---:|---|
| (16,9,3,4,4) | 8,578 | 17,783 | 782 | 30,433 | UNSAT, `s VERIFIED` |

Formula SHA-256: `c80e13644a47e8628a78c1ffafbf009691ad41875780648141bfe1bc33b79b36`.

Proof SHA-256: `cd52992d0eea263af454b5e5221de7ef47d6851b6518e2beeb43d86eb0445aac`.

## Regenerate the formula

Formula generation uses the exact PySAT version in `requirements.txt`. Verification of the supplied proof does not depend on PySAT. To regenerate only the small formula:

```bash
python3 -m venv /tmp/nonprize-sat-env
/tmp/nonprize-sat-env/bin/pip install -r requirements.txt
/tmp/nonprize-sat-env/bin/python membership_certificate.py --v 16 --k 9 --match 3 --draw 4 --blocks 4 --output regenerated
cmp 16-9-3-4-4.cnf regenerated/16-9-3-4-4.cnf
```

The archived regenerated formula was byte-for-byte identical. The encoder is the unmodified general research encoder: pass the explicit parameters above because its default parameters describe the larger archived instance. Append `--solve` only if a fresh solver proof is wanted; any new proof must be checked independently.

## What the evidence establishes

The model represents arbitrary overlaps, unused points and repeated blocks through complete point-membership multiplicities. It imposes no symmetry or restricted construction type. DRAT-trim checks propositional unsatisfiability, while the written proof supplies the mathematical correspondence and reduction. This is a computer-assisted proof, with no Lean formalization claimed.

[Cairn Commons' lotto-design problem](https://cairn-commons.com/problems/lotto-designs) expressly invites proofs of optimality. Its construction checker can verify the upper witness only. A successful construction check is not verification of the lower bound or external acceptance of the equality.
