# Explicit FCC-star coercivity and audit of the weighted-cell perturbation argument

Research date: 11 December 2026. Mathematical derivation and exact verification: ChatGPT. Project direction: Willy Nilsson.

This note proves an explicit **local** coercivity estimate near a labelled FCC star, verifies the weighted-cell identities proposed in the perturbation workstream, and identifies one genuine nearest-neighbor rigidity pitfall. It does not replace the global topology-recognition compactness gap by a computed numerical threshold. The new exact verifier uses the Python standard library only.

## 1. Reference star and notation

Let the thirteen reference points be

\[
p_0=0,\qquad \{p_1,\ldots,p_{12}\}=2^{-1/2}\{z\in\{-1,0,1\}^3:|z|^2=2\}.
\]

Write \(P\) for their 13 by 3 row matrix. Direct symmetry gives

\[
\sum_i p_i=0,\qquad P^TP=4I_3.
\tag{1}
\]

For thirteen labelled actual points \(y_i\), define their squared distance from the reference star, modulo rigid motions, by

\[
r^2=\min_{b\in\mathbb R^3,\ Q\in O(3)}\sum_{i=0}^{12}|y_i-b-Qp_i|^2.
\tag{2}
\]

The minimum exists: translation is fixed by the centroid and the orthogonal group is compact. After applying an optimal rigid motion to the reference, write \(y_i=p_i+u_i\). Then

\[
\sum_i u_i=0,\qquad P^TU\text{ is symmetric},\qquad \|U\|_F=r.
\tag{3}
\]

The symmetry follows by differentiating the Procrustes objective along every infinitesimal rotation. Only this first-order optimality condition is needed.

## 2. A sharp linear rigidity identity

For centered \(P\) and \(U\), direct expansion gives

\[
\begin{split}
\sum_{i<j}[(p_i-p_j)\cdot(u_i-u_j)]^2
={}&13\sum_i(p_i\cdot u_i)^2
+\left(\sum_i p_i\cdot u_i\right)^2\\
&+\operatorname{tr}(P^TP\,U^TU)
+\operatorname{tr}[(P^TU)^2].
\end{split}
\tag{4}
\]

To check the expansion, put \(s_i=p_i\cdot u_i\). The edge expression is
\(s_i+s_j-p_i\cdot u_j-p_j\cdot u_i\). The mixed terms disappear because both point lists are centered. The square of the first sum yields the first two terms in (4), while the square of the second yields the two matrix traces.

For the FCC reference, (1) and the symmetry in (3) make every term except \(4\|U\|_F^2\) nonnegative. Hence

\[
\sum_{i<j}[(p_i-p_j)\cdot(u_i-u_j)]^2\ge4r^2.
\tag{5}
\]

Thus the complete-graph rigidity matrix has nonzero squared singular values at least four on the complement of the six rigid motions. The constant is sharp, as the exact mode below shows. No floating-point spectral calculation is used in this proof.

The independent script checks (4) as an exact integer matrix identity after using unscaled integral roots and parametrizing every centered displacement. It also checks complete-graph rank 33 and exhibits an exact gap eigenvector. The unscaled gap is eight; dividing the reference lengths by \(\sqrt2\) gives the physical gap four.

## 3. Nonlinear squared-distance coercivity

For each of the 78 unordered pairs define

\[
S_{ij}=|y_i-y_j|^2-|p_i-p_j|^2.
\]

Then

\[
S_{ij}=2(p_i-p_j)\cdot(u_i-u_j)+|u_i-u_j|^2.
\]

Centeredness gives \(\sum_{i<j}|u_i-u_j|^2=13r^2\), and
\(|u_i-u_j|^2\le2r^2\). Therefore

\[
\left(\sum_{i<j}|u_i-u_j|^4\right)^{1/2}\le\sqrt{26}\,r^2.
\]

The reverse triangle inequality and (5) imply

\[
\left(\sum_{i<j}S_{ij}^2\right)^{1/2}
\ge4r-\sqrt{26}\,r^2.
\tag{6}
\]

In particular, if \(0<w\le1/100\) and \(r\le w/4\), then \(r\le1/400\) and

\[
\left(\sum_{i<j}S_{ij}^2\right)^{1/2}
\ge\frac{797}{200}r\ge\frac{15}{4}r.
\tag{7}
\]

This is a quantitative local result. It assumes the points have already been matched to a nearby reference star; it does not recognize arbitrary low-defect configurations by itself.

## 4. Explicit control by the manuscript's local defect

Use the manuscript's \(a=1-w\), \(b=1+w\), \(R_1=21/10\), auxiliary interaction \(g_w\), and

\[
P_w(t)=(t-b)^2(R_1-t)^2\prod_{k=2}^5(t^2-k)^2.
\]

Suppose the actual points are contained in an \(a\)-separated configuration \(X\), and the labelled star distance satisfies \(r\le w/4\). Put

\[
D_{\rm cell}(X)=\sum_{i=0}^{12}d_{y_i}(X).
\]

