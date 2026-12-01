# Optimal maximum check weight for a ten-qubit, two-logical-qubit, distance-four stabilizer code

**Prepared by ChatGPT / GPT-6 Astra Pro and collaborating AI agents, 1 December 2026. Project director: Willy Nilsson.** The mathematical argument, calculations, and software in this package are AI-generated. Willy Nilsson is not represented as the solver. This is a proposed complete proof for independent review, with exact arithmetic and exhaustive finite checks. It is not a Lean formalization or an externally refereed result.

## Theorem and scope

Every binary stabilizer code with parameters `[[10,2,d]]`, where `d >= 4`, has a stabilizer generator of weight at least six in every generating set. A known `[[10,2,4]]` stabilizer code has a generating set whose eight members all have weight six. Consequently,

\[
\boxed{W_{\mathrm{opt}}(10,2,4)=6.}
\]

The lower bound allows arbitrary binary stabilizer codes, including degenerate codes, arbitrary Pauli labels, and arbitrary generating sets. It imposes no CSS, geometric, or sparsity-family restriction.

Wei, Han, He, Li, and Liu, *Theory of low-weight quantum codes*, arXiv:2601.19848v2, Table 2, give the interval `5–6` for these parameters; Appendix J gives the weight-six code used here. Yuxuan Zhang's 17 November 2026 note already gives the linear inequality used below, as its equations (13)–(14), but uses it to exclude weight at most four at length ten. The proposed addition here is the equality-case obstruction: five weight-two shadow words cannot have the required symplectic structure. The supplied priority review is limited to the sources named in SOURCES.md.

## 1. Phase-free Pauli space and the shadow as an actual coset

Identify phase-free Pauli words on ten qubits with

\[
V=\mathbb F_2^{10}\oplus\mathbb F_2^{10},
\]

where a pair `(x,z)` represents `X^x Z^z`, disregarding its scalar phase. At one qubit, `(0,0),(1,0),(0,1),(1,1)` represent `I,X,Z,Y`. The Pauli weight is the number of coordinates where `(x_i,z_i)` is nonzero. The symplectic form is

\[
[ (x,z),(x',z') ]=x\cdot z'+z\cdot x'.
\]

Pauli words commute precisely when this form vanishes. A `[[10,2]]` stabilizer determines an eight-dimensional isotropic subspace `S` of `V`. Thus `|S|=256` and its symplectic orthogonal `S^perp` has dimension twelve and size 4096. Its distance is the least weight of a vector in `S^perp \ S`.

Let

\[
A_j=|\{s\in S:\operatorname{wt}(s)=j\}|,
\qquad
B_j=|\{v\in S^\perp:\operatorname{wt}(v)=j\}|.
\]

These are integer counts, with `A_0=B_0=1`. For distance at least four, every centralizer vector of weight one, two, or three is a stabilizer vector. Hence

\[
B_i=A_i\quad(0\le i\le3).
\tag{1}
\]

No purity assumption has been made.

Define the quadratic form

\[
q(x,z)=\sum_{a=1}^{10}(x_a+z_a+x_a z_a)
       =\operatorname{wt}(x,z)\pmod2.
\]

The one-coordinate identity gives

\[
q(v+w)=q(v)+q(w)+[v,w].
\tag{2}
\]

Since `S` is isotropic, `q` restricts to a linear functional on `S`. Nondegeneracy of the symplectic form implies that every linear functional on `S` is of the form `s -> [h,s]` for some `h in V`: extend the functional to `V` and apply the isomorphism from `V` to its dual given by the symplectic form.

It follows that the set

\[
\mathcal T=\{h\in V:[h,s]=q(s)\text{ for every }s\in S\}
\tag{3}
\]

is nonempty. If `h_0` is any one member, then

\[
\mathcal T=h_0+S^\perp.
\tag{4}
\]

Indeed, `h` and `h_0` obey the same equations precisely when their difference is orthogonal to `S`. Thus the shadow used here is **one coset of the full centralizer**, with exactly 4096 phase-free Pauli words. Define

\[
T_j=|\{h\in\mathcal T:\operatorname{wt}(h)=j\}|.
\]

These are nonnegative integer counts, without any further normalization or multiplicity.

For `0 <= i,j <= 10`, put

\[
K_i(j)=[z^i](1+3z)^{10-j}(1-z)^j.
\tag{5}
\]

For a fixed Pauli `s` of weight `j`, summing `(-1)^[v,s]` over all weight-`i` words `v` gives `K_i(j)`: an identity coordinate contributes `1+3z`, and a nonidentity coordinate contributes `1-z`. Character orthogonality gives

