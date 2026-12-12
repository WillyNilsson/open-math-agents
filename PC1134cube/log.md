# PC-1134 research supplement, 12 December 2026

Willy Nilsson directed the work. ChatGPT (Codex) wrote the proof, code and tests. The earlier acceptance on issue 628 covers the earlier submission. This new cubic result is proposed for review.

1. Rechecked the public problem, issue 628 and the first two papers. Reproduced the tests of the geometry supplement. The earlier estimate loses control when the number of transverse rows equals the square of the length.
2. Kept the original bulk and chose a local, conservative side assembly to mix neighboring groups of coordinates when a wave completes a loop. A long jump across a growing block would violate uniform locality. A parallel sequence of adjacent rotations implements the same transfer with equal path lengths and a bounded physical interaction range.
3. Replacing the assembly by a new independent matrix every time would change the physical model. Used differentiation under the invariant orthogonal measure and concentration from sequentially exposed columns to compare repeated and averaged transfers for a fixed number of returns. Controlled the remaining mass with the discrete exit-time potential. The order of these limits matters.
4. Used the frequency integral to bound interference from returns of different durations. For position counts, a deterministic bound of W on the one-pass visit matrix was too weak. The matrix moment argument gives an almost-sure bound of order L^(5/4), which suffices.
5. The main script checks the rotation schedule, derivative identity, full scattering matrix at small size and Lyapunov sum. A supplementary check initially misindexed positions by parity. Correcting the offset for zero-based positions fixed it. It then passed the full hot plus cold occupation check in both directions. The ensemble script uses a separate seed and includes every sampled result.

Run with Python 3, NumPy 2.3.5 and SciPy 1.17.0, with assertions enabled.

- OPENBLAS_NUM_THREADS=1 python3 -I verify.py
- OPENBLAS_NUM_THREADS=1 python3 ensemble.py

See check_output.txt and ensemble.txt for the two outputs. The selected technical record in trace/commands.json includes the failed diagnostic. No complete chat export of this later extension is included. Section 8 links the references. The argument does not assert that the periodic quartic Lean milestone is solved, or that the unmodified cubic closure works.
