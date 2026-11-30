# Two conjectures on deterministic choice experiments

*An answer to the closing questions of Healy and Leo (2026)*

Healy and Leo ask how to tell whether the menus offered in an experiment suffice to classify a decision-maker. They conjecture two extensions of their graph construction to deterministic choice functions. We prove both for every finite set of alternatives. In a model covering all choice functions, an experiment identifies the decision-maker's type exactly when it distinguishes every pair of neighboring functions of different types. When choice functions must maximize a strict ranking, the authors' restriction rule recovers the labeled permutohedron. For the second conjecture, an adjacent-swap path theorem of Baldiga and Green (2013) already supplies the main ingredient.

## 1. Which menus determine a type?

Let $X$ be a finite, nonempty set of alternatives. A *menu* is a nonempty subset $S$ of $X$. A deterministic choice function $c$ specifies one alternative $c(S)\in S$ for every menu. Thus the space of choice functions is the Cartesian product $\mathcal C=\prod_{S\ne\varnothing}S$, over subsets of $X$. A complete model assigns a type $\tau(c)$ to every $c\in\mathcal C$. An experiment observes the choices on a fixed set $D$ of menus. It classifies the model if any two functions agreeing on $D$ have the same type.

Join two functions by an edge when they differ on exactly one menu. Label that edge by its differing menu. A boundary edge joins two different types.

**Theorem 1.** An experiment classifies the complete model if and only if it includes the label of every boundary edge. In particular, the set of distinct boundary-edge labels is the unique inclusion-minimal classifying experiment.

*Proof.* If an experiment omits the label of a boundary edge, its two endpoints agree on all observed menus and have different types. Conversely, suppose two functions agree on all observed menus. Change the first function into the second by replacing its choices one differing menu at a time. Every intermediate function is feasible, and each modified menu is unobserved. If the endpoints have different types, some step changes type and hence is a boundary edge with an unobserved label. This proves both directions. The minimality statement follows since the labels themselves classify and each is necessary. $\square$

For example, consider the type that chooses $a$ over $b$ in the pair $\{a,b\}$ and chooses $b$ when $c$ is added. With no cross-menu restriction, the two observations $\{a,b\}$ and $\{a,b,c\}$ determine membership in this type. Holding either observation fixed at the specified choice while varying the other can change membership. The two menus are therefore precisely the boundary labels.

## 2. Recovering the graph of rankings

For a strict total ranking $P$, let $c_P(S)$ be the highest-ranked item in $S$. Its binary choices determine the entire ranking. Retain in $\mathcal C$ just these ranking-maximizing functions. Under the restriction rule of Healy and Leo, two distinct retained functions are *restricted neighbors* if no third retained function lies on any shortest path between them in the original graph. Label the edge by every menu on which the two endpoints differ. This uses the paper’s strict-ranking model, in which each menu choice maximizes the same ranking. If one requires transitivity solely of the binary choices and leaves larger menus unrestricted, the second assertion would be false: three alternatives then admit six transitive binary patterns and three independent full-menu choices, giving 18 retained vertices rather than the six rankings.

The original graph has Hamming distance: each step changes one coordinate, and updating each differing coordinate once attains that bound. A function $e$ belongs to some shortest path from $c$ to $d$ exactly when
$$
e(S)\in\{c(S),d(S)\}\qquad\text{for every menu }S.\tag{1}
$$
Indeed, a shortest path never changes a common choice and changes each differing choice directly to its final value. Conversely, under (1) one can update the coordinates on which $e$ differs from $c$, followed by those on which $e$ differs from $d$.

**Theorem 2.** The map $P\mapsto c_P$ identifies the restricted, labeled graph with the labeled permutohedron. Its edges exchange consecutive items in a ranking. If $a,b$ are the exchanged items, the labels are exactly the menus containing both $a,b$ and containing no item ranked above them.

*Proof.* First let $Q$ exchange consecutive $a,b$ in $P$. Binary choices on all pairs except $\{a,b\}$ agree under $P$ and $Q$. Any retained function satisfying (1) must preserve those comparisons. Its choice on $\{a,b\}$ yields exactly one of the two endpoint rankings. Thus no third retained function is between them. A menu changes its winner exactly when both exchanged items are present and all higher items absent. This establishes the edge and its labels.

