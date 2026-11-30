# Which signed changes of ranking weights leave every best–worst report unchanged?

Fix a finite totally ordered label set $X$. The order selects coordinates for the construction. A ranking is a word listing each label exactly once. Write $V_X$ for the real vector space on those words, including one empty word for $X=\varnothing$. A probability law is a nonnegative vector of mass one. On each menu $S\subseteq X$ of size at least two the observable is the joint law of the first and last labels of the word restricted to $S$. We also keep the total mass. Denote the kernel of this linear observation map by $K_X$. The mass row is redundant for $|X|\ge2$, since the cells of any one menu sum to it. It fixes the convention for zero or one label, where $K_X=0$.

## A complete kernel basis for every finite number of items

Let $D_i$ erase label $i$ from each word, adding the weights of equal results. On $V_T$ put
$$
H_T=\bigcap_{i\in T}\ker D_i,\qquad H_\varnothing=V_\varnothing .
$$
For $|T|\ge2$, write $C_T$ for the full-menu first/last table and $B_T=H_T\cap\ker C_T$. Set $B_\varnothing=B_{\{i\}}=0$. Given a word or signed law on $T$, let $P_{X\setminus T}$ prepend the labels of the complement in increasing order.

**Theorem.** The entire signed observational kernel is a direct sum
$$
K_X=\bigoplus_{T\subseteq X}P_{X\setminus T}B_T .
$$
Each local summand has the explicit basis given below by a matrix with $|T|(|T|-1)$ rows and at most four signed units per column. In particular, all nonnegative rationalizations of observed data arising from one probability law $p$ are precisely the vectors
$$
p+\sum_j t_jg_j\quad\text{with}\quad t_j\in\mathbb R,\quad p+\sum_jt_jg_j\ge0,
$$
where $g_j$ runs through the resulting global basis. The coefficients $t_j$ are unique for any specified second law. This general basis is over the reals. The five-item result below also gives an integral basis. Decomposition of a difference places no nonnegativity requirement on intermediate partial sums.

**Proof of the splitting.** Deleting $i$ preserves invisibility, since data on surviving menus are already part of the original data. Let $L_i$ prepend a fresh label $i$. This also takes invisible laws to invisible laws. A menu excluding $i$ uses the original reports. On a menu including $i$, the first item is forced and the last is the old worst marginal on the remaining menu. For a remaining menu of size at least two this is a sum of the old endpoint cells. For a remaining singleton it is the total mass. The mass is zero in either case.

Use $D_iL_i=I$ to write, on any component of a law, $v=(I-L_iD_i)v+L_iD_iv$. The first term is killed by $D_i$. The second term removes $i$ to a separate, prefixed position. Process labels in increasing order and apply the split inside the prefix already accumulated. For distinct labels, deletions commute and $D_jL_i=L_iD_j$. Consequently, each branch preserves all earlier vanishing deletions. Every branch ends with some labels $T$ kept, all their deletions zero, and their complement forming the increasing prefix. Starting with an invisible law, the body of each branch remains invisible. On $H_T$ all proper-menu reports already vanish, since an outside label can be deleted without loss of the report. When $|T|\ge2$, mass vanishes there as well. Thus its invisible part is exactly $B_T$. Conversely each prefixed $B_T$ is invisible by the prefix argument.

The same split applied to arbitrary $v$ spans $V_X$ with the prefixed $H_T$. The basis construction below proves $\dim H_T={!|T|}$, the derangement number, with $!0=1$. The dimensions of the summands sum to $|X|!$, by sorting permutations by their set of nonfixed labels. Hence the sum on $V_X$ is direct, and so is its restriction to $K_X$. ∎

## Derangements and a sparse endpoint matrix