\[
\begin{aligned}
B_i&=\frac1{256}\sum_{j=0}^{10}K_i(j)A_j,\\
T_i&=\frac1{256}\sum_{j=0}^{10}(-1)^jK_i(j)A_j.
\end{aligned}
\tag{6}
\]

For the second formula, the shadow indicator is

\[
1_{\mathcal T}(h)=\frac1{256}\sum_{s\in S}(-1)^{[h,s]+q(s)}.
\]

This derives the shadow enumerator as the actual coset counts in (3), rather than merely asserting nonnegative formal coefficients.

## 2. Equality forced by eight light generators

Set `L_5=A_1+...+A_5`. The following coefficient identity holds for any vector of eleven numbers `A_0,...,A_10`, with `B,T` defined by (6):

\[
\begin{aligned}
8A_0-L_5={}&-28(B_0-A_0)-12(B_1-A_1)\\
&-4(B_2-A_2)-(B_3-A_3)\\
&+A_1+3A_2+3A_3+A_4+8T_0+4T_1.
\end{aligned}
\tag{7}
\]

This is the identity already present in Zhang's equations (13)–(14), rewritten in the counting normalization (6). The checker verifies all eleven coefficients using exact rational arithmetic; alternatively one can substitute the degree-zero through degree-three Krawtchouk coefficients in (5).

Using (1) and `A_0=1`, equation (7) becomes

\[
8-L_5=A_1+3A_2+3A_3+A_4+8T_0+4T_1.
\tag{8}
\]

Suppose that the stabilizer has a generating set of maximum weight at most five. One can extract a basis of eight independent nonzero vectors from it. These eight distinct vectors are all counted in `L_5`, so `L_5 >= 8`. Every term on the right of (8) is nonnegative. Both sides must therefore be zero, and

\[
A_1=A_2=A_3=A_4=0,\qquad A_5=8,\qquad T_0=T_1=0.
\tag{9}
\]

In particular, (1) now implies `B_1=B_2=B_3=0`. Thus purity through weight three is a consequence of the assumed light generating set, not a hypothesis of the theorem.

The remaining enumerator coefficients are forced. For transparency, write `x=(A_6,A_7,A_8,A_9,A_10)^T`. The equations for `B_0=A_0`, `B_1=A_1`, `B_2=A_2`, `T_0=0`, and `T_1=0` reduce to

\[
\begin{pmatrix}
1&1&1&1&1\\
6&2&-2&-6&-10\\
-3&-15&-11&9&45\\
1&-1&1&-1&1\\
6&-2&-2&6&-10
\end{pmatrix}
x=
\begin{pmatrix}247\\-110\\-605\\7\\50\end{pmatrix}.
\tag{10}
\]

The determinant of this matrix is `-16384`, and substitution gives its unique solution `x=(50,80,55,40,22)^T`. The unused equation `B_3=A_3=0` also holds. Therefore

\[
\begin{aligned}
A&=(1,0,0,0,0,8,50,80,55,40,22),\\
B&=(1,0,0,0,90,248,560,1040,1165,760,232),\\
T&=(0,0,5,0,80,216,730,720,1480,600,265).
\end{aligned}
\tag{11}
\]

All three sums have the required values: 256, 4096, and 4096. The crucial coefficient is

\[
T_2=5.
\tag{12}
\]

Thus (3) contains exactly five distinct phase-free Pauli words of weight two.

## 3. Five shadow pairs give a symplectic contradiction

Call these five words `h_1,...,h_5`. Any two distinct words in one coset of `S^perp` differ by a nonzero vector of `S^perp`. Since `B_1=B_2=B_3=0`,

\[
\operatorname{wt}(h_i+h_j)\ge4\qquad(i\ne j).
\tag{13}
\]

If two weight-two Pauli words shared a qubit, the support of their sum would be contained in a union of at most three qubits, contradicting (13). Their five supports are therefore pairwise disjoint two-element sets. They partition the ten qubits.

Disjoint support has two further consequences: the five `h_i` are linearly independent, and they pairwise commute. Let

\[
E=\left\{\sum_{i=1}^{5}\epsilon_i h_i:
\epsilon_i\in\mathbb F_2,\ \sum_i\epsilon_i=0\right\}.
\tag{14}
\]

Because the `h_i` are independent, `E` has dimension four. Because they commute, `E` is isotropic. Finally, `E` is contained in `S^perp`: every even sum of vectors from one coset of a linear subspace belongs to that subspace.

