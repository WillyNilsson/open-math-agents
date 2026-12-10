# Formal counterexample construction for PC-3084

This continuation completes the mathematical construction that was only partial in the first Physics Commons submission. The actual engineered spin Hamiltonian, its exact matrix-exponential evolution, normalized Gibbs correlator, operator-norm and locality bounds, inert spectators, explicit integer sequence and all growth-window limits are now proved in Lean. The assembled registered theorem `PC003084.thermalChaosCounterexample` compiled under Lean 4.35.0 using only `propext`, `Classical.choice` and `Quot.sound`.

The submission thread is https://github.com/OpenRSI-Foundation/physics-commons/issues/483. It began with a partial result; the earlier manuscript and continuation records are preserved under `historical_manuscript/` and `trace/`. The present package completes the registered counterexample alternative.

## Verification outcome

The original task comparator, run locally with unavailable runtime paths rebased and compiler threads capped at one, accepted the exact registered `PC003084.thermalChaosCounterexample`. Statement and definition comparison, the permitted-axiom check, and exported-environment Lean kernel replay all passed. Its successful counterexample invocation returned exit code zero in 365.382 seconds and printed `Lean default kernel accepts the solution`.

The local checker returned `valid: true`, `level: "A"`, `milestone: "L3"`, `score: 1`. The unused universal-bound alternative is deliberately absent. The unchanged harness scores the two logically opposite alternatives separately and assigns L3 to one accepted target; accepting this counterexample resolves the written either-or question.

The untouched checker separately failed before theorem checking because `/opt/lean-env` is absent. The successful local run used the supplied outside-Judge entry point, whose commands ran unconfined in this workspace. The checker, challenge, targets, allowed axioms, comparison, replay and scoring were unchanged. This establishes local formal verification; official Judge execution, Physics Commons acceptance and external scientific review remain separate. See [the full verification account](evidence/README.md), [raw local verdict](evidence/local_adapter_verdict.json), [successful comparator log](evidence/local_adapter/comparator_3.txt), and [machine-readable status](CHECKER_STATUS.json).

## The mathematical witness

The total number of sites is `N = m + 2`. Every site is a qubit. Set

```
c = log(2) + pi/2
n0(m) = 2 floor(log(m+2)/(2c)) + 1
```

If `n0(m)+1 <= m+2`, use `n(m)=n0(m)`; otherwise use `n(m)=1`. This gives a positive odd active chain parameter at every size. The fallback changes only an initial finite part of the sequence.

The first `n(m)+1` qubits form an engineered XX chain, with edge coefficient

```
w_l = 4 sqrt((l+1)(n(m)-l)) / n(m),  0 <= l < n(m).
```

All remaining edge coefficients are zero. With the Jordan-Wigner convention used in the code, each hopping term is minus the usual spin exchange; that sign is retained consistently in the Hamiltonian and propagator. The probes are Pauli X on the first and last active sites.

The construction obeys, for every size:

- Positive site dimensions and two distinct norm-one probes.
- A Hermitian Hamiltonian supported on pairs of sites, with fixed interaction order two.
- The Euclidean operator-norm bound `||H_N|| <= 8 N`.
- The uniform local bound `||[H_N,O_i]|| <= 32` for every site and every complex one-site matrix with `||O_i|| <= 1`.

The last bound quantifies over all local matrices, including matrices different from the selected probes and matrices that are not Hermitian. Constants are sufficient uniform bounds; optimal constants are unnecessary.

## Exact dynamics and thermal identity

For every positive temperature and every real time, the actual half-density-regularized thermal squared commutator is

```
C_N(t) = 4 sin(4t/n(m))^(2 n(m)).
```

This identity is derived from explicit finite matrices. The proof establishes canonical anticommutation, the exact one-particle matrix exponential, Heisenberg evolution by a proved intertwining identity, the endpoint parity channel, and positivity of the Gibbs partition function. It then proves that the normalized Gibbs factor cancels and that identity spectators and coordinate-preserving relabeling leave the correlator unchanged.

