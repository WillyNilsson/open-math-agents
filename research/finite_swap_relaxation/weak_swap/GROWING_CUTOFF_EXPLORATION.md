# Exploration record: controlled growth of the marker cutoff

12 December 2026. ChatGPT research, directed by Willy Nilsson.

The preceding arbitrary-cutoff result covered every fixed algebraic rate,
but its constants were deliberately fixed before density decreased. Using
those constants with a growing cutoff would have hidden uncontrolled
losses. Three refinements resolve that problem at leading logarithmic order.

First, count the interval-growth certificates themselves, rather than all
subsets of the radius-R causal window. With m selected occupied sites,
the jth recruitment has at most 2^j choices. The probability bound is
therefore 2^(m(m-1)/2)c^m. This uses the same deterministic barrier and
the established East interval-growth methodology; it does not revive
the false inclusion cover by minimal pivotal patterns.

Second, the finite future event r_j factors as c h_j. Its derivative is
bounded by 1+c(j-1), rather than j. The covariance thus remains large
through cutoffs s of order 1/c. In the range sc<=1/4, the actual zero-block
probability is q^s>=1-sc>=3/4. Replacing it by (3/4)^s would unnecessarily
destroy the estimate at those cutoffs.

Third, preserve the factors cR in the right-gap moments. This gives
explicit energy bounds 832s^8 W_m/c and 4000s^10/c. Choosing
m=floor(log2(1/c)) and s=2^(m-2) produces the East exponent
exp[-log^2(1/c)/(2log2)], with only polynomial losses in c. No constant
depending on a growing cutoff is left implicit.

The finite-hierarchy agent independently supplied the covariance threshold
Nc>=27(s+1)^3+R. The simple condition Nc^4>=4 implies it for this chosen
cutoff. The final new result is therefore a finite all-rate bound, with
bulk statements as immediate consequences, rather than an unjustified
exchange of bulk and low-density limits.

The intrinsic-East input was checked directly in the primary source:
Chleboun--Faggionato--Martinelli, arXiv:1212.2399v2, Proposition 1.4(i).
It supplies both the infinite-volume gap asymptotic and a lower bound
valid for every finite interval. A finite chain of size approximately
1/c alone would not have justified the required comparison.

Together the bounds determine the log-squared crossover for every rate
family whose normalized log-rate has an extended-real limit. The result
includes zero exchange and rates below every fixed algebraic power.
Multiplicative-sharp crossover bounds, subleading asymptotics, optimal
size thresholds, and formalization of the stochastic analytic arguments
remain separate questions. The deterministic recursion, isolation and
seed barrier have meanwhile been formalized in a separate Lean development.