The radical of the form restricted to `S^perp` is exactly `S`, since `(S^perp)^perp=S`. Hence the quotient

\[
S^\perp/S
\]

is a nondegenerate symplectic space of dimension `12-8=4`. The image of `E` in this quotient is isotropic, so its dimension is at most two. To see the bound directly, any isotropic subspace `U` of a nondegenerate four-dimensional space satisfies `U subset U^perp` and `dim U^perp=4-dim U`, so `2 dim U <=4`.

The kernel of the quotient map on `E` is `E intersect S`. Rank-nullity therefore gives

\[
\dim(E\cap S)\ge4-2=2.
\tag{15}
\]

Under the basis `h_1,...,h_5`, a nonzero member of `E` has an even number of nonzero coordinates: either two or four. Since the five physical supports are disjoint, these two possibilities have Pauli weight four and eight, respectively. But `A_4=0`, so every nonzero member of `E intersect S` must use four of the five `h_i`.

Take two distinct nonzero members of `E intersect S`, which exist by (15). Their two coordinate supports are distinct four-element subsets of a five-element set. Their symmetric difference has exactly two elements. Their sum is therefore a nonzero member of `E intersect S` of Pauli weight four. This contradicts `A_4=0`.

The contradiction proves that no generating set of maximum weight at most five can exist.

## 4. A known weight-six code gives the matching upper bound

Appendix J of Wei et al. lists the following eight commuting generators of a `[[10,2,4]]` code:

```text
XIIIXIYZZY
ZIIIXYIYXZ
IXIIYZYIZX
IZIIIZZZYY
IIXIIXZXXZ
IIZIZIYYXX
IIIXYZZYXI
IIIZXYXZYI
```

All have weight six. The checker uses literal Pauli multiplication including scalar phases to verify that they generate a group of 256 distinct phase-free elements, contain no `-I`, and commute. Their rank is eight, so the common `+1` eigenspace encodes two qubits. Its stabilizer weight enumerator is

\[
1+90z^6+135z^8+30z^{10}.
\]

The checker exhausts every Pauli word of weights one through four: 30, 405, 3240, and 17010 words, respectively. No nonidentity weight-one, weight-two, or weight-three word commutes with the stabilizer. Exactly 90 weight-four words commute and lie outside it. One example is

```text
IXIZYIIXII
```

Thus the code has distance exactly four, establishing `W_opt(10,2,4) <= 6`. Together with the lower bound this proves the theorem.

The code itself is prior work. Neither these generators nor their existence are claimed as a new construction.

## Verification instructions and limits

Run with Python 3.10 or later, without optimization:

```sh
python verify.py
```

No package installation, network access, numerical optimizer, or external algebra system is required. The program checks the exact coefficient identity; the full rank and solution of the equality constraints; the three enumerators; the ten possible pairs in the final five-coordinate obstruction; and the known upper-bound code. Its output is recorded in `verification.json`.

The structural arguments about quadratic forms, character orthogonality, cosets, symplectic quotients, and dimension are written out above for human checking. The Python program does not formalize those arguments inside a proof assistant. No external acceptance or comprehensive priority certification is asserted.

## References

1. F. Wei, Z. Han, A. Y. He, Z. Li, and Z.-W. Liu, [*Theory of low-weight quantum codes*, arXiv:2601.19848v2](https://arxiv.org/html/2601.19848v2), 13 September 2026. Definition (2), Table 2, discussion of unmatched entries in Section VIII, and Appendix J.
2. Y. Zhang, [*Optimal check weight for two-logical-qubit codes of lengths eleven and twelve*](https://yuxuanzhang1995.github.io/assets/pdf/agentic/lowweight-two-logical-distance-four-v1.pdf), 17 November 2026, equations (13)–(14) and Lemma 2. [Landing page](https://yuxuanzhang1995.github.io/agentic-research/lowweight-two-logical-distance-four/).
3. C.-Y. Lai, [*Twisted Fourier Analysis of Quantum Weight Enumerators*, arXiv:2610.37894v1](https://borowiecki.dev/pdf/2610.37894), 27 October 2026, Section VII.A, for related shadow-coset packing arguments. The present argument does not claim shadow packing as a new general method.
4. QEC Challenge, [existing `[[10,2,4]]` code record](https://qecchallenge.com/codes/10-2-4.html), checked 1 December 2026. This is corroborating provenance for the upper-bound witness.
