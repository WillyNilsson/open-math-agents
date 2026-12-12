# Optimal rare-link oracle time and geometric memory limits

Research directed by Willy Nilsson; written derivation and independent checks by ChatGPT, 12 December 2026.

This continues the explicit fixed-alphabet qutrit observer research. In the actual boundary-only chain at infinite temperature, a pure retained private memory of dimension a>=2 and equal-prior target error epsilon require

    T >= arcsin(1-2 epsilon) max(1,D/a) / lambda

where D=2*3^L and lambda=sqrt(3)g. The proof uses the rare rank-two defect gauge and the trace-norm and operator-norm lengths of a path of subspace reflections.

[PROOF.md](PROOF.md) also solves a **separate relaxed oracle** exactly: two possible drifts 0 and Delta, with spectrum of Delta equal to (+lambda,-lambda,0,...,0), and arbitrary common instantaneous global routing. The lower bound is attained for all memory dimensions by a finite balanced cyclic schedule. A more general theorem gives the exact optimum for any two-eigenvalue mixed memory; a completely mixed memory provides no information under coherent unitary evolution at infinite temperature. The actual physical boundary-only routing problem remains open. Global reference cancellation/routing is a changed access assumption, and the original chain's independent modular-charge lower bound still applies.

Reproduce:

    python -m pip install -r requirements.txt
    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python check_geometric_budget.py

The script tests actual finite matrix identities and constructs the relaxed oracle's control unitaries. It is not a boundary-only pulse sequence. 210 diagnostic cases passed. The full mathematical proof is written, with supporting Lean modules in lean/. See VERIFICATION.md for the precise verification scope. No independent review, priority determination or named Physics Commons solution is asserted.
