# Sharp scalar Chernoff endpoint bound

Direction: Willy Nilsson. Mathematics and formalization: ChatGPT.

**Fresh audit passed:** both proof modules and the generated audit compiled cleanly. All 20 named declarations were audited, with zero warnings and only the three standard Lean axioms.

This independent package proves the scalar inequality

\[
C_s(x,c)=
\frac{
e^{sc}\sinh((1-s)x)+e^{-(1-s)c}\sinh(sx)
}{\sinh x}
\ \ge\ \operatorname{sech}(x/2)
\]

for every \(x>0\), \(0\le s\le1\), and \(c\in\mathbb R\). Equality holds at \(s=1/2,c=0\), so the constant is sharp uniformly in \(s,c\). At \(s=0\) or \(s=1\), the left side equals one.

The expression as written has a zero denominator at \(x=0\). The theorem assumes \(x>0\); it does not use Lean's totalized division to represent a continuous extension there.

## Exported theorems

Namespace: `ChernoffScalar`. Import `ChernoffScalar`.

```lean
def endpointOverlap (x s c : ℝ) : ℝ :=
  (Real.exp (s * c) * Real.sinh ((1-s) * x) +
    Real.exp (-(1-s) * c) * Real.sinh (s * x)) / Real.sinh x

theorem chernoff_endpoint_bound_closed {x s : ℝ} (hx : 0 < x)
    (hs0 : 0 ≤ s) (hs1 : s ≤ 1) (c : ℝ) :
    (Real.cosh (x/2))⁻¹ ≤ endpointOverlap x s c

theorem endpointOverlap_half_zero {x : ℝ} (hx : 0 < x) :
    endpointOverlap x (1/2) 0 = (Real.cosh (x/2))⁻¹
```

The interior version is `chernoff_endpoint_bound`. The denominator-free inequality is `chernoff_numerator_bound`:

\[
2\sinh(x/2)\le
e^{sc}\sinh((1-s)x)+e^{-(1-s)c}\sinh(sx).
\]

## Proof

For fixed \(x>0\), set

\[
g(t)=t\bigl[\log\sinh(tx)-\log t\bigr],\qquad t>0.
\]

The first module proves convexity by differentiating twice:

\[
g''(t)=\frac{K(tx)}{t\sinh^2(tx)},\qquad
K(u)=2u\sinh u\cosh u-\sinh^2u-u^2.
\]

The derivative identity \(K'(u)=4u\sinh^2u\), together with \(K(0)=0\), yields \(K(u)\ge0\) for \(u\ge0\). Midpoint convexity gives

\[
g(s)+g(1-s)\ge2g(1/2)=\log(2\sinh(x/2)).
\]

The second module applies convexity of the exponential to obtain the weighted arithmetic–geometric mean inequality in logarithmic form. For positive \(a,b\),

\[
e^{sc}a+e^{-(1-s)c}b
\ge
\exp\!\left[
(1-s)\log\frac{a}{1-s}+s\log\frac bs
\right].
\]

Taking \(a=\sinh((1-s)x)\), \(b=\sinh(sx)\) and combining the inequalities gives the numerator bound. Finally
\(\sinh x=2\sinh(x/2)\cosh(x/2)\).
All positivity, continuity, derivative, and endpoint conditions used in these steps are proved.

## Scope of the quantum connection

For a classical likelihood ratio \(r\in[a,b]\) with \(0<a<b\), the concavity chord for \(r^s\), together with its mean being one, gives

\[
\mathbb E r^s\ge
\frac{(b-1)a^s+(1-a)b^s}{b-a}.
\]

Setting \(a=e^{c-x},b=e^{c+x}\) transforms this expression into \(C_s(x,c)\). This is the intended classical application. The two modules here prove the displayed \(C_s\) inequality; they do not formalize this likelihood-ratio substitution or a quantum reverse-test theorem.

For faithful density matrices, the written quantum reduction uses
\(T=\sigma^{-1/2}\rho\sigma^{-1/2}\), its eigenvalues \(t_i\), and

\[
q_i=\langle i|\sigma|i\rangle,\qquad
p_i=t_iq_i,\qquad
\tau_i=\frac{\sigma^{1/2}|i\rangle\langle i|\sigma^{1/2}}{q_i}.
\]

Then \(\rho=\sum p_i\tau_i\), \(\sigma=\sum q_i\tau_i\). A separately justified quantum joint-concavity/data-processing inequality supplies
\(\operatorname{Tr}\rho^s\sigma^{1-s}\ge\sum_i p_i^s q_i^{1-s}\).
That quantum theorem is **not part of this package's Lean proof**. This boundary matters when discussing the all-orders Chernoff conjecture stated after Proposition 20 of [Reeb–Kastoryano–Wolf, arXiv:1102.5170](https://arxiv.org/pdf/1102.5170). No priority claim is made here.

## Reproduction

The only proof dependency is Mathlib. The pinned runtime is Lean 4.35.0 with Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`.

```bash
python verify_chernoff.py \
  --lean-binary "$CHERNOFF_LEAN" \
  --mathlib-root "$CHERNOFF_MATHLIB"
```

The verifier enforces an exact two-source SHA-256 manifest, builds from scratch into `verified/lib/lean`, and audits every named declaration. Only `propext`, `Classical.choice`, and `Quot.sound` are accepted; no proof placeholders or added axioms are permitted. It rejects source-folder and previous local-output import fallbacks.

The machine-readable result is `chernoff_verification.json`. Fresh compiler logs and object files are under `verified/`. The pre-existing exact-affinity-range package remains unchanged.

## Prior mathematical statement

A later literature check identified the same scalar bound in generalized Kantorovich form in Takayuki Furuta, *Basic properties of the generalized Kantorovich constant K(h,p) and its applications*, Acta Sci. Math. (Szeged) 70 (2004),319–337: Theorem1(ii)/Remark1 and Theorem3(ii). [Primary PDF](https://acta.hu/download.phtml?id=2785). The exact substitution and general-measure correspondence are documented in the [Chernoff manuscript](../chernoff/CHERNOFF_THEOREM.md). These Lean modules independently verify a derivation of the established scalar inequality; no newness of its mathematical statement is claimed.
