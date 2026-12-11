# Independent review: three-family entropy cancellation and resonant billiard meshes

**Reviewer:** ChatGPT agent `local_interaction`, independently of the authors of the reviewed notes.  
**Date:** 11 December 2026.  
**Outcome:** PASS for the claims reviewed below. No concrete mathematical defect was found. The stronger outer-row contradiction in Section 3 is an additional consequence of the stated scanner hypotheses. Neither review establishes a grand-challenge completion.

## 1. Materials and verification boundary

The area-law review covers `area_scout/ThreeFamilyObstruction.lean`, `area_scout/check_three_families.py`, `area_scout/AREA_LAW_ROUTE_AUDIT.md`, and the relevant hypotheses and mechanisms in the cached introduction, scanner, amplification, and geometry source files. The billiard review covers the resonant calculation in Section 3 of `formal_scout/BIRKHOFF_REDUCTION.md`, the scope distinction in its Section 4, the associated diagnostic script, and the normalized action and mesh estimates in the cached primary TeX sources.

The accompanying `initial_review_checks.json` records SHA-256 hashes of the originally reviewed files, including cached primary TeX. For publication, `audit_checks.py` uses the portable `--package-root` layout and records current package hashes; the primary manuscripts are linked, not redistributed. Its mathematical calculations are unchanged. The parent separately completed a fresh Lean build and axiom audit, recorded under `evidence/local_lean/`. `audit_checks.py` is an independent bounded diagnostic. It replays the exact integer subsystem check without running the reviewed script's file-writing entry point, checks the six finite-field determinants independently, and evaluates the nonlinear billiard action's endpoint derivatives directly before taking a finite difference. No reviewed source file was edited.

This review did **not** freshly compile or axiom-audit the Lean module. Its definitions and proofs were read semantically. The existing compiled artifact is not being presented as an independent fresh-build receipt. The full two-dimensional area-law manuscript and the full smooth billiard-rigidity manuscript were not independently proved or replayed here.

## 2. Three-family entropy obstruction: PASS

### The exact state and reduced matrices

The state is

\[
|\Psi\rangle=\frac13\sum_{i,j\in\mathbb F_3}
|i,j,i+j,i+2j\rangle.
\]

Its nine support vectors are distinct. The four coordinates correspond to the linear forms with coefficient vectors

\[
(1,0),\ (0,1),\ (1,1),\ (1,2).
\]

Every pair has nonzero determinant over \(\mathbb F_3\). Hence projection of the nine support vectors onto either part of every two-versus-two partition is a bijection. When one pair is traced out, equality of the traced coordinates forces equality of the two original labels. The kept coordinates then run through all nine possibilities exactly once. Every two-party marginal is therefore exactly \(I_9/9\).

This independently establishes the six matrix identities checked by the Lean file. The nested product coordinates in `amplitude` represent the four displayed entries in the intended order. All six `gram` definitions sum over the correct complementary coordinates. Normalization is 9 before division by the state's amplitude factor squared.

The one-party marginals are \(I_3/3\). Purity gives the corresponding three-party nonzero spectrum \((1/3,1/3,1/3)\). Thus, writing \(h=\log 3\),

\[
S(B)=S(A_j)=h,\qquad S(BA_j)=2h,
\qquad I(B:A_j)=0,
\]

while \(S(A_1A_2A_3)=h>0\).

The Python check is stronger than a floating-point spectral calculation: its reduced matrices are exact integer Gram matrices with common denominator 9. They are positive semidefinite by construction. The verified identities \(M^2=\lambda M\) and \(\operatorname{tr}M=9\) then determine the rank and the equal nonzero eigenvalues. All 16 subsystem checks passed on independent replay.

### The exact information identity and its sign

For a pure state on \(BA_1\cdots A_k\), define

\[
TC=\sum_j S(A_j)-S(A_1\cdots A_k),
\qquad
DTC=\sum_j S(A_{\ne j})-(k-1)S(A_1\cdots A_k).
\]

Purity gives \(S(BA_j)=S(A_{\ne j})\) and \(S(A_1\cdots A_k)=S(B)\). Direct substitution yields

\[
\sum_j I(B:A_j)=2S(B)+TC-DTC.
\]

The sign in the note and in `three_family_identity` is correct. For two families, \(TC=DTC\). For this three-family example, \(TC=2h\) and \(DTC=4h\), so the missing positive correction \(DTC-TC=2h\) accounts for the entire exterior entropy.

In the source's proposed three-family analogue, taking one region per family and an empty discarded subsystem makes every hypothesis error zero. Any conclusion bounding \(S(A)\) by a finite constant times those errors would then fail. Tensor powers also rule out a universal size-independent additive allowance in that unrestricted entropy inequality.

