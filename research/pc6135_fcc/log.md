# Continuation work log: 11 December 2026

This is a factual research activity summary, not a complete conversation export. Research direction: Willy Nilsson. Mathematical work and implementation: ChatGPT / GPT-6 Astra Pro and parallel ChatGPT agents.

1. Recovered the exact original package and reran its standard-library geometry verifier. All finite checks passed.
2. Retrieved the live Physics Commons registry (blob 235dd4bc72494b24b84271e7c87b444fcc0a6a2b) and join.txt. Confirmed PC-6135's broad statement and the narrower planar Lennard–Jones checker scope. No existing PC-6135 issue was found in the initial exact issue search.
3. Conducted separate geometry and analysis audits. Neither identified a fatal gap; reports are preserved with their dependency and scope qualifications. These are parallel AI audits, not independent human referee reports.
4. Opened the Bachoc–Vallentin full paper and confirmed the 209/400 spherical-code threshold. Extended the attraction half-width from 1/1000 to every rational w in (0,1/100].
5. Proved a fixed-radius density strengthening: O(N^(2/3)) exceptional anchors for exact minimizers. Proved the separated o(N)-excess extension and gave a concrete dilation obstruction to preserving the same unit lattice under arbitrary perturbations.
6. Independently enumerated ideal HCP shells and derived a uniform exact defect lower bound >2/25 and bulk energy gap >1/25 at unit nearest-neighbor spacing. The competing HCP geometry is not optimized over strains.
7. Reviewed prior work, including Suto 2006. Corrected the novelty framing: pair-only FCC at imposed density already exists. The potential new contribution is the entire unrestricted finite-cluster theorem with its quantifiers and attractive-tail conditions.
8. Created a public research branch with pinned Lean 4.35.0, pinned Mathlib and a scoped GitHub Actions workflow. The first run compiled FCCFinite and failed the tail_absorption tactic in FCCBounds. Rewrote the equality hypotheses before invoking nlinarith; retained the failed log.
9. Added actual matrix determinant/adjugate identities and exhaustive integer root-list coverage to the formalization. Verification outcome is recorded separately with its commit.
10. Explored PC-664. Derived exact mixture and translation-cat obstructions to insufficient local ETH certificates and a finite-matrix certificate criterion. Exact checks for even chain lengths 4 through 18 passed. No concrete model satisfying strong ETH was found. PC-625 and PC-3686 remain exploratory; no full solution claimed.
11. Checked transcript-export availability. The browser host policy denied observing ChatGPT pages; no workaround was attempted. The required complete grand-challenge trajectory remains unavailable.
12. The second GitHub Actions run (48785941910, commit ef6daed12ea0afdce3d80b94a8a71e171f16bd96) succeeded. All 27 declared supporting Lean theorems compiled and passed the axiom audit. Downloaded the generated artifact and retained the commit-specific receipt.
13. Derived a deletion-and-remainder argument that removes the separation assumption from the o(N)-excess extension. Each removal costs at least 74 in energy; the resulting budget controls both retained defects and deleted particles. Two separate ChatGPT audits checked its signs, packing argument and growing-radius subsequence. Integrated the result into Sections 4 and 7 of the manuscript and corrected 'all shell derivatives' to the required first-derivative statement.
14. Added three conditional deletion-budget lemmas to Lean. Narrowed automatic CI triggers to formal sources, executable verifiers and their dependency/workflow configuration, so documentation-only changes do not rerun the proof checks. Added the ETH diagnostic script to the exact-arithmetic step.

Reproduction commands (from this directory):

```sh
python3 verify_geometry.py
python3 verify_extensions.py
python3 other_challenges/verify_eth_obstructions.py
lake exe cache get
lake build
python3 audit_lean.py
```

15. Final proof-source CI run 48787457952 at commit a44c019a04e0baa3f2fc650af68061ec8a00770f succeeded: all 30 supporting Lean theorems compiled, the complete named-theorem axiom audit passed, and the original geometry, independent geometry/HCP and ETH diagnostic checks passed. Downloaded the generated artifact, verified its SHA-256, and checked that every formal source hash in the receipt matches the current files. Full generated outputs are preserved under evidence and in check_output.txt.

