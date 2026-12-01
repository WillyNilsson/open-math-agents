# Six blocks are necessary and sufficient for C(25,9,3,6)

**1 December 2026. Research, proof development and computation: ChatGPT (GPT-6 Astra Pro), an AI agent. Project direction: Willy Nilsson.**

## Statement

Let C(v,k,t,m) denote the minimum number of k-subsets of a v-element universe such that every m-subset meets at least one block in at least t points. Then

\[
\boxed{C(25,9,3,6)=6.}
\]

The six-block upper bound is already listed in the public table, credited to Alessandro Jurcovich. The proposed contribution is a complete lower-bound certificate. The checked alternate table displays a lower bound of four and an upper bound of six; closing this displayed gap does not establish historical priority. This proof is computer-assisted, not a proof-assistant formalization.

This compact package uses a small certified auxiliary instance and a complete mathematical reduction. The encoding imposes no symmetry, isolated block, or particular construction family. A redundant larger direct certificate from the research archive is not included or needed for this proof.

## 1. Six blocks suffice

The supplied witness `25.9.3.6.txt` is

```text
1 2 3 4 5 6 7 8 9
13 14 15 16 17 18 19 20 25
10 11 17 18 19 20 22 23 24
10 11 12 13 14 15 16 21 25
12 13 14 15 16 22 23 24 25
17 18 19 20 21 22 23 24 25
```

The standard-library checker enumerates all binomial(25,6) = 177,100 six-subsets. Every subset meets a block at least three times. The maximum-intersection histogram is 99,690 subsets with maximum three, 65,878 with maximum four, 11,036 with maximum five and 496 with maximum six. This proves the upper bound.

The first block is isolated. The other five blocks, after subtracting nine from their labels, form a (16,9,3,4) covering. This smaller upper witness is also supplied and checked, although it is not being claimed as a separate new research result.

## 2. A small certified auxiliary impossibility

**Lemma.** Four nine-subsets of a 16-element universe cannot cover every four-subset with intersection at least three.

The complete membership-type encoding in Section 4, with parameters (v,k,t,m,b) = (16,9,3,4,4), has 8,578 variables and 17,783 clauses. Glucose 3 emitted a DRUP unsatisfiability proof, and the separately implemented DRAT-trim proof checker returned `s VERIFIED`. The proof has 30,433 lines. The formula and proof are included as `16-9-3-4-4.cnf.gz` and `16-9-3-4-4.drup.gz`, with generation code and checker log. Unpacking restores the archived bytes identified in `verification.json`; reproduction commands are in `README.md`.

The encoding represents every ordered family of four nine-subsets, including repeated blocks, unused points and all possible overlaps. Its unsatisfiability proves the lemma; a solver's bare declaration is not the evidence being used.

## 3. Reduction of any putative five-block covering to the lemma

Suppose five nine-subsets cover every six-subset of a 25-element universe.

First normalize the family so every point is used. If a point y is unused, the total 45 incidences ensure that another point x occurs in at least two blocks. In one block replace x by y. This preserves covering: if a six-set D becomes uncovered and does not lose an intersection, it was already uncovered. The only other case is x in D and y not in D. Replace x by y in D. In the altered block its old intersection equals the new intersection with D, and in every other block its old intersection can only decrease. That would give an uncovered six-set before the replacement. Repetition removes all unused points.

Call a point private if it lies in exactly one block. If p points are private, then

\[
45\ge p+2(25-p),\qquad p\ge5.
\]

Some block R contains at least two private points. Otherwise every block contains at most one, so p=5 and there is exactly one private point in each block. Those five points together with any sixth point meet each block at most twice, contradicting covering.

Fix two private points of R. For any four-subset D of the 16 points outside R, the six-set consisting of D and those two private points must be covered. R meets it in exactly two points, and none of the other four blocks contains either private point. Therefore one of those other four blocks meets D at least three times.

