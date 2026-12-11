# PC253: a kernel-checked exact finite minimax height

## Result

The Lean theorem `PC253.minimaxBarrier_eq_four` proves that the minimum
possible peak syndrome height is exactly **4** for the explicit fifteen-bit
model defined in `PC253Finite.lean`. The lower bound quantifies over every
finite path of single-bit flips, including paths of arbitrary length,
backtracking, and repeated states.

This is an exact finite certificate result. It does not prove a thermal
memory lifetime, an asymptotic barrier for larger codes, or a general
self-correction theorem.

## Exact model

The state space is `Fin (2^15)`, containing all 32,768 fifteen-bit masks.
Paper-labelled qubit `q` corresponds to bit `q-1`. A step flips one of the
fifteen bits using XOR with its power of two.

The incidence is transcribed directly from the public primary paper by
Lucas Daguerre and Isaac H. Kim, *Code switching revisited: Low-overhead magic
state preparation using color codes*, arXiv:2410.07327v3, Tables IV and V
(Tables 4 and 5 in the HTML):

- [Primary paper, pinned version](https://arxiv.org/abs/2410.07327v3)
- [Public HTML with the incidence tables](https://arxiv.org/html/2410.07327v3)

The height is the number of the **18 listed geometric face supports** having
odd overlap with the current mask. Dependent face terms are counted
individually; the model does not replace the 18 terms by a rank-ten basis.

The specified endpoint test is:

1. The mask has odd total Hamming weight.
2. Its overlap with each of the four published cell supports is even.

These are the endpoint and height predicates of the finite challenge being
certified. The formal theorem does not reinterpret them as a different
Hamiltonian's error syndrome or require endpoints to have zero height.
In particular, the certified endpoint mask 7 has height 3.

The code contains the literal public face and cell supports and readable
definitions of parity, height, the endpoint test, and the single-bit step
relation. No private checker or private task definitions are imported or
included. The proof and runner are independent of the earlier PC3084 and
Majorana packages.

## Upper certificate

Flip the physical qubits `[1, 2, 3]`:

| Step | Mask | Support | Height |
|---|---:|---|---:|
| Initial | 0 | Empty | 0 |
| Flip 1 | 1 | `{1}` | 3 |
| Flip 2 | 3 | `{1,2}` | 4 |
| Flip 3 | 7 | `{1,2,3}` | 3 |

Kernel `decide` verifies every step, all four heights, and the final endpoint
test. Thus an admissible path with peak at most 4 exists.

## Lower certificate and universal path proof

Use the cut consisting of the five masks

\[
S=\{0,1,4,16,16384\}.
\]

These are the empty support and the four singleton supports at labels
1, 3, 5, and 15. Kernel `decide` verifies two finite assertions:

- None of the five cut states satisfies the endpoint predicate.
- For every cut state and each of the fifteen possible flips, the new state
  either remains in the cut or has height at least 4.

The second assertion examines exactly 75 local transitions. It does not
attempt to enumerate infinitely many finite walks.

`CutBound.lean` supplies the general argument. Any finite walk beginning
inside a predicate and ending outside it has a first edge leaving it.
If every outgoing edge has destination height at least a specified bound,
that walk contains a state meeting the bound. The proof is by induction on
the finite walk length and does not require the state space to be finite.

Applying this lemma to the checked cut gives
`PC253.every_path_peak_at_least_four`. The explicit upper path gives
`PC253.reaches_within_four`. Finally `minimaxBarrier` is defined as the least
natural bound admitting an admissible path, and the two inequalities prove
`PC253.minimaxBarrier_eq_four`.

The minimum's existence follows from the explicit upper certificate.
The use of `Nat.find` is mathematical minimization with a supplied existence
proof; it is not an unverified numerical search result.

## Verification

The complete audit covers **32 named declarations**: 16 theorems, 13
definitions, one abbreviation, and two decidability instances. All compiled
without warnings and use only the permitted standard axioms `propext`,
`Classical.choice`, and `Quot.sound`.

The finite certificates use ordinary Lean `decide`, so their reduction is
checked by the kernel. The sources contain no `native_decide`, `sorry`,
`admit`, or new axioms. The verification script rejects these tokens after
masking comments and strings, checks that its declaration inventory is
complete, and checks every declared dependency reported by `#print axioms`.

Recorded environment:

- Lean 4.35.0, commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`.
- Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`.
- `LEAN_NUM_THREADS=1` and `lean -j1`.

To reproduce with a compatible installation:

```bash
python3 next_research/PC253_formal/verify_pc253.py \
  --lean-binary /path/to/lean \
  --dependency-root /path/to/project/.lake/packages
```

The package root should contain the cached Mathlib dependency directories,
each with its `.lake/build/lib/lean` directory. The script compiles into its
own `build/lib/lean` directory, writes complete compiler logs, regenerates
the axiom audit, and records source, output, runner, and log hashes. No
network access or original machine path is needed.

## Files

| File | Purpose |
|---|---|
| `CutBound.lean` | General finite-walk first-exit and boundary-height theorem |
| `PC253Finite.lean` | Public incidence, finite certificates, and exact minimax theorem |
| `verify_pc253.py` | Portable compilation and exhaustive axiom audit |
| `PC253AxiomAudit.lean` | Audit commands for every named declaration |
| `PC253AxiomAudit.log` | Full axiom results |
| `logs/CutBound.log` and `logs/PC253Finite.log` | Complete source compiler logs |
| `pc253_verification.json` | Machine-readable verification receipt and hashes |
| `model_scope.json` | Exact interpretation and unproved broader questions |
| `artifact_manifest.json` | Frozen artifact hashes |

This supplementary formalization establishes the finite minimax statement
under the displayed predicates. Any connection from that combinatorial
statement to a thermal dynamics model must supply its Hamiltonian,
transition rates, temperature assumptions, and memory observable separately.
