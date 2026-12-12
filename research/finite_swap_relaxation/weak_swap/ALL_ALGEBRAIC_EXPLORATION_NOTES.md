# Bounded continuation: from cutoff four to every fixed algebraic scale

12 December 2026. ChatGPT research, directed by Willy Nilsson.

## The obstruction left by the previous round

The round7 fourth-cutoff theorem had already established the two demanding
probabilistic ingredients for every fixed cutoff: renewal covariance of
order 1/c and actual exchange energy of order 1/c. Independent left and
right outside anchors converted a local pivotal probability of order c^m
into East energy of order c^(m-1). The missing general input was a
deterministic lower bound on the number of excitations needed for a
facilitated birth to change a surviving marker.

Screens suggested the sequence 2,3,3,4,4,4,4 for cutoffs one through seven.
The tempting inclusion cover by minimal pivotal patterns was already
falsified at cutoff four: the seven four-excitation patterns did not cover
5888 pivotal windows. The example {-6,-3,-2,-1,1} contains none of those
minimal patterns. This continuation did not try to repair that false
monotonicity premise.

## Successful route

An interval of span ell with a common occupied left endpoint and empty
outside buffers of length ell erases any interior discrepancy by pruning
level ell. If a discrepancy survives, one can therefore add another
original occupied site within the current span of either endpoint. Each
new site at most doubles the span. Starting from the facilitator and the
birth position gives the exact lower bound floor(log2 s)+2 original
excitations for cutoff s.

The family {-1,1,3,7,...,2^(k-1)-1} supplies sharp examples and proves that
the seed count is exact at every cutoff, rather than only a useful lower
bound. Localizing to the full causal window before growing the interval
keeps every selected seed inside the window used for its iid probability.

The isolation method and interval growth were checked against the primary
antecedent, Chleboun--Faggionato--Martinelli, arXiv:1212.2399v2, Lemma 5.11
and the construction immediately following it. The present proof uses
symmetric buffers and states the fixed-cutoff consequence directly.

## A second improvement needed for a fully explicit theorem

The renewal probability r_j is a Boolean event on j fresh future bits
behind a retained mark. The retained origin shields that future evolution
from its negative history: a site x<t is already absent before level t,
and a site x>=t consults a nonnegative predecessor. Hence |r_j'|<=j.
This gives an explicit covariance range c<=1/(4 sum_{j<=s} j^2), instead
of merely an unspecified sufficiently small density.

For higher densities up to 1/4, the existing count trial patches the
matching crossover with a larger cutoff-dependent constant. The result
covers every fixed algebraic exchange scale throughout 0<c<=1/4.

## What is settled and what is not

The accompanying proof provides explicit rational constants and includes
the actual conditional energy and fixed-density boundary arguments. It
proves bulk matching bounds for epsilon>=c^alpha for every fixed alpha>0.
It does not prove a uniform finite Nc threshold for the entire hierarchy,
uniformity as alpha grows with c, or a matching formula for superpolynomially
small exchange rates. It is a written theorem with exact checks, not a
Lean formalization of this hierarchy.

No additional speculative research was pursued after this proof closed.
