# PC-2815: the remaining C² regularity bridge

**Date: 11 December 2026. Status: the full problem is not solved here.** This note isolates the remaining bridge and proves two obstructions to proposed shortcuts. The calculations concern the actual near-boundary billiard generating action where stated. A separate abstract twist-map example is explicitly not a Euclidean billiard counterexample.

## 1. Exact target and existing input

PC-2815 asks whether every bounded convex planar billiard with a C² simple closed boundary and an entire interior collar foliated by closed convex caustics is an ellipse. It does not assume smooth individual leaves, a smooth transverse parameter, central symmetry, or closeness to an ellipse. The selected catalogue has status `partially_resolved`.

The two September 2026 OpenAI preprints start with a **C∞ boundary of positive curvature**. The first assumes smooth physical caustics; the companion starts with a continuous phase foliation and supplies smooth physical leaves. Thus the companion removes the leaf-regularity assumption, but does not remove the boundary-regularity assumption. Its mesh and Fourier-row inputs require bounded C^{m+15} norms of the normalized curvature variable, with m=2 in the inverse construction. This is a threshold for those particular estimates, not an independently verified finite-regularity version of the entire rigidity theorem: the analytic iteration also invokes the initial smooth Fourier tails. [S1–S2]

For a C² positively curved boundary, its support function h is C², its radius of curvature r=h+h″ is continuous and positive, and the coordinate

\[
dx/d\theta=k r(\theta)^{1/3},\qquad
u(x)=\log(d\theta/dx)
\]

only makes u continuous. There is no C^{17} bound supplied by these hypotheses.

### A valid reduction: positive curvature

Mather's theorem for a C² convex billiard with a zero-curvature point gives trajectories approaching both oriented grazing ends of the phase cylinder. A closed convex caustic supplies an essential invariant circle separating these ends. A full caustic collar supplies such circles arbitrarily near the positive grazing end, contradicting the crossing conclusion. Hence the curvature cannot vanish. Its continuity and compactness then give a strictly positive minimum. Convex caustics correspond to essential invariant curves even when the caustic is nonsmooth. [S3–S4]

Thus the unresolved part is a **boundary regularity bootstrap**, not an additional positive-curvature hypothesis. This is a deduction from existing results, not a new rigidity theorem.

## 2. Route A: string construction does not automatically smooth

The tempting implication “C² table + convex caustic ⇒ smooth caustic ⇒ smooth table” is false at its first step. Arnold–Bialy construct C² convex tables with nonsmooth strictly convex caustics. Their string-construction theorem also applies to arbitrary convex compact caustics. [S4]

The full collar could impose additional compatibility, but a single leaf does not. In particular, one may not assume that two caustics of the same outer table are themselves in a compatible string family, or that their string maps commute. Those are extra properties requiring proof.

## 3. Route B: exact resonant loss in the stationary-mesh inverse

Here is a self-contained calculation showing why the existing arbitrary-input mesh estimates cannot simply be changed to bounds depending only on the C² geometry, or the C⁰ norm of u.

### 3.1 Conventions and finite-q existence

Fix an integer q≥3. Put

\[
\delta=2\pi/q,\qquad a=\pi/q,
\qquad u_\varepsilon(z)=\varepsilon\cos(qz).
\]

For a smooth real input u, let φ′=e^u. If φ(μ)=(φ(X)+φ(Y))/2, define the normalized action

\[
D_u(X,Y)=
-\int_X^\mu[1-\cos(\phi(z)-\phi(X))]e^{-2u(z)}\,dz
-\int_\mu^Y[1-\cos(\phi(Y)-\phi(z))]e^{-2u(z)}\,dz.
\tag{1}
\]

This is the arbitrary-input action used in the cited proof. The endpoints of the mesh are fixed at X₀=x and X_q=x+2π. Its q−1 internal vertices satisfy

\[
(D_u)_2(X_{j-1},X_j)+(D_u)_1(X_j,X_{j+1})=0,
\quad 1\le j\le q-1.
\tag{2}
\]

At ε=0, φ(z)=z and

\[
D_0(X,Y)=-(Y-X)+2\sin((Y-X)/2).
\]

