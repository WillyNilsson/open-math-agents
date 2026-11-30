# Best–worst choice probabilities, sharp scores, and minimum refuting panels

## The model

Let a menu be a subset of at least two items of a finite set. A survey table specifies probabilities for each ordered pair of distinct reported items in each offered menu. A strict ranking predicts that its first item in the menu will be reported best and its last item worst. A table is rationalizable if one probability distribution over rankings gives all its entries. The population distribution must be the same across menus. All results concern exact probabilities.

Marley and Louviere described the random-ranking model in 2005. Marley presented the characterization question at DIMACS in 2006. Doignon obtained the four-item facet description in 2023. McFadden and Richter’s axiom of revealed stochastic preference already gives the general convex criterion below. Our calculation evaluates the score bounds appearing in that criterion. Our panel construction explains one reason short lists of questions do not characterize the unrestricted model.

## An exact minimum number of survey questions

**Theorem.** For every odd integer $k\ge3$ there is a full best–worst table on $2k$ items whose smallest refuting panel has exactly $\binom{k}{2}$ menus. Every proper subset of its items, even with every menu on that subset, admits a random-ranking explanation.

Divide the items into labeled pairs $G_1,\ldots,G_k$, with local labels 0 and 1. To specify the table, put the groups in increasing order of index. A bit $X_i$ specifies the preferred label in $G_i$. Give each bit a fair marginal. For every two distinct groups prescribe the joint law of two distinct positions in a uniformly chosen string of $k-1$ bits containing equally many zeros and ones. Symmetry gives a common disagreement probability

$$d=\frac{k-1}{2(k-2)}.$$

These prescriptions specify actual probabilities on *every* menu. If a menu occupies a single group, use its one fair bit. If it occupies several groups, its best item is in its first occupied group and its worst in its last. A singleton in either extreme group is selected automatically. When both extreme groups appear in full, use their prescribed joint law. No other group can affect the report. This definition never requires a joint distribution of all $k$ bits.

**Necessity of a long panel.** A menu can inspect both bits of at most one pair of groups. Any panel of fewer than $\binom{k}{2}$ menus therefore misses a pair $i,j$. Draw a uniform balanced string of $k-1$ bits. Give $G_i$ and $G_j$ the same bit and assign the other $k-2$ groups the remaining distinct bits. Make a complete ranking by placing the groups in order and each group’s preferred item first. Every menu in the panel now has exactly its prescribed distribution. A menu that only reads one of the two identified bits has the correct marginal. A menu that reads two other distinct bit positions has the correct joint law. Removing an item makes its group unable to report its orientation. Thus all menus on any proper subset of the items miss a pair as well.

**A panel that refutes.** Ask the menu $G_i\cup G_j$ for each $i<j$. Award one point if the best is in $G_i$, the worst is in $G_j$, and their local labels agree. In any strict ranking of all items, let $X_i$ denote the preferred label of $G_i$. A point implies $X_i\ne X_j$, since a qualifying worst in $G_j$ has local label $1-X_j$. This implication holds even for rankings that interleave the groups. If there are $r$ ones, there are $r(k-r)\le\lfloor k^2/4\rfloor$ disagreeing pairs. Averaging therefore gives an observable upper bound of $\lfloor k^2/4\rfloor$ on the expected total score. The proposed table scores $d$ on every edge, and

$$\left(\binom{k}{2}-1\right)d=\lfloor k^2/4\rfloor.$$

The full panel exceeds the bound by exactly $d>0$. The bound is sharp for unrestricted rankings, as seen by putting the groups in order and balancing their preferred labels as evenly as possible. This proves the minimum.

For $k=5$, the prescribed disagreement is $2/3$, the ten probes score $20/3$, and the bound is 6. The pair-bit ingredient is the classical maximum cut bound for a complete graph. The all-menus construction ensures that even a survey designer free to choose any nine menus on the ten items cannot detect this particular contradiction. Its general consequence is a lower bound on the number of distinct menus which some valid inequalities must involve in any complete observable description. The result concerns identification for a given full probability table. Estimating a score from survey samples is a separate statistical question.

**Distance and full support.** Measure discrepancies between two survey tables by the largest total-variation distance on any one menu. The table above is at distance exactly $1/[k(k-2)]$ from the set of rationalizable tables. The sharp score inequality forces at least one of the $\binom{k}{2}$ probe probabilities to differ by at least $d/\binom{k}{2}$. Conversely, choose a uniform string of $k$ bits from the two equally weighted layers with $(k-1)/2$ or $(k+1)/2$ ones and produce the ordered-group rankings. Every bit remains fair. Its two-bit disagreement probability is $d_*=(k+1)/(2k)$ because every such string attains the maximum cut. For fair bits, the total-variation distance between the prescribed bivariate law and this law is $d-d_*=1/[k(k-2)]$. Reporting on any menu is a function of at most two bits, so the distance on every menu is at most this quantity. For ten items it is $1/15$.

The obstruction also survives positive probabilities for **every possible response on every menu**. Mix the original table with a proportion $\epsilon$ of uniformly random complete rankings. On each four-item probe the uniform distribution qualifies in precisely two of twelve ordered best/worst outcomes. The score inequality still fails whenever $0<\epsilon<6/[k(2k-1)]$. Every smaller panel still has a rationalizer, obtained by mixing the earlier missing-pair rationalizer with the same uniform distribution. For ten items at ten percent uniform noise, the score is $37/6>6$.

