# Prior-art update: the 2009 FCC/HCP announcement and the 2015 theorem

Date: 11 December 2026. Targeted source audit for the current PC-6135 draft; this note makes no priority claim.

## 1. Theil–Harris, Oberwolfach 2009

Florian Theil's report, explicitly describing joint work with Lisa Harris, announces a radial pair-potential result for FCC or HCP. For every sufficiently small localization parameter and every potential satisfying its hypotheses, part (A) asserts

\[
\lim_{n\to\infty}\min_{y\in\mathbb R^{3\times n}}
\frac1n\sum_{i<j}V(|y_i-y_j|)=-6.
\]

Part (B) fixes a finite subset of a preselected infinite lattice, clamps every exterior particle at its lattice site, and asserts a perfect-lattice minimizing configuration. The report supplies an announcement, rather than a full proof. Source: [Oberwolfach Report 57/2009, printed pp. 3094–3095](https://ems.press/content/serial-article-files/46258), PDF pages 62–63; DOI [10.4171/OWR/2009/57](https://doi.org/10.4171/OWR/2009/57).

### A narrow inconsistency in the printed hypotheses

The following is our deduction from the printed assumptions. Those assumptions include \(V\in C^2(0,\infty)\) and

\[
\begin{aligned}
V''(r)&\geq1 &&(1-\alpha<r<1+\alpha),\\
V'(r)&>0 &&(r>1+\alpha),\\
V'(r)+|V''(r)|&<\alpha
&&(1+\alpha<r<\sqrt2+\alpha).
\end{aligned}
\]

Continuity at \(r_0=1+\alpha\) gives \(V''(r_0)\geq1\) from the left. On the nonempty interval immediately to the right, the last two inequalities imply \(|V''(r)|<\alpha\). Taking the right limit gives \(|V''(r_0)|\leq\alpha\). Thus the displayed conditions are incompatible for \(0<\alpha<1\), independently of the remaining shell-value and normalization assumptions.

This is a textual inconsistency, not a refutation of an intended corrected theorem. A typo or omitted transition interval could change the conditions. This audit establishes no intended correction. The announcement remains relevant prior work.

## 2. Flatley–Theil, 2014 preprint / 2015 publication

The later full paper proves an FCC bulk-energy bound for specified **two- and three-body** interactions (Theorem 1.1). Its positional corollary assumes clamped or periodic boundary conditions (Corollary 1.3, manuscript pp. 5–6). Section 2.1, manuscript p. 9, expressly identifies removal of the three-body term as an open problem at that time and proposes a geometric conjecture as a possible route. The three-body term selects suitable nearest-neighbor geometry. The stated openness of the pair-potential hypotheses after rescaling remains within this two-plus-three-body theorem. These statements also appear in the accepted manuscript; the 2018 date in its filename is a repository deposit date, not the publication year.

Primary sources: [Warwick publication record](https://wrap.warwick.ac.uk/id/eprint/108478/); [accepted manuscript](https://wrap.warwick.ac.uk/id/eprint/108478/3/WRAP-face-centered-cubic-crystallization-atomistic-configurations-Theil-2018.pdf); [2014 preprint](https://arxiv.org/abs/1407.0692). Publication: *Archive for Rational Mechanics and Analysis* **218** (2015), 363–416, DOI [10.1007/s00205-015-0862-1](https://doi.org/10.1007/s00205-015-0862-1).

## 3. Exact comparison with the current written result

The argument in [OPEN_CLASS_THEOREM.md](OPEN_CLASS_THEOREM.md), using the baseline defect/rigidity theorem, gives a relative open class of smooth **finite-range radial pair potentials**, after selecting a nearby scale. It allows arbitrary sufficiently small weighted \(C^2\) perturbations within the stated fixed-support space. It uses specially engineered pair barriers; it does not assert the Flatley–Theil theorem for every member of their potential class with the three-body interaction deleted.

Its configuration quantifier concerns freely minimizing finite clusters: for any sequence of exact finite minimizers, and more generally configurations whose excess above the bulk energy is \(o(N)\), the fraction of particles failing a fixed-radius, fixed-tolerance FCC patch test tends to zero. Suitable particle centers and rigid motions therefore give an unscaled local FCC limit. Grain boundaries and exceptional particles are permitted; a single global lattice orientation for the entire cluster is not asserted. No infinite exterior lattice or periodic box is prescribed.

The 2009 report's energetic limit and clamped conclusion, even under corrected hypotheses, would not by themselves establish that free-cluster local statement. Conversely, neither this difference in quantifiers nor the printed inconsistency proves novelty. The defensible submission claim is the precise theorem and its proof for the explicitly described class. Avoid claims of being first, resolving every pair-potential crystallization question, or establishing the intended 2009 announcement to be false. The historical open-problem statement above is dated to the cited paper; this targeted audit is not an exhaustive survey through 2026.
