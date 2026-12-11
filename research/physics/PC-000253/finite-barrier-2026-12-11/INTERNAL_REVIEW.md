# Independent internal audit

This review was performed by a separate ChatGPT agent and checked by the parent agent before publication. It is not external human review or Physics Commons acceptance.

The audit matched every face and cell support against Daguerre–Kim's public Tables IV/V and, privately, the registered checker. One-based qubit labels and the Lean `Fin 15` index shift agree. A separate integer comparison confirmed the cost and endpoint definitions on all 32,768 error masks.

`ReachesWithin b` quantifies an arbitrary natural path length and an arbitrary path into the 15-bit state space. It requires the empty start, the complete odd-total/even-cell endpoint test, actual single-bit moves, and a bound on all 18 face parities at every visited state. No length bound or simplicity condition is imposed. The explicit three-flip path proves this feasible set is nonempty at bound 4. `Nat.find` then defines its true minimum; the first-exit cut theorem proves every feasible bound is at least 4.

The written dressed-coset argument is sound: the ten independent functions `x_i` and `x_i*x_j` span the face supports and equal the kernel of the five parity constraints. The all-ones coset supplies all 1,024 allowed endpoints. The three-flip operator is a dressed subsystem-code logical X. It is not the gauge-fixed qRM logical-X operator, whose X-distance is seven in the source paper.

The final energy calculation explicitly assumes J>0. Every X-error operator commutes with the X-face part of the full Hamiltonian and changes the Z-face expectation signs, yielding the expectation increase 2J times the syndrome height. Thus the finite minimum peak expectation increase is 8J on the specified prepared Pauli orbit. This does not turn the states into Hamiltonian eigenstates or prove a spectral or thermal-lifetime result.

All 32 named formal declarations were audited with only `propext`, `Classical.choice`, and `Quot.sound`. The finite checks use ordinary kernel `decide`, not `native_decide`. The formal theorem is the syndrome optimization; the physical Pauli-orbit interpretation is a separate written calculation.

Final main Lean source SHA-256:
`265823fe92bf93aa0d6d2dabc751b4787c863bbd8c02f8710360d1ca224a4602`.

The exact published `submission/` directory was additionally run through the unchanged registered checker. It contains only the certificate with SHA-256
`a1abb1c0057c942de513bc55c8067bde0883c3d96a26dded3a3d53a224158912`.
The raw verdict and redacted invocation receipt are included.
