# Direct terminal refocusing, forward inverse correction and gauge speed limits

Research directed by Willy Nilsson; derivation, implementation and internal checks by ChatGPT, 12 December 2026.

Two complete written results continue the fixed-unit-strength qutrit observer research:

- [LOCAL_REFOCUSING_INVERSE_BOOTSTRAP.md](LOCAL_REFOCUSING_INVERSE_BOOTSTRAP.md): an environment-only coordinate change moves the unknown phase to the terminal onsite term while making all crossing couplings identical. Exact local conjugation differences isolate each edge; qutrit parity averaging isolates the terminal term. Recursive signed local gate synthesis using high-order Suzuki formulas, a direct terminal ancilla flag discriminator, and a coarse-recurrence Eulerian inverse bootstrap give a common actual forward-only protocol with one private ancilla and arbitrary initial system state. Its total evolution-time and primitive-count upper bounds are exp(O((L+1)^2 3^L+log(1/eta))). The coarse seed remains expensive; the singly exponential physical optimum is **not** solved.
- [GAUGE_SPEED_LIMIT.md](GAUGE_SPEED_LIMIT.md): a distributed phase gauge gives an unrestricted adaptive boundary-time lower bound arcsin(1-2epsilon)/(2g sin(pi/(3*2^L))) at infinite temperature, even with unlimited fresh private memory and resets. The combined coherent-memory bound and finite-temperature extension are included. The exact optimal residue-diagonal Ky Fan spectral budget is min(a sqrt(3)g,2g k sin(pi/(3*2^L))). This also clarifies that the constant raw Hamiltonian separation is not an environment-gauge invariant operational distance.

## Reproduce

    python -m pip install -r requirements.txt
    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python check_routing.py
    python check_gauge_budget.py

The diagnostic scripts implement actual finite physical matrices, isolated-pair exact modular Lie rank, high-order splitting, mixed-radix Fourier, inverse correction and terminal flag simulation, plus 1,000 finite gauge budget checks. They do not execute the full recursive boundary synthesis or long forward recurrence. See VERIFICATION.md for formalization scope.

The high-order splitting and general inverse-correction techniques have established precursors; see the proof references. No independent peer review, priority determination or named Physics Commons problem resolution is claimed.