The stationary mesh is X_j=x+jδ. Its fixed-endpoint Hessian is (sin a)/2 times the Dirichlet second-difference matrix. This matrix is negative definite: for w₀=w_q=0,

\[
\sum_{j=1}^{q-1}w_j(w_{j-1}-2w_j+w_{j+1})
=-\sum_{j=0}^{q-1}(w_{j+1}-w_j)^2.
\]

Consequently, for each fixed q and x, the ordinary finite-dimensional implicit-function theorem gives a unique differentiable local stationary branch for sufficiently small |ε|. No uniform-in-q size of that neighborhood is asserted.

### 3.2 First variation of one edge

For an arbitrary variation v, differentiating (1) at u=0 makes the two moving-midpoint terms cancel. Changing the order of integration gives

\[
(\partial_\varepsilon D_{\varepsilon v})(X,X+\delta)|_0
=\int_0^\delta K_\delta(z)v(X+z)\,dz,
\]

where

\[
K_\delta(z)=2+\cos a-3\cos(\min\{z,\delta-z\}).
\tag{3}
\]

For v(z)=cos(qz), symmetry of K and qδ=2π give

\[
\int_0^\delta K_\delta(z)\cos(qz)\,dz
=-6\int_0^a\cos z\cos(qz)\,dz
=-\frac{6\sin a}{q^2-1}=:I_q,
\tag{4}
\]

and the sine integral is zero. Thus the edge variation is I_q cos(qX). To differentiate the Euler expression correctly, write the edge variation as f(X,T), where T=Y−X. The two adjacent edges contribute f_T(X−δ,δ)+f_X(X,δ)−f_T(X,δ). The first and last terms cancel because v and hence f_T are δ-periodic in X. The remaining term is the derivative under simultaneous translation of an edge:

\[
-q I_q\sin(qx)=\frac{6q\sin a}{q^2-1}\sin(qx).
\tag{5}
\]

### 3.3 Exact derivative of the mesh

Write X_j(ε)=x+jδ+w_j(ε), where w₀=w_q=0. Differentiating (2) and dividing by sin(a)/2 yields

\[
\dot w_{j-1}-2\dot w_j+\dot w_{j+1}
=-\frac{12q}{q^2-1}\sin(qx).
\]

Since the second difference of j(q−j) equals −2, the unique solution is

\[
\boxed{\dot w_j(x)=\frac{6q}{q^2-1}j(q-j)\sin(qx).}
\tag{6}
\]

Taking x=π/(2q) gives

\[
\max_j|\dot w_j|
=\frac{6q}{q^2-1}\left\lfloor\frac{q^2}{4}\right\rfloor
\sim\frac32q.
\tag{7}
\]

For even q this is 3q³/[2(q²−1)]; for odd q it is exactly 3q/2. Meanwhile ||v||∞=1. The source's scaled mesh norm includes q² max_j|w_j|, so its derivative grows at least as (3/2)q³. The step-difference part also diverges.

This is a genuine low-regularity obstruction in the **unrestricted input-to-stationary-mesh map**, not merely an artifact of a numerical solver. It rules out a q-independent Lipschitz derivative bound in that scaled norm based only on ||u||∞.

The direction also corresponds to an actual bounded C² deformation of a circle. To first order, δr=−3cos(qθ), so

\[
\delta h(\theta)=\frac{3}{q^2-1}\cos(q\theta),
\qquad ||\delta h||_{C^2,\max}\le4\quad(q\ge2),
\]

where the norm is the maximum of the suprema of h, h′ and h″. The mesh statements in this note continue to use q≥3.

If needed, subtract log((2π)^{-1}∫e^{εcos(qz)}dz) from u_ε to normalize φ's period; this changes no first variation. The resulting radius is q-fold symmetric and has no first Fourier harmonic, so it defines a closed positively curved table for small ε.

### 3.4 What the full collar might still do

Define the critical action by W_q(x;u)=∑_{j=0}^{q−1}D_u(X_j(x;u),X_{j+1}(x;u)), and use the Fourier convention [f]_n=(2π)^{-1}∫₀^{2π}f(x)e^{-inx}dx. Stationarity removes the internal-vertex variations when differentiating W_q. Summing the q edge variations and selecting its qth Fourier coefficient gives

