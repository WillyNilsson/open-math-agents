# All-orders quantum Chernoff inequalities

The [complete manuscript](CHERNOFF_THEOREM.md) proves the inequality stated as the 2011 Reeb–Kastoryano–Wolf conjecture, a stronger logarithmic spectral-width bound, and the sharp Gibbs-state consequence. All-order quantum steps are written proofs using cited Lieb, Stahl and Golden–Thompson theorems. The [scalar endpoint inequality](../chernoff_scalar/README.md) has its own Lean certificate. The scalar bound is identified with Furuta’s 2004 generalized Kantorovich theorem; priority for the resulting quantum formulations is unestablished.

The [Hilbert review](HILBERT_INDEPENDENT_REVIEW.md), [manuscript review](MANUSCRIPT_REVIEW.md), and logarithmic-width review record independent internal AI checks. The root script `check_chernoff.py` and independent `check_derivation.py` produce numerical and symbolic diagnostics; those are not universal proof certificates. NumPy, SciPy, mpmath, and SymPy are needed for the diagnostic scripts; exact versions are recorded in the receipts where available.

Willy Nilsson directed the research; ChatGPT performed the mathematics, formalization, implementation and internal reviews.
