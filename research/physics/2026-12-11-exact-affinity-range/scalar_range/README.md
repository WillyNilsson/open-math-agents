# Exact scalar affinity range at fixed second and fourth log moments

Research direction: Willy Nilsson. Mathematics and formalization: ChatGPT.

**Verification result:** fresh build passed for all four proof modules and the generated audit. All **57 named declarations** were audited, with zero warnings and only the standard axioms `propext`, `Classical.choice`, and `Quot.sound`.

This package formalizes the complete scalar interval underlying the finite-state quantum affinity problem. Every nondegenerate permitted value is realized by **two squared-gap atoms**, with strictly positive probabilities. Consequently, the associated construction from swapped binary probability pairs needs only four classical states; the matrix/state realization is a separate module outside this package.

## Mathematical statement

Let

\[
F(y)=\operatorname{sech}(\sqrt y/2),\qquad y\ge0,
\]

and let \(w_i\ge0\), \(\sum_iw_i=1\), \(y_i\ge0\). Define

\[
M=\sum_iw_i y_i,\qquad
J_4=\sum_iw_i y_i^2,\qquad
A=\sum_iw_iF(y_i).
\]

The variable \(y\) is the square of a log-likelihood gap. Thus \(M\) and \(J_4\) represent its second and fourth moments.

For \(M>0\) and \(J_4>M^2\), the exact attainable set is

\[
\boxed{
\left(
\operatorname{sech}(\sqrt M/2),\
1-\frac{M^2}{J_4}
\left[1-\operatorname{sech}\!\left(\frac12\sqrt{\frac{J_4}{M}}\right)\right]
\right].
}
\]

The lower endpoint is an unattained infimum. The upper endpoint is attained. Every value between them is attained by two atoms \(0\le a<M<b\) and strictly positive weights \(p,q\).

The boundary cases are also proved:

- The moments obey \(J_4\ge M^2\).
- If \(M=0\), then \(J_4=0\) and \(A=1\).
- If \(J_4=M^2\), then \(A=F(M)\). A two-atom witness with identical atom locations and weights \(1/2,1/2\) is provided, including \(M=0\).

## Stable exported interface

All declarations are in `ThermalAffinityRange`.

```lean
def affinityFactor (y : ℝ) : ℝ :=
  (Real.cosh (Real.sqrt y / 2))⁻¹

def upperAffinity (M J4 : ℝ) : ℝ :=
  1 - M ^ 2 / J4 * (1 - affinityFactor (J4 / M))
```

The main witness theorem is in `AffinityRange.lean`:

```lean
theorem exists_twoAtom_affinity_of_between {M J4 A : ℝ}
    (hM : 0 < M) (hJ : M ^ 2 < J4)
    (hAl : affinityFactor M < A) (hAu : A ≤ upperAffinity M J4) :
    ∃ p q a b : ℝ, 0 < p ∧ 0 < q ∧ p + q = 1 ∧
      0 ≤ a ∧ a < M ∧ M < b ∧
      p * a + q * b = M ∧ p * a ^ 2 + q * b ^ 2 = J4 ∧
      p * affinityFactor a + q * affinityFactor b = A
```

`ScalarAffinityEnvelope.lean` strengthens this to
`exists_twoAtom_affinity_iff`: the existence of precisely such a witness is equivalent to membership in `Set.Ioc (affinityFactor M) (upperAffinity M J4)`.

For an arbitrary finite probability law, use:

- `finite_affinity_lower_strict`;
- `finite_affinity_upper`;
- `finite_affinity_interval_of_variance_pos`;
- `finite_moment_feasibility`;
- `finite_affinity_zero_mean`;
- `finite_affinity_eq_of_zero_variance`.

The degenerate witness is `exists_twoAtom_affinity_of_zero_variance`. The theorem `lower_lt_upper` proves that the interval is nonempty under the stated strict moment condition.

## Explicit continuous family

Set \(\delta=J_4-M^2>0\). For \(t\ge\delta/M\), define

