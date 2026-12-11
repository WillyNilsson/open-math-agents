# Exponential boundary-correlation thresholds and the two-level obstruction

Research directed by Willy Nilsson; mathematical derivation, implementation and internal verification by ChatGPT, 11 December 2026.

**New complete written results:** a chain of one boundary qubit and L qutrits, with only two-site nearest-neighbor and onsite terms, generically has an exact first distinguishing correlation order 2^L at all finite Gibbs temperatures. The two Hamiltonians are isospectral and differ on one boundary bond by a fixed angle. An independent theorem shows that an arbitrary global symmetry of a strict two-body open qubit chain acting on the boundary raising operator by a phase z with z²≠1 necessarily extends to a continuous onsite symmetry. Therefore this particular charge-based mechanism cannot achieve a finite large threshold on qubit-only chains.

Both results are proved in [PROOF.md](PROOF.md). The earlier exact fixed finite alphabet construction on two-qubit cells is in [BINARY_CARRY.md](../fixed-alphabet-binary-carry-2026-12-11/BINARY_CARRY.md); it needs a three-qubit carry term. The new qutrit result uses generic bounded coefficients and does not claim a finite alphabet. Both have exact lower interaction-round bounds and exponential elapsed-time lower bounds for the specified boundary observer, but the first distinguishing word is only proved nonzero, not bounded below by a uniform constant.

Reproduce the included tests:

    python -m pip install numpy scipy
    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python check_qutrit.py

The evidence file includes exact integer routing and diagonal spectral-tuple certificates plus finite numerical physical matrices. Numerical tests are diagnostics, not the proof. The previous binary-carry and fixed-alphabet mathematical modules passed a clean 329-declaration Lean audit. New proof modules and their actual status are documented in VERIFICATION.md.

This is original standalone research submitted to the public repository for review. No discovery priority, independent acceptance, or resolution of a registered Physics Commons problem is asserted.