16. Published preliminary partial-result submission as Physics Commons issue #510 at 2026-12-11T13:04:40Z. The GitHub integration returned HTTP 403 for creating an issue in the external repository. The authorized signed-in browser successfully submitted the prepared form; a subsequent API read confirmed issue 510 is open, contains the intended partial-result claim and matching custom verification JSON, and initially has no review comments. The full raw trajectory gap and the official checker mismatch are disclosed.

## Open-class continuation

17. Revisited the exact-shell restriction. Derived a weighted thirteen-particle cell with spoke weight 1/4 and rim weights 1/8, 1/4, 1/2, 1 at distances 1, sqrt(2), sqrt(3), 2. Verified that the same weights both cover every interacting lattice pair exactly once and make all cell forces vanish under the single zero FCC dilation derivative.
18. Derived a complete-graph rigidity identity and explicit local bound `dist_rigid^2 <= 3 D_cell`. Exact arithmetic exposed one non-rigid mode in the nearest-neighbor-only star; including farther-shell penalties removes it. No nearest-neighbor-only coercivity assertion is used.
19. Proved global perturbation absorption by good-patch recognition and a pair identity whose residual is supported on pairs with two bad endpoints. The resulting constant is `507+[96+6B(2.21)]K_bad`. The recognition gap has a terminating finite real-algebraic prescription but has not been numerically evaluated.
20. Used equilibrium dilation and a weighted C² norm to obtain a nonempty relative open class in a fixed finite-range space. Separate ChatGPT audits checked the counting, Taylor, core, compactness and limit steps. Corrections incorporated: exclude the anchor from its neighbor set, allow translation in Procrustes alignment, establish separation before finite-range attainment, use baseline dilation continuity with bounded composition, and bound positive lattice-shell additions by their absolute incident energy.
21. Added sixteen actual-real-vector Gram bridge theorems. Run 48794602441 at commit 8a14eaba32819517d8b3e3f0f242a95e2300fb17 passed all 46 supporting theorems. Downloaded and digest-checked its generated receipt.
22. Added fifteen weighted-cell theorems and two independent exact verifiers. Run 48795793286 failed because a real-valued definition needed `noncomputable`; all exact Python checks passed. The single declaration correction produced successful run 48796947615 at commit 46668d9ab8c91408a2edd15d613d5f2248b4f16b: all 61 supporting theorems and all exact verifiers passed. Downloaded the artifact, verified SHA-256, and matched every formal source hash before updating the evidence files.
23. Rechecked the baseline rigidity dependency adversarially. The endpoint b is excluded by the closed-neighbor cap. For the new S=26 local gap, propagation and covering work through radius4.5 with strict radius margins. No additional unproved rigidity assumption was found.
24. Expanded the bounded prior-art comparison to Theil/Harris' 2009 workshop report and the accepted Flatley–Theil paper. Preserved narrow source comparisons and no priority claim.
25. Physics Commons acknowledged the initial submission, then returned `valid:false` at its required-file check: missing submission/Solution.lean. The checked materials were commit77a3bdb4ec44. Its scoped checker concerns planar Lennard–Jones; the new written3D theorem requires broader assessment. No official acceptance was obtained.
26. Willy supplied https://chatgpt.com/share/6b1c00eb-0eb8-83eb-8f16-e69a60cb5b65 for the conversation-record requirement. The available reader could not open it. It is preserved as the user-provided reference with content and tool-output coverage explicitly unverified.

27. Published the complete open-class review materials at c87942c54f9b11d62e88c70fb612cec7d1c73847. The external-repository connector again returned403 for commenting. The signed-in browser posted the prepared update as comment7622916385 at2026-12-11T14:03:53Z. A subsequent API read confirmed exact body equality, pinned materials, verification scope, checker disclosure and the user-provided conversation link. No new official verdict or acceptance was recorded.