\[
a(t)=M-\frac{\delta}{t},\qquad b(t)=M+t,
\qquad
p(t)=\frac{t^2}{t^2+\delta},\qquad
q(t)=\frac{\delta}{t^2+\delta}.
\]

The algebra module proves

\[
p+q=1,\quad p,q>0,\quad 0\le a<M<b,\quad
pa+qb=M,\quad pa^2+qb^2=M^2+\delta.
\]

At \(t=\delta/M\), one has \(a=0\), \(b=J_4/M\), and \(q=M^2/J_4\), giving the upper endpoint exactly. As \(t\to+\infty\), \(a\to M\), \(p\to1\), and \(q\to0\). The high-atom contribution tends to zero by the bound \(0<F\le1\). The overlap therefore tends to \(F(M)\).

Continuity on \([\delta/M,\infty)\), this limit, and the intermediate value theorem prove realization of every desired value. No monotonicity of the parameterized overlap is assumed or needed.

## Strictness and upper-bound proof

The existing thermal scalar factor is \(f(y)=\operatorname{sech}(\sqrt y)\). Its second-derivative numerator is

\[
G(x)=x(\sinh^2x-1)+\sinh x\cosh x,
\qquad
G'(x)=3\sinh^2x+2x\sinh x\cosh x.
\]

The new proof establishes \(G(x)>0\) for \(x>0\). Strict increase of the first derivative on the positive interior, together with continuity at zero, gives strict convexity on the full closed half-line. Scaling \(F(y)=f(y/4)\) then gives strict convexity of \(F\). The equality case of finite Jensen excludes the lower endpoint whenever \(J_4>M^2\).

The upper bound uses the previously verified convexity of

\[
h_{1/2}(y)=\frac{1-F(y)}{y},\qquad h_{1/2}(0)=\frac18,
\]

under weights proportional to \(w_i y_i\). All divisions requiring positivity are justified in the proof. Zero-mean and zero-variance cases have separate theorems.

## Source files and dependency boundary

| File | Content |
|---|---|
| `AffinityStrict.lean` | Factor, strict convexity, finite strict Jensen, feasibility, degenerate cases |
| `TwoAtomAlgebra.lean` | Explicit atoms and weights, positivity, moment identities, endpoint, continuity |
| `AffinityRange.lean` | Limit, strict path lower bound, intermediate-value realization, degenerate witnesses |
| `ScalarAffinityEnvelope.lean` | Finite upper bound, exact interval equivalence, endpoint separation |

The package imports the frozen `FourthKernel` module, which imports `ThermalScalar` and `FourthKernelCurvature`. It does not modify those sources. The proof is entirely scalar; no claim that a quantum-state realization has been formalized follows from this package alone.

## Reproduction and audit

The verifier requires Lean **4.35.0** and Mathlib commit
`56a005855ea17e0b0958f73ec801ae140b0a1679`.
Supply existing compiled dependency directories explicitly:

```bash
python verify_scalar_range.py \
  --lean-binary "$SCALAR_LEAN" \
  --mathlib-root "$SCALAR_MATHLIB" \
  --include "$SCALAR_THERMAL_LIB" \
  --include "$SCALAR_KERNEL_LIB"
```

`SCALAR_THERMAL_LIB` must contain the verified `ThermalScalar.olean`; `SCALAR_KERNEL_LIB` must contain `FourthKernel.olean` and `FourthKernelCurvature.olean`.

The verifier checks an exact source allowlist and SHA-256 manifest, creates a fresh `verified/lib/lean` directory, compiles all four modules, and generates an exhaustive `#print axioms` audit for every named declaration. Only Lean's standard `propext`, `Classical.choice`, and `Quot.sound` are accepted. Source-folder and old local output fallbacks are rejected. The source scan rejects proof placeholders and added axioms. The receipt also records toolchain identity, source and dependency hashes, warning counts, and module timings.

Machine-readable results are in `scalar_range_verification.json`; compiler logs and fresh object files are under `verified/`. No numerical experiment is used as proof.