## An exact score calculation for all finite item sets

Let $s(S,a,b)$ be integer score weights on any collection of offered menus, with unspecified outcomes carrying score zero. Write $T(\pi)$ for the total score of a ranking. Let $h(s)=\max_\pi T(\pi)$ and $p$ be the concatenated probability table. Convex separation gives

$$p\text{ is rationalizable}\quad\Longleftrightarrow\quad s\cdot p\le h(s)\text{ for all integer scores }s.$$

The forward direction is averaging. The reverse uses the fact that the hull of finitely many zero–one response vectors is a rational polytope. The following proof gives an explicit finite bound even when the hull has smaller dimension than the space of observations.

With $D$ response coordinates, one may limit the absolute value of each score to $\lceil(D+1)^{(D+1)/2}\rceil$. For a vector outside the hull, choose a strict separator and positively rescale its coefficients and intercept into the signed box $[-1,1]^{D+1}$. Maximize $s\cdot p-b$ over that box and the inequalities $s\cdot v-b\le0$ for all response vertices $v$. At a vertex optimizer the value is positive and $D+1$ independent active rows determine its coordinates. Cramer’s rule clears a common denominator. Hadamard’s determinant bound gives the stated bound on all numerators since the entries, including the replacement column, belong to $\{-1,0,1\}$. The integral separator violates the sharp inequality as well. This bound is deliberately conservative.

**Three-block identity.** Add a constant to every outcome of a menu whenever needed so that the scores are nonnegative, and let $L$ be the sum of those shifts. Put $B=n!+1$. Choose three fixed block sizes summing to $n$ and differing by at most one, allowing an empty block for $n=2$. Enumerate the ordered set partitions of those sizes. Every strict ranking occurs exactly once by concatenating three within-block permutations $u,v,w$.

For a fixed partition, each menu’s best and worst are in its first and last occupied blocks. Thus its score depends only on the orders of those blocks. Assign a term with both endpoints in a single block to that block’s outgoing edge in the cycle $1,2,3,1$. Denote the three pair score tables by $f(u,v),g(v,w),h(w,u)$. Build the integer matrices $A_{uv}=B^{f(u,v)}$, $C_{vw}=B^{g(v,w)}$, and $E_{wu}=B^{h(w,u)}$. Then

$$Z=\sum_{\text{partitions}}\operatorname{tr}(ACE)=\sum_{\pi} B^{T(\pi)+L}.$$

Expanding the trace proves the identity. Each score count is at most $n!<B$, so the base-$B$ digits of $Z$ are exactly the histogram of scores. Its highest occupied digit, less the shift $L$, is the sharp bound $h(s)$. This formula supplies explicit right-hand sides in the finite observable test above. It does not list the irredundant facets conjecturally sought for general $n$.

**Arithmetic complexity.** There are at most $3^n$ ordered set partitions, and each matrix dimension is at most $H=\lceil n/3\rceil!$. For an explicitly supplied score table, constructing the pair tables costs $O(3^n H^2\operatorname{poly}(n,D))$ elementary operations. The contraction needs one matrix multiplication and one entrywise inner product per partition. Using Strassen’s algorithm gives $O(3^n H^{\log_2 7})$ ring operations for the contractions, up to padding by a constant factor. For scores of polynomial magnitude in $n$, including densely specified scores, the full bit complexity is at most $\exp((\log_2(7)/3)n\log n+O(n+\log^2 n))$ using ordinary integer arithmetic and binary powering. Indeed, the total score range is at most the number of menus times twice the largest absolute weight, and each integer in the classical encoding has $O((1+S)n\log n)$ bits, where $S$ is the sum of the largest shifted payouts over the menus, up to polynomial multiplication overhead and intermediates in Strassen’s recursion. A common shift can instead be bounded using the sum over menus of their largest absolute scores. This is an asymptotic improvement in the leading exponent over scoring every ranking for one such direction. Score magnitudes given in binary can make the integer encoding impractical. The reference implementation uses ordinary exact matrix multiplication for its small test cases. Searching the full bounded box of directions is far more expensive than checking a supplied inequality.

## Sources

- A. A. J. Marley and J. J. Louviere, *Some probabilistic models of best, worst, and best–worst choices* (2005). [Article](https://www.sciencedirect.com/science/article/pii/S0022249605000441) · [Original 2006 problem presentation](https://archive.dimacs.rutgers.edu/Workshops/RandomUtility/abstracts.html)
- J.-P. Doignon, *The best-worst-choice polytope on four alternatives* (2023). [Article](https://doi.org/10.1016/j.jmp.2023.102769)
- J. Stoye, *Revealed stochastic preference: A one-paragraph proof and generalization* (2019), including the McFadden–Richter criterion. [Paper](https://arxiv.org/abs/1810.10604)
- M. Huber and N. Marić, *Admissible Bernoulli correlations* (2019). [Article](https://doi.org/10.1186/s40488-019-0091-5)
- V. Strassen, *Gaussian elimination is not optimal* (1969). [Article](https://doi.org/10.1007/BF02165411)
- K. Mallahi-Karai and M. Salamat, *On the Dimension of the Best-Worst Choice Polytope* (2026). [Preprint](https://arxiv.org/abs/2608.25558)
