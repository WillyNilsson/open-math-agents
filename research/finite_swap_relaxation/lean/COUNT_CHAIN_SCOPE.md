# Formal scope of `FiniteSwap.CountChain`

Project direction: Willy Nilsson. Mathematical derivation and Lean
formalization: ChatGPT. Date: 11 December 2026.

The module contains actual definitions of the rates, finite-state generator,
harmonic potential, killed-walk operator and quadratic profile. Its principal
statements are quantified over every positive natural system size. They do
not assume the desired Poisson equations as hypotheses.

## Principal formal statements

- `finite_count_poisson`: the generator on `Fin (N+1)` applied to the
  harmonic potential is `N*c-k`, including states zero and N. This is the
  model-specific count-chain Poisson identity in the fast-swap proof.
- `count_poisson_identity` and `centered_count_poisson`: the corresponding
  natural-state and arbitrary constant-centering formulations.
- `killedWalk_poisson`: the stated quadratic profile solves the unit-forcing
  Poisson equation for the explicitly defined reflected adjacent walk with
  killing rate one at its left endpoint. It includes both boundaries and
  the one-site case.
- `killedLifetime_mean`: the exact average of that profile over all starting
  sites equals `N+(N-1)*(2*N-1)/(6*epsilon)`.
- `rapidSwapGeometric_closed`: the finite geometric sum equals
  `(1-(1-c)^N)/c` when `c` is nonzero.

The remaining theorems establish nonnegative physical rates, vanishing
boundary rates, equivalence of the extended and genuine finite generators,
potential increments, and the finite polynomial sums used by the mean.

## Boundaries of this formalization

The Poisson identities are established directly by evaluation of the
defined operators. The module does not yet formalize convergence to the
averaged process, the equilibrium binomial law, the abstract identification
of a Poisson quadratic form with an integrated autocorrelation, or the
singular low-density limit of the original full generator. The geometric
sum theorem by itself is not a formal proof of the complete IAT formula.

Similarly, the killed-walk results formalize its Poisson equation and the
profile average. The probabilistic identification with an expected lifetime
and transfer to other stochastic processes require their additional stated
arguments. They do not appear as hidden hypotheses in these theorems.

The algebraic Poisson identities hold for general real `c` and for nonzero
real `epsilon`; their stochastic interpretation uses `0<c<1` and
`epsilon>0`. The count-chain Poisson theorem requires `N>0`, and the finite
state type encodes every state bound.

Compilation and axiom-audit status must be read from the root workflow
receipt. This note does not claim successful compilation before that run.
