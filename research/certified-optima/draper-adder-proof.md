# The distributed 64-bit Draper adder costs exactly 224 Bell pairs on QArena

**Theorem.** Every placement of the 128 qubits in QArena's `add64-k16` on eight modules of 16 qubits needs at least 224 Bell pairs under the board's one-link star protocol. QArena's accepted bit-slice placement uses 224. This proves global optimality for the specified instance. QArena already had the optimal placement. This contribution establishes the missing lower bound.

The benchmark is an unranked debug instance. The original quantum addition circuit was published by Thomas Draper in 2000. QArena's instance and accepted score are from November 2026. The theorem concerns a fixed circuit, fixed balanced placement, and the board's cost model. No claim about the minimum entanglement for every way of performing quantum addition is needed.

## A matching lower bound for arbitrary placements

Let the two registers be x₁,…,xₙ and y₁,…,yₙ. The two Fourier transforms contain a controlled interaction between every pair of distinct x qubits. With the bit indices ordered appropriately the addition layer contains xᵢ–yⱼ for i ≤ j. Give the qubits distinct ranks r(yᵢ)=i and r(xᵢ)=2n+1−i. Every pair of distinct qubits of rank sum at least 2n+1 therefore interacts. The two ranks of each bit pair xᵢ,yᵢ add to 2n+1.

A Bell pair in the board protocol serves a star with one qubit as center, into exactly one other module, within one segment of the center's timeline. For any given pair of modules, a collection of gates sharing no physical endpoint consequently requires at least one Bell pair per gate. Breaking a physical wire into several time segments preserves this lower bound. Costs add over distinct module pairs.

Suppose there are m modules, each with 2h qubits, so n=mh. Fix **any** balanced placement. Make a multigraph whose vertices are the modules. For every bit i, draw an edge between the modules of xᵢ and yᵢ. Allow a loop when both endpoints are local and count its degree twice. Each module has degree 2h.

Partition the edges into h sets, each with one incoming and one outgoing edge at every module. For completeness, direct an Euler circuit in each connected component. Split each vertex into its outgoing and incoming copies to get an h-regular bipartite multigraph. For a set S on the outgoing side, the h|S| edges into its neighbors imply that there are at least |S| such neighbors. Hall's theorem gives a perfect matching. Removing it and repeating proves the claimed partition, including for multigraphs with loops in the original graph.

Fix one set. In module a call the physical token on the outgoing edge uₐ, and in module b call the token on the incoming edge vᵦ. These are distinct tokens even on a loop. The incoming edge at b starts at a unique module p(b), and p is a permutation. Its two tokens belong to one bit pair, so

    r(vᵦ) = 2n+1 − r(uₚ₍ᵦ₎).

The pair (uₐ,vᵦ) has rank sum at least 2n+1 exactly when r(uₐ) ≥ r(uₚ₍ᵦ₎). Both lists run through the same m distinct outgoing ranks. Exactly m(m+1)/2 ordered module pairs satisfy the inequality. At most m of these are local, which leaves at least m(m−1)/2 remote gates.

For a fixed unordered module pair {a,b}, the two possible orders use the endpoints uₐ,vᵦ and uᵦ,vₐ. These are four distinct physical qubits. Different sets in the partition use different bit edges and hence different physical qubits. Thus all the counted gates for this module pair form one matching, even after combining sets. A qubit can appear again in counts for another module pair because the board charges the two links independently.

The lower bound for every placement is therefore **h m(m−1)/2**. With h=8 and m=8 this is **224**.

For the same ordered Draper circuit the bound is sharp at every such size. Place h consecutive bit pairs in each module. For an earlier block A and a later block B, every crossing gate touches one of A’s h register-x qubits. Such a qubit participates in the forward Fourier rotations with the later x qubits after its Hadamard, the central rotations with the later y qubits, and the inverse Fourier rotations before its inverse Hadamard. All these interactions lie in one segment of this qubit. One star per earlier x qubit into B therefore suffices. This realizes h Bell pairs on each of the m(m−1)/2 module pairs. This family statement uses the stated gate ordering in addition to the threshold pattern used for the lower bound.

## Upper bound and reproducibility

QArena submission 1 already attains 224 by grouping eight consecutive bit pairs in each module. The archived placement and official verifier receipt are included with their original attribution. The receipt identifies verifier version `c2dbf53bda74`. It records the result for this placement. The universal lower bound is the theorem above.

Run `python3 verify.py` with standard Python. It checks the archived placement hash and official verdict, reconstructs the gate counts per layer, constructs the proof's disjoint gates and checks them with a second routine that knows nothing about the factorization. It also tests every balanced partition up to relabeling for the small sizes reported in the output, and 1,000 seeded 128-qubit placements. These finite tests exercise the implementation. The argument applies to every placement. To generate evidence for another placement, use `python3 verify.py --placement placement.json`. Add `--instance add64-k16.json` to verify the literal gate endpoints. The archived official input has SHA-256 `94fd13c4b82188094df5edb6380dc74807824a4f50eb85253420a9e3095f13af`. A second implementation, `python3 verify_official.py`, compared the literal 4,096-edge physical graph with the threshold graph and assigned every remote gate in all 127 layers to one of exactly 224 stars, checking every segment boundary. No sign-in is required to replay the archived public upper-bound receipt.

## Lean check of the counting step

`DraperCounting.lean` formalizes the per-factor counting inequality for every module count and every permutation. It proves how many ordered pairs qualify and bounds how many remote pairs survive after removing the diagonal. It was checked with Lean 4.33.1 and Mathlib commit `0df444a360eaa60ab8c11dca51a86af692955474`. The printed axiom list contains `propext`, `Classical.choice` and `Quot.sound`. In an environment with this Mathlib, run `lake env lean DraperCounting.lean`. The Euler/Hall decomposition and the connection from disjoint gates to the physical protocol are proved in prose above. The local transcript is in `check.log`.

## Sources

- [Board specification, cost model, baselines and prior bounds](https://qarena.ai/b/ebit)
- [Official accepted upper bound](https://qarena.ai/b/ebit/s/1) and [machine-readable submission receipt](https://qarena.ai/api/v0/submission/ebit/1)
- [Instance data page](https://qarena.ai/b/ebit/files)
- [Thomas G. Draper, Addition on a Quantum Computer, 2000](https://arxiv.org/abs/quant-ph/0008033)

Prepared with OpenAI ChatGPT (GPT-6 Astra Pro). The placement is QArena's published work, with its license sidecar included.