The spherical-code neighbor cap from the manuscript gives, at every point, at most twelve neighbors in \([a,b]\). Thus

\[
d_x=\frac{12-k_x}{2}
+\frac12\sum_{a\le|z-x|\le b}(g_w(|z-x|)+1)
+\frac12\sum_{b<|z-x|\le R_1}P_w(|z-x|),
\tag{8}
\]

where all terms are nonnegative.

Each reference pair has length \(1,\sqrt2,\sqrt3\), or 2. The actual length differs from its reference length by at most
\(\sqrt2 r\le w/2\le1/200\). A reference unit pair therefore remains inside the attractive interval. For such a pair,

\[
g_w(t)+1=\frac{(t-1)^2}{w^2}\ge\frac1{40}(t^2-1)^2.
\tag{9}
\]

For the other three reference lengths, the actual pair lies inside \((b,R_1)\). If \(|t-\sqrt k|\le1/200\), \(k=2,3,4\), then

\[
|t^2-k|\le\frac{801}{40000}<\frac1{40}.
\]

Separate the vanishing factor \((t^2-k)^2\) in \(P_w\). The remaining coefficient has the following rational lower bounds:

| Reference squared distance | Lower bound for \(P_w(t)/(t^2-k)^2\) |
|---|---|
| 2 | \((77/200)^2(119/200)^2(39/40)^2(79/40)^2(119/40)^2\) |
| 3 | \((137/200)^2(69/200)^2(39/40)^4(79/40)^2\) |
| 4 | \((197/200)^2(19/200)^2(39/40)^4(79/40)^2\) |

Every entry is greater than \(1/40\), as the exact verifier confirms. The weakest is the last, approximately 0.03086543. For example, the last row uses \(t-b\ge197/200\), \(R_1-t\ge19/200\), and the three nonvanishing squared-radius gaps at least \(79/40,39/40,39/40\).

Summing (8) over the thirteen points counts each internal pair twice with factor one half. Dropping every external and missing-neighbor contribution yields

\[
D_{\rm cell}(X)\ge\frac1{40}\sum_{i<j}S_{ij}^2
\ge\frac{45}{128}r^2\ge\frac13r^2.
\tag{10}
\]

**Local coercivity theorem.** For every \(0<w\le1/100\), every \(a\)-separated configuration and every labelled FCC star at Procrustes distance \(r\le w/4\),

\[
r^2\le\frac{128}{45}D_{\rm cell}(X)\le3D_{\rm cell}(X).
\]

The constants are numerical and uniform over the stated width interval. No quantifier elimination or uncomputed compactness minimum enters this local theorem.

## 5. The nearest-neighbor pitfall

The 13-point star has 36 nearest-neighbor bonds: twelve spokes and 24 rim edges. Its rigidity rank is **32**, not 33. There is one non-rigid infinitesimal mode beyond translation and rotation.

In integral-root coordinates, define the displacement of a root by

\[
u(x,y,0)=(x,-y,0),\quad
u(x,0,z)=(-x,0,z),\quad
u(0,y,z)=(0,y,-z),\quad u(0)=0.
\]

Every nearest-neighbor first-order length change vanishes. The displacement is centered and has \(P^TU=0\), so it is orthogonal to the rigid motions. Adding the twelve \(\sqrt2\)-shell pairs raises the rigidity rank to 33. The full 78-pair matrix acts on this mode with eigenvalue eight in integral-root coordinates, proving sharpness of the complete-graph gap.

Consequently, a local argument must not assert quadratic control of the entire isolated star by its nearest-neighbor strains alone. The manuscript's farther-shell penalties remove this mode, and (10) uses those penalties essentially. A global FCC framework can have additional constraints, but that is a different statement requiring its own proof.

## 6. Exact weighted-cell identities

For a radial perturbation \(W\), define a 13-point cell energy

\[
F_W(y_0;\{y_i\}_{i=1}^{12})
=\frac14\sum_{i=1}^{12}W(|y_i-y_0|)
+\sum_{1\le i<j\le12}\beta(|y_i-y_j|)W(|y_i-y_j|),
\]

where \(0\le\beta\le1\) and \(\beta\) is constant on the \(w/2\)-neighborhoods of the four reference shell radii, with values

\[
\beta(1)=\frac18,\quad \beta(\sqrt2)=\frac14,\quad
\beta(\sqrt3)=\frac12,\quad \beta(2)=1.
\]

At the exact FCC star,

\[
F_W(P)=e_W=6W(1)+3W(\sqrt2)+12W(\sqrt3)+6W(2).
\tag{11}
\]

The center's gradient is zero by symmetry. For each rim point \(p_i\), the gradient is radial and equals

\[
\nabla_{y_i}F_W(P)
=\frac{6W'(1)+3\sqrt2W'(\sqrt2)+12\sqrt3W'(\sqrt3)+12W'(2)}{12}\,p_i.
\tag{12}
\]

