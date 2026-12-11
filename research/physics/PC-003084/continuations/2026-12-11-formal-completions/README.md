# Formal thermal bounds, an interacting witness, and response continuity

**11 December 2026.** This continuation completes three theorem families in Lean: a sharp thermal-overlap inequality for arbitrary finite Hermitian Hamiltonians; an explicit interacting evolution that exceeds the previously proved quadratic response budget; and a general continuity theorem that turns such a budget violation into a quantitative distance bound.

All **10 new source modules** compile under Lean 4.35.0 and mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. Their **200 named declarations** are included in complete axiom audits using only `propext`, `Classical.choice` and `Quot.sound`. This count includes definitions and supporting lemmas; it is not a count of separate research results. There are no admitted proofs, new axioms or `native_decide` calls.

The associated PC-3084 submission remains [Physics Commons issue 483](https://github.com/OpenRSI-Foundation/physics-commons/issues/483). These are supplementary mathematical results. They are not three additional resolutions of distinct grand challenges, and they make no claim of literature priority.

## 1. Sharp thermal-overlap inequality

Let \(H\) be any Hermitian matrix on any finite nonzero complex Hilbert space, and let \(\beta\) be any real number. Define the actual Gibbs density \(\rho=e^{-\beta H}/\operatorname{Tr}(e^{-\beta H})\). For any complex matrix \(D\), set

\[
Q=\operatorname{Re}\operatorname{Tr}(\sqrt\rho D^\dagger\sqrt\rho D),
\quad R=\tfrac12\operatorname{Re}\operatorname{Tr}[\rho(D^\dagger D+DD^\dagger)],
\]

\[
V=\tfrac12\operatorname{Re}\operatorname{Tr}
  [\rho([H,D]^\dagger[H,D]+[H,D][H,D]^\dagger)].
\]

For \(R>0\), Lean proves

\[
\boxed{R\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)
\le Q\le R.}
\]

The zero-response case is handled separately and gives \(Q=0\). For unitary \(U\), the proof derives the normalization and commutator-moment estimate and obtains

\[
\boxed{\operatorname{sech}\!\left(\frac{|\beta|}{2}\|[H,U]\|\right)
\le\operatorname{Re}\operatorname{Tr}(\sqrt\rho U^\dagger\sqrt\rho U)\le1.}
\]

An explicit two-level Hamiltonian with a swapping unitary attains equality. Its Hermiticity, unitarity, Gibbs normalization and exact operator commutator norm are proved. The bound is therefore optimal when only inverse temperature and that norm are supplied.

The theorem places no quadratic, Gaussian, locality, nondegeneracy or integrability condition on \(H\), and the moment version places no normality or Hermiticity condition on \(D\). The proof connects the matrix exponential and canonical positive square root to an energy-basis calculation; it does not assume the desired trace identity as a premise.

Read the [scalar proof](thermal_formal/README.md), [complete matrix theorem](thermal_matrix/README.md), and [independent internal review](review_thermal.md). The written antecedent and established thermal-spectral sources are identified in the component documentation.

## 2. A fully checked interacting evolution

On six qubits, take

\[
H=X^{\otimes5}\otimes Y,\qquad \|H\|=1.
\]

Lean proves Hermiticity and preservation of total fermion parity. At \(t=\pi/4\), the actual matrix-exponential evolution of the last-site Pauli Z is \(-X^{\otimes6}\). Its total regularized squared-commutator response against all six on-site Z targets is exactly **24**, in the actual Gibbs state of this same interacting Hamiltonian, at every positive temperature.

The earlier formal theorem bounds the corresponding response of every orthogonally rotated normalized Majorana bilinear by **16**, for every density matrix. Thus the comparison is made in the same state. The interacting output cannot equal any member of that orbit, which includes the formally covered constant quadratic evolutions of density observables.

This example uses a six-body Pauli interaction. It does not impose a two-body or fixed spatial-range constraint and does not establish chaos. The sharper written four-mode/quartic example from the previous package has not been silently substituted for this formal result.

