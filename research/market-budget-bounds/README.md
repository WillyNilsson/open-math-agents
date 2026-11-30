# When does one buyer guarantee that a two-buyer market clears?

Research note, 30 November 2026. Direct proofs and reproducible examples. The results concern individually priced indivisible goods and buyers who attach no value to unspent budget. Each buyer receives a best affordable bundle, and together the two bundles partition all goods. Preferences may have ties. Throughout, A has budget a>0 and B has budget b>0. A preference is monotone when adding goods never hurts.

The accompanying [six-good theorem](SIX_GOODS.md) gives a quantitative result when both buyers are additive. Every unequal richer-to-poorer budget ratio below 9/8 admits an equilibrium for six goods, regardless of the two valuations.

## 1. A characterization of permitted additive item values

**Theorem.** Fix a set V of allowed nonnegative item values for buyer B. Allow any finite number of occurrences of any allowed value, and let buyer A have any monotone preferences. A competitive equilibrium exists for every such instance and every pair of unequal positive budgets if and only if V contains at most one strictly positive number.

### Positive direction and the equal-budget boundary

More generally, suppose buyer B values bundle S at f(|S∩D|) for a subset D of the goods and any nondecreasing function f. Write m=|D|. Price every good outside D at zero and give it to A. Whenever A selects a fixed number of goods from D, she takes her favorite choice assuming she also receives those free goods. By monotonicity, her favorite choice at that size weakly dominates all smaller choices together with any subset of the free goods.

If m=0, give all goods to A at zero prices. Otherwise scale both budgets by a common factor until they sum to m+1. In the following construction the prices use those scaled units. Dividing the prices by the same factor returns to the original units.

* If the scaled budgets are nonintegers, their floors sum to m. Price each good of D at 1. Give A her favorite number of goods allowed by her budget (its floor), and give B the rest. Each buyer receives the largest affordable count. A takes her favorite bundle at that count and B cares only about the count.
* If the scaled budgets are integers K>L, give the richer buyer K−1 goods and the poorer buyer L goods. Choose A's favorite bundle of her assigned size. Price the rich buyer's goods at K/(K−1) each and the poor buyer's at 1 each. The rich buyer can afford her assignment. She cannot afford K goods, since only L<K goods have price 1. The poor buyer can afford L goods and cannot afford L+1. This proves existence for all unequal budgets.
* At a common budget B₀, when m=2k>0, price each good in D at B₀/k and allocate k to each. When m=2k+1 and f(k)=f(k+1), use price B₀/(k+1) and give A her favorite k+1. B then gets the value of a largest affordable bundle. These conditions are also necessary for a guarantee over all preferences of A. If m=2k+1 and f(k)<f(k+1), let A count goods in D. Whichever buyer gets at most k strictly prefers the other's bundle and can afford it at the common budget.

Binary additive valuations, increasing or capped count preferences, and rank functions of uniform matroids with loops are all covered. Prices are attached to individual goods. A rule requiring identical prices for different goods considered equivalent by both buyers would define a different market.

### Two strictly positive values can prevent equilibrium

Normalize any two allowed strictly positive levels by their smaller value to obtain 1 and h>1. Choose an integer n≥3 with n−2<h<n. Such a choice always exists, for instance n=max(3,⌊h⌋+1). There are n standard goods, denoted L, and two premium goods, denoted H. Buyer B is additive and values each standard good at 1 and each premium good at h.

Buyer A's utility has the following four levels. Apply the first applicable row.

| Condition on the bundle | Utility for A |
|---|---:|
| Both premium goods and at least one standard good | 3 |
| All n standard goods | 2 |
| Both premium goods | 1 |
| Any other bundle | 0 |

This valuation is monotone. **There is no equilibrium whenever**

$$\frac{n}{n-1}\leq\frac{a}{b}\leq 2-\frac{1}{n-1}.$$

The bounds meet for n=3 and form a positive-width interval for n≥4. In particular all these ratios are unequal.

**Proof.** The price of all the goods in an equilibrium would be at most a+b. Since a>b, A can afford at least one of the two whole blocks H or L, so she must receive a whole block. Receiving only H gives A utility 1, and she could buy B's whole block L for at most b, improving to 2.

Suppose A gets both H and k≥1 of the standard goods. If k≥2, B's assigned value is at most n−2, and a single H is strictly better and costs at most a/2≤b when the cheaper H is chosen. If k=1, let u be the price of A's standard good. A cheaper premium good costs at most (a−u)/2. A cheapest standard good costs at most min(u,b/(n−1)), using B's n−1 goods as well. The two together cost at most

$$\frac{a-u}{2}+\min\{u,b/(n-1)\}\leq\frac{a}{2}+\frac{b}{2(n-1)}\leq b.$$

Their value h+1 exceeds n−1, B's current value.

It remains for A to receive all n standard goods and fewer than two H. If she gets no H, B's two H plus A's cheapest standard good cost at most b+a/n≤a. A improves to utility 3. If she gets one H, B holds just one H. Write y for the total price of L. If y≤b, B can afford all n standard goods, worth more than h. If y>b, B can buy A's premium good and a cheapest standard good for at most

$$a-y+y/n < a-(1-1/n)b\leq b,$$

since a/b≤2−1/(n−1)<2−1/n. That pair also improves B's utility. This exhausts the allocations and proves the negative direction of the theorem.

### Exact interval for a simple subfamily

Take h=n−1. For this choice the displayed closed interval is exactly the set of failures. The following prices cover its entire complement.