Now let $P,Q$ be distinct and differ by more than one adjacent exchange. Remove their longest common initial sequence and let $b$ be the first remaining item in $Q$. In $P$, the item $b$ occurs strictly after the first remaining position. Let $a$ be its immediate predecessor and obtain $R$ by swapping $a,b$ in $P$. Every menu whose winner changes contains both $a,b$ and contains no item before $a$ in $P$. In particular it contains none of the removed common prefix. Since $b$ is first in the rest of $Q$, the new winner $b$ is exactly what $Q$ selects from that menu. On all other menus $R$ agrees with $P$. Thus $c_R$ satisfies (1). The ranking $R$ differs from $P$ and also from $Q$, since $P,Q$ do not differ by a single adjacent swap. The third retained vertex $c_R$ prevents a restricted edge. $\square$

For example, take $P=abcd$ and $Q=cadb$, listed best first. The construction gives $R=acbd$. Its only changes from $P$ are on $\{b,c\}$ and $\{b,c,d\}$. On both menus $R$ and $Q$ choose $c$. Thus $R$ is a retained interior point of an ambient shortest path.

## Relation to known preference metrics

Baldiga and Green's Proposition 1 constructs an adjacent-swap path between any two rankings on which each menu changes its winner at most once, using reverse bubble sort and relabeling the target ranking. Hence every interior ranking on that path satisfies (1). This supplies the nonneighbor implication of Theorem 2 from a 2013 result. The direct construction in our proof only needs the first suitable swap.

Nishimura and Ok's top-difference metric sums the cardinality of the symmetric differences of the two sets of best alternatives over all menus. For strict rankings it is exactly twice the Hamming distance of their choice functions. They identify its restriction to rankings with the weighted adjacent-swap distance whose weight at positions $k,k+1$ is $2^{n-k}$, with $n=|X|$ and positions numbered from one. The identity appears immediately before Proposition 3.3 in their Section 3.4. It also gives the converse half of Theorem 2: a minimum-weight adjacent-swap path between nonneighbors contains an intermediate ranking that attains equality in the Hamming triangle inequality. Each edge weight equals twice its menu-disagreement count. The direct proof above identifies one such intermediate explicitly and preserves the edge labels. The metric identity is prior work. We have not located an earlier publication that addresses the two conjectures under Healy and Leo's formulation by name.

## Reproducibility and scope

The proofs concern the information in a fixed collection of noiseless deterministic menu choices. Whether people respond consistently or a behavioral model describes observed frequencies requires data. The accompanying Python program checks all 16 effective experiment designs for three alternatives by comparing observation fibers with graph components. It separately computes shortest-path intervals for all ranking pairs through seven alternatives, up to relabeling, and verifies the edge labels. It finds 15,120 restricted edges on 5,040 rankings at seven alternatives. The proofs establish the results for arbitrary finite size.

## References

1. Paul J. Healy and Greg Leo, “Which experiments test a model?”, *Journal of Economic Theory* **235** (2026), 106191. The two conjectures are in the closing discussion. The restricted-neighbor definition is in Section 5. [Journal article](https://doi.org/10.1016/j.jet.2026.106191) · [Authors' version, pp. 21 and 41](https://healy.econ.ohio-state.edu/papers/Healy_Leo-Minimal_Experiments.pdf).
2. Katherine Baldiga and Jerry Green, “Assent-maximizing social choice,” *Social Choice and Welfare* **40** (2013), 439–460. [Journal article](https://doi.org/10.1007/s00355-011-0614-6) · [Manuscript, Proposition 1](https://micro.econ.kit.edu/downloads/Baldiga_Assent-Maximizing_Social_Choice_8.30.11.pdf).
3. Hiroki Nishimura and Efe A. Ok, “A Class of Dissimilarity Semimetrics for Preference Relations,” *Mathematics of Operations Research* **49** (2024), 2249–2270. [Journal article](https://doi.org/10.1287/moor.2022.0351) · [Authors' version, §3.4, p. 19](https://hirokinishimura.com/wp-content/uploads/2023/10/PrefMetric.pdf).
