# A best–worst survey facet for every number of alternatives

Let X have at least four items, including distinct a,b,c,d. Define the observed linear expression

$$q_S(x,y)=\sum_{S\subseteq T\subseteq X}(-1)^{|T|-|S|}p_T(x,y),$$

where $p_T(x,y)$ is the probability of reporting x best and y worst in menu T. On a deterministic ranking this equals one precisely when the consecutive segment from x down to y has item set exactly S. Indeed, $p_T(x,y)$ requires every item of T to lie in that segment, including the two endpoints. Inclusion–exclusion cancels the contribution whenever an additional item lies in the segment.

**Theorem.** For every number of items $n\ge4$, the following inequality defines a facet of the full best–worst polytope:

$$f=q_{abc}(a,b)+q_{acd}(d,a)-q_{abcd}(d,b)\ge0.$$

On a ranking, the two positive terms detect the contiguous words acb and dca. They cannot occur together, since their requirements for a and c are opposite. The negative term detects precisely dacb or dcab, each of which contains one of the two positive words. Thus f takes values 0 and 1. On n items it takes value 1 on exactly $2((n-2)!-(n-3)!)$ rankings, by treating each prescribed word as a single block.

The facet property has the following test. Let g be any affine function of the observable probabilities that vanishes on all rankings with f=0. It suffices to show g is constant across all rankings with f=1. Then every such g agrees with a scalar multiple of f on all vertices. The dimension of the space of affine forms on the affine hull of the whole polytope vanishing on this face is one, which is its codimension.

## Three probability identities used in the proof

A signed collection of rankings is called a trade here when its total mass and the signed count of each reported response on every menu vanish. Every observable affine function has signed sum zero on a trade.

1. Alternate the signs of the 24 permutations of four items according to parity. Every full-menu response cancels by exchanging the two middle items. A three-item menu response fixes its whole restricted order, and inserting the missing item in the four possible positions gives alternating signs. A two-item response cancels by exchanging the absent items. This also balances single-endpoint marginals obtained by summing response probabilities.
2. Take two adjacent pairs, in a fixed order of the pairs, and independently flip them. Put a fifth item either first or last. Weight the eight resulting rankings by parity of the three binary choices. Without the fifth item a menu only observes the pair flips. With the fifth item, fixing its position fixes one endpoint, and the other is determined by at most one pair flip. Thus each observable probability has signed sum zero.
3. Independently flip three disjoint adjacent pairs arranged in a fixed order, with arbitrary fixed items before, between, or after the pairs. Each menu's first and last occupied positions or pairs are determined before any flips. Its reported response reads at most two flips; summing against the product of all three signs gives zero.

We will also inflate some ranks into blocks. Permute a fixed number of disjoint, nonempty, internally ordered blocks, with fixed items in a prefix or suffix outside the permuted region. Any affine observable g on the original items restricts to an affine best–worst observable on rankings of the blocks. For a particular menu, an endpoint outside the blocks is fixed. Inside, the first and last occupied blocks determine the selected items because each block is internally ordered. If just one block endpoint is needed, its marginal is a sum of joint probabilities. The empty or one-occupied-block cases give constants. This proves the reduction for every menu and hence every g.

## The two finite bases

With four items exactly acbd and bdca score 1. They have opposite permutation signs. Identity 1 forces their g-values to agree.

With five items, denote the extra item by e. Exactly eight rankings score 1. In the following table the two displayed rankings are the only positive-score terms of their indicated trade and their signs are opposite. The code verifies every entry by integer enumeration.

| Strict rankings joined | Trade |
|---|---|
| acbde, acbed | Fix a first, permute b,c,d,e by identity 1 |
| acbde, bdcae | Fix e last, permute a,b,c,d by identity 1 |
| acbde, deacb | Permute the four blocks a, b, c, de by identity 1 |
| acbde, eacbd | Move e first or last, flip ac and bd by identity 2 |
| acbed, bedca | Permute the four blocks a, be, c, d by identity 1 |
| acbed, dcaeb | Move d first or last, flip ac and be by identity 2 |
| bdcae, ebdca | Move e first or last, flip bd and ac by identity 2 |

The seven equalities connect all eight rankings. All 112 remaining rankings have zero g-value by hypothesis. This proves the five-item base. An independent rank calculation on the 160 survey coordinates gives affine dimensions 85 for all rankings and 84 for the tight rankings.

## Arbitrarily many items

Call items outside a,b,c,d fillers. In any strict ranking (one with f=1), either acb or dca is contiguous. The remaining distinguished item is on one side of that triple. The entire word therefore consists of a fixed filler prefix, the distinguished triple and singleton in one of the two possible orders with a possibly empty string of fillers between them, and a fixed filler suffix. Regard the middle filler string as one internally ordered block when nonempty. Permute that block and the four distinguished singleton blocks. On this family f is exactly the five-item score, because contiguity of the distinguished letters is broken by an occupied filler block just as by a single filler. If the filler string is empty this is the four-item base instead. By the inflation observation and the base case, all positive-score variants have the same g-value. In particular we can reorder the middle as acbd followed by the filler block. This puts the four distinguished letters together and preserves the relative order of all fillers.

In any context, the five-item base permits the move x acbd ↔ acbd x for any adjacent filler x. Thus for fixed relative filler order all strict rankings have the same g-value. Finally move acbd next to any two adjacent fillers x,y and apply identity 3 to the consecutive pairs ac, bd, xy. The four possible distinguished cores are acbd, cabd, acdb, cadb. Only acbd scores 1. Consequently the trade equates g on acbd xy and acbd yx. Adjacent transpositions connect all filler orders. This proves the theorem.

Every item is essential. Begin with acbd followed by all fillers. Moving any filler between a and c kills the score. Moving d just before a also kills it. Moving a past c kills it, as does moving c after b or b before c. In each pair of rankings, deleting the moved item leaves identical restricted orders. Thus the facet cannot be obtained by simply ignoring any one item. The component nonnegativities $q_S\ge0$ are previously known necessary inequalities. The displayed facet compares three such probabilities.

The proof uses the classical inclusion–exclusion interpretation of the best–worst Block–Marschak polynomials. Its equalities concern probability tables on exact finite menus and require no inference from empirical samples.