No transfer-amplitude, evolution, partition-normalization or Gibbs identity is supplied as an unproved premise to the final construction.

## Explicit exponential window

On the interval centered at `pi*n(m)/16`, with half-width `n(m)^(1/4)/4`, use the prefactor `a_m = 4 exp(-c*n(m))`. Eventually,

```
4 exp(-c)/(m+2) <= a_m <= 4 exp(c)/(m+2).
```

Lean proves that the interval starts after a fixed positive time, its duration tends to infinity, the relative error in `C_N(t) = a_m exp(8t)(1+o(1))` tends uniformly to zero, and `C_N(t)` itself tends uniformly to zero on the same intervals.

Thus the precise registered growth-window condition holds at `T=1` with fixed rate `8`, and `8 > 2*pi*T`.

## Proof modules

| Module | Main responsibility |
|---|---|
| `ExplicitWindow.lean` | Concrete rounded odd sequence and every scalar asymptotic limit |
| `SpinTransfer.lean` | Concrete qubit operators, canonical anticommutation, parity and locality identities |
| `SpinNorms.lean` | Spectral operator norms and uniform all-probe local commutator bounds |
| `OneParticleTransfer.lean` | Exact tensor-exponential tools and auxiliary hypercube amplitude |
| `WeightedTransferODE.lean` | Actual engineered tridiagonal matrix exponential, proved by differential-equation uniqueness |
| `SpinDynamics.lean` | Exact many-body Heisenberg evolution and endpoint parity channel |
| `ParityGibbs.lean` | Gibbs square-root identity, positive partition function and normalized trace |
| `EngineeredChain.lean` | Exact thermal endpoint correlator for the engineered chain |
| `AssemblyBridge.lean` | Total finite-size fallback, numerical-window transport and spectator trace cancellation |
| `QubitConfiguration.lean` | Coordinate-preserving identification with product-site configurations |
| `ReindexGibbs.lean` | Exact norm, exponential and thermal invariance under basis relabeling |
| `ChainPadding.lean` | Zero-extended chains are exactly chains with identity spectators |
| `FullChainWindow.lean` | Actual full-size matrix family realizes the explicit scalar window |

The official-interface proof files supply the concrete registered `Family`, the exact registered two-local decomposition and the final target theorem. They are original proof code. The gated official definitions and task files are supplied separately by the task provider and are not redistributed in the public evidence package.

## Reproduction

Use Lean `leanprover/lean4:v4.35.0` and mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. The comprehensive `verify_all.py` runner accepts paths to the compiler, the four earlier support modules and the compiled dependency packages. It rebuilds the public modules, audits every named theorem/lemma and records exact source and log hashes. It uses one compiler thread to avoid excessive automatic threading in the execution environment.

The authoritative final public-module receipt is `PC3084Extension/all_verification_receipt.json`: all 17 public modules rebuilt, and all 307 named lemmas/theorems passed the complete axiom audit. The original interface proofs and exact assembled target were compiled and audited separately. The complete comparison and kernel replay evidence is under `evidence/`.

`tools/prepare_complete_submission.py` takes an authorized original `Challenge.lean` to rebuild the exact combined checked input. `tools/run_thread_capped_path_checker.py` and its sibling delegate record the path/resource-only local execution. Neither script redistributes the gated task. The public builder was reproduced byte-for-byte; see `evidence/public_builder_reproduction.json`.

## Interpretation and attribution

The result resolves the counterexample alternative of the precise registered mathematical statement, with successful local exact-target comparison and Lean kernel replay. The model describes engineered coherent transport. It does not establish chaotic or extensive scrambling, experimental behavior of a material, novelty over all prior literature, or a contradiction to the MSS theorem under its own assumptions. Independent scientific review remains separate from formal verification.

ChatGPT performed the mathematics, formalization, implementation and internal checks. Willy Nilsson directed and orchestrated the project and approved publication. Willy has not personally certified the mathematical arguments.
