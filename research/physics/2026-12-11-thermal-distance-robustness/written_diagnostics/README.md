# Supporting diagnostics for the written thermal extensions

**These are floating-point diagnostics. They do not constitute formal proofs or interval certificates.** The corresponding complete mathematical arguments are in the thermal research review. Both written extensions remain separate from the Lean-verified bandwidth envelope.

Project direction: Willy Nilsson. Mathematics and code: ChatGPT.

## Reproduce

```bash
python3 verify_written_extensions.py --output written_extensions_diagnostics.json
```

The recorded environment is Python 3.12.16, NumPy 2.3.5, and SciPy 1.17.0. The master seed is `202612113084`. All case seeds, dimensions, spectral shapes, eigenvalues, inverse temperatures, energy shifts, probe types, and equality parameters are recorded. The receipt includes source and input-matrix hashes. A second run reproduced all receipt fields exactly except elapsed time on the same environment. QR/eigenvector conventions can change matrix hashes across linear-algebra library builds.

## Scope and outcomes

All **668 cases** passed at the declared absolute tolerance `5e-12` and relative tolerance `5e-11`. The maximum observed discrepancies were substantially smaller than those tolerances.

| Experiment | Cases | Result |
| --- | ---: | --- |
| Arbitrary faithful-state pairs, dimensions 1–24, condition numbers up to exp(12) | 161 | No violated bound beyond rounding; 72 pairs had a state commutator Hilbert–Schmidt norm above 1e-12 |
| Exact reversed-binary-state equalities | 7 | Maximum affinity equality error 1.11e-16 |
| Arbitrary Hamiltonian/probe fourth-moment checks, dimensions 1–16 | 288 | 120 positive-transfer cases; 168 zero-transfer controls; no violated bound beyond rounding |
| Mixed two-level equalities, including 32 prescribed feasible moment triples | 212 | Maximum normalized fourth-moment equality error 6.66e-16 |

### Arbitrary faithful states

The script checks

\[
A=\operatorname{Tr}(\sqrt\rho\sqrt\sigma)
\ge\operatorname{sech}(\sqrt M/2)
\ge\operatorname{sech}(\|\log\rho-\log\sigma\|/2),
\quad
M=\tfrac12\operatorname{Tr}[(\rho+\sigma)(\log\rho-\log\sigma)^2].
\]

Independent matrix and spectral calculations of affinity agree within `4.45e-16`; their log moments agree within `5.69e-14`. The maximum signed residual `lower bound − actual affinity` is `8.89e-16`, consistent with binary64 rounding at equality. All independently recovered state eigenvalues remained positive. Reconstructing logarithms by a second eigendecomposition has a maximum operator error of `5.59e-11`, reflecting the sensitivity of small eigenvalues. The inequality calculation itself uses the known positive spectra from which the states were constructed.

### Fourth energy-transfer moment

For `C1=[H,D]`, `C2=[H,C1]`, define the symmetrized Gibbs squared magnitudes `R`, `V`, and `W` of `D`, `C1`, and `C2`. The diagnostic checks

\[
I=R-Q\ge\frac{V^2}{W}
\left[1-\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{W/V}\right)\right]
\]

when `V>0`. Probes include general complex non-Hermitian matrices, Hermitian matrices, unitaries, and commuting complex controls. The inverse temperatures include negative, zero, and positive values; scalar energy shifts test invariance of the normalized Gibbs construction. Direct matrix exponentiation agrees with the spectral Gibbs density within `7.20e-15` in operator norm.

`I` is evaluated as `||[sqrt(rho),D]||HS²/2` to avoid subtracting nearly equal numbers. The identity with `R-Q` is checked separately, with maximum error divided by `R` below `3.84e-16`. The general fourth-moment inequality's maximum signed residual, divided by `R`, is `5.56e-17`. Matrix and spectral commutator-moment calculations agree to a maximum scaled error of `8.05e-15`.

When `V/R <= 1e-26 * max(1, bandwidth²)`, the script takes a separate zero-transfer branch rather than forming an unstable `W/V`. These cases are individually identified. The zero-transfer controls still check the other identities and inequalities.

## Analytic normalization checks

For standard Brownian motion, the first exit time `tau` from `(-1,1)` obeys

\[
\mathbb E e^{-s\tau}=\operatorname{sech}\sqrt{2s},\qquad\mathbb E\tau=1.
\]

The exact normalization appears on page 447 of [De-la-Peña, Hernández-del-Valle, and Pacheco-González, ANZIAM J. 50 (2009)](https://doi.org/10.1017/S144618110900025X). Thus `T=c²*tau/2`, with `c=abs(beta)/2`, gives precisely `E exp(-y*T)=sech(c sqrt(y))`. This source comparison is analytic; no Brownian simulation is used.

For every prescribed feasible triple `R>0`, `V>0`, `W>=V²/R`, set

\[
\Omega=\sqrt{W/V},\qquad r=V^2/(RW),\qquad D=\sqrt R\,U_r.
\]

Then `0<r<=1`, and the two-level Gibbs identities give exactly `R_actual=R`, `V_actual=R*r*Omega²=V`, and `W_actual=R*r*Omega⁴=W`. The skew information is exactly the claimed lower bound. If `R=1`, the probe is unitary. The 32 independent prescribed triples reproduce the requested moments to maximum relative error `9.94e-16`.

The JSON preserves every individual outcome and the case producing each maximum signed residual. Values beyond the tested ranges, particularly extremely ill-conditioned noncommuting states, are outside this bounded diagnostic scope.