\[
C_q(u)=-\frac{q^2}{6\pi}[W_q(\cdot;u)]_q:
\qquad (dC_q)_0(v)
=\frac{q^3\sin(\pi/q)}{\pi(q^2-1)}[v]_q.
\tag{8}
\]

The multiplier tends to one and never vanishes for q≥3. In the source's smooth collar setting, the full collar imposes C_q(u)=0 for every sufficiently large q: only rotation numbers represented inside the collar are involved. It does not impose a statement here about every small q. Tangent directions within that integrable class therefore cannot contain these resonant high Fourier modes. Consequently (6) does **not** refute a bootstrap restricted to the exact integrability constraint set, and does not refute PC-2815. It shows that the unrestricted estimates used in the smooth argument cannot be transplanted unchanged. A successful low-regularity proof would need to establish the corresponding constraints and exploit them before, or jointly with, solving for the meshes.

## 4. Route C: weak-KAM/action-angle regularity

The full foliation supplies more than isolated invariant circles: rational leaves are completely periodic, and weak-KAM methods give a jointly C¹ generating function for a C⁰-integrable C¹ exact symplectic twist map. The associated angle maps are initially semiconjugacies. The inspected Arnaud–Zavidovique theorem does not automatically give smooth action-angle coordinates; its conjugacy conclusions have additional hypotheses. Rational invariant graphs inherit the finite differentiability of the map, rather than gaining arbitrarily many derivatives. [S5–S6]

A C² billiard has only a C¹ billiard map away from grazing. Even granting the corresponding local versions on compact subannuli, the preceding conclusions do not reach the C^{17} normalized-curvature input, nor provide one C∞ physical caustic. The local-to-global extension of abstract annulus results is not silently being claimed here.

### An explicit reason abstract integrability cannot supply the entire bootstrap

Let

\[
b(\theta)=\varepsilon\left(|\sin\theta|^3-\frac{4}{3\pi}\right),
\]

with ε>0. This is periodic, mean zero, C² and not C³. Choose c₀>4ε and a small η>0 with c₀−η>3ε. The functions g_c(θ)=c+b(θ), c∈(c₀−η,c₀], are support functions of nested strictly convex C² curves. Indeed

\[
g_c+g_c''=c+\varepsilon\left(6|\sin\theta|-8|\sin\theta|^3-\frac{4}{3\pi}\right)>0,
\]

because |6s−8s³|≤2 for 0≤s≤1.

The shear Φ(θ,I)=(θ,I+b(θ)) is exact symplectic: b has a periodic primitive. Conjugate the integrable twist

\[
F_0(\theta,I)=(\theta+c_0-I,I)
\]

by Φ. Its explicit formula is

\[
F(\theta,p)=
\bigl(\theta+c_0-p+b(\theta),\,
p-b(\theta)+b(\theta+c_0-p+b(\theta))\bigr).
\tag{9}
\]

This is an exact symplectic C² map with strict twist ∂θ′/∂p=−1. Every graph p=g_c(θ) is invariant; its dynamics is conjugate to the rigid rotation by c₀−c. The entire annulus is foliated and the rotation tends to zero at its outer end. Nevertheless, its support functions and boundary curve remain nonsmooth beyond their finite differentiability.

**Equation (9) is not asserted to be a Euclidean billiard reflection map.** It is a counterexample only to the proposed abstract implication from “exact twist + full invariant foliation + convex support leaves” to infinite regularity. The special Euclidean reflection identity must enter any valid bootstrap. Assuming it follows from abstract action-angle theory would omit the central step.

## 5. Smooth approximation is not a substitute

Heat smoothing of support functions preserves strict convexity: if h_t=h_{θθ}, then r=h+h″ obeys the same heat equation. But even a noncircular ellipse immediately leaves the family of ellipses under this smoothing.

To see this exactly, write h²=nᵀAn with A positive definite. The curvature identity is h+h″=det(A)/h³. A tangent deformation within centered ellipses must have the form δh=(nᵀBn)/(2h). If heat flow were tangent to that family, then

\[
n^TBn=2hh''=\frac{2\det A}{h^2}-2h^2.
\]

