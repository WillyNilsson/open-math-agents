# Exact correlation-order thresholds in finite quantum dynamics

Research directed by Willy Nilsson; mathematical derivations, numerical implementations and internal verification by ChatGPT (11 December 2026).

This is a public standalone research note, **not an announcement of a landmark problem solution, new-priority determination, or independent expert acceptance**. The observation model is explicit: ordinary ordered products of specified single-site Heisenberg probes, evaluated in the normalized trace or corresponding Gibbs state. It is not unrestricted quantum tomography.

## Complete written results

1. **Even nearest-neighbor ring.** For N≥4 even, two commuting static Ising rings with identical bond magnitudes and opposite total bond sign have equal normalized infinite-temperature trace of every transverse-probe word of length <N at arbitrary times. At length N a two-time word is an opposite scalar involution in the two systems; contrast 2, the maximum. At finite inverse temperature beta, every shorter word of length l differs by at most 2 |tanh(beta g)|^(N−l), while the order-N contrast remains 2.
2. **General signed graph against positive reference.** The exact first distinguishing transverse word order is 2 ceil(ell/2), where ell is the length of the shortest negative-sign cycle. If all cycles have positive sign, every allowed word agrees. The terminology is relative sign balance, not a claim about antiferromagnetic ground-state frustration on odd cycles.
3. **Isospectral single-probe construction.** In dimension 4m, two norm-g Hamiltonians with the same ±g spectrum and a common physical single-qubit probe agree for every Gibbs word of length <2m and differ maximally at 2m. For m a power of two, n=log2(m)+2 physical qubits give exact order 2^(n−1). This construction does not assert fixed-range locality on the selector qubits.
4. **Finite-dimensional sufficiency.** Agreement on all words through dimension d1²+d2² suffices for exact agreement on all longer words in the same alphabet, via the finite-dimensional reachable linear span. This is a standard finite-dimensional mechanism, included to delimit the problem.

The proofs are in [EXACT_CORRELATION_HIERARCHY.md](EXACT_CORRELATION_HIERARCHY.md) and [SINGLE_PROBE_MOMENT_HIERARCHY.md](SINGLE_PROBE_MOMENT_HIERARCHY.md). [VERIFICATION.md](VERIFICATION.md) distinguishes written proofs, numerical diagnostics and formal proof scopes. No gated benchmark problem definitions or private trajectory are reproduced.

## Reproduction

Python 3.12:

    python -m pip install -r requirements.txt
    python scripts/correlation_hierarchy.py
    python scripts/single_probe_hierarchy.py

The scripts write JSON diagnostics to evidence/. They use finite configuration sums and direct 2x2/4x4 or larger physical matrix products; the analytic proofs do not depend on floating-point calculations.

## Related established work (not a priority determination)

- Signed-graph switching/balance: Harary's balance theorem, as discussed in Thomas Zaslavsky, *Negative (and positive) circles in signed graphs: A problem collection*, https://doi.org/10.1016/j.akcej.2018.01.011 (available search excerpt examined; full publisher access was unavailable).
- The elementary Ising even-subgraph expansion: https://qft.org/courses/ising-model-and-graphical-expansions/ (opened).
- Scali and Kyriienko, *Learning structural balance of graphs from quantum spectral features*, arXiv:2609.11736, https://arxiv.org/abs/2609.11736 (search abstract examined; full page unavailable). Their spectral moment approach is directly related background; it does not establish priority for the present word-order claims.
- Xu and Swingle, *Scrambling Dynamics and Out-of-Time-Ordered Correlators in Quantum Many-Body Systems*, PRX Quantum 5, 010201 (2024), https://doi.org/10.1103/PRXQuantum.5.010201 (abstract examined), for higher-order dynamical probes.
- The primitive-root finite Fourier sum, elementary Pauli algebra, and finite-dimensional reachable-space argument are standard. The combination and particular exact thresholds require focused comparison with the literature.

No Physics Commons issue is claimed here: the current public index includes PC-3079 (late-time autocorrelation envelopes), PC-3084 (thermal chaos bound), PC-3654 (dual-unitary circuit correlations) and PC-1416 (computational barriers), but these finite Ising/selector results do not settle their exact general claims. We do not submit an unrelated result under those numbers.

## Sharp thermal extension

[OPTIMAL_THERMAL_CONTRAST.md](OPTIMAL_THERMAL_CONTRAST.md) gives the matching exact optimum 2u^(N−m)(1−u^(2m))/(1−u^(2N)) at every even order m≤N, where u=|tanh(beta g)|. Odd words have zero contrast; even orders ≥N attain two. The independent enumeration script `scripts/optimal_thermal_contrast.py` passed 231 comparisons. The full physical formalization remains incomplete at this snapshot.
