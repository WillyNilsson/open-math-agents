# Sharp thermal bounds from two commutator moments

Project direction: Willy Nilsson. Mathematics, code and formalization: ChatGPT.

The result removes the energy-bandwidth assumption from the earlier upper thermal envelope. It uses two moments of the actual energy-transfer distribution and is attained by a Hermitian observable in an actual two-level Gibbs system for every feasible positive moment triple.

## The matrix theorem

Let H be any finite-dimensional Hermitian matrix, beta any finite real number, and D any complex matrix on the same nonzero Hilbert space. Put

\[
\rho=\frac{e^{-\beta H}}{\operatorname{Tr}e^{-\beta H}},\qquad
\mathcal R_\rho(B)=\frac12\operatorname{Tr}\rho(B^\dagger B+BB^\dagger),
\]

\[
R=\mathcal R_\rho(D),\quad
V=\mathcal R_\rho([H,D]),\quad
W=\mathcal R_\rho([H,[H,D]]),\quad
Q=\operatorname{Tr}(\sqrt\rho D^\dagger\sqrt\rho D).
\]

These quantities are real and nonnegative. They obey V²≤RW. If V>0, then R,W>0 and

\[
\boxed{\frac{R}{\cosh\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)}
\ \le Q\ \le
R-\frac{V^2}{W}\left[1-\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{W/V}\right)\right].}
\]

The left bound was proved in the earlier package. The right bound is the new formal completion. When V=0, every nonzero weighted energy gap vanishes, W=0, and Q=R. The displayed ratios should be read through that separate branch. The Lean theorem also includes it, using Lean's total real division. No energy cutoff, commutativity of H and D, positive-temperature restriction, or Hermiticity of D is required.

For a Hermitian D, R−Q is its Wigner–Yanase skew information. Thus the new upper bound on Q gives a sharp lower bound on that quantity. For a unitary D, R=1.

## Proof and actual-matrix bridge

In an energy eigenbasis, write p_i=e^(−beta E_i)/Z and

\[
w_{ij}=\frac{p_i+p_j}{2}|D_{ij}|^2,\qquad y_{ij}=(E_i-E_j)^2.
\]

The matrix identities give R=Σw, V=Σwy, W=Σwy² and

\[
R-Q=\sum_{ij}w_{ij}\left[1-\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{y_{ij}}\right)\right].
\]

For c≥0 define h_c(y)=(1−sech(c sqrt(y)))/y for y>0, with h_c(0)=c²/2. The companion kernel package proves its continuity and convexity on the full nonnegative half-line, including c=0. Jensen's inequality under the normalized weights w_ij y_ij/V gives

\[
R-Q=V\sum_{ij}\frac{w_{ij}y_{ij}}Vh_c(y_{ij})
\ge Vh_c(W/V).
\]

Substitution yields the bound. Cauchy–Schwarz gives V²≤RW and supplies the positivity needed in the nonzero branch.

The formal matrix bridge proves the fourth moment is exactly the symmetric response of the double commutator. It derives this identity through the same unitary spectral change of basis as the previous zeroth- and second-moment identities. The result uses the normalized matrix exponential and canonical CFC square root, without assuming the spectral representation as an extra hypothesis.

## Sharpness for every feasible positive triple

Fix R>0, V>0 and W with V²≤RW. Set

\[
a=V^2/W,\qquad \Omega=\sqrt{W/V},\qquad
H=\begin{pmatrix}-\Omega/2&0\\0&\Omega/2\end{pmatrix},\qquad
D=\begin{pmatrix}\sqrt{R-a}&\sqrt a\\\sqrt a&-\sqrt{R-a}\end{pmatrix}.
\]

The observable is Hermitian and D²=RI. Its actual Gibbs moments are exactly R, aΩ²=V and aΩ⁴=W, while

\[
Q=R-a+a\operatorname{sech}(\beta\Omega/2).
\]

This attains the upper bound. The formal witness uses the equivalent scaled Hermitian involution sqrt(R)[sqrt(1−r)Z+sqrt(r)X], r=V²/(RW). Its Hermiticity, unitarity before scaling, squared-entry intensities, actual matrix responses and existential realization are proved in Lean. In particular, sharpness does not depend on admitting non-Hermitian observables.

## Formal interface and reproduction

The source is consolidated into one module so that rebuilding does not repeatedly load the same Mathlib environment. Its documented sections retain the finite Jensen proof, matrix bridge, spectral inequality, final matrix statements and equality family. This changes neither the declarations nor their mathematical assumptions.

| Declaration | Scope |
|---|---|
| `ThermalOverlap.finite_sizeBiased_jensen` | General finite positive-weight Jensen step |
| `ThermalOverlap.gibbsOverlap_fourthMoment_upper` | Spectral bound, including the zero-transfer case |
| `ThermalMatrix.matrix_spectral_fourthMoment` | Actual double-commutator/spectral identity |
| `ThermalMatrix.gibbs_trace_fourthMoment_bounds` | Two-sided bound for the literal normalized Gibbs density |
| `ThermalMatrix.gibbs_unitary_fourthMoment_upper` | Unit-response specialization |
| `ThermalMatrix.every_feasible_fourthMoment_attained` | Hermitian two-level attainment for every feasible positive triple |

Use the pinned Lean 4.35.0 and Mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. Supply fresh compiled dependencies from the earlier thermal matrix package, thermal envelope package and the new kernel package:

```bash
python3 verify_fourth_moment.py \
  --lean-binary /path/to/lean \
  --mathlib-root /path/to/mathlib \
  --include /path/to/thermal_matrix/build/lib/lean \
  --include /path/to/thermal_envelope/build/lib/lean \
  --include /path/to/fourth_kernel/verified/lib/lean
```

The verifier enforces the frozen source manifest, builds from an empty output directory, audits every named declaration, rejects nonstandard proof axioms and checks source hashes again afterward. The source folder is excluded as an import fallback. The generated `fourth_moment_verification.json` records the exact source, dependencies, compiler, per-declaration axiom sets and logs.

The mathematics is a finite-dimensional moment inequality. Successful formal verification does not establish literature priority or resolve the broader physics questions attached to the original challenge. The companion research note compares the result with existing thermal spectral filters and moment methods.
