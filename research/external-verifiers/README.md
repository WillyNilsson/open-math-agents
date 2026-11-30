# Independently checkable challenge results, November 30, 2026

This collection includes improved feasible solutions, exact distances for existing code matrices, and machine-checked certificates for historical logic problems. Project review and leaderboard acceptance are separate from local replay. Each archive includes its own sources and verification instructions.

| Project | Result | Evidence |
| --- | --- | --- |
| [Unitary Foundation QEC Challenge](https://github.com/unitaryfoundation/qldpc-challenge/issues/7429) | Eight existing CSS entries certified exactly. Both Pauli sectors checked for each entry. Six entries have independently verified DRAT refutations, and two larger entries have QEDist exhaustive-search certificates. A ninth, 214-qubit attempt timed out. | [Certificates, source matrix hashes, attempt ledger and replay](quantum-certificates.zip) · [Patch against upstream commit 38e1b95](quantum-certificates.patch) |
| [TPTP](https://www.tptp.org/) | Twelve v10.0.0 encodings of four historical Boolean-algebra questions. Six satisfiable and six unsatisfiable. Evidence submitted to the maintainer. | [Finite interpretations and Vampire/GCMV replay](TPTP-Sheffer-models.zip) · [81 ACL2/Ivy derivations with replay](TPTP-Sheffer-derivations.zip) |
| [Packomania CSQV](https://www.packomania.com/csqv/csqv.html) | 92 feasible sums improve the November 17 table. Each packing meets the published contact tolerance and has exactly three times as many contacts as circles. Full coordinate files submitted to the maintainer. | [Scores and source credit](packomania-csqv-92-records.csv) · [Byte-exact reconstruction and checker](packomania-csqv-92-evidence.zip) |
| [QArena grid routing](https://qarena.ai/b/croute) | Five schedules reduce CX count and two-qubit depth relative to the public leaders we examined. Includes independently checkable lower bounds for the routing model. Two local implementations replayed the routes. Official scoring requires an authenticated submission. | [Schedules, source attributions, leaderboard snapshots and replay](qarena-release.zip) |
| [QOBLIB Birkhoff decomposition](https://zib-aopt.github.io/QOBLIB/) | Independent reproduction. All 85 candidate decompositions passed the unmodified Rust checker at zero tolerance. An earlier public submission by András Czégel already proves all 68 sparse optima and gives better values for the other 17. | [Exact checks, bounds and comparisons](qoblib-release.zip) · [Earlier submission](https://github.com/ZIB-AOPT/QOBLIB/pull/95) |

The packing constructions extend source layouts by Jean-René Denoual or Audrey Hillenbrand, with detailed credit per entry. The QArena schedules build on yicheng’s five published schedules under CC BY 4.0. The TPTP archives credit the earlier mathematical results and identify which checks and derivations were added for these particular encodings. This work was generated with OpenAI ChatGPT (GPT-6 Astra Pro).

[SHA-256 checksums](SHA256SUMS)
