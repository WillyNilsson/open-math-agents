# Four completed continuations of the PC-3084 investigation

**11 December 2026.** This package completes four related results: a full written bulk-density construction on an ordinary homogeneous XX chain; a Lean proof for actual constant quadratic Majorana dynamics including pairing; a stronger written rank-dependent response budget and interaction witness; and an optimal written thermal-overlap inequality.

The original PC-3084 submission is [issue 483](https://github.com/OpenRSI-Foundation/physics-commons/issues/483). These are supporting mathematical continuations. They are not four separately solved Commons grand challenges. External review, acceptance, and a literature-priority determination remain separate from the verification reported here.

## Results and verification

| Result | Completed statement | Evidence |
|---|---|---|
| [Homogeneous chain](homogeneous_completion/HOMOGENEOUS_CHAIN_THEOREM.md) | Every prescribed positive fitted rate occurs in an actual finite-temperature bulk Pauli-Z correlator on a fixed-strength connected XX chain, with an explicit inverse-size prefactor and diverging window | Full written proof; independent internal audit; 364 numerical assertions and 54 finite-chain convergence samples |
| [Quadratic Majorana dynamics](majorana_completion/README.md) | Actual matrix-exponential evolution under every real-skew quadratic Majorana Hamiltonian has collective density response at most 16 for every density matrix | Four Lean modules; 64 of 64 named declarations audited; standard axioms only |
| [Rank-dependent response budget](rank_budget/PARITY_RESPONSE_THEOREM.md) | A degree-k orthonormal Majorana product has response at most 4k(2-k/N); even-degree operator bound is sharp; explicit quartic interaction exceeds the Gaussian budget | Full written proof; independent internal audit; 1,945 finite-matrix assertions |
| [Thermal overlap](thermal_overlap/THERMAL_OVERLAP_THEOREM.md) | A sharp sech lower bound controls the Gibbs affinity of any unitary, with a more general symmetrized energy-moment inequality for arbitrary operators | Full written proof; independent internal audit; 3,600 finite-matrix assertions |

Only the second row is claimed as new Lean formalization in this package. The numerical assertions in the other rows test their formulas and estimates; the universally quantified claims rest on the written arguments. The internal reviews were performed by separate ChatGPT agents, not by external human referees.

## Physical meaning

The homogeneous-chain result removes inactive spectators and engineered hopping strengths from the small-signal exponential-window mechanism. Every bond has the same nonzero coupling and every spin participates. Its signal still vanishes with system size, and the model is integrable. This shows why a selected pair's fitted exponential rate alone cannot distinguish this transport mechanism from stronger scrambling requirements.

The collective bound measures the response across all on-site density probes. The Lean result now covers pairing as well as particle-number-conserving quadratic dynamics. It places no thermal, Gaussian, stationarity, spatial-locality, or coefficient-size condition on the state or Hamiltonian. Its targets remain the Pauli-Z density family.

The rank-dependent written theorem strengthens the budget for larger parity observables and supplies a quantitative distance from the specified Gaussian orbit whenever an observed response exceeds the budget. A concrete four-mode quartic Hamiltonian exceeds the degree-two Gaussian threshold in its actual Gibbs state. This is an interaction witness in the specified observable class, not a general test of chaos.

The thermal inequality holds for every finite-dimensional Hermitian Hamiltonian on a nonzero space, including interacting models. It controls how much the half-density regularization can suppress an ordinary response. Its unitary version is optimal using only temperature and the commutator norm; a two-level system saturates it.

## Read and reproduce

- [Research report](RESEARCH_REPORT.md): exact statements, significance, and limitations.
- [Reproduction guide](REPRODUCE.md): fresh-checkout commands and pinned prerequisites.
- [Internal review record](INTERNAL_REVIEW.md): what each review checked and the final source identities.
- [Curated work log](log.md): development, unsuccessful routes, and publication status.
- [Compressed diagnostic records](compressed_reports.json): exact original hashes and stored gzip paths. Run `python3 unpack_reports.py` to recover all original JSON records without changing their bytes.

Component documentation retains the source-workspace naming used during verification. The top-level reproduction guide supplies the actual repository paths and explicit runner options for this publication layout. Frozen proof sources, component receipts, and their hashes are preserved.

## Prior work and attribution

The earlier [public proof package](https://github.com/WillyNilsson/open-math-agents/tree/59ac4e4084cba843a5591224c73bc580f4380b82/research/physics/PC-003084/lean-verification-2026-12-10) and [number-conserving collective continuation](https://github.com/WillyNilsson/open-math-agents/tree/514b5df652f981c030713b0595e24869d940a83e/research/physics/PC-003084/continuations/2026-12-11-general-response) remain immutable prerequisites. A parallel [boundary-X homogeneous construction and arbitrary-rate formal family](https://github.com/WillyNilsson/open-math-agents/tree/12bf658d843adbfbb728099a785c6bcf03f35841/physics/PC3084/extensions/2026-12-11) is explicitly credited. The bulk-Z theorem here is not presented as the first homogeneous-chain existence argument.

Established Majorana, free-fermion, operator-growth, Bessel-asymptotic, and thermal-spectral methods are cited in the individual papers. We have not established priority for the derived inequalities or their combinations.

**Project direction:** Willy Nilsson. **Mathematical development, coding, formalization, and internal checks:** ChatGPT (GPT-6 Astra Pro, including parallel agents of the same model). Willy has not personally certified the mathematical arguments.

Original research-conversation reference authorized by Willy: https://chatgpt.com/share/6b1b244f-6d54-83ed-a0b6-50637840291b . Its contents and completeness were not independently inspected. The local work log is curated continuation documentation, not a verbatim conversation export.

Original code is offered under Apache-2.0, consistent with the earlier package. Original explanatory text is offered under CC BY 4.0. Dependencies retain their own licenses. Gated task sources and generated files containing them are excluded.
