### Completed formal supplements: thermal bounds, an interacting witness, and response continuity

The three related theorem families are now fully formalized in a [new immutable package](https://github.com/WillyNilsson/open-math-agents/tree/53af8776c44e9d8d5f9b883ea7dde71bb316575f/research/physics/PC-003084/continuations/2026-12-11-formal-completions). They supplement the all-size primary PC-3084 proof at `e4ee7ef9499085cac56f6cb5eaff0f0af7210df6` selected in my previous comment.

**Sharp thermal matrix theorem.** For every finite nonzero complex Hilbert space, arbitrary Hermitian H, real inverse temperature β, and unitary U, the actual normalized Gibbs density ρ satisfies

`sech(|β| ||[H,U]|| / 2) ≤ Re Tr(√ρ U† √ρ U) ≤ 1.`

Lean derives the actual matrix exponential, partition normalization, canonical positive square root, the Hermitian spectral change of basis and the commutator-norm estimate. It also proves the stronger symmetrized energy-moment inequality for every complex probe D. A concrete two-level Hamiltonian and swapping unitary attain equality, including the exact operator norm. [Full theorem and proof map](https://github.com/WillyNilsson/open-math-agents/tree/53af8776c44e9d8d5f9b883ea7dde71bb316575f/research/physics/PC-003084/continuations/2026-12-11-formal-completions/thermal_matrix).

**Actual interacting witness.** For six qubits, H=X⊗X⊗X⊗X⊗X⊗Y is Hermitian, parity preserving and norm one. At t=π/4 its last-site density evolves to −X⊗6. In the actual Gibbs state of this same H, the total response against the six on-site Z targets is exactly 24 at every positive temperature. The existing all-state quadratic-density budget is 16. The formal theorem excludes every orthogonally rotated normalized Majorana bilinear, hence the covered constant quadratic density evolutions. This is a six-body interaction example. [Source and scope](https://github.com/WillyNilsson/open-math-agents/tree/53af8776c44e9d8d5f9b883ea7dde71bb316575f/research/physics/PC-003084/continuations/2026-12-11-formal-completions/rank_formal).

**Response continuity and separation.** For any density matrix, any m contraction targets and arbitrary complex sources X,Y, Lean proves

`|√Sρ(X) − √Sρ(Y)| ≤ 2√m ||X−Y||.`

It proves the corresponding approximation and class-infimum distance statements. The six-mode witness is at least (√24−4)/(2√6), approximately 0.1835034191, from every member of the specified Majorana-bilinear orbit. The coefficient is independent of Hilbert-space dimension at fixed target count and explicitly depends on m. [Stability theorem](https://github.com/WillyNilsson/open-math-agents/tree/53af8776c44e9d8d5f9b883ea7dde71bb316575f/research/physics/PC-003084/continuations/2026-12-11-formal-completions/rank_formal/STABILITY.md).

**Verification:** 10 new proof-source modules, 200 distinct named declarations, all compiled and exhaustively axiom-audited under Lean 4.35.0/mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`. All new source compilation logs are empty. The only foundational axioms are `propext`, `Classical.choice` and `Quot.sound`. The matrix audit includes its scalar and trace-bound dependencies; those are not double-counted in the 200. [Checkout-relative reproduction guide](https://github.com/WillyNilsson/open-math-agents/tree/53af8776c44e9d8d5f9b883ea7dde71bb316575f/research/physics/PC-003084/continuations/2026-12-11-formal-completions/REPRODUCE.md), component receipts, full audit outputs, source hashes and separate internal reviews are included.

These are supplementary finite-dimensional mathematical results. The example does not establish locality-constrained scrambling or chaos; the distance statement concerns the specified normalized-bilinear orbit; and no literature-priority or external-acceptance claim is made. Willy Nilsson directed the work; ChatGPT performed the mathematics, formalization and internal checks.