The source's **two-family** lemma is unaffected: its proof pairs each family with its complement and cancels all individual region entropies. This is precisely the step that does not survive replacement by three independent families. A new bound on the positive part of \(DTC-TC\), stronger joint information control, or a genuine two-family geometric construction could change the situation. None is ruled out by the example.

### Formal and physical scope

The Lean file proves exact finite normalization and reduced-matrix counts, plus two real algebra statements. It does not define von Neumann entropy or derive the entropy interpretation inside Lean. The companion written spectral argument supplies that connection correctly. It also does not construct an area-law counterexample or a family of ground states violating a uniform local-Hamiltonian theorem.

The construction is an established four-qutrit absolutely maximally entangled / secret-sharing state, related by local relabeling to the Cleve–Gottesman–Lo code. Attribution in the note is appropriate; no new code is being claimed.

## 3. Dimensional scaling: PASS, with a stronger literal-transplant obstruction

The source defines the scanner's \(n\) as the number of padded **sites in each depth row**, not simply a linear geometric radius. It requires

\[
|T_j\setminus T_{j-1}|\le n\quad(1\le j\le L),
\qquad L=\lfloor n^{1-\ell}\rfloor.
\]

The final geometry fixes \(\ell=10^{-5}\). For a primary planar template it actually takes \(n\asymp r^{1+2\delta_0}\), with \(\delta_0=2\times10^{-7}\), and explicitly uses

\[
(1+2\delta_0)(1-\ell)<1
\]

to obtain \(L=o(r)\). For simple square templates, \(n\asymp r\) suffices. The audit's simplified square comparison does not misstate the role of \(n\).

For a cube of side \(r\) in spatial dimension \(d\ge3\), even the first row has order \(r^{d-1}\) sites. Thus a direct substitution \(n\asymp r^{d-1}\) gives

\[
\frac{L}{r}\asymp r^{(d-1)(1-\ell)-1}\longrightarrow\infty.
\]

The exponent calculation and the violation of the template requirement \(L\le s_0\asymp r\) are correct. To make this particular power sublinear would require \(\ell>1-1/(d-1)\), a substantial change from the source's chosen exponents. That inequality alone is not claimed to suffice for a redesigned proof.

There is a stronger obstruction if one copies the **entire all-depth row condition** unchanged. Let

\[
T=\{0,\ldots,r-1\}^{d},\qquad
T_j=T+[-j,j]_{\mathbb Z}^{d},\qquad r\ge1.
\]

For every integer \(j\ge1\),

\[
|T_j\setminus T_{j-1}|=(r+2j)^d-(r+2j-2)^d.
\]

At \(j=L\), monotonicity of the derivative of \(x^d\) gives

\[
|T_L\setminus T_{L-1}|
\ge2d(r+2L-2)^{d-1}
\ge2dL^{d-1}.
\]

Put \(a=1-\ell\). Since \(\lfloor n^a\rfloor\ge n^a/2\) for \(n^a\ge1\), the copied row condition would force

\[
n\ge2dL^{d-1}
\ge d\,2^{2-d}n^{a(d-1)}.
\]

For \(d\ge3\) and \(\ell=10^{-5}\), \(a(d-1)>1\), so this is impossible at arbitrarily large \(n\). **Merely enlarging \(n\) to cover the first row does not repair the literal scanner transplant:** the enlarged \(n\) also prescribes an even thicker collar and hence larger outer rows.

This argument only excludes that unchanged parameterization and row hypothesis on growing higher-dimensional cubes. It does not exclude different templates, a different row schedule, different exponent choices, or a different restoration or entropy argument. The dimension-dependent polynomial volume factors in the amplification proof are also not, by themselves, a universal obstruction to adaptation. Its existing bounds simply do not provide the required sublinear physical-radius guarantee after the naïve substitution.

## 4. Billiard resonant derivative and conclusion: PASS

### Independent derivation from the actual action

The normalized action in the note agrees with the inspected primary TeX. At \(u=0\), let \(T=Y-X=2a=2\pi/q\). Its unperturbed value is

\[
D_0(X,Y)=-T+2\sin(T/2).
\]

When differentiating with respect to \(u=\varepsilon v\), the two midpoint boundary terms cancel. On the left half, the first variation is

\[
-\int_0^a\sin z\left(\int_0^zv(X+w)\,dw\right)dz
+2\int_0^a(1-\cos z)v(X+z)\,dz.
\]

Changing the order in the first integral gives the coefficient

\[
-(\cos w-\cos a)+2(1-\cos w)
=2+\cos a-3\cos w.
\]

Reflection supplies the right half. This proves the claimed kernel. For \(v(z)=\cos(qz)\), its cosine coefficient is

\[
I_q=-6\int_0^a\cos z\cos(qz)\,dz
=-\frac{6\sin a}{q^2-1},
\]

and the sine coefficient is zero.

