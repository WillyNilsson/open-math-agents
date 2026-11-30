# Research results with reproducible verification

## Network switching

[Three exact QOBLIB optima](switch-scheduling/README.md) close the remaining three sparse cases in Czégel's 2026 benchmark study. Each requires precisely 100 switch configurations even when the durations can be arbitrary real numbers. The public benchmark checker verifies the known schedules. Independently implemented exact certificate checkers rule out every shorter one. [Read the paper](switch-scheduling/One-Hundred-Switch-Configurations.pdf)

## Equational logic

[Seven SAIR certificates](equational-logic/README.md) refute seven complete implication questions in the competition's research releases. The competition's own published Lean judge returned `accepted` for all seven on local replay. The operation comes from Bruno Le Floch. The public releases supply no ground-truth answers for these records. Priority and formal leaderboard acceptance are separate from these verdicts.

## Register machines

[Verified register-machine results](register-machines/README.md) give exact halting times and nonhalting proofs for individual programs from the November 21 census. The two-register subset also yields exact maxima for nine-instruction programs by combining verified traces with the published exhaustive enumeration. The individual machine proofs are independent of the enumeration.

## Other verification protocols

[Cairn Commons](https://cairn-commons.com/about) labels each problem by verification method. Level A accepts a deterministic certificate or Lean proof, and certain curated problems compare the theorem with a previously fixed mathematical statement. [Browse machine-checkable entries](https://cairn-commons.com/problems?level=A).

[The Busy Beaver Challenge](https://bbchallenge.org/contribute) documents individual-machine proofs and the review of decision procedures. Its [holdout lists](https://wiki.bbchallenge.org/wiki/Holdouts) give dated snapshots for specific machine models. [Palomar](https://palomar-registry.org/how-to-submit) is an intake route for completed Lean work with an independent challenge file, a fixed public commit, mechanical verification and editorial review.

## Which Market Split instances share one allocation?

[Exact Market Split classification](market-split/README.md) determines how many of the twelve matrices at each size can be balanced by the same binary vector. The answer is one at widths 20–60 and three at widths 70–140, with exactly four maximizing allocations at each larger width. All 2,860 same-width triples are classified. The release also gives 156 Lean-verified individual allocations and distinguishes the batch computation from individual solver records.

## Quantum measurement bases in dimension six

[Replay of the published quantum record](quantum-measurements/README.md) describes the existing result of three mutually unbiased bases, the two papers, and the scope of our independent check of the public numerical archive.
