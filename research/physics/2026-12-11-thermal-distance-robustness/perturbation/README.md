# Perturbed dynamics in the Gibbs state of the same Hamiltonian

**11 December 2026.** This package closes the thermal robustness question left
in the preceding round's `EXPLORATORY_NEXT.md`. It proves that the six-site
static response witness survives arbitrary sufficiently small Hermitian
perturbations when **both the time evolution and the thermal density matrix
use the perturbed Hamiltonian**. All three proof modules are compiled Lean
theorems. Numerical examples are supporting diagnostics.

## The completed theorem

Use the preceding static six-site Hamiltonian

\[
H=\frac{\sqrt5}{3}(X_0X_1+X_4X_5)
+\frac{2\sqrt2}{3}(Z_1Z_2+Z_3Z_4)+X_2X_3,
\qquad t_* = \frac{3\pi}{4}.
\]

Each of its five bond terms has operator norm at most one. For **any**
Hermitian 64-by-64 matrix \(V\), put

\[
v=\|V\|,\quad H'=H+V,\quad
\rho'_{\beta}=\frac{e^{-\beta H'}}{\operatorname{Tr}(e^{-\beta H'})},\quad
A'=e^{it_*H'}Z_5e^{-it_*H'}.
\]

For a density matrix \(\rho\), the collective response is the literal matrix
expression

\[
S_\rho(A)=\sum_{j=0}^5
\operatorname{Re}\operatorname{Tr}
\bigl(\sqrt\rho\,[A,Z_j]^\dagger\sqrt\rho\,[A,Z_j]\bigr).
\]

Define the explicit thermal lower bound

\[
L(\beta,v)=8\operatorname{sech}(|\beta|v)
+16\operatorname{sech}(|\beta|(2+v)).
\]

Then the formal theorem `perturbed_dynamical_gibbs_lower` states

\[
\boxed{
S_{\rho'_{\beta}}(A')\ge
\left[\max\left\{0,\sqrt{L(\beta,v)}-3\pi\sqrt6\,v\right\}\right]^2.
}
\tag{1}
\]

The theorem holds for every real finite \(\beta\), including zero and negative
values, and every Hermitian \(V\). The maximum with zero makes the lower bound
valid even when the displayed expression inside it is negative.

A completely rational sufficient window is also formalized:

\[
\boxed{
|\beta|\le\frac12,\quad \|V\|\le\frac1{100}
\quad\Longrightarrow\quad
S_{\rho'_{\beta}}(A')\ge\left(\frac{373}{100}\right)^2
=13.9129>\frac{40}{3}.
}
\tag{2}
\]

The finite-size comparison bound for the specified normalized
Majorana-bilinear orbit at six sites is \(40/3\). It holds for every density
matrix and therefore applies to this exact same \(\rho'_\beta\). The formal
theorem `perturbed_not_bilinear` consequently excludes the actual perturbed
observable \(A'\) from that orbit throughout (2). In physical units with
\(k_B=\hbar=1\), positive temperature \(T\ge2\) gives the displayed thermal
window. The constants in (2) are conservative sufficient conditions.

## Why changing the Gibbs state causes no gap in the proof

The proof never substitutes the old Gibbs state for the perturbed one.
Let \(W=X_0Y_1Y_2Y_3Y_4Y_5\), the exact endpoint of the unperturbed evolution.
For each target site set \(D_j=WZ_j\). Every \(D_j\) is unitary and
\([W,Z_j]=2D_j\). The preceding static formalization proves

\[
\|[H,D_j]\|=0\quad(j=0,1),\qquad
\|[H,D_j]\|\le4\quad(j=2,3,4,5).
\]

Since \(\|[V,D_j]\|\le2v\), the corresponding bounds for \(H'\) are \(2v\)
and \(4+2v\). Apply the already formalized arbitrary-Hamiltonian Gibbs
overlap theorem directly to \(H'\) and its actual Gibbs density. It gives

\[
\operatorname{Re}\operatorname{Tr}
\bigl(\sqrt{\rho'_\beta}D_j^\dagger\sqrt{\rho'_\beta}D_j\bigr)
\ge \operatorname{sech}
\left(\frac{|\beta|}{2}\|[H',D_j]\|\right).
\]

Multiplying by four and summing proves \(S_{\rho'_\beta}(W)\ge L(\beta,v)\).
This step is the main addition beyond the preceding norm-only robustness
argument: the thermal state is allowed to change with the Hamiltonian.

The new generic finite-matrix module independently proves

\[
\|e^{it(H+V)}-e^{itH}\|\le |t|\|V\|,
\qquad
\|A_{H+V}(t)-A_H(t)\|\le2|t|\|V\|\|A\|.
\tag{3}
\]

It differentiates
\(e^{i(t-s)(H+V)}e^{isH}\), uses the unitary invariance of the operator
norm, and applies the Banach-space mean value inequality. The result is
proved for arbitrary finite matrix index types and every real time, without
a commutation assumption on \(H\) and \(V\). At \(t_*\), equation (3) and
the exact static transfer give \(\|A'-W\|\le(3\pi/2)v\).

Finally, the previously formalized response continuity theorem, applied in
the fixed density \(\rho'_\beta\), gives

\[
\sqrt{S_{\rho'_\beta}(A')}\ge
\sqrt{S_{\rho'_\beta}(W)}-2\sqrt6\|A'-W\|.
\]

Combining the three inequalities proves (1). For (2), elementary rational
exponential estimates yield
\(L(\beta,v)\ge(199/50)^2\) and \(3\pi\sqrt6 v\le1/4\) throughout the
stated rectangle. Therefore the response square root is at least
\(199/50-1/4=373/100\). These estimates and the numerical comparison with
\(40/3\) are all checked inside Lean.

## Locality, parity, and energy units

Equation (1) and the formal robustness window impose only Hermiticity on
\(V\). They therefore cover local parity-preserving perturbations as a
subfamily; they do not assert that every allowed \(V\) is local.
For a physically local sufficient condition, decompose \(V\) into five
Hermitian nearest-neighbor bond terms \(V_j\), each commuting with total
parity. If \(\|V_j\|\le1/500\), then the triangle inequality gives
\(\|V\|\le1/100\). The perturbed Hamiltonian retains nearest-neighbor
two-body interactions and parity, and each bond norm is at most \(501/500\).
This last per-bond specialization is an elementary written consequence of
the formal global-norm theorem, not an additional Lean declaration here.

If an exact unit bond cap is required, divide the perturbed Hamiltonian by
\(501/500\) and multiply the observation time by the same number. The
observable is unchanged. The same Gibbs density then corresponds to a
temperature divided by \(501/500\). The original theorem uses the
unrescaled Hamiltonian and temperature units stated above.

The comparison class uses the original Jordan-Wigner Majoranas and original
physical Z probes. The unperturbed XX/ZZ chain admits a uniform spin rotation
to an XX/YY model with transformed probes. The formal result proves the
specified observable-class separation and its thermal robustness. It makes
no claim of representation-independent nonintegrability or chaos, including
for generic perturbations. Neither the global-norm window nor the diagnostics
establish robustness to fixed per-bond errors in a thermodynamic limit.

## Written arbitrary-length continuation

Combining the same argument with the preceding **written** static transfer
family at even length \(N\), with \(t_N=\pi N/8\), gives

\[
L_N(\beta,v)=8\operatorname{sech}(|\beta|v)
+4(N-2)\operatorname{sech}(|\beta|(2+v)),
\]

\[
S_{\rho'_{N,\beta}}(A'_N)\ge
\left[\max\{0,\sqrt{L_N(\beta,v)}-4t_N\sqrt N\,v\}\right]^2.
\tag{4}
\]

This is a written consequence for every even \(N\), conditional on the
preceding written transfer theorem. The concrete six-site statement is the
one connected end to end to actual matrices in the new Lean modules.
At fixed finite inverse temperature, this elementary argument preserves an
extensive response when the global perturbation norm is sufficiently small
on the order of \(1/N\). For \(N-1\) perturbed bonds, the sufficient
per-bond scale is consequently of order \(1/N^2\). Improving this scaling
requires more detailed stability estimates.

## Verification and reproduction

The modules, in dependency order, are `DuhamelStability.lean`,
`PerturbedGibbs.lean`, and `PerturbedDynamics.lean`. They use Lean 4.35.0 and
Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`, together with the
previous public prerequisites, rank, local, thermal, and static packages.

`verify_perturbed.py` accepts `--lean-binary`, `--mathlib-root`, and repeated
`--include` arguments. It verifies frozen source hashes, clears its own
generated build directory, compiles each source without using source-folder
olean fallbacks, audits every named declaration, and emits
`perturbed_verification.json`. The allowed axiom dependencies are only
`propext`, `Classical.choice`, and `Quot.sound`; source placeholders and
nonstandard axiom declarations are rejected. The runner requires zero
compiler warnings as well as successful compilation.

`verify_perturbed_numeric.py` performs 90 deterministic full-matrix
diagnostics at \(N=4,6,8\), using perturbations containing simultaneous
XX, XY, YX, YY, ZZ bond interactions and Z fields. It computes the actual
perturbed Gibbs matrices, matrix exponentials, channel commutator norms,
output errors, and responses. The diagnostics cover positive, zero, and
negative inverse temperatures. The recorded scalar margin thresholds are
floating-point evaluations of (1); they are not certified replacements for
the formal rational window.

## Existing literature and attribution

The Duhamel estimate is standard. A more general operator setting and the
corresponding dynamical norm bounds appear in Bruno Nachtergaele, Robert
Sims, and Amanda Young, *Quasi-Locality Bounds for Quantum Lattice Systems.
Part I*, J. Math. Phys. 60, 061101 (2019), Propositions 2.6 and 2.7,
equations (2.47) and (2.59):
[arXiv:1810.02428v2](https://arxiv.org/abs/1810.02428v2).
Here it is formalized and combined with the existing thermal and response
inequalities to close this project's stated perturbation gap. No priority
claim is made for Duhamel, continuity of observables, or the underlying
perfect-transfer construction.

Willy Nilsson directed the research. ChatGPT (GPT-6 Astra Pro) derived the
new combination, implemented the formalization and diagnostics, and carried
out internal checks. External scientific review is a separate stage.
Original code: Apache-2.0. Original explanatory text: CC BY 4.0.