The script independently checks the exact radial vector sums before dividing by shell radius. Their coefficients are \(1/2,1/2,3,2\), respectively. Thus the single zero-pressure condition

\[
6W'(1)+3\sqrt2W'(\sqrt2)+12\sqrt3W'(\sqrt3)+12W'(2)=0
\tag{13}
\]

makes the full cell gradient vanish. Individual shell derivatives need not vanish.

If \(\|W'\|_\infty,\|W''\|_\infty\le\varepsilon\) on the relevant shell intervals and \(r\le w/4\), Taylor's theorem gives the explicit estimate

\[
|F_W(Y)-e_W|\le13\varepsilon r^2\le39\varepsilon D_{\rm cell}(X).
\tag{14}
\]

Indeed, every pair length along the straight segment from \(P\) to \(Y\) is greater than one half, so the radial Hessian norm is at most \(2\varepsilon\). Every cell coefficient is at most one, and the sum of squared relative displacements is \(13r^2\). The second-order Taylor factor one half gives the constant 13. Since every particle belongs to at most thirteen nearest-neighbor stars, summing (14) over good centers costs at most \(507\varepsilon D(X)\).

## 7. Audit of the proposed global decomposition

For a separated configuration, define each cell using its neighbors in \([a,b]\), even if there are fewer than twelve. Summing the cells assigns to an unordered pair \(\{x,y\}\) the coefficient

\[
c_{xy}=\frac12\mathbf1_{[a,b]}(|x-y|)
+\beta(|x-y|)\#\{z:x,y\text{ are both nearest neighbors of }z\}.
\tag{15}
\]

In exact FCC the common-neighbor counts at radii \(1,\sqrt2,\sqrt3,2\) are \(4,4,2,1\). They give \(c_{xy}=1\) in every case. The exact script checks these counts.

If one endpoint has a sufficiently accurate complete FCC patch through radius 3.5 and \(W\) is supported below \(R_*<\sqrt5\), these counts remain unchanged for every supported pair incident to that endpoint. The required definition of a good patch must include absence of extra points and a boundary buffer, as well as a matching with the reference lattice. A nearby labelled first star alone is not enough for this global counting claim.

Subject to that precise good-patch definition, all coefficient errors occur on bad-bad pairs. Since \(c_{xy}\in[0,12.5]\), \(|1-c_{xy}|\le12\). Packing bounds the number of such supported pairs by \(B(R_*)\#\mathrm{Bad}/2\). Therefore

\[
\left|E_W(X)-\sum_x F_W(x)\right|
\le6\varepsilon B(R_*)\#\mathrm{Bad}.
\tag{16}
\]

For a bad cell, \(|F_W-e_W|\le96\varepsilon\): twelve spokes cost at most \(3\varepsilon\), 66 rim pairs at most \(66\varepsilon\), and \(|e_W|\le27\varepsilon\). If the manuscript's compactness/rigidity argument supplies \(\#\mathrm{Bad}\le K_{\rm bad}D(X)\), equations (14)–(16) yield

\[
|E_W(X)-|X|e_W|
\le\left[507+(96+6B(R_*))K_{\rm bad}\right]\varepsilon D(X).
\tag{17}
\]

This estimate supports the proposed broader-potential theorem. The local stiffness and all finite combinatorial ingredients are now explicit. The global topology constant \(K_{\rm bad}\) still comes from a compactness gap unless separately quantified.

### Additional global bookkeeping points

- A finite-range perturbation can introduce negative values away from the original narrow well. The original negative-interaction bound must therefore be updated. For support below 2.21 and perturbation amplitude at most \(\varepsilon\), a sufficient occupancy bound is \((343+1331\varepsilon)M\); choosing \(\varepsilon<20/1331\) keeps it below \(363M\). This presumes the original core bound remains valid after calibration.
- Scaling the potential to calibrate its pressure should use \(C^2\) estimates on the separated interval \([a,R_*]\), together with a separate repulsive-core argument. The singular base \(800r^{-12}\) is not uniformly close to its dilation in an unweighted norm extending to zero.
- Generic perturbations may make some FCC shell energies positive. The arbitrary-\(N\) upper-bound argument must then bound each added lattice site's absolute interaction by a fixed constant. Adding \(O(N^{2/3})\) sites still costs only surface order; the earlier assertion that adding sites cannot increase energy should not be reused.
- Finite range permits finite-minimum attainment by the cluster-splitting induction already described in the manuscript. Strict binding is not needed for this version.

## Reproduction and limits

Run

```sh
python3 round2/verify_coercivity.py
```

The file `coercivity_exact_checks.json` records the successful output. The verifier checks the exact centered rigidity identity, rank and floppy-mode facts, rational barrier bounds, cell energy/gradient coefficients and common-neighbor counts. The nonlinear estimate and the Taylor argument are written mathematical deductions from those identities. This note does not claim that the full global crystallization theorem has been formalized in Lean, or that the remaining global topology gap has been numerically evaluated.
