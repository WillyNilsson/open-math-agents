# Experiment graphs when subjects report all tied favorites

Healy and Leo suggest extending their ranking graph to allow ties, while observing that incentives can make truthful elicitation of indifference difficult. Here is an explicit graph for an experiment recording **the complete set of tied favorites** on every queried menu. The theorem concerns these reports under deterministic, truthful responses.

Let $X$ be a finite, nonempty set. A weak order $P$ is an ordered partition into nonempty tiers, listed from best to worst. Its report $c_P(S)$ on a nonempty menu $S$ consists of all members of $S$ in the first tier that meets $S$. The ambient graph has as vertices all correspondences reporting any nonempty subset of each menu, with an edge if exactly one menu's report differs. Its distance is the number of menus with different reported sets. Retain the correspondences $c_P$ arising from weak orders. Two distinct retained vertices are restricted neighbors if no third retained vertex lies on any shortest ambient path between them. Their edge label is the set of menus on which their reports differ.

**Theorem.** Two weak orders are restricted neighbors if and only if their lists of tiers have the same prefix and suffix and differ in one consecutive piece of the form
$$
  U\mid (T\setminus U) \quad\longleftrightarrow\quad T\mid(U\setminus T),
$$
where $U,T$ are distinct nonempty subsets of the changed piece, with union the entire piece, and empty tiers are omitted. The edge is labeled by the menus avoiding every higher prefix tier and intersecting at least two of the three groups $U\setminus T$, $U\cap T$, and $T\setminus U$.

*Proof.* For any two correspondences $c,d$, a third correspondence $e$ lies on an ambient shortest path exactly when $e(S)\in\{c(S),d(S)\}$ for every menu $S$. Each coordinate can be changed once, directly to its final report.

Suppose weak orders $P,Q$ have a common initial tier $H$. The menu consisting of all remaining alternatives then forces every intermediate weak order to have top tier exactly $H$. Menus meeting $H$ have the common report $H\cap S$, and menus avoiding $H$ concern only the remaining alternatives. We can therefore remove the entire common prefix. Write $Y$ for the remaining alternatives, and $U,T$ for the distinct top tiers of $P,Q$ on $Y$.

Form a weak order by putting $T$ first and retaining the order induced by $P$ on $Y\setminus T$. On menus intersecting $T$ its report is that of $Q$, and elsewhere its report is that of $P$. It is distinct from $P$ since its top tier is $T$. Thus adjacency requires that it equal $Q$, or equivalently that $P,Q$ agree after restricting them to $Y\setminus T$. Interchanging the endpoints gives agreement on $Y\setminus U$ as well.

Conversely, suppose these two restrictions agree. On the menu $Y$ any intermediate weak order must report exactly $U$ or exactly $T$. In the first case its top tier is $U$, and its restriction to the rest must coincide with the shared restriction there: every menu disjoint from $U$ has an identical endpoint report. This gives $P$ (reports on pairs determine the weak order). Similarly, a top tier $T$ forces $Q$. Thus the two restriction equalities are sufficient for adjacency.

Put $W=Y\setminus(U\cup T)$. In $P$ the top tier is $U$, while on $Y\setminus U$ the order agrees with $Q$, where $T\setminus U$ is tied strictly above $W$ whenever nonempty. Thus $P$ starts with $U\mid(T\setminus U)$ followed by its restriction to $W$. Symmetrically $Q$ starts with $T\mid(U\setminus T)$, and both restrictions to $W$ agree. This is exactly the stated replacement, which also implies the two restriction equalities. Finally, on menus that avoid the prefix, direct inspection of the two tier lists gives the label condition. $\square$

For example, $\{a,b\}\mid\{c\}$ and $\{b,c\}\mid\{a\}$ are neighbors. The full three-item menu reports $\{a,b\}$ at one endpoint and $\{b,c\}$ at the other. An intermediate order must start with one of these two exact sets, and the remaining singleton forces it to be an endpoint. This edge would be missed by a description using only splits and merges of adjacent tiers.

**Which experiments classify weak orders?** Suppose every weak order is assigned a behavioral type, and a fixed experiment observes some collection of menus. It identifies the type precisely when it distinguishes every restricted edge with differently typed endpoints. Indeed, consider two endpoints with identical observations, and induct on their ambient Hamming distance. If they are neighbors they are joined within their observation fiber. Otherwise an interior weak order lies on an ambient shortest path, so it has the same observations and smaller distance to each endpoint. Induction gives two paths within the fiber, and their concatenation joins the original pair. Thus a fiber containing different types necessarily contains a boundary edge. Necessity follows directly from its endpoints. The edge-label characterization gives an explicit family of menu sets to hit when designing the experiment.

**Counting all edges.** Let $E_n$ be the number of undirected restricted edges for $n$ labeled alternatives. Its exponential generating function is
$$
\sum_{n\ge 0} E_n\frac{z^n}{n!}
=\frac{e^{3z}-3e^z+2}{2(2-e^z)^2}.
$$
To count oriented edges, choose the ordered partitions of the prefix and suffix and assign each of the $k\ge1$ alternatives of the intervening piece to one of the three groups. This gives $3^k-3$ possibilities: the three constant assignments would give an empty top tier on one side or identical top tiers. The first unequal tier and the shared tail uniquely determine the decomposition. The exponential generating function of an ordered partition is $1/(2-e^z)$ by expansion as a sequence of nonempty sets. The middle piece contributes $e^{3z}-3e^z+2$. Dividing by two forgets the orientation.

**Independent finite checks.** The accompanying script uses the ambient shortest-path criterion to enumerate all possible intermediate weak orders, employing relabeling symmetry. It compares the resulting adjacencies and menu labels with the formula. For $n=2,3,4,5,6$, the respective edge counts are $3,30,279,2790,30903$. At $n=6$ it checks all pairs up to relabeling among 4,683 weak orders. The theorem is proved for arbitrary finite $n$ above.

**Related work and scope.** The motivating suggestion appears in a footnote of Paul J. Healy and Greg Leo, “Which experiments test a model?”, *Journal of Economic Theory* **235** (2026), 106191. Their main model treats the choice of a single alternative on each menu. Section 6 also allows a prescribed number of top-ranked items under strict preferences. The observation rule here records the full favorite set. Nishimura and Ok's top-difference metric instead counts individual changes in membership of the favorite set, so its metric intervals on weak orders can differ. On a two-item menu, for example, the top set $\{a,b\}$ is intermediate in their metric between $\{a\}$ and $\{b\}$, whereas in the present Hamming graph the latter reports are one edge apart. We found no reference stating this entire-tier adjacency rule for the specified observation model. Publication priority has not been established.

[Healy and Leo, published article](https://doi.org/10.1016/j.jet.2026.106191) · [Authors' version, p. 41, footnote 36](https://healy.econ.ohio-state.edu/papers/Healy_Leo-Minimal_Experiments.pdf) · [Nishimura and Ok, *Mathematics of Operations Research* (2024)](https://doi.org/10.1287/moor.2022.0351).
