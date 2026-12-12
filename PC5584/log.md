# Work log

1. Read PC-5584 and the designated source, especially survey equations (34), (44), (47). The determinant problem requires idempotency. A pure interacting wave function only needs pure representability of the one-body matrix.
2. Considered explicit occupation rounding and local orbitals. Ordinary dependent rounding only gives a mixture. Searched for generalized Pauli constraints and opened Reuvers, arXiv 1911.00471v3. Read Proposition 18 with m=1 and the surrounding finite-dimensional argument.
3. Scale the surrogate mass to N+8, then scale the one-body matrix down. The extra cost is absorbed by the Gagliardo–Nirenberg correction for every d at least two. To pass to infinite dimension keep all leading occupations fixed, rather than normalizing the truncation and potentially violating the cap.
4. The official task returned HTTP 401. The catalogue scope covers both branches. The manuscript establishes only the unrestricted pure-state branch. No Lean certificate or automatic verdict is claimed.
5. Python 3 standard library, run python3 -I verify.py. The optional checks illustrate occupation-tail compression and the scalar inequalities. The proof uses Reuvers's theorem, not sampling. trace/commands.json contains selected redacted computation calls and outputs.
6. ChatGPT (Codex) developed the derivation, implementation and draft. Willy Nilsson directed the research.