For the Euler forcing, the previous and next edge derivatives must be combined before using the resonance. The \(T\)-derivatives cancel because the input is \(2\pi/q\)-periodic. The remaining simultaneous-translation derivative is

\[
-qI_q\sin(qx)=\frac{6q\sin a}{q^2-1}\sin(qx).
\]

The fixed-endpoint Hessian is \((\sin a)/2\) times the Dirichlet second-difference matrix, with the negative sign encoded in its diagonal entries. It is negative definite. Solving the resulting linear system gives exactly

\[
\dot w_j(x)=\frac{6q}{q^2-1}j(q-j)\sin(qx).
\]

At \(x=\pi/(2q)\), the maximum is \(6q\lfloor q^2/4\rfloor/(q^2-1)\), with the stated even/odd formulas. The source's scaled norm contains \(q^2\max_j|w_j|\), so its derivative grows at least as \(3q^3/2\). The norm includes additional derivatives and step differences; omitting them here only weakens the lower bound. The fixed-\(q\) implicit-function argument does not assert a uniform neighborhood in \(\varepsilon\).

### Actual tables versus constrained tables

The resonant direction can be realized by smooth strictly convex Euclidean billiard tables. Normalize \(u\) by subtracting \(\log I_0(\varepsilon)\), where \(I_0\) is the mean of \(e^{\varepsilon\cos(qx)}\). Its derivative at zero vanishes. The resulting angle map has period increment \(2\pi\); the induced radius is \(q\)-fold symmetric and therefore satisfies the closure condition for \(q\ge2\). Linearizing \(r=e^{-3u}\) at the circle gives

\[
\delta r=-3\cos(q\theta),\qquad
\delta h=\frac{3}{q^2-1}\cos(q\theta).
\]

The explicitly defined maximum \(C^2\) norm is indeed at most 4 for \(q\ge2\). There is no norm-convention ambiguity in the reviewed version of the note.

These are actual table deformations, but they are **not asserted to preserve a full caustic collar**. The first-variation calculation for the selected critical-action coefficient is also correct:

\[
(dC_q)_0(v)=\frac{q^3\sin(\pi/q)}{\pi(q^2-1)}[v]_q.
\]

Stationarity removes the internal-mesh terms, and the multiplier is nonzero and tends to one. Thus the exact high-rational-action constraints exclude this resonant tangent direction within the corresponding integrable class. The calculation defeats an unrestricted uniform low-regularity mesh estimate; it does not defeat a proof that exploits the simultaneous integrability constraints first.

The separate shear-conjugated exact twist map in Section 4 is expressly not identified with a Euclidean reflection map. It correctly illustrates the insufficiency of abstract twist dynamics and a full invariant foliation alone to supply infinite regularity. It is not a counterexample to the billiard target.

### Independent numerical check and limits

The independent diagnostic uses 64-point Gaussian quadrature for the actual normalized action's endpoint derivatives, solves for its moving midpoint, takes a central \(\varepsilon\)-difference with step \(3\times10^{-5}\), and then solves the unperturbed fixed-endpoint Hessian system. It does not insert the claimed kernel into the numerical calculation.

For \(q=3,4,7,16\), the maximum absolute forcing error was below \(2.82\times10^{-9}\), and the maximum relative mesh-derivative error was below \(1.45\times10^{-9}\). These numerical checks corroborate the written derivation; they do not prove the all-\(q\) formula or any regularity theorem.

This focused review does not independently certify all the external regularity, Mather, or weak-KAM inputs cited elsewhere in the note. The conclusion that the supplied routes have not completed PC-2815 is correctly delimited.

## Primary-source connection

- OpenAI, [*A two-dimensional area law from a global spectral gap*](https://github.com/openai/math/tree/main/preprints/A-two-dimensional-area-law-from-a-global-spectral-gap-September-24-2026), inspected cached primary TeX: scanner row hypotheses, amplification radius bounds, and the two-family entropy/geometric construction.
- Cleve, Gottesman, and Lo, [*How to share a quantum secret*](https://arxiv.org/abs/quant-ph/9901025), the established secret-sharing construction underlying the AME example; the matrix argument above is independently explicit.
- OpenAI, [*Rigidity of Smooth Billiards with a Continuous Caustic Collar*](https://github.com/openai/math/tree/main/preprints/Rigidity-of-Smooth-Billiards-with-a-Continuous-Caustic-Collar-September-24-2026), inspected normalized action and arbitrary-input stationary-mesh estimates.
- OpenAI, [*Continuous Phase Foliations Create Analytic Caustic Collars*](https://github.com/openai/math/tree/main/preprints/Continuous-Phase-Foliations-Create-Analytic-Caustic-Collars-September-24-2026), inspected corresponding normalization and analytic input.

The primary manuscripts are used only within the stated review boundary. This document does not assert priority or novelty for the underlying AME construction, entropy definitions, or standard differentiation tools.
