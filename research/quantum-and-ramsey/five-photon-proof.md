# The five-photon path has exact Type-I fusion cost (28, 10, 7)

On QArena's `fp-path5`, the optimum is **28 expected supplied photons, 10 expected fusion attempts, and 7 peak live photons** in the stated lexicographic order. The first two numbers are individual lower bounds. The live-photon bound applies to every policy attaining 28 expected supplied photons. Browne and Rudolph supplied the fourteen-Bell-pair construction in 2005. QArena implemented it as public submission 3 and specifically recorded five-photon optimality as unknown. This note supplies lower bounds under its rules. It does not claim priority across every resource model in the linear-optics literature.

## A bound that covers all adaptive policies

Stop just after the first fusion producing any connected component with at least five vertices, even if its graph differs from the path. Every policy that produces the path must reach this time. A source cannot create such a component, and free local complementations, measurements and relabellings cannot join components. We include the outcome before an optional subsequent discard, so the stopping time applies even if an oversized component is immediately trimmed.

Give each connected component a charge according to its number of vertices. Before the stopping time the charges add over components. At the stopping time give the entire graph the charge in the last column and freeze the process.

| Charge | 0 or 1 | 2 | 3 | 4 | Stopped |
| --- | ---: | ---: | ---: | ---: | ---: |
| Supplied photons, P | 0 | 2 | 8 | 17 | 28 |
| Fusion attempts, F | 0 | 0 | 2 | 5 | 10 |

A fresh Bell pair adds exactly two to P and zero to F. Local complementation preserves connected components. Measuring away vertices may split a component. A split of at most four vertices cannot increase either charge because both functions are nondecreasing and superadditive through size four. A fusion within one component leaves fewer vertices in that component on both outcomes, so it also cannot increase either charge.

For a fusion of distinct components of sizes a,b in {1,2,3,4}, success joins them and consumes one vertex. Failure removes one vertex from each and can split the survivors. Thus the two outcomes have a combined charge bounded, for the affected components, by

    w(min(5,a+b−1)) + w(a−1) + w(b−1).

This expression is at most 2(w(a)+w(b)) for P, and at most 2(w(a)+w(b)+1) for F. There are only ten unordered size pairs. For a stopping outcome we assign the fixed target value and omit all other live components, which can only help the bounds. As fusion has probability one half in each branch, the expected increase in charge is at most the resource paid for that step.

Initially the charge is zero. Sum the conditional inequalities up to a fixed number of steps of the stopped process. Its expected charge is at most its expected cumulative cost. All accepted policies halt almost surely, and their live-photon cap bounds the charge. Bounded convergence on the charge and monotone convergence on the cost give at least 28 expected supplied photons and 10 expected fusion attempts. Any operations after the first size-five component have nonnegative cost. This proof includes policies that recycle arbitrary branch fragments, use local Clifford operations, or route through graphs other than paths.

## Why seven photons must be live in a photon-optimal policy

For a cross-component fusion of sizes 2 and 3 the P bound is strict. The incoming charge is 10, whereas the expected outgoing charge is at most (17+2)/2 = 9.5. If any such fusion were attempted with positive probability before the stopping time, its positive expected slack would force expected photon cost strictly above 28. A first four-vertex component must be created by precisely this fusion. Consequently a photon-optimal policy never has a four-vertex component before stopping.

With all components of size at most three, the first component of size at least five must be made by fusing two size-three components. On the first occasion that two triples coexist, their number must just have risen from one to two. Free operations cannot create a triple from a component of size at most three. A fusion that increases the triple count must successfully fuse two pairs; a triple plus an isolated photon can at most preserve the triple count. The existing triple and two incoming pairs therefore occupied at least seven live photons. This is a peak constraint even if a policy takes the relevant branch with small probability.

## Achievability and rerun

QArena submission 3 is a five-state recycling policy. It builds two three-photon paths and fuses their endpoints. Failure leaves two Bell pairs available for rebuilding. The exact board receipt, unchanged submitted bytes and the source's license sidecar are included. Run `python3 verify.py` from this directory. It replays both branches of all four fusion states directly from the graph rules and solves both expectation systems over rational numbers. The result is 28, 10, 7. No new leaderboard score is involved.

The same script exhausts all connected labelled graphs of sizes one through four and every internal and cross-component fusion choice up to equivalent ordering of the input components. It also checks local complementations and every subset deletion. The proof above explains why these local cases imply a lower bound for arbitrary policies. The exhaustive checks provide an independent check of the graph rules and the charge inequalities.

Lean 4.33.1 checks the complete size-inequality tables, strict drift for a 2+3 fusion, the fragmentation inequalities, and the finite weighted summation lemma. With Mathlib commit `0df444a360eaa60ab8c11dca51a86af692955474`, run `lake env lean FusionPotential.lean`. The passage from physical graphs to component sizes, the stopping-time argument, and the peak argument are written proofs. See `lean.txt` and `replay.txt` for the recorded checks.

## Sources

- [QArena rules, statement of the optimality gap, and score](https://qarena.ai/b/fusion)
- [Exact official acceptance record for submission 3](https://qarena.ai/api/v0/submission/fusion/3) and [unchanged policy](https://qarena.ai/a/1872.json)
- [Daniel E. Browne and Terry Rudolph, Resource-Efficient Linear Optical Quantum Computation, Phys. Rev. Lett. 95, 010501 (2005)](https://doi.org/10.1103/PhysRevLett.95.010501)
- Related optimization literature includes [Kieling, Gross and Eisert, Minimal resources for linear optical one-way computing](https://arxiv.org/abs/quant-ph/0601190) and [Gross, Kieling and Eisert, Potential and limits to cluster-state quantum computing using probabilistic gates](https://arxiv.org/abs/quant-ph/0605014). Their fixed-inventory expected-length objective differs from this benchmark's expected cost to a prescribed target.

Prepared with OpenAI ChatGPT for Willy Nilsson, November 30, 2026.
