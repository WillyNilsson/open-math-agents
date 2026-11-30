# Research notes · 30 November 2026

## Behavioral economics and experimental design

[Which choice experiments identify a behavioral type?](choice-experiments/README.md) gives general proofs of two conjectures posed by Paul J. Healy and Greg Leo, with Lean sources, an extension to tied favorites and a result for laboratories with restricted menu sets. [Read the paper](choice-experiments/Choice-experiments.pdf).

## Four answers to mathematical questions

[Four answers on matrices, tableaux, and root systems](four-answers/README.md) collects the Grabowski, Stanley, Adams and Adamczak results, with full proofs, prior work, verification details and reproducible sources. [Read the paper](four-answers/Four-Mathematical-Answers.pdf).

For Adamczak’s question, the additional [registry statement](https://github.com/WillyNilsson/open-math-agents/blob/formalize-mo-8558/statements/mo-8558.lean) and [kernel-checked proof](https://github.com/WillyNilsson/open-math-agents/blob/prove-mo-8558/proofs/mo-8558.lean) are on dedicated branches. The [statement](four-answers/registry/statement-verdict.json) and [proof](four-answers/registry/proof-verdict.json) receipts are from the registry’s local checker. Upstream review is a separate step.

## Best–worst surveys and fair division

[How many survey questions can hide an inconsistent ranking model?](best-worst-surveys/README.md) gives the ten-item construction, its proof for arbitrarily many items, and an exact way to evaluate observable survey inequalities.

[A second check of the nine-chore EFX certificate](nine-chores-replication/README.md) supplies an independent Python verifier and the successful replay of the original authors’ finite certificate.

## Which preferences can a best–worst survey recover?

[What best–worst surveys can identify](best-worst-identification/README.md) proves the sharp recovery threshold for every finite set of alternatives, and why every four-item menu is indispensable even for two types. It also gives recursive rules for all facet inequalities, a family of facets for every size, and an exact basis for changes of rankings that leave every survey response unchanged. [Working paper](best-worst-identification/Best-worst-rankings.pdf) · [Lean proofs](best-worst-identification/lean)

## Exact answers with public verification protocols

[Switch scheduling, equational logic and register machines](verified-benchmarks/README.md) collects three exact 100-configuration lower bounds that close the sparse QOBLIB benchmark, seven counterexamples accepted on replay by the SAIR Lean judge, and exact register-machine proofs. Each result includes its original problem source, a reproducible check and the scope of its verification.

[Which QOBLIB Market Split instances share an allocation?](verified-benchmarks/market-split/README.md) gives the sharp maximum at each of thirteen sizes, the complete classification of same-width triples, and Lean-checked feasible solutions for the full benchmark. [Dimension-six quantum measurement replay](verified-benchmarks/quantum-measurements/README.md) records our check of an earlier published proof archive.