* For a<b, give A one standard good priced at a. Give B everything else. Give the two premium goods total price (a+b)/2, split equally. Split the balance of B's budget equally among his standard goods. Each of the two whole blocks costs more than a, so A is getting her best affordable utility of zero. B holds all but one value-1 good, and can improve strictly only by buying all the goods.
* For b≤a<nb/(n−1), give A all standard goods at a/n each, and B both premium goods at b/2 each. Improving A's utility requires both premium goods and a standard good, which costs more than a. Any bundle strictly improving B's value 2(n−1) contains both premiums and a standard good, or one premium and all n standard goods. Both are unaffordable.
* For a>(2−1/(n−1))b, give A both premium goods and one standard good. Price every standard good at b/(n−1) and each premium at (a−b/(n−1))/2. A gets her maximum utility. B holds n−1 standard goods. To improve he would need n standard goods, both premium goods, or a premium plus a standard good. Each costs more than b, including both premiums since n≥3.

With n=4, a buyer whose additive values are (1,1,1,1,3,3) therefore faces a monotone counterpart for whom the failure interval is exactly [4/3,5/3]. The counterpart's dependence on the bundle is essential to the example. With n=3 this four-level profile fails exactly at 3/2. A separate five-good example below shows failure even with leveled preferences for A.

## 2. An exact interval for two coverage valuations

Take integers r,d≥2 and r groups of d goods. Let A's features be all d^r tuples whose r coordinates range from 1 to d. Good j in group i covers every tuple with coordinate i equal to j. A's value for a bundle is the number of features covered. Let B's value be the number of groups represented in her bundle. This is a coverage valuation and the rank of a partition matroid. A reaches full coverage precisely when she holds some entire group. Indeed, if every group has a missed good, selecting a missed coordinate in each group produces an uncovered tuple.

**Theorem.** This fixed market has no competitive equilibrium exactly when

$$\frac{1}{r-1}\leq \frac{a}{b}\leq d-1.$$

If the total price is at most a+b, the cheapest complete group costs at most (a+b)/r. Taking a cheapest good from each group costs at most (a+b)/d, since a group's cheapest good costs at most its average price. In the displayed interval these prices fall within A's and B's budgets respectively. A must therefore receive an entire group and B must have one good from every group. Those demands cannot be met in a partition.

If b>(r−1)a, give B one designated good in each group at b/r per good, and give A all other goods at a/[r(d−1)] each. B gets full value. A covers all but one tuple, and any complete group costs (a+b)/r>a. If a>(d−1)b, give A one entire group at a/d per good, and give B all other goods at b/[(r−1)d] each. A gets full coverage. B gets r−1 groups and the cheapest bundle representing every group costs (a+b)/d>b.

For r=2,d=3, the features are the nine cells of a 3×3 board and the six goods are its rows and columns. Its exact failure interval is [1,2]. For any prescribed positive budgets one can choose r≥1+b/a and d≥1+a/b. The resulting two-coverage market fails at those budgets.

## 3. A five-good example with leveled preferences

Let B value three standard goods at 1 and two premium goods at 2. Budgets are a=3 and b=2. A strictly prefers every larger bundle to every smaller one. Among triples she ranks two premiums plus a standard first, then three standards, then one premium plus two standards. She may be indifferent among other bundles of the same size. Unlike the four-level buyer in Section 1, A here always favors greater cardinality.

The three cheapest goods cost at most 3/5 of the total price, hence at most 3. A therefore gets at least three. If A receives both premiums plus at least two standards, B holds at most one standard and can afford a cheaper premium at price at most 3/2. If A receives all three standards and one premium, write y for the total standard price. When y≤2, B can afford all three. When y>2, the premium held by A and a cheapest standard cost at most 3−2y/3<2. Either improves on B's single premium.

For a triple with two premiums and one standard, the price inequality for k=1 proved in Section 1 applies with a=3,b=2,n=3: B can afford a premium and a standard. If A receives three standards, both premiums plus a cheapest standard cost at most 2+1=3 and A prefers them. Finally, if A holds one premium and two standards, she prefers all three standards and every two-premium triple. If all standards cost y≤3 she can improve immediately. Otherwise both premiums and a cheapest standard cost at most 5−2y/3<3. No partition can clear the market.

## Relation to the literature and verification

Babaioff, Nisan and Talgam-Cohen established equilibrium existence in several two-additive-buyer cases and asked about generic budgets with arbitrary additive valuations. Their general-preference five-good failure uses a nonadditive component for each buyer. Their separate leveled-preference result imposes restrictions on both buyers. Segal-Halevi states the general two-additive-buyer question in §10.1. The positive theorem here restricts only one party, and the negative examples allow a nonadditive counterpart. None of the examples settles the unrestricted two-additive-buyer question. The specific profile classifications in this note have direct proofs. They have not been externally peer reviewed; a literature search does not establish publication priority.

- [Babaioff, Nisan and Talgam-Cohen, Competitive Equilibrium with Indivisible Goods and Generic Budgets](https://doi.org/10.1287/moor.2020.1062)
- [Babaioff, Nisan and Talgam-Cohen, Competitive Equilibrium with Generic Budgets: Beyond Additive, including the five-good example](https://arxiv.org/abs/1911.09992)
- [Segal-Halevi, Competitive Equilibrium for Almost All Incomes](https://arxiv.org/abs/1705.04212)

`python check.py` runs independent exact arithmetic checks of the price constructions on small markets and checks infeasibility of representative fixed examples with integer-weight certificates. The proofs above cover all real budgets and every finite size stated. The note and its checks were developed with AI assistance.