Write a permutation of $T$ in disjoint cycles. Start each cycle at its smallest label and order the cycles by decreasing smallest label. In the associative algebra of words with concatenation, replace the cycle $p=(p_1,\dots,p_s)$ by its left-nested commutator
$$
b_p=[[\cdots[p_1,p_2],p_3],\dots,p_s],\qquad [U,V]=UV-VU.
$$
A singleton cycle gives the letter itself. Multiply the factors in the specified order to get $b_\sigma$; the empty product represents the empty word.

**Basis lemma.** All $b_\sigma$ form a basis for $V_T$, and those for derangements form a basis for $H_T$.

Indeed, the lexicographically least word of $b_p$ is the written cycle, with coefficient one. At each new commutator step the appended word starting at the smallest letter precedes every prepended word. The smallest word of $b_\sigma$ therefore consists of the flattened cycles in order. Splitting this word at its left-to-right record minima recovers the cycle boundaries. The leading words range bijectively over all rankings, proving unitriangularity. Substituting the empty word for $i$ performs $D_i$. If $i$ belongs to a nonsingleton bracket, substituting the multiplicative identity into the bracket kills the term. In contrast, $D_i$ maps the basis elements with a singleton cycle $i$ bijectively onto the basis on $T\setminus\{i\}$. Therefore $D_iv=0$ cuts out exactly the coefficients of the singleton-$i$ terms. Intersecting over $i$ leaves the derangements. ∎

Let $e_a$ be the coordinate vector of label $a$ and $u_p=e_{p_1}-e_{p_2}$ for any nonsingleton cycle $p$. The first-coordinate marginal of $b_p$ is $u_p$ and the last-coordinate marginal is $(-1)^{|p|-1}u_p$. To check this, start with two letters and successively use $b_{p,z}=b_pz-zb_p$, observing that $b_p$ has zero mass.

For a derangement, the following endpoint columns give $C_T b_\sigma$.

- Three or more cycles give zero. An interior factor of zero mass is summed out.
- Two cycles $p,q$, in their written order, give $(-1)^{|q|-1}u_p\otimes u_q$.
- One cycle of length $k\ge3$ with final letter $z$ gives $u_p\otimes e_z+(-1)^{k-1}e_z\otimes u_p$.
- A two-letter cycle $(a,b)$ gives $e_a\otimes e_b-e_b\otimes e_a$.

Let $M_T$ be the matrix of these columns in the ordered off-diagonal endpoint coordinates. Choose any independent spanning columns $J$. For each remaining column $j$, compute $M_j=\sum_{h\in J}\lambda_{hj} M_h$. A basis for $B_T$ is
$$
b_j-\sum_{h\in J}\lambda_{hj}b_h,\qquad j\notin J .
$$
Each such vector has its own unit free coordinate. These vectors are independent and span by elimination, including the case of a zero column. The theorem now provides the full basis on $X$.

## Local ranks without enumeration

For $k=2$, the one primitive commutator is visible. For $k=3$, the two minimum-first one-cycle brackets have independent first marginals, so their ranks are respectively $r_2=1,r_3=2$. For every $k\ge4$,
$$
r_k=\operatorname{rank}M_T=k(k-2).
$$

To prove this, let $Z$ consist of all real matrices on off-diagonal ordered pairs with both row and column sums zero. The directed coordinates can be identified with edges of a bipartite graph with $k$ row vertices and $k$ column vertices, omitting edges $i\to i$. This graph is connected. Its oriented incidence matrix has rank $2k-1$ (a spanning tree attains this rank, and the sum of all rows vanishes). Thus $\dim Z=k(k-1)-2k+1$.

The alternating $2\times2$ rectangles supported on disjoint pairs of row and column labels span $Z$. A spanning tree expresses every circulation as a linear combination of alternating cycles by canceling the non-tree edges. An even cycle of length at least eight has a chord, since each row misses only its identically labeled column, and hence splits into shorter alternating cycles. In a chordless six-cycle the three row labels equal the three column labels, since each row's nonneighbor within the three columns must be its namesake. Pick a fourth row. For each of the three cycle rows, combine it with the fourth row and its own two neighboring cycle columns to form a rectangle; oriented compatibly, their sum is the six-cycle. This proves the claim for every $k\ge4$.

