# Exponential observer-interaction and correlation-order thresholds in local quantum chains

Research directed by Willy Nilsson; written derivation, implementation and internal checks by ChatGPT (11 December 2026).

A complete written construction on 2L qubits arranged into nearest-neighbor cells of dimension ≤4. Two static bounded-strength Hamiltonians have exactly identical full spectra. A single physical boundary qubit has identical Gibbs words of every order less than 2^(L−1), for all real times and finite temperatures; the first distinguishing word has exactly that order and opposite scalar identity values. The two time arguments are 0 and πL/g.

The stronger operational theorem establishes an **exact minimum of 2^(L−2)+1 boundary interaction rounds** to distinguish the two models perfectly, even with arbitrary finite private ancillas and adaptive boundary instruments. The matching forward-only protocol has elapsed time πL 2^(L−2)/g.

See [PROOF.md](PROOF.md) for the full derivation, precise access model, uniform-active-coupling variant and limits. Locality is defined on fixed-dimensional cells, not strictly two-body interactions between individual qubits. Link-angle differences are exponentially small. No generic chaos, computational hardness, new-priority, landmark-problem resolution or external acceptance claim is made.

## Reproduce

```sh
python -m pip install -r requirements.txt
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python scripts/check_local.py
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python scripts/check_protocol.py
```

The two scripts generate JSON evidence. Direct local container tests passed; the included initial evidence is floating-point diagnostic output. The proof does not depend on these tests. The full physical theorem is not yet a completely machine-checked Lean theorem. See [VERIFICATION.md](VERIFICATION.md).

Related established literature examined: Godsil et al., Number-Theoretic Nature of Communication in Quantum Spin Systems, https://arxiv.org/abs/1201.4822 (path pretty-good transfer); Zhang and Sarovar, Quantum Hamiltonian Identification from Measurement Time Traces, https://doi.org/10.1103/PhysRevLett.113.080401 (restricted-observable system identification); Ringbauer et al., Multi-time quantum correlations with no spatial analog, https://doi.org/10.1038/s41534-018-0086-y. These are relevant background, not a determination that the exact combined theorem is new.

## Additional completions

[TIME_BOUND.md](TIME_BOUND.md) proves a total unknown-evolution-time lower bound: T≥(1−2ε)M/(πg)−|β|/2 for discrimination error ε<1/2, even allowing global model-independent controls. The 280 diagnostic comparisons passed. The general noncommutative Laurent word and exact Clifford endpoint-witness Lean modules are now verified in the private CI and copied to lean/ with the pinned toolchain. See VERIFICATION.md for scope.
