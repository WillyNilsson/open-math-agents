# Exact full-East density envelope in Lean

12 December 2026. Research, proof and formalization: ChatGPT. Project direction: Willy Nilsson.

For every fixed physical size n>=1 and positive exchange rate epsilon, define

\[
U_n(\epsilon)=n+\frac{(n-1)(2n-1)}{6\epsilon},\qquad
t_j=n+\frac{j(2n-j-1)}{2\epsilon},\quad 0\le j<n,
\]

\[
D_n(\epsilon)=\frac1n\sum_{j=1}^{n-1}t_j^2\ge0.
\]

`FiniteSwap/FullEastDensityEnvelope.lean` proves, for the actual full-model normalized count correlation integral and every 0<c<1,

\[
\boxed{U_n(\epsilon)-cD_n(\epsilon)\le\tau_n(c,\epsilon)\le U_n(\epsilon).}
\]

It then proves both

\[
\boxed{\lim_{c\downarrow0}\tau_n(c,\epsilon)=U_n(\epsilon),\qquad
\sup_{0<c<1}\tau_n(c,\epsilon)=U_n(\epsilon).}
\]

The code uses n=N+1, so N=0 includes the one-site case. The final hypotheses are only the size and positive-rate restrictions. The density supremum ranges over the actual physical-density values, rather than a set containing an artificially assigned value at density zero.

## Proof through the actual generator

The trial potential is h(eta)=sum_j t_j(eta_j-c). Earlier configuration theorems prove its actual reservoir-plus-swap Poisson equation. The new module evaluates its full East energy from the actual coordinate differences. The added interior flips contribute exactly c^2(1-c) sum_(j=1)^(n-1) t_j^2. The full-model Poisson variational inequality therefore gives the lower affine envelope after division by the proved variance n c(1-c). The existing reservoir energy comparison gives the upper envelope.

Since D_n is fixed when n and epsilon are fixed, the affine envelope squeezes the actual IAT to U_n as c approaches zero from above. The theorem uses a total density-indexed function solely to state the filter limit; it proves that this wrapper equals the actual integral eventually in the physical interval. The IsLUB theorem directly quantifies only over 0<c<1. Approximation by arbitrarily small positive densities establishes the supremum.

## Final declarations and scope

- `configuration_east_iat_dilute_bounds`: explicit two-sided affine envelope.
- `configuration_east_iat_dilute_limit`: one-sided density limit of the actual IAT.
- `configuration_east_density_envelope_isLUB`: physical density values have least upper bound U_n.
- `configuration_east_density_supremum`: the corresponding `sSup` identity.

The module contains eleven theorem declarations. It assumes no density monotonicity, asserts no positive-density maximizer, and makes no derivative claim for D_n. Its fixed-parameter error can be large when size grows or exchange decreases. Uniform joint-parameter statements require separate estimates.

The final source SHA256 is `ed2ef2358f7eacee8148cba71c61d34aee2c823a90318eb8a33dfadd64c20565`. Its local pinned compilation passed without warnings. The independent semantic review is [INDEPENDENT_DENSITY_ENVELOPE_REVIEW.md](../reviews/INDEPENDENT_DENSITY_ENVELOPE_REVIEW.md). Integrated CI evidence is recorded separately in the current verification receipt.
