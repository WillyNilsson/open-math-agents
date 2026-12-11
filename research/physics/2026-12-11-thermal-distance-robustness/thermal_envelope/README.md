# Sharp thermal overlap envelope with bounded energy gaps

**11 December 2026.** Three new Lean modules prove the bounded-gap upper
envelope, connect it to arbitrary actual Gibbs matrices, and prove an
actual two-level unitary family attains equality. All 24 named declarations
passed a fresh build and axiom audit with zero source warnings.

## The theorem

Let \(H=H^\dagger\) be any finite complex Hamiltonian, let
\(\rho=e^{-\beta H}/\operatorname{Tr}e^{-\beta H}\), and let \(D\) be
any complex probe. Write

\[
Q=\operatorname{Tr}(\sqrt\rho D^\dagger\sqrt\rho D),\quad
R=\tfrac12\operatorname{Tr}\rho(D^\dagger D+DD^\dagger),\quad
V=\tfrac12\operatorname{Tr}\rho([H,D]^\dagger[H,D]+[H,D][H,D]^\dagger).
\]

For \(\Omega>0\) bounding every absolute energy gap,

\[
R\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)
\le Q\le R-\frac{1-\operatorname{sech}(\beta\Omega/2)}{\Omega^2}V.
\]

The lower expression is conventionally written for \(R>0\). If \(R=0\),
all three quantities are zero; the formal matrix theorem covers that case.
Every real \(\beta\), including zero and negative values, is allowed.
There are no restrictions on interaction geometry, degeneracy, or the probe's
Hermiticity or normality. An enclosing energy interval \([a,b]\), \(a<b\),
provides the bandwidth \(\Omega=b-a\) in a separate corollary.

The previous thermal package proves the lower moment inequality and all
matrix-to-spectral identities. In the energy basis, the nonnegative weights
\(w_{ij}=\frac12(p_i+p_j)|D_{ij}|^2\) have total \(R\), squared-gap
moment \(V\), and weighted sech average \(Q\). The new scalar theorem
applies the chord bound for the previously proved convex function
\(f(y)=\operatorname{sech}\sqrt y\). The matrix module transports the
result back through the actual Hermitian spectral theorem and canonical
square root, rather than assuming a Gibbs formula as an external hypothesis.

The deficit corollary rearranges the paired bounds into

\[
\frac{1-\operatorname{sech}(\beta\Omega/2)}{\Omega^2}V
\le R-Q\le
R-R\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right).
\]

For Hermitian \(D\), this is a pair of bounds on the established
Wigner–Yanase skew information. The code defines the literal trace deficit;
its interpretation as skew information is explained in the research note.

## An actual unitary attaining the upper envelope

Set \(H=\operatorname{diag}(-\Omega/2,\Omega/2)\) and

\[
U_r=\begin{pmatrix}\sqrt{1-r}&i\sqrt r\\i\sqrt r&\sqrt{1-r}\end{pmatrix},
\qquad0\le r\le1.
\]

Lean proves \(U_r^\dagger U_r=I\) before deriving its intensities and
responses. The results are \(R=1\), \(V=r\Omega^2\), and
\(Q=1-r+r\operatorname{sech}(\beta\Omega/2)\). Thus every allowed
normalized second moment attains the upper envelope in an actual finite
Gibbs state with an actual unitary probe. The endpoint \(r=0\) includes
the commuting case. The algebraic equality theorem assumes only
\(\Omega\ne0\); the inequality uses \(\Omega>0\).

Both boundaries are individually sharp over all Hamiltonians with bandwidth
**at most** the stated \(\Omega\): the earlier pure swap at gap
\(\sqrt V\) attains the lower boundary in the normalized case.
No assertion of sharpness for a fixed arbitrary many-body Hamiltonian is made.

## Formal theorem map

| Module | Key declarations |
|---|---|
| `ThermalEnvelope.lean` | `ThermalOverlap.cosh_scaled_secant`, `finite_spectral_bandwidth_upper`, `gibbsOverlap_bandwidth_upper`, `mixedTwoLevel_upper_saturates` |
| `ThermalMatrixEnvelope.lean` | `ThermalMatrix.gibbs_trace_bandwidth_bounds`, `gibbs_unitary_bandwidth_upper`, `gibbs_trace_deficit_bounds`, `gibbs_trace_bandwidth_of_interval` |
| `ThermalEnvelopeSharpness.lean` | `ThermalMatrix.mixedUnitaryProbe_mem`, `mixed_unitary_matrix_moment`, `mixed_unitary_matrix_overlap`, `mixed_unitary_matrix_saturates` |

## Verification

`verify_thermal_envelope.py` accepts the pinned `--lean-binary`,
`--mathlib-root`, and repeated `--include` directories. It verifies frozen
source hashes, clears its own `build`, compiles the three modules, and audits
all 24 definitions and theorems. Dependencies are restricted to `propext`,
`Classical.choice`, and `Quot.sound`. The previous thermal matrix build
directory supplies the imported scalar and matrix modules. The aggregate
runner rebuilds those dependencies from their published sources first.

The final local receipt is `envelope_verification.json`; source compiler logs
and the complete audit are in `logs/`. The parent publication record gives
the separately observed hosted result.

## Literature and attribution

The [independent derivation and primary-source comparison](../THERMAL_LITERATURE_AND_EXTENSIONS.md)
place this result alongside Falk–Bruch thermal inequalities, Petz
quasi-entropies, Wigner–Yanase skew information, and
[Huo's thermal QFI moment envelopes](https://arxiv.org/abs/2612.10986).
The spectral-measure, Jensen, and chord methods are established. The exact
formula's literature priority remains unestablished. The note also gives
two separately labeled written extensions awaiting Lean formalization.

Willy Nilsson directed the research. ChatGPT performed the mathematics,
formalization, implementation, and separate internal review. Original code
is Apache-2.0; explanatory text is CC BY 4.0; dependencies retain their licenses.
