# Source and reproducibility record

**Retrieved or inspected on 11 December 2026.** The following records describe what was actually inspected, not a claim that every cited paper was fully audited. Only primary literature was used for technical conclusions.

## Catalogue and community records

- [Founding catalogue](https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json), source blob `d2e87be58171659c87ff0433c083f5bcbcb787f3`. Parent supplied a current 141-entry high-tier extract; this scout counted it and retained its 21 primary-field selections in `selected_statements.json`.
- Parent-provided `work/round10/own_problems.json` and `work/round10/community_progress.json`: inspected for related benchmark scope and accepted high-tier records. These are source snapshots, not independently regenerated complete repository histories.
- [Physics Commons issues](https://github.com/OpenRSI-Foundation/physics-commons/issues): seven read-only search queries recorded in `github_search_snapshot.json`. The one Vlasov title match was [issue 369](https://github.com/OpenRSI-Foundation/physics-commons/issues/369), concerning Einstein–Vlasov compactness. No public mutations were performed.

## Primary billiard literature

| Source | Inspected portion | What it establishes for this scout |
|---|---|---|
| [OpenAI, smooth billiard rigidity, September 2026](https://github.com/openai/math/tree/main/preprints/Rigidity-of-Smooth-Billiards-with-a-Continuous-Caustic-Collar-September-24-2026) | Introduction, analytic section, joint-collar section through their TeX sources | Stated C∞ positive-curvature hypotheses, actual normalized action, mesh and Fourier-row estimates, analytic-iteration regularity inputs. Not a complete audit of the 146-page work. |
| [OpenAI, continuous phase foliation companion, September 2026](https://github.com/openai/math/tree/main/preprints/Continuous-Phase-Foliations-Create-Analytic-Caustic-Collars-September-24-2026) | Introduction, geometry, analytic and caustics TeX | Retains a C∞ table while upgrading a continuous phase foliation to analytic geometric structure. |
| [Mather, Glancing billiards](https://doi.org/10.1017/S0143385700001681) | Primary publisher abstract and assumptions | C² convex zero-curvature obstruction. Full PDF was not obtained; the invariant-circle separation deduction is described explicitly in our note. |
| [Arnold–Bialy, Nonsmooth convex caustics](https://msp.org/pjm/2018/295-2/pjm-v295-n2-p01-s.pdf) | Definition 1 and Theorems 3–4 in the primary PDF | String construction does not force a smooth caustic from a C² table. |
| [Arnaud–Zavidovique, Actions on foliations](https://webusers.imj-prg.fr/~maxime.zavidovique/articles/MCAMZ2.pdf) | Main regularity and straightening statements | Joint C¹ generating functions and additional hypotheses for action-angle conjugacy. Also identified as [arXiv:2011.01546](https://arxiv.org/abs/2011.01546). |
| [Arnaud–Zavidovique, Invariant foliations manuscript](https://webusers.imj-prg.fr/~maxime.zavidovique/articles/Propintro-2.pdf) | Theorems 1.3, 3.1 and rational-leaf regularity | Available finite-regularity conclusions, no automatic infinite differentiability. No unverified publication date or present-day openness claim is assigned to this author manuscript. |
| [Arnaud, PMIHÉS 109 (2009)](https://www.numdam.org/item/PMIHES_2009__109__1_0/) | Primary journal record and theorem descriptions | C¹ invariant-curve conclusions; not an infinite-regularity theorem. |

The OpenAI paper PDF fetch did not succeed through the web retriever, so the relevant files were read through the GitHub connector instead. The downloaded TeX files under `sources/` are reference copies, **not original deliverables**. They should not be republished as this scout's work. The original source-blob identifiers returned by the connector were:

| Local reference copy | GitHub blob SHA |
|---|---|
| `birkhoff_01-introduction.tex` | `828a77b83fabf6f036f8f0f1c72ebadeb0174440` |
| `birkhoff_02-analytic.tex` | `f601f0cc7a902f321e13d2624f6da2c4c02fbc4a` |
| `birkhoff_03-joint.tex` | `7c9004f7f31f54c64aa6ef05c2f1df720be01bb4` |
| `companion_introduction.tex` | `6df55b7cbefdcad5ca5ffbad7406047de56f3878` |
| `companion_geometry.tex` | `b8e99f5810957c35bef35226e12b487051281194` |
| `companion_analytic.tex` | `e280316b19964b6f5d09163080661da388ba5b57` |
| `companion_caustics.tex` | `a6d66fc495921a75a13d33e4a9e1e3815eef918b` |

## Primary sources for the other shortlisted transfers

- [Duerinckx–Jabin, arXiv:2608.04104v3](https://arxiv.org/html/2608.04104v3): inspected the deterministic theorem's force-exponent condition and the discussion of the 3D Coulomb endpoint obstruction. Used only for the precise transfer test in `TRIAGE.md`.
- [Feistl-Held–Pickl, JSP, DOI 10.1007/s10955-026-03687-y](https://link.springer.com/article/10.1007/s10955-026-03687-y): primary abstract/statement identifies the retained cutoff; no complete proof audit.
- [Jiang–Lin, arXiv:2507.04307v4](https://arxiv.org/html/2507.04307v4): inspected the epsilon-loss theorem, its threshold relation and the complementary-domain discussion. Used to test the two proposed deductions, not to certify the whole paper.
- [Chen–de la Llave, arXiv:2103.03847](https://arxiv.org/abs/2103.03847): abstract and setting inspected; its a priori unstable scope does not directly cover PC-1140's a priori stable target.

## Reproduce the explicit formula checks

From a Python environment with `sympy` and `mpmath` installed, run:

```bash
python check_billiard_linearization.py
```

The script writes `billiard_linearization_diagnostics.json` beside itself. It checks the fixed-endpoint second difference, its zero boundary values, the exact product-to-sum integral reduction, six 80-digit edge integrals at q=3,4,8,16,32,64, and the ellipse heat-flow Fourier coefficients. The receipt records the installed package versions and the q, period, endpoint and norm conventions. It explicitly sets `proof_certificate` to `false`.

The elementary universal proofs are in `BIRKHOFF_REDUCTION.md`. There is no Lean module, formal axiom audit, or full-solution checker for this scout.
