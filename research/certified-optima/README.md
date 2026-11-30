# Exact results for finite verification problems

November 30, 2026. Each package identifies the original benchmark or research question, the evidence it checks, and the prior work it builds on.

## Distributed quantum arithmetic

Every static placement of QArena's 128-qubit Draper adder on eight modules of 16 costs at least **224 Bell pairs** under its one-link star protocol. QArena's bit-slice placement already attains 224. Its original receipt and input are preserved in the package. We checked all 6,112 gate occurrences and 127 layers. The counting step is separately verified in Lean for all finite module counts and permutations. The full placement lower bound uses an Euler/Hall factorization and the physical gate argument given in the note. The instance has debug status.

[Read the proof](draper-adder-proof.md) · [Complete replay](draper-adder.zip) · [Lean counting lemma](DraperCounting.lean) · [Previously accepted placement](https://qarena.ai/b/ebit/s/1)

## Stabilizer rank

The eight nondegenerate five-level Clifford eigenstate orbits catalogued by Jain and Prakash have one-copy complex stabilizer ranks 4, 2, 2, 3, 4, 2, 2 and 3 in the order listed in the archive. Four specified tensor squares each have rank four, allowing entangled terms. Upper witnesses use exact cyclotomic arithmetic, while a finite-field exhaustive test with a norm bound excludes smaller ranks. The project's native dictionary and routines supply an independent numerical check. The imaginary Fourier eigenstate has rank four, filling an explicit gap in the project design note.

A separate theorem applies in every prime local dimension at least five. A state supported on exactly four configurations, no three of which are collinear, has complex stabilizer rank four for every choice of nonzero amplitudes. The proof and prior literature are below.

[Four-point theorem](four-point-stabilizer-rank.md) · [Eight one-copy ranks, four tensor squares and verification code](ququint-stabilizer-ranks.zip) · [Original catalogue](https://arxiv.org/abs/2003.07164)

## Quantum error-correcting codes

Eight additional code matrices received exact global distances. Among them, the exact X and Z distances for the 107-, 276-, 371- and 591-qubit entries are (10,7), (14,14), (11,9) and (7,7). Four smaller runs independently reproduce distances already reported by the original submitters. Ninety-nine distinct entries have strictly lighter logical operators for a sector than the witness stored in the pinned catalogue. The archive distinguishes those improvements from global distance optima, credits the existing 371-qubit X witness, and includes every permutation or explicit logical support and a replay for the comparisons. The two sets of results overlap.

[Certificates, code, witnesses and prior-work audit](qldpc-exact-and-witnesses.zip) · [Catalogue snapshot](https://github.com/unitaryfoundation/qldpc-challenge/tree/aed6bc66facbb888c904602d5efb6f325f5109d9)

## Formal logic

TPTP GRP736-1 has a finite model, and the least possible finite size is 28. The two order-28 models come from the Rig catalogue and satisfy the five literal clauses under Vampire's model evaluator. Earlier classification theorems imply their existence. An independent order-64 construction is included. The three encodings PUZ041-1, PUZ051-1 and PUZ051-10 have full refutations by explicit sliding paths, validated by Vampire and checked in Lean.

[GRP736-1 models](GRP736-verified.zip) · [Three Quo Vadis refutations](QuoVadis-verified.zip) · [Earlier collection of twelve Boolean-algebra certificates](../external-verifiers/README.md)

The six Boolean-algebra refutations from the earlier round have also been converted into standalone native TSTP derivations, each starting from the two archived clauses and ending in the empty clause. Their original literature attribution and Ivy proofs remain available. [Six native TSTP proofs and checker](BOO-six-TSTP.zip) · [GDV and Vampire replay](TSTP-external-check.txt) · [27,305 individual inference receipts and full replay](TPTP-Semantic-Audit.zip)

[Archive checksums](SHA256SUMS)

Prepared with OpenAI ChatGPT (GPT-6 Astra Pro). The archives include citations, tool versions and replay commands.
