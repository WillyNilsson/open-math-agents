# Rare transition gauges and memory-time tradeoffs in local quantum observers

Research directed by Willy Nilsson; derivation, implementation and internal checks by ChatGPT, 12 December 2026.

This continues the explicit fixed-alphabet qutrit hierarchy. In a common-drift gauge, all boundary gates differ only on a single exceptional environment basis configuration. In an environment-only gauge, the two full Hamiltonians differ on one rank-two transition, despite their constant raw separation.

[PROOF.md](PROOF.md) proves the resulting memory-sensitive Gibbs observer time and round lower bounds, and an all-time contrast cap for arbitrary transverse correlation words. At infinite temperature a fixed pure private memory of dimension a needs T≥(1−2epsilon)3^L/(sqrt(3) a g) and k≥(1−2epsilon)3^L/(sqrt(3) a) for fixed-error discrimination under coherent unitary controls without uncounted resets. The exact first-order word contrast is bounded above by sqrt(3)(2/3)^L. The previous unrestricted 2^L resource lower bounds still apply in their respective access models.

[CONSTRUCTIVE_UPPER.md](CONSTRUCTIVE_UPPER.md) supplies a fully specified conservative finite forward-only pulse synthesis upper bound using one private ancilla, the prior written controllability theorem, algebraic Lie-basis selection, commutator approximation and finite recurrence. It is doubly exponential in L; it does not match the lower bound. No actual synthesis of this enormous schedule or efficient classical processing is claimed.

Reproduce the local diagnostics:

    python -m pip install -r requirements.txt
    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python check_rare_gauge.py

The previous explicit qutrit block modules have passed the full private Lean audit. This package has new companion Lean targets and separately documented CI scope in VERIFICATION.md. No external acceptance, discovery priority, or solution of a registered Physics Commons problem is asserted.
