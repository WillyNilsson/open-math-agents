# Exact optimal order-versus-precision curve for the uniform Ising ring

Research directed by Willy Nilsson; written derivation and checks by ChatGPT, 11 December 2026.

This strengthens the bound in EXACT_CORRELATION_HIERARCHY.md to a matching optimum for every order. It is a complete written proof.

For even N≥4, g>0, finite real beta, and the two corresponding Gibbs states, use u=|tanh(beta g)| in [0,1). For every even 0≤m≤N, the supremum over all ordered words of exactly m transverse spin factors (arbitrary real times and sites) of the absolute difference of their thermal traces is exactly

D_N(m)=2 u^(N−m)(1−u^(2m))/(1−u^(2N)).

Use 0^0=1 as for ordinary nonnegative integer powers. For odd m the traces vanish separately, so the exact contrast is zero. For any even m≥N the optimum is 2. If the allowed order is *at most* M, the optimum equals D_N of the largest even order not exceeding min(M,N).

## Upper bound

If the word has a net nonzero spin flip, its Gibbs trace is zero. Otherwise the number v of distinct observed sites is at most m/2. Their touched edges S have cardinality s≤2v≤m. The earlier finite-temperature argument computed the **exact L1 distance** of the two marginal probability distributions of the s touched bond variables:

D_N(s)=2 u^(N−s)(1−u^(2s))/(1−u^(2N)).

For every word, its diagonal phase is a function of those touched variables only, with modulus one, so its contrast is at most D_N(s). The function D_N(s) is nondecreasing for integers 0≤s≤N: rewrite its numerator as 2(u^(N−s)−u^(N+s)), where the first term is nondecreasing and the second nonincreasing as s grows. This also covers u=0 under the integer-power convention. Thus D_N(m) is an upper bound whenever m≤N.

## Attainment

Select m/2 sites from the even alternating set (e.g. 0,2,...,m−2). These sites are mutually nonadjacent, so exactly m distinct edges are touched. Form the ordered word W_s=product over the selected sites of X_v(t*)X_v(0), with t*=pi/(4g). Each pair product contributes the two incident edge phases; at this time the edge phase is i y_e, where y_e is the signed bond variable. The word is diagonal and its value is i^m times the product U of the m touched bond variables.

Let mu=−tanh(beta g), a=mu^m and b=mu^(N−m). Under the unconditioned independent biased signs, U has mean a and the untouched product has mean b, independently. Conditioning the full product on sigma=±1 gives

E_sigma U=(a+sigma b)/(1+sigma ab).

Subtract the two and take absolute value:

|E_+ U−E_- U|=2 |b|(1−a²)/(1−a² b²)=D_N(m).

The factor i^m has modulus one, so the physical word attains the upper bound. This proof includes m=0 (identity, contrast zero), m=N (contrast two), and beta=0. For even m>N append enough adjacent pairs X_v(0)X_v(0)=I to the order-N word. For odd m no word can have every site occur an even number of times, so its trace vanishes against a diagonal Gibbs state. These statements prove every claimed optimum.

At beta=0 the minimum distinguishing order is exactly N. At beta≠0 the minimum exact order is 2, but low-order differences can be exponentially small. Under scalar bounded deterministic errors of radius eta in each of two predictions, an order budget M has a guaranteed distinguishing witness if and only if its optimal contrast exceeds 2 eta (assuming only that observation model; at equality the closed error intervals/disks can touch). This is not a bound for unrestricted experimental protocols or arbitrary measurements.

## Diagnostic

Run `python scripts/optimal_thermal_contrast.py`. Independent enumeration at N=4,6,8,10,12,14 and seven real inverse temperatures gave 231 comparisons, maximum absolute discrepancy 1.16e-14. The analytic proof does not depend on these numerical results. The exact optimum's full physical formalization is not claimed at this snapshot.