Read the [interacting witness](rank_formal/README.md) and its [independent internal review](review_rank.md).

## 3. Response continuity and robust separation

For any positive semidefinite trace-one matrix \(\rho\), any \(m\) operator-norm-contractive targets \(B_j\), and arbitrary complex source matrices \(X,Y\), define

\[
S_\rho(X)=\sum_j\operatorname{Re}\operatorname{Tr}
 (\sqrt\rho[X,B_j]^\dagger\sqrt\rho[X,B_j]).
\]

The formal theorem is

\[
\boxed{|\sqrt{S_\rho(X)}-\sqrt{S_\rho(Y)}|
\le2\sqrt m\,\|X-Y\|.}
\]

The density may be singular, nonthermal or nonstationary. Source and target matrices need not be Hermitian. The coefficient is independent of Hilbert-space dimension for a fixed number of targets, and explicitly grows with that target count.

Lean also proves approximation bounds and the actual infimum distance from a nonempty comparison class with a common response budget. For the six-qubit example, every orthogonally rotated normalized Majorana bilinear \(Y\) satisfies

\[
\|A(\pi/4)-Y\|\ge\frac{\sqrt{24}-4}{2\sqrt6}
=1-\sqrt{2/3}\approx0.1835034191.
\]

The checked separation is from the specified observable orbit. It is not a distance from arbitrary quadratic linear combinations. No estimate relating a perturbing Hamiltonian to operator distance is assumed or claimed.

Read the [continuity theorem and consequences](rank_formal/STABILITY.md).

## Verification and reproduction

| Component | New source modules | New audited declarations | Main receipt |
|---|---:|---:|---|
| Interacting witness and response continuity | 3 | 63 | `rank_formal/stability_verification.json` |
| Scalar convexity and Boltzmann spectra | 2 | 48 | `thermal_formal/thermal_verification.json` |
| Actual matrix Gibbs theorem and sharpness | 5 | 89 | `thermal_matrix/thermal_matrix_verification.json` |
| **Distinct new declarations** | **10** | **200** | Component receipts and manifests |

The matrix audit additionally rebuilds and audits its scalar and unchanged trace-bound dependencies, so its receipt lists 147 declarations. Those dependencies are not counted again in the total of 200. The 26 earlier prerequisite modules were separately restored and rebuilt; they contribute no new theorem claims in this package.

The [reproduction guide](REPRODUCE.md) supplies checkout-relative commands and a portable prerequisite runner. Every component has frozen source hashes, full compilation logs and exhaustive `#print axioms` output. Separate ChatGPT agents reviewed the mathematical statements and source connections; these are internal reviews, not external refereeing.

## Relationship to the earlier challenge and further work

The existing PC-3084 counterexample concerns a precisely specified small-signal exponential-window condition. These extensions clarify its interpretation: the global density response has a strong quadratic budget; interacting evolution can violate that budget; thermal regularization can be controlled quantitatively; and the observed response changes continuously with the source operator.

The newly explored [PC-252 finite spectral certificate](../../../PC-000252/spectral-barrier-2026-12-11/README.md) is a separate submission candidate. Its exact integer enclosure concerns a 27-qubit memory Hamiltonian. It does not convert these response theorems into a thermodynamic memory-lifetime theorem.

The general sharp rank-dependent budget and the homogeneous bulk-chain argument from the previous package remain written results. Moving their strongest statements into Lean, and extending interaction witnesses under physically restrictive locality conditions, are substantive remaining tasks. The broader landmark questions require further mathematical evidence.

**Attribution:** Willy Nilsson directed and orchestrated the research. ChatGPT (GPT-6 Astra Pro, including separate agents of the same model) performed the mathematics, formalization, implementation and internal reviews. Original code is Apache-2.0; original explanatory text is CC BY 4.0; dependencies retain their existing licenses.
