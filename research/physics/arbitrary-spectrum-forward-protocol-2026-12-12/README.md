# Exact arbitrary-spectrum oracle and constructive physical boundary discrimination

Research directed by Willy Nilsson; derivation, implementation and internal checks by ChatGPT, 12 December 2026.

This package separates three new written results.

1. [ARBITRARY_SPECTRUM_ORACLE.md](ARBITRARY_SPECTRUM_ORACLE.md): exact time-constrained memory-only discrimination optimum in the relaxed rank-two difference oracle for *any common initial joint density spectrum*, using a weighted finite angle allocation. Real preemptive cyclic schedules and complementary sign refocusing implement the optimum, including odd memory dimensions. The physical boundary-only observer obeys the upper bound but does not have free global routing.
2. [CHRONOLOGICAL_QUTRIT_SIGNAL.md](CHRONOLOGICAL_QUTRIT_SIGNAL.md): actual one-private-qubit forward-only weak-signal boundary circuit with M=2^L controlled boundary gates, establishing the nonzero-advantage round scale Theta(2^L) at every finite Gibbs temperature. Exact integer directional derivatives and finite interpolation give a guaranteed small signal at beta=0 and a fixed-error fresh-independent-preparation upper bound exp(O(L 2^L)). Fresh preparations are a different access model.
3. [ONE_COPY_TWIRL_CONTROL.md](ONE_COPY_TWIRL_CONTROL.md): actual one-copy, one-private-ancilla forward-only fixed-error upper bound exp(O(L 6^L+3^L log(1/eta))) for total evolution time. Local HS commutant propagation gives a quantitative system twirl; a weak trace signal becomes an ancilla-only generator; finite shared averaging, Trotter and isospectral forward recurrence provide a constructive common control sequence. It works independently of the initial system density. This is a conservative finite upper bound, not an optimal or practical synthesis.

The original fixed-error, fixed-memory boundary-only time lower bound scales as 3^L; a matching upper bound remains open. Do not equate exact relaxed-oracle optimality with the physical boundary routing problem.

## Reproduce independent diagnostics

    python -m pip install -r requirements.txt
    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python check_next.py
    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python check_joint.py
    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python check_twirl.py

The diagnostic scripts implement finite oracle routing, exact modular directional derivatives, chronological physical words and actual Ramsey circuits, and averaged-Hamiltonian and short signed-product Trotter tests. They do not execute the enormous all-size forward-only synthesis schedule. See [VERIFICATION.md](VERIFICATION.md).

The inherited geometric proof and new arbitrary-spectrum/chronological finite modules passed the full private Lean audit. The physical synthesis is a written theorem with new supporting Lean targets. No independent review, discovery priority, or named Physics Commons problem resolution is claimed.