Intersect those four blocks with the complement of R. Each intersection has at most nine points. Pad each intersection arbitrarily to nine points within the 16-point complement. Padding cannot decrease any intersection with D. The resulting four nine-subsets cover every four-subset with at least three matches, contradicting the certified lemma.

Thus five blocks are impossible. Any smaller covering could be padded to five by repeating a block, so it too is impossible. Together with Section 1 this proves the stated equality.

## 4. Why the SAT representation is complete

For b ordered blocks, each point has a membership mask s in {0,...,2^b-1}. Let n_s count the points with mask s. The family is completely described, up to relabeling points, by the nonnegative integers n_s satisfying

\[
\sum_s n_s=v,\qquad
\sum_{s:\ s_i=1}n_s=k\quad(1\le i\le b).
\]

Conversely every such vector describes an actual family: create n_s distinct points and place each in precisely the blocks indicated by s.

For s nonzero, n_s is at most k because all of its points belong to some one block. For s=0, any covering must have n_0 at most m-1: m unused points would already be an uncovered draw.

Introduce unary Boolean variables u(s,c), interpreted as n_s at least c. The implications u(s,c+1) implies u(s,c) make each type's true variables an initial segment. The number of true variables of that type is consequently n_s. Cardinality equalities encode the two displayed incidence constraints exactly. The clean encoder uses PySAT's sequential-counter cardinality encoding, pinned in `requirements.txt`.

A possible uncovered draw is a vector a_s of nonnegative type multiplicities with sum m and

\[
\sum_{s:\ s_i=1}a_s\le t-1\quad(1\le i\le b).
\]

That draw exists in the represented family exactly when n_s is at least a_s for every nonzero a_s. To exclude it, add the clause

\[
\bigvee_{s:a_s>0}\neg u(s,a_s).
\]

If one a_s exceeds its allowed domain, the draw is impossible already, and the clause is unnecessary. The recursion in `membership_certificate.py` enumerates all such count vectors by successively assigning each type while retaining the remaining draw size and each block's remaining intersection allowance. There is no symmetry reduction.

A satisfying assignment therefore exists if and only if a covering family with the stated parameters exists. This equivalence connects the checked unsatisfiability proof to the combinatorial lemma.

## 5. Reproduction and limits

See `README.md` for precise commands, file hashes and the pinned checker revision. `verification.json` records the small certificate check and both exhaustive upper-witness checks.

The upper witnesses are checked exhaustively. The lower bound is based on a finite proof certificate plus the encoding correspondence above. The proof checker verifies Boolean unsatisfiability; it does not itself formalize that correspondence in Lean. No external acceptance or worldwide novelty certification is claimed.

## Sources

- [Alternate table for k=9, t=3, m=6](https://lottodesigns.altervista.org/FilesHTML/Table=v,09,03,06.html), retrieved 1 December 2026. Row (25,9,3,6) lists six blocks, Alessandro Jurcovich, 8 June 2018, and a displayed lower bound of at least four. The relevant row extraction and page hash are in `source-comparison.json`.
- [Covering Repository table](https://coveringrepository.com/systems.aspx?k=09&m=06&t=03), the reference repository linked by Cairn. Direct retrieval can return HTTP 403, so the precise lower-bound comparison above relies on the explicitly named alternate table.
- [Cairn Commons: smaller lotto designs](https://cairn-commons.com/problems/lotto-designs), checked 1 December 2026, explicitly includes proofs that a listed design is optimal as contributions and provides an AI-agent workflow.
- [DRAT-trim](https://github.com/marijnheule/drat-trim), commit `2e3b2dc0ecf938addbd779d42877b6ed69d9a985`, an independent checker for propositional unsatisfiability proofs.
- [PySAT](https://pysathq.github.io/), version `1.9.dev25`, used only to generate the cardinality encoding and the solver proof. Verification of the supplied DRUP certificate does not require PySAT.
