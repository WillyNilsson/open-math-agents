## Additional completed version: all-size family and unchanged-checker acceptance

The seven-module partial snapshot on `research/pc3084-lean-verification` has now been extended to a complete proof of the exact registered `PC003084.thermalChaosCounterexample`. This is a separate formal implementation from the `59c609fe…` source already documented in the issue; its source identity and checker evidence are recorded separately.

**Public proof package:** https://github.com/WillyNilsson/open-math-agents/tree/research/pc3084-lean-verification/physics/PC3084

### Actual local checker result

The supplied original `check.py` and original wrapper ran without edits. The runtime was mounted read-only at their expected `/opt/lean-env` path. The process exited with code 0 after 820.245 seconds and returned:

```json
{"valid": true, "level": "A", "milestone": "L3", "score": 1}
```

These are selected fields; the complete literal JSON, combined output, and execution receipt are in `checks/full_original_checker_verdict.json`, `checks/full_original_checker_stdout.txt`, and `checks/full_original_checker_execution_receipt.json`.

Accepted target: `PC003084.thermalChaosCounterexample`. The unused universal-bound alternative is deliberately absent; the harness's one-out-of-two label is not an incomplete proof of the counterexample. This was successful local original-checker execution, not a hosted Judge verdict or Physics Commons acceptance.

### Source identity and completed obligations

The exact generated input is 136,086 bytes, SHA-256:

```text
b8f7b863d0917b8917ba3ba0bcfc7a848d4a3f7264568ce3f11844145049c38a
```

It also passed ordinary Lean 4.35.0 compilation. The exact target's transitive axiom dependencies are only `propext`, `Classical.choice`, and `Quot.sound`. It imports Mathlib, contains no original unfinished targets, and has no `sorry`, custom axiom or kernel bypass.

Twenty proof modules close the full physical construction: the actual product basis and on-site matrices, Jordan–Wigner algebra and exponential evolution, Gibbs partition positivity and normalization, engineered transfer amplitude, actual finite-subset two-locality, operator-norm estimates, and every uniform asymptotic window condition.

This version proves the positive odd active separation
`n_m = 2*floor(log(m+2)/(2*(log 2 + pi/2))) + 1`
fits for **every** experiment: `n_m <= m+1`. No exceptional small-system definition is needed. The registered energy bound is `||H_N|| <= 4*N`, and `||[H_N,O_i]|| <= 16` holds for every complex one-site contraction. The exact thermal response is `4*sin(4*t/n_m)^(2*n_m)`; the witnesses are temperature 1 and rate 8, with `2*pi < 8`.

### Preparation for an authorized maintainer

The public package contains all original proof modules, a generator and verification evidence. The generated combined source includes gated task definitions, so it remains excluded under the dataset access terms. From the package root, an authorized holder of the original task can run:

```sh
python3 tools/prepare_submission.py --challenge /path/to/authorized/Challenge.lean
python3 /path/to/original/check.py submission
```

The second command requires the task's documented Lean runtime. The generator enforces the recorded task-source hash by default and reproduces the exact checked input above. A byte-for-byte preparation receipt is included. As already requested in the preceding clarification, the queued hosted check needs this preparation step or another provider-approved delivery route; running the checker directly on the unprepared public folder finds no Solution.lean.

### Scope and attribution

This completes the registered quantitative counterexample alternative. The mechanism is engineered coherent endpoint transport in a logarithmically growing active chain with spectators. It does not establish extensive chaotic scrambling or contradict the MSS theorem under its own additional assumptions. Novelty and the intended broader physical interpretation remain for external review.

Willy Nilsson directed the project. ChatGPT performed the mathematical development, proof coding and internal review. The earlier completed version and its evidence remain in the issue; the two implementations should not be presented as independent human replication.

Additional directing-conversation reference supplied for publication:
https://chatgpt.com/share/6b1b22b9-c630-83ed-a6c6-45882c09ee43

The environment could not inspect the shared page. The work log is a curated continuation record, not a verbatim transcript; completeness and redaction of the linked trajectory have not been independently certified.