Thus 1/(nᵀAn) would be a trigonometric polynomial of degree two. After diagonalizing A, put nᵀAn=a+b cos(2θ), b≠0. Multiplying a proposed reciprocal c+d cos(2θ)+e sin(2θ) by a+b cos(2θ), the degree-four coefficients force d=e=0; the degree-two coefficient then forces c=0. This cannot give the constant one. Hence the heat vector is not tangent to the ellipse family.

Combined with the cited smooth rigidity claim, this demonstrates that ordinary support-function smoothing does not preserve a full caustic collar even on the known integrable examples. A proof by smoothing would require a separately established **integrability-preserving** approximation mechanism.

## 6. Outcome and surviving route

The positive-curvature reduction is sound. Three completion routes were tested: geometric string smoothing, direct low-regularity inversion, and weak-KAM/action-angle regularity. None supplies the missing C²-to-smooth bridge. The exact resonant derivative (6) and the abstract countermodel (9) identify where two otherwise plausible shortcuts fail.

The surviving route is a constrained regularity theorem for the Euclidean billiard action: derive a gain in the regularity of r=h+h″ from the simultaneous vanishing of every sufficiently high rational-action obstruction, with estimates that use the full collar before dividing by the small fixed-endpoint Hessian. No such gain is proved here. Nor has the 146-page smooth-rigidity preprint been independently audited in full; only the relevant hypotheses and analytic inputs were inspected.

The accompanying script checks the exact second-difference identity symbolically, the edge integral at six q values with 80-digit arithmetic, and the ellipse tangency calculation symbolically. It is a reproducible diagnostic, not a full Lean certificate and not a solution submission.

## Sources opened

- **[S1]** OpenAI, *Rigidity of Smooth Billiards with a Continuous Caustic Collar* (24 September 2026), [primary repository](https://github.com/openai/math/tree/main/preprints/Rigidity-of-Smooth-Billiards-with-a-Continuous-Caustic-Collar-September-24-2026). Read introduction and Sections 2–3 TeX directly through the GitHub connector. Definition 1.1, Theorem 1.2, mesh/Fourier estimates in Section 2.
- **[S2]** OpenAI, *Continuous Phase Foliations Create Analytic Caustic Collars* (24 September 2026), [primary repository](https://github.com/openai/math/tree/main/preprints/Continuous-Phase-Foliations-Create-Analytic-Caustic-Collars-September-24-2026). Read introduction, geometry, analytic, and caustics TeX. Theorem 1.1 retains a C∞ table; the analytic section imports the same high-regularity estimates.
- **[S3]** J. N. Mather, *Glancing billiards*, ETDS **2** (1982), 397–403, [publisher](https://doi.org/10.1017/S0143385700001681). Primary abstract and exact assumptions inspected; full PDF was not obtained.
- **[S4]** M. Arnold and M. Bialy, *Nonsmooth convex caustics for Birkhoff billiards*, Pacific J. Math. **295** (2018), 257–269, [primary PDF](https://msp.org/pjm/2018/295-2/pjm-v295-n2-p01-s.pdf). Definition 1, Theorem 3 and Theorem 4 inspected.
- **[S5]** M.-C. Arnaud and M. Zavidovique, *Actions of symplectic homeomorphisms/diffeomorphisms on foliations by curves in dimension 2*, [author PDF](https://webusers.imj-prg.fr/~maxime.zavidovique/articles/MCAMZ2.pdf), [arXiv:2011.01546](https://arxiv.org/abs/2011.01546). Main regularity/conjugacy statements inspected.
- **[S6]** M.-C. Arnaud and M. Zavidovique, *Invariant foliations for symplectic twist maps of the annulus: a construction through generating functions*, [author manuscript](https://webusers.imj-prg.fr/~maxime.zavidovique/articles/Propintro-2.pdf). Theorems 1.3 and 3.1 and rational-leaf discussion inspected; this is identified as the author manuscript, not given an unverified publication date.
- **[S7]** M.-C. Arnaud, *Three results on the regularity of the curves that are invariant by an exact symplectic twist map*, Publ. Math. IHÉS **109** (2009), 1–17, [primary journal record](https://www.numdam.org/item/PMIHES_2009__109__1_0/). Theorem descriptions confirm C¹ conclusions, not automatic C∞ regularity.
