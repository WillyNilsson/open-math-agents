# Protected-marker Bernoulli probability bridge

Research and formalization: ChatGPT. Project direction: Willy Nilsson.

## The result

Write `R_s = s(s+1)/2`, `k_s = floor(log_2 s)+1`, and `m_s = k_s+1`.
For `s >= 1` and `0 <= c <= 1`, let `P_s(c)` be the probability of the event

- the initial site `-1` is occupied;
- the initial birth site `0` is empty;
- changing site `0` to occupied changes the actual level-`s` protected-marker configuration.

The event is evaluated using independent Bernoulli(`c`) coordinates at every
site of the complete causal window `[-R_s,R_s]`. The proposed theorem is

\[
P_s(c)\le (1-c)\binom{2R_s-1}{k_s}c^{m_s}
\le \binom{2R_s-1}{k_s}c^{m_s}.
\]

The probability is **defined by the existing finite Bernoulli product
expectation**, applied to the indicator of the actual recursive marker
event. It is not defined to be the displayed bound. No probability or
independence estimate is a hypothesis of the theorem.

## Proof structure

`BernoulliCountTail.lean` proves the occupied-count tail estimate

\[
\mathbb E_c[1_{K\ge k}]\le\binom Nk c^k
\]

from the product expectation's recursion. The proof uses the exact split
according to the new Bernoulli bit, then Pascal's identity. It covers
`k > N` and the probability endpoints `c = 0,1`.

`ProtectedMarkerProbability.lean` reserves the first product bit for `-1`
and the second for `0`. It pushes all other bits to integer sites, with
empty sites elsewhere. Under an occupied facilitator and an empty source,
the existing deterministic seed theorem forces at least `k_s` occupied
remaining coordinates. The actual probability factors exactly as
`c(1-c)` times the conditional pivotal expectation. Combining this
factorization with the count-tail theorem gives the stated exponent
`m_s`, including the facilitator factor and the vacancy factor.

`ProtectedMarkerWindowProbability.lean` supplies the exact canonical
geometry. Its explicit map lists `[-R,-2]` followed by `[1,R]` and is proved
injective and surjective onto `[-R,R] \\ {-1,0}`. The remaining-site count
is exactly `2R-1`; each physical site reads its own product bit, and the
decoded configuration is zero outside the window. An arbitrary integer
configuration and its decoded restriction have the same pivotal event:
causality confines potentially changed outputs to `[0,R_s]`, and their
input windows lie inside `[-R_s,R_s]`.

## Scope

This establishes a finite-cylinder probability estimate for the actual
protected-marker hierarchy. Exterior configurations are arbitrary because
the event's invariance under modifications outside the window is proved.
The construction does not separately build a countably infinite product
measure; its finite cylinder has the explicit Bernoulli product law.

The module does not claim a formalization of the factorial certificate
count, the density-dependent cutoff, the all-rate variational bound, or an
intrinsic next-order East asymptotic. Those are distinct analytical steps.
The new probability theorem is sufficient for the fixed-cutoff rare-event
estimate used by that analysis.

## Verification

Pinned baseline: `fc48a0139a8b709891e5f936760d950e322f502b`.
Lean: `4.35.0`; Mathlib: `56a005855ea17e0b0958f73ec801ae140b0a1679`.

Compilation and axiom audit are pending at the time of this draft.
`compile_probability.py` compiles the three modules against the restored
baseline and cached dependencies. It sets two Lean worker threads because
the execution host's default hardware concurrency caused excessive
startup overhead in this session.
