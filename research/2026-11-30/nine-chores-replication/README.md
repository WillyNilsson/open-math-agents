# A second check of the nine-chore EFX certificate

An anonymous October 2026 working paper, *Nine chores for three agents*, reports that every nonnegative additive three-agent instance with nine indivisible chores admits an EFX allocation. It supplies a computational proof for the remaining case after a written reduction. The theorem and its proof data are the original authors’ work. The scripts here give a second implementation of the computational checks in Python’s standard library.

[Original release and manuscript](https://evidencepress.org/releases/efx-nine-chores/) · [Upstream source and proof data at the tested commit](https://github.com/ipitchford/efx-nine-chores/tree/bbf42af0ef4cbe9b01620272dcd87e206b21f6e3) · [Archival DOI](https://doi.org/10.5281/zenodo.23234194)

## What the certificate proves

The costs of the nine chores can differ across agents. EFX requires that for each person, deleting *any one* chore from that person’s bundle leaves a burden no greater than the cost they assign to either other bundle. An owned chore can have zero cost. The conclusion is existence for exactly nine chores.

The written argument uses the eight-chore existence result of Zhang and the shared-cheapest-chore insertion argument of Kobayashi, Mahara and Sakamoto. A hypothetical counterexample survives a small perturbation to positive, distinct costs in each row. If two agents share a cheapest chore, the insertion argument gives a fair allocation. With distinct cheapest chores, lowering one minimum per row to zero preserves every maximum deletion residual and can only lower comparison-bundle totals. Relabelling and positive row scaling give a canonical instance with 21 real variables. In that domain any allocation with an empty bundle fails, since another bundle contains enough chores to leave a strictly positive burden after a deletion. The certificate rules out failure of every allocation into three nonempty bundles.

[Eight-chore paper](https://arxiv.org/abs/2609.10585) · [Matching and insertion paper](https://arxiv.org/abs/2305.04168)

## Reproduce

Run the following from this directory using Python 3.10 or later. The full checker accepts the compressed proof data as stored in Git.

```sh
git clone https://github.com/ipitchford/efx-nine-chores.git efx-nine-upstream
git -C efx-nine-upstream checkout --detach bbf42af0ef4cbe9b01620272dcd87e206b21f6e3
python3 verify_input.py efx-nine-upstream
python3 verify_proof.py efx-nine-upstream
```

The full command runs both the input comparison and the refutation check. Its JSON output can be compared with [the fresh receipt](verification.json).

## How the two checks work

**The economic definition.** The input checker enumerates all 19,683 assignments. It reconstructs the failure disjunction for all 18,150 assignments into nonempty bundles. In each owned bundle, only possible cheapest deletions need to be retained because they maximize the remaining burden. The code derives the eligible deletions from the transitive closure of the canonical cost order. It compares the resulting multiset of disjunctions with the parsed SMT input. It represents an affine form by a rational product of distinct primes, one prime per coordinate and one for the constant term. Unique factorization makes this an exact comparison of all coefficients.

**The refutation.** The proof checker independently validates every used input premise against the reconstructed EFX disjunctions and domain constraints. It checks each arithmetic premise by assuming all its literals false and taking the supplied nonnegative rational linear combination. Every variable must cancel, leaving an impossible strict or non-strict constant inequality. It then checks each Boolean derivation by setting its conclusion false and propagating the supplied previously checked clauses until a contradiction. Deriving the empty clause establishes unsatisfiability. The checks use the released certificate files and import no upstream Python modules.

| Checked quantity | Count |
|---|---:|
| Canonical real variables | 21 |
| Domain assertions | 27 |
| Allocation failure clauses | 18,150 |
| Empty-bundle assignments handled by the written argument | 1,533 |
| Retained deletion literals | 191,104 |
| Input axioms used in the refutation | 4,550 |
| Certified arithmetic axioms used | 370,780 |
| Boolean clause derivations | 172,146 |
| Propagation reasons | 8,088,323 |

The SHA-256 of the SMT input is `65b0e3d6b2f234a6391db058771b8597a7bdd6feb003813ddc88630843ceab5b`. The independent finite check relies on the written reduction for its applicability to arbitrary nonnegative nine-chore instances. It does not decide the conjecture for an unrestricted number of chores. The original working paper remains unrefereed.

The original authors’ verifier also completed a fresh full replay on the same proof data. [Upstream checker output](upstream-replay.txt).