Every such rectangle belongs to the primitive endpoint image. Begin two disjoint commutators at the chosen row pair and column pair respectively, distribute any extra letters into their tails, and concatenate. Every deletion kills the resulting product, and the two initial differences give precisely the rectangle up to sign. This argument allows arbitrary order within the two factors because it only requires membership in $H_T$; the canonical derangement spanning basis already established membership in the endpoint column space.

Finally, for every primitive endpoint table its row and column sums satisfy $\operatorname{col}=(-1)^{k-1}\operatorname{row}$ by the displayed column formulas, and the row sum vector has total zero. Hence within the image the kernel of taking row sums is precisely $Z$. The image of row sums has dimension $k-1$: a single nested commutator with any desired initial two letters realizes their difference. Rank-nullity gives $k(k-1)-2k+1+(k-1)=k(k-2)$. ∎

Since $V_X=\bigoplus_T P_{X\setminus T}H_T$ and $K_X=\bigoplus_T P_{X\setminus T}B_T$, the signed observation rank and kernel dimension are
$$
R_n=1+\sum_{k=2}^n\binom nk r_k,\qquad \dim K_X=n!-R_n .
$$
The constant is the empty-set mass coordinate. For normalized probability laws the affine dimension of the prediction polytope is $R_n-1$.

| $n$ | Derangements | Local endpoint rank | Local invisible dimension | Global observation rank | Global invisible dimension |
|---:|---:|---:|---:|---:|---:|
| 2 | 1 | 1 | 0 | 2 | 0 |
| 3 | 2 | 2 | 0 | 6 | 0 |
| 4 | 9 | 8 | 1 | 23 | 1 |
| 5 | 44 | 15 | 29 | 86 | 34 |
| 6 | 265 | 24 | 241 | 290 | 430 |
| 7 | 1,854 | 35 | 1,819 | 890 | 4,150 |

## Integral observed tables have signed integer lifts

**Corollary.** In every size, an integral best–worst table (including the mass coordinate) in the real linear span of the ranking response vectors is an integer linear combination of those vectors. The ranking coefficients can have either sign.

For $k\ge4$, the cycle proof above also works over the integers. Canceling non-tree edges of an integer circulation uses integer coefficients. Splitting a cycle at a chord or filling a six-cycle uses only signed units. Hence every integral table of zero row and column sums is the endpoint table of an integral primitive law, as every rectangle has an integral product-of-commutators lift. Now take any integral table in the real primitive endpoint image. Its first marginal is an integral vector of mass zero. Lift it by an integer sum of one-cycle commutators beginning with the desired two letters, using a fixed reference label to express that marginal in a lattice basis of differences. Upon subtraction the remaining integral table has both margins zero, by the signed row/column identity. This proves integral primitive lifting. For $k=3$ the two primitive first marginals form a lattice basis of zero-sum vectors and the first marginal is injective on the primitive image. For $k=2$ a single endpoint entry gives the coefficient of the basic commutator.

Choose a real signed law giving the specified integral global observations. Apply the successive deletion/prepending splits. On observable vectors, deletion restricts the list of menus; prepending either reproduces a child table or puts its worst marginal in one row; forming the complementary projection only uses subtraction. Each branch therefore continues to have integral observations, including its mass. In particular each resulting primitive component has an integral full-menu endpoint table. Replace it by the integral primitive lift just constructed; all proper-menu observations vanish for both. The empty component is already fixed by its integer mass, and the singleton primitive space is zero. Prepending the same complementary labels and summing produces an integer signed law with the original observations. ∎

This corollary addresses the lattice of signed reports. It leaves open any further demand that an integer realization use only nonnegative respondent counts.

