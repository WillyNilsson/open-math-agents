# Uniform-temperature corollary for the fixed constructed family

## Result

`UniformTemperature.lean` proves that the already constructed
`PC3084.OfficialFamily.concreteFamily` satisfies the registered property

`concreteFamily.HasThermalGrowth T 8`

for every real temperature `T > 0`. The family is fixed before the temperature
is quantified. Its Hamiltonians, local dimensions, endpoint Pauli-X probes,
active-chain lengths, and zero-weight spectator extensions do not depend on
temperature.

The proof uses the existing exact identity, valid for every size and time,

\[
C_{T,m}(t)=4\sin\!\left(\frac{4t}{n(m)}\right)^{2n(m)},\qquad T>0,
\]

where `n(m) = activeLength m`. Thus the entire correlator function agrees at
any two positive temperatures. Rewriting by that equality reuses the already
proved growth window, including the same window and prefactor witnesses.

## Quantified ratio statements

For every prescribed `R > 0`, define

\[
T_R=\frac{4}{\pi R}.
\]

The new module proves `T_R > 0`, the actual registered growth property at
`T_R`, and the exact equation

\[
\frac{8}{2\pi T_R}=R.
\]

It also proves that for every real `R` there is a positive `T` for this same
family with `R < 8/(2*pi*T)`. Its explicit witness is
`T = 4/(pi*(abs R + 1))`. A separate theorem gives the direct bound violation
throughout `0 < T < 4/pi`.

## Admissibility and interpretation

The registered `Family.IsAdmissible` property has no temperature parameter.
The proof reuses the same established admissibility witness: qubit site
dimension 2, locality parameter 2, energy bound `8*(m+2)`, and one-site
commutator bound 32. No constants are adjusted as temperature decreases.

This is a low-temperature ratio corollary of the already proved exact Gibbs
identity. It is not a new Hamiltonian construction, a new mechanism for
chaos, or an independently established chaotic Lyapunov exponent. The rate
8 remains the rate in the registered asymptotic relative exponential-fit
window. The new proof does not address temperature zero.

## Verification and scope

All eight named theorems compile under Lean 4.35.0 and have axiom dependencies
contained in `{propext, Classical.choice, Quot.sound}`. The compiler exited 0.
Two tactic-formatting linter warnings concern `<;>`; there are no proof errors.
The complete output is `UniformTemperature.log`; source, output, dependency,
and log hashes are in `UniformTemperature_verification.json`.

The new module imports the previously verified `OfficialFamily` interface
without reproducing the official definitions. The frozen original source
files were not edited. This extension has not been submitted publicly, and
the registered comparator was not rerun for these new corollaries.
