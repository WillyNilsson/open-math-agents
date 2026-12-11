# Gravitation, high-energy, and cosmology triage

11 December 2026. Internal exploratory work; no public submissions. The input snapshot contains 49 high-tier entries with one of these three primary fields. This review does not certify their catalogue statuses as mathematical facts.

## Ranked manageable targets

| Rank | Entry and route | Concrete result or obstacle | Completion assessment |
| --- | --- | --- | --- |
| 1 | PC-001038, cold baryon-dense QCD: information-theoretic obstruction in a specified sampling model | Exact all-estimator lower bound for additive pressure in a hidden-mean phase oracle; two exact counterexamples to extending it from the mean phase alone. | A complete theorem for the oracle. **No QCD completion:** no realization of the hard oracle family by the prescribed physical QCD inputs, and known-action access is absent from the model. |
| 2 | PC-000118 / PC-000003, Hubble tension: combine existing interpolation constraints with affinity bounds | Existing accepted contribution #190 already gives sharp conditional interpolation extrema and Gaussian confidence limits. Distinct Gaussian likelihood means have infinite log-likelihood width, so our width-based Chernoff theorem is vacuous. | No full mechanism identification or new completion. The existing sound-horizon/material-background assumptions survive any statistical reformulation. |
| 3 | PC-003929, microscopic de Sitter: finite-dimensional symmetry obstruction | Exact noncompact-symmetry versus finite-entropy obstruction is established prior work by Goheer–Kleban–Susskind. Finite-time or approximate emergent symmetry does not satisfy its premise. | No completion of microscopic de Sitter construction. A repeated exact-symmetry no-go would not be a new result. |
| 4 | PC-000005, information paradox: distinguish entropy curves from channel unitarity | A curve for one input does not determine the channel on all inputs. This is a useful diagnostic limitation, but the stated target asks about actual gravitational evaporation. | No resolution of the physical target. Not pursued as a supposed completion. |
| 5 | PC-000186, QCD plaquette regrouping | Current #212 already achieves zero sign excess for the registered 2×8 benchmark and gives a sharp threshold for its allowed local grouping rule. | No fresh completion available by optimizing that same benchmark. The contribution itself explicitly leaves full finite-density QCD open. |

## Why the remaining entries were not promoted

The vacuum Einstein censorship, final-state, BKL, black-hole uniqueness, Kerr–de Sitter stability and Penrose entries require global nonlinear PDE control in their exact stated regularity and asymptotic classes. No finite-dimensional entropy or identifiability argument supplies that control. A counterexample in a truncated model would not refute those statements. The scattering-analyticity, UV-supergravity, controlled-string-vacuum and gravitational-S-matrix entries similarly require all-channel/all-point or all-loop consistency, not a few amplitudes or an effective action with an uncontrolled cutoff.

The dark-matter identity, dark portals, neutrino nature, Higgs extensions, varying constants, Hawking-radiation detection, baryogenesis and inflation-mechanism entries require observations or physical constructions that distinguish alternatives. An identifiability result can eliminate a proposed inference, but cannot select nature's mechanism. The neutron-star composition entry already explicitly recognizes that a barotropic equation of state does not identify microscopic composition. Strong CP and measurement were excluded from this scout to avoid duplicating active work.

## Community and primary-source checks

- [PC-118 issue #190](https://github.com/OpenRSI-Foundation/physics-commons/issues/190), read current issue and [pinned proof/README](https://github.com/DTitovAI/physics-commons-research/blob/5fec473130f7cf1d0b9f83a009701e8c80b34984/pc-118/README.md), Git blob `15cc2783b321b83bc059fde0580de2550337b3d3`. Its own conclusion is conditional and does not determine the cause of the tension.
- [PC-186 issue #212](https://github.com/OpenRSI-Foundation/physics-commons/issues/212), read current submission and comments. The maintainer's 5 December comment records acceptance with status Audited; that status concerns the submitted scoped result.
- Searches of current Commons issues found no matching contributions for “cold baryon”, “PC-1038”, or “information paradox”. This is a search result, not a proof of absence. “De Sitter” returned #342 (a different collapse-model question) and #227 (rotating Nariai rigidity).
- [Troyer–Wiese, arXiv:cond-mat/0408370](https://arxiv.org/pdf/cond-mat/0408370), original sign-problem complexity construction and explicit restricted-class caveat.
- [Mandl–Sexty–Unterhuber, arXiv:2604.19649v2](https://arxiv.org/pdf/2604.19649), primary hot-QCD progress; its above-crossover scope is not the cold benchmark.
- [Goheer–Kleban–Susskind, arXiv:hep-th/0212209v3](https://arxiv.org/pdf/hep-th/0212209), established finite-entropy/exact-symmetry incompatibility.

## False starts retained

1. A relative-error argument for the mean phase does not automatically prove an additive-pressure lower bound. The separate two-point theorem in `PHASE_ORACLE.md` addresses the actual logarithmic output.
2. Even that theorem does not prove QCD hardness: the required hard family has not been embedded in physical QCD.
3. Full mean-phase variance does not lower-bound the information in a sample. An explicit unit-circle family reveals its mean in one sample.
4. Applying the new finite-width affinity theorem to Gaussian Hubble likelihoods fails its finite-width premise.
5. A guessed `pc-118/proof.md` path returned 404; the pinned `README.md` contains the actual argument and was read instead.

All three promoted mathematical investigations presently yield scope clarification or model obstructions, not a completed landmark or grand challenge.
