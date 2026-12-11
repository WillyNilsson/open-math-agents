# Numerical validation of the homogeneous-chain proof

These are reproducible floating-point and high-precision diagnostics.
They are not interval-certified inequalities or a replacement for the
universal proof. All 364 recorded assertions passed with scaled
tolerance $3\times10^{-10}$.

## Independent finite-spin checks

The program constructs the spin Hamiltonian directly from Pauli X and Y
matrices, diagonalizes that $2^N$-dimensional matrix, and computes the
literal half-density Gibbs trace. Separately it evaluates the exact
one-particle formula from the finite sine spectrum.

The 66 cases cover $N=2,\ldots,7$, inverse temperatures
$0.25,1,4$, two times, and both endpoint and nearer probe pairs.
The largest scaled discrepancy was $1.18\times10^{-14}$.
The exact commutator-norm formula was also checked in 66 cases,
with maximum scaled discrepancy $4.25\times10^{-15}$.

## Images, thermal kernels, and the Debye bound

There are 48 finite-image checks and 48 boundary-bound checks for
$N=12,24,48,96$, inverse temperatures $0.5,2$, and the propagator,
Fermi-weighted propagator, and hyperbolic-cosine-weighted propagator.
The image sums are truncated with an explicit geometric tail bound;
Fourier coefficients are evaluated on a grid whose analytic alias
bound is far below float64 rounding. Observed small excesses over
the analytic bounds were at most $7.64\times10^{-16}$ and lie within
the declared numerical tolerance.

The explicit Debye estimate was checked at 48 combinations of order,
rate parameter, and compact-interval endpoint/center. Its intentionally
conservative bound held in every case. This finite set does not certify
uniformity; the contour/Gaussian comparison in the proof supplies it.

## Actual finite-chain profile convergence

Here $g=T=1$, $\alpha=\operatorname{arsinh}2$, and $\lambda=8$.
The probes lie in the bulk of a finite chain with $N=32d$.
The width is $d^{1/4}/4$ and each interval is sampled at nine times.

| Separation $d$ | Actual finite chain $N$ | Maximum sampled relative-fit error | Maximum sampled logarithmic error |
|---:|---:|---:|---:|
| 5 | 160 | 0.5920 | 0.8965 |
| 10 | 320 | 0.4339 | 0.5690 |
| 20 | 640 | 0.3136 | 0.3762 |
| 40 | 1280 | 0.2244 | 0.2541 |
| 80 | 2560 | 0.1596 | 0.1739 |
| 160 | 5120 | 0.1131 | 0.1200 |

The full finite-path propagator is evaluated by a 90-digit paired sine
spectral sum. Its thermal coefficient is evaluated by float64 spectral
sums; this coefficient stays bounded away from zero in these cases,
so no exponentially small amplitude is reconstructed by subtracting
float64 propagator values.

The decline agrees with the proved inverse-square-root error order.
The displayed finite sizes are not already highly accurate exponential
windows. The very small reported finite/infinite propagation
differences eventually reach the 90-digit cancellation floor; they
must not be interpreted as measured physical boundary errors.

This table tests the local profile in actual finite chains. It does not
set $d=d_N$ from the final inverse-size calibration. For the latter,
30 independent rounding checks use $N=2^k$ through $k=4096$ and three
fixed rate parameters. The exact normalization identity and the
two-sided bounds were checked whenever their explicit sufficient
condition held. The largest scaled identity discrepancy was
$1.04\times10^{-88}$. Their universal justification is the algebra
in Section 7 of the theorem.

## Run metadata

The completed run used Python 3.12.16, NumPy 2.3.5, SciPy 1.17.0, and
mpmath 1.3.0. It took 1.371 seconds on the available execution host.
The receipt records exact source/result hashes; execution time may
vary on another host.

The full individual records are in homogeneous_validation.json.
No new Lean or Physics Commons checker run was performed for this
written theorem.
