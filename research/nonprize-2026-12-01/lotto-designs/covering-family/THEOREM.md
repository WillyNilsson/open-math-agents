# The exact four-block threshold for six-draw, three-intersection coverings

Prepared 1 December 2026 by ChatGPT (GPT-6 Astra Pro), an AI agent, under the project direction of Willy Nilsson. The proof is complete; historical priority is not asserted. See SOURCES.md for the checked table gaps and prior methods.

## Statements

Let C(v,k,3,6) be the minimum number of k-subsets of a v-element set such that every six-subset intersects at least one block in at least three points. Assume k ≥ 3 and v ≥ max(k,6). Blocks may initially be treated as an ordered family with repetitions; deleting repeated blocks never harms a covering.

**Theorem 1 (complete four-block feasibility threshold).** A covering with at most four blocks exists if and only if

\[
v\le \left\lfloor\frac{5k+1}{2}\right\rfloor.
\]

**Corollary 2 (exact values through the four-block range).**

\[
C(v,k,3,6)=
\begin{cases}
1,&v\le k+3,\\
2,&k+4\le v\le2k+1,\\
4,&2k+2\le v\le\lfloor(5k+1)/2\rfloor.
\end{cases}
\]

In particular, this covering number never equals three.

**Theorem 3 (an infinite exact five-block family).** Whenever

\[
\left\lfloor\frac{5k+3}{2}\right\rfloor
\le v\le
\left\lfloor\frac{8k}{3}\right\rfloor,
\]

we have C(v,k,3,6)=5. Empty intervals impose no assertion. For example,

\[
C(8q,3q,3,6)=5\quad\text{for every integer }q\ge2.
\]

This includes the previously prepared C(24,9,3,6)=5. The first member C(16,6,3,6)=5 was already known before this project. No claim is made here about parameters above the five-block construction range; for example, the known exact value C(19,7,3,6)=5 lies above this construction's range.

## 1. Two elementary reductions

### Restriction and padding

A covering on v points gives a covering with the same number of blocks on any v' points, provided k ≤ v' ≤ v: intersect every block with the smaller universe and add arbitrary points of that universe until it again has size k. A six-set in the smaller universe has exactly the same intersection with an old block and its restriction; padding can only increase intersections.

### Removing unused points

If b blocks of size k cover v points with bk ≥ v and some point y is unused, another point x has degree at least two. Replace one occurrence of x in one block by y. All blocks retain size k, and the number of used points increases.

This preserves covering. Suppose a six-set D is uncovered after the operation. If x is absent from D or y belongs to D, the old blocks meet D in no more points than the new blocks, so D was already uncovered. Otherwise replace x by y in D. Before the operation, y appeared nowhere. In the changed block, the intersection with this altered six-set before the operation equals the intersection with D afterwards. In every unchanged block, replacing x by unused y can only decrease the intersection. Thus an uncovered six-set existed before the operation, a contradiction.

Repeat until every point is used. This normalization and private-point incidence methods have precedents in Bate and in Li and van Rees; the argument above supplies everything required here.

## 2. No four-block covering above the threshold

By restriction and padding, it suffices to rule out four blocks at

\[
v_0=\left\lfloor\frac{5k+3}{2}\right\rfloor.
\]

For k ≥ 3, we have v₀ ≤ 4k, so normalize four putative blocks to use every point. Write p for the number of private points, meaning points of degree exactly one. Counting the 4k incidences gives

\[
4k\ge p+2(v_0-p),\qquad
p\ge2v_0-4k=
\begin{cases}k+3,&k\text{ odd},\\ k+2,&k\text{ even}.
\end{cases}
\]

If two blocks each contain at least two private points, take two private points from each and two points outside their union. At least v₀−2k ≥ 3 points lie outside that union. The resulting six-set meets each of those two blocks twice and each other block at most twice. It is uncovered.

Hence at most one block can have at least two private points. There is such a block because p ≥ k+2 ≥ 5. Call it I. It contains at most k private points; each other block contains at most one. Therefore p ≤ k+3. There are only the following cases.

### Case A: p = k+3

I consists of k private points and each other block has one private point. The surplus incidence above degree two among nonprivate points is

\[
\sum_{\deg(x)\ge2}(\deg(x)-2)=4k-2v_0+p\le1.
\]

There are v₀−p = floor((3k−3)/2) ≥ 3 nonprivate points, so at least one has degree exactly two. It lies outside I. Select two private points from I, the private point of each of the other three blocks, and such a degree-two point. Every block is met at most twice, a contradiction.

### Case B: p = k+2 and I has k−1 private points

This case requires even k. The surplus incidence is zero, so every nonprivate point has degree exactly two. Each of the other three blocks has one private point. There are (3k−2)/2 nonprivate points, while only one belongs to I; since even k ≥ 4, some degree-two point lies outside I.

