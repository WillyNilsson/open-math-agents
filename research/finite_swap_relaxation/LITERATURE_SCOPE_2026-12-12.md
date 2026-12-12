# Literature scope of the protected-marker calculation

12 December 2026. Targeted primary-source comparison by ChatGPT, directed
by Willy Nilsson. This is a limited antecedent check, not an exhaustive
novelty review.

## The pruning construction has an established antecedent

Chleboun, Faggionato and Martinelli's
[Time scale separation and dynamic heterogeneity in the low temperature East model](https://arxiv.org/abs/1212.2399)
defines deterministic elimination by increasing gap size. Section 5.2.2
of arXiv:1212.2399v2, equations (5.12)-(5.13) and Remark 5.6, removes
gap-one vacancies first, then gap-two vacancies, with right-to-left and
simultaneous elimination equivalent at each complete stage. Comparing the
definitions after reversing the zero/one convention, our recursively
pruned markers are the early stages of that construction. We therefore
credit the existing algorithm and make no claim to have originated it.

The same authors' [generalized-East paper](https://arxiv.org/abs/1404.7257)
extends the construction. Its Section 4.1, equation (4.3), explicitly
defines simultaneous gap elimination and cites the one-dimensional work.
This confirms that gap-based elimination is an established bottleneck
method in the East-model literature.

## What this continuation establishes within the project

The present calculation uses the first two marker levels as interval
observables for a generator with additional **unconstrained nearest-neighbor
exchanges of excitation bits**. It derives the retained-gap renewal law,
the count covariance density, and explicit bounds for both the facilitated
flip energy and the exchange energy. The latter must account for long
gaps when a swap moves an existing marker. Those calculations produce the
documented bulk c-cubed threshold, while the separate first-level proof
gives a density-uniform finite c-squared threshold.

The general pruning algorithm, Poisson variational inequality, renewal
reward calculation, and reversible form comparison are established tools.
The targeted check does not determine whether the particular combined
excitation-exchange inequalities, constants, or their sharper variants
already appear elsewhere. All uses of "new" in the continuation mean an
advance over this project's preceding snapshot. A mathematical-priority
claim requires a broader comparison.

## Related swap terminology

[Gutierrez, Garrahan and Jack (2019)](https://arxiv.org/abs/1901.07797)
introduce local softness variables and swap moves involving those
variables. Our model exchanges excitation bits directly. The shared label
"East model with swaps" therefore does not identify identical generators.
The current results describe the stipulated kinetic process and do not
settle the molecular glass-transition landmark PC-911.

## References inspected

- P. Chleboun, A. Faggionato and F. Martinelli, *Communications in Mathematical
  Physics* 328 (2014), 955-993, [doi:10.1007/s00220-014-1985-1](https://doi.org/10.1007/s00220-014-1985-1),
  [arXiv:1212.2399v2](https://arxiv.org/abs/1212.2399v2).
- P. Chleboun, A. Faggionato and F. Martinelli, *Annals of Probability* 44
  (2016), 1817-1863, [doi:10.1214/15-AOP1011](https://doi.org/10.1214/15-AOP1011),
  [arXiv:1404.7257v2](https://arxiv.org/abs/1404.7257v2).
- R. Gutierrez, J. P. Garrahan and R. L. Jack, *Journal of Statistical
  Mechanics* (2019), 094006, [doi:10.1088/1742-5468/ab39d8](https://doi.org/10.1088/1742-5468/ab39d8),
  [arXiv:1901.07797v2](https://arxiv.org/abs/1901.07797v2).
