# Competitive equilibrium for two buyers and five indivisible goods

Research note · 30 November 2026 · Computer-assisted proof, open for independent review

**Theorem.** Let two buyers have nonnegative additive valuations on at most five indivisible goods and strictly positive, unequal budgets. There are nonnegative item prices and a partition of all goods such that each allocated bundle maximizes its owner's valuation among bundles that buyer can afford. Prices can be chosen positive when there are goods.

The theorem holds at **every** unequal budget pair. This resolves the five-good case of the two-agent additive competitive-equilibrium question in E. Segal-Halevi, *Competitive Equilibrium for Almost All Incomes*, §10.1. The question for an arbitrary number of goods remains open. The computer-assisted argument below uses integer arithmetic.

## A sufficient test for an allocation

Write M for the set of goods and v_i(T) for buyer i's value for subset T. Normalize the budgets to (t, 1−t), where 0<t<1. We first assume all 32 subset values of each buyer are distinct. For a division (A, M∖A), buyer 1 improving by switching to T means v_1(T)>v_1(A). Buyer 2 improving by switching to M∖T means v_2(T)<v_2(A). Thus a strictly positive price vector p of total 1, satisfying p(A)=t, supports the division whenever

- p(T)>p(A) for every T with v_1(T)>v_1(A), and
- p(T)<p(A) for every T with v_2(T)<v_2(A).

The assigned bundles exhaust the budgets, and every strictly preferred alternative is unaffordable.

Call A efficient if there is no T with v_1(T)>v_1(A) and v_2(T)<v_2(A). For strict subset orders this is ordinary Pareto efficiency. In this case q=v_1/v_1(M) satisfies both strict conditions, by efficiency. Take any two nonzero, nonnegative vectors satisfying the weak versions of both price tests and normalize each to have total 1. Write u and v, u<v, for their prices of A. **Every budget t strictly between u and v supports an equilibrium with this allocation.** To see this, perturb both price vectors slightly toward q. They become strictly feasible and strictly positive, and their prices of A still straddle t. A convex combination gives the required exact price of A.

There is also an equilibrium with buyer 2 taking all five items whenever t<1/6. Assign price (1−t)/5 to each item. Buyer 1 cannot afford one item. Symmetrically buyer 1 can take everything when t>5/6.

## Finite price certificate

For each allocation cardinality k=1,2,3,4 the supplied integer data give 34, 80, 80, 34 nonnegative nonzero vectors respectively. The first k coordinates stand for goods in A. The checker relabels these vectors for each allocation. For every efficient A it retains the vectors passing the two weak price tests by checking all 32 subsets. The smallest and largest retained prices of A divided by the price of M bound a certified open interval. The proof of existence uses these particular vectors only.

The endpoints across the vectors consist of 0, 1/6, 1/5, 1/4, 2/7, 1/3, 3/8, 2/5, 3/7, 4/9, 1/2 and the reflections of these numbers about 1/2. In total there are 20 intervening open intervals and 19 interior endpoints. The C++ verifier tracks all 39 independently. An interval's open endpoints are respected. A budget at a critical fraction is certified when a supporting interval contains it strictly.

The generator obtained the vectors by intersecting four independent hyperplanes from the nonnegative orthant facets and the comparisons p(T)=p(A). Signed minors of integer matrices give directions of intersection in five dimensions. The price vectors found by the generator are conveniences for the existence proof. The verifier tests their properties from the integer data.

## Exhausting valuations

Order buyer 1's singleton values increasingly by relabeling goods. For a buyer in this order, every possible change of subset ranking occurs on a hyperplane s·w=0, with s a nonzero vector in {−1,0,1}^5. Up to sign there are 26 such hyperplanes crossing the interior of 0<w_1<w_2<w_3<w_4<w_5. To see which hyperplanes cross, write the dot product in terms of the five positive increments w_1,w_2−w_1,…,w_5−w_4. Its coefficients are the suffix sums of s. The hyperplane crosses the interior precisely when the coefficients include both signs.

The generator enumerates the nonnegative, sorted rays of these 26 hyperplanes and the five bounding hyperplanes of the sorted cone, taking all sets of four independent equations. It then successively splits the sorted cone along each comparison, keeping the list of generating rays on each closed side if and only if some retained ray lies strictly on that side. This test recognizes full-dimensional children. A point strictly on the corresponding side, combined with an interior point of the parent, gives an interior point for the child; conversely a full-dimensional child has an extreme ray strictly on that side. Every extreme ray of a full-dimensional comparison chamber meets four independent bounding hyperplanes, so the initial list contains the needed rays for every stage. Summing retained rays yields a strict integer representative of each final chamber.

