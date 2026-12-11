# Magnet exploration: exact directions and an unsuccessful target search

The target ground-state certificate at `(g,h)=(0.63,0.09)` was not obtained. The completed exact result is a symmetry-difference correction outside the inspected old variable family, together with exact identity checks for all 16 directions selected in the extended numerical experiment.

Read [the full research note](search/RESEARCH.md) for the operator construction, physical assumptions, three adaptive rounds and final outcome. The final tested family has 87 variables and 367 necessary rays. Its floating-point relaxation reports a ceiling `0.628501705626766`, below the target, and the final candidate has a negative local eigenvalue. This is numerical evidence about a specified certificate family. It establishes no new physical stability endpoint and is not an exact impossibility proof.

The [optional reproduction guide](search/README.md) provides standalone exact checks, a quick check of the saved numerical functional, and commands for a full search from pinned third-party inputs. The packet includes the 38 active new spectral vectors and a manifest for the 49 active published integer rays. All 16 selected directions pass exact orbit, support, singlet-vacuum and passive-occupation checks. These optional checks were run locally and are distinct from the hosted eight-stage core replay.

The prior contribution's reported positive endpoint and family obstruction retain their original attribution. This pass did not independently replay its complete Gram positivity certificate. The independent physical-orbit review of our new direction is [here](../independent_review/REVIEW_ZERO_ORBIT.md).

A separate [independent active-ray audit](../independent_review/adaptive_audit/README.md) reconstructs the saved row selection and physical basis, and fingerprints actual integer test-vector proposals. It reproduces the numerical ceiling while explicitly recording that exact operator expectations and an exact separating combination remain uncomputed. Its reconstruction specification preserves the next exact verification task without presenting the floating matrix as a proof.

The saved search packet is independently frozen by [its own source manifest](search/source_manifest.json). The outer package's 32-file manifest and hosted evidence remain unchanged.
