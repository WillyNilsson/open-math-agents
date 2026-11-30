# A uniform near-equality bound for two additive buyers and six goods

**Theorem.** For six individually priced indivisible goods, arbitrary nonnegative additive valuations, and strictly positive budgets with richer-to-poorer ratio strictly between 1 and 9/8, a competitive equilibrium exists. In normalized budgets, the richer buyer can have any share strictly between 1/2 and 9/17. The bound is uniform over valuations. It also covers fewer goods, by adjoining and then deleting goods of value zero to both buyers.

**Published input.** For every strictly positive additive valuation profile with distinct subset sums, competitive equilibrium exists for all sufficiently small positive budget differences, with the total budget normalized to one. This is Babaioff, Nisan and Talgam-Cohen, *Competitive Equilibrium with Indivisible Goods and Generic Budgets*, Theorem 7.1 in the linked arXiv version. The larger budget can be assigned to either buyer by relabeling. The argument below needs only one such equilibrium on the desired side of equality, however near that seed must be for this particular profile. [Primary source, Theorem 7.1 and Claim 2.2](https://arxiv.org/pdf/1703.08150)

## Supporting prices for a fixed allocation

Write M for the six goods. Fix positive additive valuations with all subset sums distinct. Let buyer 1's budget share be t and buyer 2's share be 1−t. By the published theorem, take any seed t₀ strictly between 8/17 and 1/2 sufficiently close to 1/2 to admit an equilibrium. Each buyer must receive at least one good. Otherwise one receives all six at total cost at most her budget, and the other can afford the cheapest good, since the budget ratio is below 9/8 and hence below six.

Let A be buyer 1's seed bundle. Increase the price of an item in each nonempty assigned bundle by its owner's unspent amount. Both buyers exhaust their budgets. Prices have only risen, so all strictly preferred bundles remain unaffordable. The six item prices are positive: if a good cost zero the other buyer could add it to her assignment, strictly improving. Their total is now one.

For a price vector p write p(T) for the total price of T. With budgets p(A) and p(M∖A), the division is supported precisely when the following demand tests hold:

- If buyer 1 strictly prefers T to A, then p(T)>p(A).
- If buyer 2 strictly prefers M∖T to M∖A, then p(T)<p(A).

Let P be the polytope of nonnegative price vectors summing to one obtained by weakening these price inequalities. The seed price is positive and satisfies every demand comparison strictly. Hence P has interior relative to the simplex. Perturbing the seed a little in either direction of the linear functional p(A) is possible since A is nonempty and proper. Let l and u be the minimum and maximum of p(A) on P. Then l<t₀<u. Every share strictly between l and u supports this same allocation. Indeed, mix each extreme price slightly with the seed to get two positive, strictly feasible prices still straddling the desired share, then mix the resulting pair to hit it exactly.

## Where can an endpoint occur?

Both extrema occur at vertices of P. A vertex belongs to an extreme ray of the homogeneous cone before intersecting with the simplex. Its six coordinates satisfy five independent tight homogeneous equations. Each comes from a coordinate p_j=0 or a comparison p(T)=p(A). In a comparison write the row as the indicator of T minus the indicator of A. Multiply every column belonging to A by −1. The transformed comparison rows consist of zeros and ones. A coordinate row can also be given this form after a possible change of row sign. Thus a rank-five 0–1 matrix underlies the five independent equations.

The signed vector of 5×5 cofactors spans its one-dimensional nullspace. Reversing column signs recovers the price direction; the primitive nonnegative integer vector on this ray has every coordinate bounded by the largest absolute determinant of a 5×5 binary matrix. The program `check_six.py` calculates this bound as 5, testing all ways to choose five distinct nonzero binary rows from the 31 available. A zero or repeated row gives determinant zero, and a row permutation preserves the absolute determinant.

It remains to enumerate candidate shares. The checker goes through all nonzero primitive vectors with entries between 0 and 5, up to separate permutations inside A and in its complement, for each |A| from 1 through 5. At each candidate price p it collects every binary row orthogonal to the signed vector obtained by negating p on A. These include all tight comparison and coordinate rows above. It retains the share p(A)/p(M) exactly when their rational rank is five. Every endpoint is therefore on the list. This calculation uses integer elimination and rational fractions throughout.

Of the 47 distinct candidate shares, the closest below 1/2 is 8/17. The closest above is 9/17. For example, prices (5,3,4,2,2,1) with A the first two goods produce the lower candidate. It follows that l≤8/17 and u≥1/2, because t₀ is strictly between 8/17 and 1/2. Every t in that open interval supports the seed allocation. Exchanging buyer labels gives the reflected interval. Dividing the larger normalized budget 9/17 by the smaller normalized budget 8/17 gives the ratio boundary 9/8.

**Tied and zero values.** For each buyer separately add a sufficiently small positive multiple of (1,2,4,8,16,32) to the item values. Distinct binary subset sums break every old tie, and finitely many originally strict comparisons ensure the perturbation preserves all of them. A best affordable bundle for the perturbed valuation remains best for the original valuation. The existence proof therefore extends to every nonnegative additive pair. In the padding argument, dropping a good valued zero to both buyers from a supported allocation may reduce the price of the assigned bundle. The valuation of that bundle is unchanged, and every affordable alternative using only retained goods was already an affordable alternative in the larger market.

**Scope of the bound.** The closed-polytope computation locates possible endpoints. The proof interpolates strictly inside, so the ratio 9/8 requires a separate argument. The witness ray shows that the next geometric breakpoint really is present in the full arrangement. It does not exhibit an actual failing market there. The existence question across all unequal six-good budget ratios remains open in this argument.

Run `python check_six.py`. Its output is:

```
Maximum absolute 5 by 5 binary determinant: 5
Distinct arrangement shares: 47
Nearest shares strictly below and above one half: 8/17 9/17
```
