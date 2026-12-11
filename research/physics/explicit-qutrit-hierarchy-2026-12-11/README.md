# Explicit exponential boundary-correlation thresholds with fixed interactions

Research directed by Willy Nilsson; derivation, implementation and internal checks by ChatGPT, 11 December 2026.

**The main theorem removes genericity from the prior qutrit hierarchy.** For every L≥1, use one boundary qubit and L genuine three-level sites. The unit-strength fixed-alphabet Hamiltonian H=P_{L,2}−B−B† and its boundary phase rotation by pi/3 are exactly isospectral, have operator norm separation one, and have identical Gibbs X-probe words of every order less than M=2^L at all finite real inverse temperatures. A length-M distinguishing word exists at every such temperature.

- [PROOF.md](PROOF.md): complete written all-temperature proof. Infinite temperature uses an exact noncommutative homogeneous trace identity, rather than a generic spectral assumption. Nonzero temperature uses positive sector propagation and analytic continuation.
- [CONTROL.md](CONTROL.md): complete written all-size proof of exact simultaneous controllability with one private ancilla qubit and instantaneous joint ancilla/boundary gates, giving finite perfect discrimination. This is an existence result without a quantified upper bound on synthesis resources.
- The previous exact lower bounds on boundary interaction count and total unknown evolution time for Gibbs-initialized observers apply by the same modular-charge mechanism. Strict two-body qubit-only chains remain open outside the previously proved boundary-phase symmetry obstruction.
- Reproduce the independent tests with Python, NumPy and SciPy:

      OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python explicit_qutrit.py
      OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python control_rank.py

The tests use exact modular full-matrix arithmetic, arbitrary-precision integers and exact rational centered traces, together with finite-temperature floating-point diagnostics. See VERIFICATION.md for formalization scope.

No independent expert acceptance, discovery priority, efficient protocol, or registered Physics Commons problem resolution is claimed. The result is a standalone research theorem intended for technical review. Related quantum Hamiltonian identification literature includes Liu et al., arXiv:2610.02157, with a different reference-backbone access model.