## An elementary spanning family on five items

Another, symmetric set of generators works particularly well on five items.

- Choose pivot $e$ and partition the other four labels into two ordered blocks of two; choose each block's written orientation by increasing label. Generate eight rankings by independently flipping the two blocks internally and moving $e$ from first to last. The alternating signed sum over these three switches is a cube trade. On a menu excluding $e$ the pivot switch never changes the response. On a menu including $e$, if either block is missed or met only once its internal orientation is immaterial. Otherwise both blocks are met twice. Conditional on $e$ first only the last block can affect the observation; conditional on $e$ last only the first block can. Cancellation follows in every case.
- Alternatively, fix one label first or last and put the alternating sign of the four-label permutation on every remaining order. The four-item parity is invisible and fixing a fresh endpoint preserves invisibility. For a last-item lift the prefix argument applies with rankings reversed.

There are 30 cube trades and 10 fixed-end parity lifts. Exact elimination in the companion script five_kernel.py checks their respective ranks $29,9$, the rank $34$ of their union, and annihilation of every trade by all 160 five-item report rows. Because the observed matrix has rank $86$ on 120 rankings, these 40 signed changes span exactly the entire space of real ambiguities. In fact, every cube is in $H_X$ (deleting any single label cancels one of its three switches), so the cubes themselves span the 29-dimensional local $B_X$. The five distinct first-position parity lifts supply the five independent remaining dimensions in the direct sum.

The result can be sharpened for integer respondent counts. Order the labels $0,1,2,3,4$. Omit the cube with pivot 0, first block $1,2$, and second block $3,4$. Retain the other 29 cubes and the five first-position parity lifts. On the 34 lexicographic ranking coordinates listed in five_kernel.py, the resulting 34-by-34 integer matrix has determinant $+1$, checked exactly. Therefore the unique real expansion in these 34 generators of any integer-valued observational discrepancy has integer coefficients, by inverting that minor over the integers. This gives a basis of the entire five-item integer kernel. Intermediate signed populations in such an expansion can have negative counts.

## Relation to existing work and computational checks

Clémençon, Jakubowicz and Sibony developed a multiresolution analysis of permutation laws by deletion marginals, including derangement-indexed bases for the pure ranking spaces. Sibony, Clémençon and Jakubowicz subsequently gave a statistical treatment. The injective-word topology and derangement count have an earlier history, including work of Hanlon and Hersh. The direct application here uses a deterministic prefix, elementary left-nested commutators, and the restriction to joint first/last observation. The separate best–worst dimension theorem of Mallahi-Karai and Salamat gives the same dimension. These connections make attribution of the dimension or of derangement coordinates as new inappropriate.

- Clémençon, Jakubowicz and Sibony, [Multiresolution Analysis of Incomplete Rankings](https://arxiv.org/abs/1403.1994).
- Sibony, Clémençon and Jakubowicz, [A Multiresolution Analysis Framework for the Statistical Analysis of Incomplete Rankings](https://arxiv.org/abs/1601.00399).
- Hanlon and Hersh, [A Hodge Decomposition for the Complex of Injective Words](https://arxiv.org/abs/math/0311268).
- Mallahi-Karai and Salamat, [On the Dimension of the Best-Worst Choice Polytope](https://arxiv.org/abs/2608.25558).

The standalone generator kernel.py constructs every free direction using exact rational Gaussian elimination. Its built-in audit expands the bracket expressions, checks all primitive deletion and endpoint formulas through seven items, rebuilds a general integer test law using the successive projections, generates the full predicted number of nonzero directions, and independently evaluates a deterministic mixture on all menus. The exhaustive part concerns the primitive basis, its exact local relations, and generation of the global directions. The all-size statements follow from the proofs above. FiveItems.lean checks the concrete four-versus-four example on five items. FourKernel.lean proves the four-item real kernel characterization and the sharp eleven-support identification theorem.