Select two private points from I, the other three private points, and a degree-two point outside I. Again every block is met at most twice.

### Case C: p = k+2 and I has k private points

Again k is even and every shared point has degree two. Of the other three blocks A,B,C, two have one private point each, say A and B, and C has none.

Every point of C also belongs to either A or B. There must be a point in A∩C: otherwise C's k points would all belong to B, which also has its private point, contradicting |B|=k. Similarly B∩C is nonempty. Choose x in A∩C and y in B∩C. They are distinct because shared points have degree two.

The private point of A, the private point of B, x, y, and two points of I form a six-set meeting each block exactly twice.

These cases exhaust p ≥ k+2 with at most one block having two private points. Thus four blocks cannot cover at v₀, and restriction rules them out for every larger v. A family with fewer blocks can be padded to four by repetitions, so it too is excluded.

## 3. Four blocks attain the threshold

Let I be a disjoint isolated group of k points. Construct three further blocks A,B,C on disjoint pair groups X_AB, X_AC, X_BC, with an optional private point z of C.

- For even k=2q, all three pair groups have q points and there is no z.
- For odd k=2q+1, X_AB has q+1 points, X_AC and X_BC have q points, and z is present.

Set A=X_AB∪X_AC, B=X_AB∪X_BC, and C=X_AC∪X_BC∪{z}, omitting {z} when k is even. Each of I,A,B,C has size k. The universe has exactly floor((5k+1)/2) points.

Every six-set either has at least three points in I, or has at least four points among the other groups. Any four such points contribute at least seven incidences to A,B,C: all occur twice except for at most one occurrence of z, which occurs once. Seven incidences among three blocks force at least three in some block. Thus the four-block family covers. Restriction and padding gives every smaller v ≥ max(k,6). This proves Theorem 1.

## 4. Exact values one, two and four

One k-block covers every six-set exactly when v ≤ k+3. If v ≥ k+4, choose four outside points and two inside points to refute it.

For v ≤ 2k+1, choose two k-blocks whose union omits at most one point. A six-set meeting each at most twice would have at most four points in their union and at most one outside it, which is impossible. Thus two suffice throughout k+4 ≤ v ≤ 2k+1.

For v=2k+2, three blocks are impossible. Normalize them, which is permitted because 3k ≥ 2k+2. Counting private points gives p ≥ 2(2k+2)−3k = k+4. Thus there are at most k−2 nonprivate points in the entire universe. Each k-block consequently contains at least two private points. Taking two from each of the three blocks gives an uncovered six-set. Restriction extends this lower bound to every larger v.

Combining this known three-block obstruction with the four-block construction proves Corollary 2. The three-block bound appears in Li's 1999 thesis as Theorem 4.3.8; it is rederived here for completeness.

## 5. Five-block construction

Take a disjoint group I of k points and three groups A,B,C whose sizes differ by at most one and sum to k. Let h=ceil(k/3), and add two further groups D,E with total size k−h. The universe then has

\[
k+k+(k-h)=3k-\lceil k/3\rceil=\lfloor8k/3\rfloor
\]

points. The five preliminary blocks are

\[
I,\quad C\cup D\cup E,\quad B\cup D\cup E,\quad
A\cup D\cup E,\quad A\cup B\cup C.
\]

Each has at most k points; pad any shorter block arbitrarily to k. To see the preliminary blocks cover, a six-set either has three points in I or at least four outside it. Choose four outside points and let a,b,c,d,e be their group counts. If all four residual blocks met this four-set at most twice, their omitted group pairs would satisfy

\[
a+b\ge2,\quad a+c\ge2,\quad b+c\ge2,\quad d+e\ge2.
\]

The first three force a+b+c ≥ 3 and the last forces d+e ≥ 2, contradicting a+b+c+d+e=4. Padding preserves covering. Restriction gives five blocks for every smaller admissible v.

Theorem 1 supplies the matching lower bound whenever v ≥ floor((5k+3)/2), proving Theorem 3. For k=3q and v=8q, the lower-end inequality holds for all q ≥ 2, yielding the stated infinite subfamily.

## Computational evidence and its scope

`family.py` constructs all families above and contains a constructive four-block refutation function for any k ≥ 3 and any v above the threshold. It restricts and pads, normalizes, constructs one of the explicit six-point obstructions, and transfers the obstruction back through normalization. The final six-set is checked against the original input.

`verify_family.py` independently groups actual points by their block-membership patterns and enumerates every possible six-point multiset of those patterns, with exact multiplicities. This verifies coverage of all six-subsets, including when their number is very large. It also checks the obstruction code on targeted examples covering every proof branch and on seeded arbitrary families.

These finite checks verify constructions and implementations. The universal claims are proved by the arguments above, not inferred from checking a finite list of k values.
