# Successful GitHub reproduction

All five verification programs passed on 11 December 2026 in a clean GitHub
Actions job. The exact tested code commit is
`072ae4fa05ce05e60e675e68da16ec7ceb12a613`.

- [Research review PR #1](https://github.com/WillyNilsson/open-math-agents/pull/1)
- [Workflow run 48812701053](https://github.com/WillyNilsson/open-math-agents/actions/runs/48812701053)
- Job: `150080039014`, `reproduce`, conclusion `success`.
- [Verification artifact 16536173364](https://github.com/WillyNilsson/open-math-agents/actions/runs/48812701053/artifacts/16536173364)
- Artifact name: `finite-swap-relaxation-verification`.
- Artifact size: 18222 bytes.
- Artifact SHA-256: `d3b7a3dfbc7d63770c6a54e350c7d1fe2f44c0819cab430aa2e16cc2b95ae776`.

The job checked out the exact commit, installed Python 3.12.16 and the pinned
dependencies, and passed:

1. `glass_fast_limit/verify_fast_swap.py`
2. `glass_uniform/verify_uniform_gap.py`
3. `glass_numerics/verify_empty_interval_witness.py`
4. `glass_corrector/verify_uniform_corrector.py`
5. `glass_numerics/explore_finite_swaps.py --large`

The workflow log is retained in `github_actions_job.txt`. The artifact
contains the runner's raw mathematical logs, result JSON and verification
summary, including source hashes. The local verification summary committed
with the package records the corresponding local run; its timestamps and
floating run-time metadata need not match the clean CI run.

The artifact was reported unexpired when inspected, with scheduled expiry
11 March 2027. The source, local results and this receipt are also committed
to the research branch.

The documentation-only receipt commit does not change mathematical Python
files or the workflow from the tested code commit. It uses `[skip ci]` to
avoid rerunning unchanged computations; the successful run above remains
the cited verification target.

This verifies reproducibility of the documented calculations. The general
theorems rely on the written proofs and the stated assumptions. No external
peer review, Lean certification, mathematical priority or PC-911 acceptance
is implied.
