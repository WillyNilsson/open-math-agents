# Verified primary sources and reading scope

## Bessel formulas

- [NIST DLMF §10.9, equation 10.9.2](https://dlmf.nist.gov/10.9.E2).
  Read the integer-order integral representation and its condition
  $n\in\mathbb Z$. The proof uses positive integer orders and real
  arguments. Contour shifting is justified separately by entire
  periodicity.
- [NIST DLMF §10.19, equation 10.19.3](https://dlmf.nist.gov/10.19.E3).
  Read the Debye expression and the explicit fixed-positive-alpha
  wording. That pointwise statement is not treated as a uniform
  hypothesis. Section 5 derives the required uniform remainder.
- [NIST DLMF §10.20](https://dlmf.nist.gov/10.20).
  Read the real-variable uniform large-order framework away from the
  turning point. It supplies provenance; no unquoted remainder
  constant is imported from it.

## Finite fermion traces

- [I. Klich, Full Counting Statistics: An elementary derivation of
  Levitov's formula](https://arxiv.org/abs/cond-mat/0209642).
  The finite-dimensional trace identity (8) and the multi-exponential
  extension after (12) were read. The paper's finite full-Fock setting
  matches the assumptions here. A direct occupation-basis proof is
  included so no determinant differentiation is left as a bridge.

## Prior interpretation of integrable response

- [A. Lucas, Operator size at finite temperature and Planckian bounds
  on quantum dynamics](https://arxiv.org/abs/1809.07769), Section 4.
  The discussion explicitly distinguishes individual free-fermion
  OTOCs from a summed operator-size measure. This distinction is
  prior art.
- [C.-J. Lin and O. I. Motrunich, Out-of-time-ordered correlators in
  quantum Ising chain](https://arxiv.org/abs/1801.01636).
  Read the abstract and the distinction between spin observables
  local and nonlocal in Jordan–Wigner fermions. Their reported lack
  of a broad wavefront Lyapunov-growth window is compatible with
  the narrow fixed-ray tangent fit proved here.
- [V. Khemani, D. A. Huse, A. Nahum, Velocity-dependent Lyapunov
  exponents in many-body quantum, semiclassical, and classical
  chaos](https://arxiv.org/abs/1803.05902).
  The moving-ray rate interpretation is relevant background.
  It is not identified with the fixed-distance time derivative
  in this theorem.

## Earlier same-project homogeneous theorem

The following note was fetched and read in full at its immutable commit:

[A uniform XX chain with arbitrarily large selected-pair fitted
rates](https://github.com/WillyNilsson/open-math-agents/blob/12bf658d843adbfbb728099a785c6bcf03f35841/physics/PC3084/extensions/2026-12-11/UNIFORM_CHAIN_THEOREM.md).

- Repository: WillyNilsson/open-math-agents.
- Commit: 12bf658d843adbfbb728099a785c6bcf03f35841.
- Returned Git blob SHA: 0316b2ef37dc666930dc394f8038d3e11b1293cc.
- Method: boundary Pauli-X source, even-index Pauli-X target,
  Bessel-tail mass, and controlled thermal-unitary overlap.
- Status stated there: written proof, not Lean verified or externally
  certified.

The present bulk-Z endpoint-amplitude method has a different thermal
reduction and an explicit prefactor. The earlier note already states
homogeneous existence; this completion does not claim that existence
as a new independent discovery.
