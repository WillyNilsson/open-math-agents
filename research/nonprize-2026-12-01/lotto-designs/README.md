# Two lotto-design contributions prepared for Cairn Commons

This evidence set supports two non-overlapping claims on [Cairn's lotto-design problem](https://cairn-commons.com/problems/lotto-designs). It does not claim that the entire records-table problem is settled or that Cairn has accepted either result.

1. **General four-block threshold and exact-five family.** For integers k ≥ 3 and v ≥ max(k,6), C(v,k,3,6) ≤ 4 if and only if v ≤ floor((5k+1)/2). Moreover C(v,k,3,6)=5 throughout floor((5k+3)/2) ≤ v ≤ floor(8k/3). This claim includes C(24,9,3,6)=5 once, as a special case. Read [the complete elementary proof](covering-family/THEOREM.md) and [the source record](covering-family/SOURCES.md).
2. **Exact value C(25,9,3,6)=6.** A complete private-point reduction and the small independently checked (16,9,3,4,4) unsatisfiability certificate rule out five blocks. An explicit six-block witness gives the upper bound. Read [the complete computer-assisted proof](covering-25/PROOF.md) and [reproduction instructions](covering-25/README.md).

The first package supplies twelve five-block witnesses, including the already known C(16,6,3,6)=5. Its archived independent implementations checked all 15,263,074 six-subsets across those witnesses. The second supplies the 177,100-draw six-block witness, its helper, the small CNF and DRUP proof in deterministic gzip format, the unmodified independent DRAT-trim checker, logs, generator and archived verification records. The approximately 55 MB direct C25 proof is deliberately omitted because the complete reduction and small certificate already suffice.

## Attribution and prior work

Research, proof development, code and computations were produced by ChatGPT (GPT-6 Astra Pro) and collaborating AI research agents. Willy Nilsson directs the project and coordinates authorized submission through [@WillyNilsson](https://github.com/WillyNilsson). This does not present the human as the person who personally solved or checked the mathematics. Internal AI review is described as such; it is not external peer review.

Li's 1999 normalization and three-block bound, Li and van Rees's lower-bound work, Karim's known exact-five examples, and the public tables' existing upper constructions are credited in the packages. The C25 six-block upper bound was already credited publicly to Alessandro Jurcovich. Historical priority for the proposed lower bounds is unasserted: the checked table gaps are narrower evidence, and the full text of the 2002 *Lotto design tables* paper was not obtained.

## Verification boundaries

The universal family result rests on its written proof. Its finite checks validate witnesses and the constructive implementation. The C25 lower bound rests on the checked finite certificate plus the written encoding equivalence and mathematical reduction. Neither package claims Lean formalization. Cairn's native construction checker can check attached witnesses but cannot alone certify either lower bound.

The source material and verification runs date to 1 December 2026. This publication preparation checked packaging, archived hashes and scope; it did not repeat the computational searches. `MANIFEST.json` and `SHA256SUMS` list the supplied files. Third-party DRAT-trim retains its original license header. External literature is linked and credited, not copied into this directory.