This gives 516 distinct sorted, strictly positive subset orders. Independently, Conder and Slinko, *A Counterexample to Fishburn’s Conjecture*, Theorem 18, count exactly 516 representable orders on five atoms up to relabeling. The C++ verifier checks that all 516 inputs have distinct subset sums and distinct induced sorted orders. As an alternative to the generator's chamber proof, that computation and the published count suffice to cover all valuations.

For buyer 1 it suffices to use the 516 sorted representatives. For buyer 2 all 120 relabelings of every representative are considered. There are exactly 516 × 516 × 120 = 31,950,720 profile checks. The C++ verifier applies the allocation test to all of them. Every profile covers every unequal budget. It also certifies the equal budget split for 31,535,640 of the profiles.

## Ties, lower item counts, and equal budgets

For each buyer, arbitrarily small generic positive perturbations of individual weights preserve all originally strict preferences and break all ties. For instance, add a sufficiently small positive multiple of (1,2,4,8,16). The finite original strict gaps bound the perturbation, while binary subset sums break ties. Equilibrium prices and allocations for the perturbed profile are also equilibria for the original profile. For fewer than five items, pad with zero-valued items; dropping these from the resulting allocation preserves affordability and removes no genuinely desired original bundle.

At equal budgets an equilibrium exists exactly when there is an envy-free division, a criterion valid for any number of goods. Necessity follows because each buyer can afford the other buyer's bundle. For sufficiency, replace an envy-free division by a Pareto-efficient dominating division (A,M∖A). For positive total valuations normalize each valuation to sum to one. Then v_1(A)≥1/2≥v_2(A). For every improving T of buyer 1, both v_i(T)>v_i(A) by efficiency. Likewise v_2(T)<v_2(A) implies v_1(T)<v_1(A). A convex combination of v_1,v_2 with price of A equal to 1/2 satisfies the strict demand tests. If a buyer values all goods at zero, the other can receive all goods. The criterion is a known consequence of the budget-proportional allocation argument in Babaioff, Nisan and Talgam-Cohen. In particular both buyers having identical weights (1,2,4,8,16) precludes equal budgets because envy-freeness would require equal halves of the odd total 31.

## Replay

Use Python 3 and NumPy for the optional data generator, and a C++20 compiler for the verifier. Keep assertions enabled.

    python3 geometry.py
    g++ -O3 -std=c++20 verify_all.cpp -o verify_all
    ./verify_all < geometry.txt

A second, self-contained implementation generates integer valuation vectors by increasing their largest coordinate until it finds 516 distinct orders. It constructs weak price candidates independently on the grid {0,1,2,3}⁵, identifies efficient allocations by scanning records in the other buyer’s preference ordering, and checks demand directly for both buyers. It reads no inputs. Both implementations return precisely the same unequal-budget coverage and equal-budget count.

    c++ -std=c++20 -O3 independent.cpp -o check
    ./check

To compute an actual allocation and exact prices, run the supplied standard-library Python tool. It checks the result against every bundle for both buyers.

    python3 market_prices.py --first 7 12 3 9 11 --second 5 2 13 3 21 --budgets 7 4

The SHA-256 hash of geometry.txt is 278a6cf10614f6cfe73b81e5a42ce6308bb448f1de8a646e36cc1e8e85b1dee4.

## Primary references

- [Babaioff, Nisan and Talgam-Cohen, Competitive Equilibrium with Indivisible Goods and Generic Budgets](https://arxiv.org/abs/1703.08150)
- [Segal-Halevi, Competitive Equilibrium for Almost All Incomes, §10.1](https://arxiv.org/abs/1705.04212)
- [Conder and Slinko, A Counterexample to Fishburn’s Conjecture, Theorem 18](https://www.math.auckland.ac.nz/~slinko/Research/Conder-Slinko2.pdf)
- [November 2026 three-buyer preprint, §1.2, expressly leaves the two-buyer question open](https://hexagonmath.org/pdf/2611.00857v1)

The result and the two implementations were developed with AI assistance. The finite verification uses native C++ computation. Independent peer review and a Lean formalization remain outstanding.
