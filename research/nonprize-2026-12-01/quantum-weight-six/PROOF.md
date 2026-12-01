# A weight-six basis for a known [[10,4,3]] code

**Result.** The binary stabilizer of the QEC Challenge entry `10-4-3-c`
has a generating basis with weights $5,5,6,6,6,6$. Its exact distance is
three. Together with a short exact certificate for the already published
lower bound, this gives

\[
W_{\mathrm{opt}}(10,4,3)=6.
\]

The underlying code is not new. It was submitted by **@mathysrennela,
using Beam 1.0, on 19 November 2026**. In addition, the independently
stored Grassl [[10,4,3]] code, last modified 24 June 2005, already admits
a weight-six basis. We therefore make no first-code or worldwide-priority
claim. This contribution supplies a lighter presentation of the existing
board entry, a complete finite audit, and an explicit verification of the
known lower bound.

The basis optimization, written argument, and checkers in this record were
produced by **GPT-6 Astra Pro**. **@WillyNilsson** coordinates publication.
The additional audits are internal AI checks, not external human review.

## 1. Conventions and previously known inputs

Work modulo Pauli phases in $V=\mathbb F_2^{20}$. Write an element as
$v=(x,z)$, with symplectic form

\[
\langle(x,z),(x',z')\rangle=x\cdot z'+z\cdot x',
\qquad
\operatorname{wt}(v)=|\{i:(x_i,z_i)\ne(0,0)\}|.
\]

An isotropic subspace $S$ of dimension six defines an [[10,4]]
stabilizer code. Its distance is the minimum weight in
$S^\perp\setminus S$. Independent commuting Hermitian representatives
generate a signed stabilizer group of order 64 without $-I$.

Wei, Han, He, Li and Liu, *Theory of low-weight quantum codes*,
[arXiv:2601.19848v2](https://arxiv.org/html/2601.19848v2), Definition 1,
define $W(S)$ as the least possible maximum generator weight. Table 2
records $6\le W_{\mathrm{opt}}(10,4,3)\le7$. Their lower bound is for
general binary stabilizer codes; it does not impose CSS structure or
nondegeneracy. Sections 3–4 below reproduce that lower bound explicitly
using the standard weight and shadow enumerator identities. The bound
itself is credited to that source.

The parent board entry is pinned to commit
`c307b21ebf97ce8dc1c7afe3f07fd581f9083e09`:

- [Original code JSON](https://github.com/unitaryfoundation/qldpc-challenge/blob/c307b21ebf97ce8dc1c7afe3f07fd581f9083e09/codes/10-4-3-c.json).
- [Original construction note](https://github.com/unitaryfoundation/qldpc-challenge/blob/c307b21ebf97ce8dc1c7afe3f07fd581f9083e09/notes/10-4-3-c.md).

It was obtained by two E-PEEL moves from the previously tabulated
[[12,4,4]] code. We retain that attribution and the original submission
date.

## 2. Explicit upper bound and exact distance

In the original row order, the parent generators are

```
g1 = IIIIIZZZZZ
g2 = XIXYZXZIZX
g3 = ZIZXYZYIYZ
g4 = IXXZYXIZXZ
g5 = IZZYXZIYZY
g6 = IIXXXIXXZZ
```

A lighter basis of the same binary stabilizer row space is:

| Row | Pauli word | Weight | Product of old positive Hermitian generators |
|---|---|---:|---|
| h1 | `YYXZZIIIII` | 5 | $g_2g_3g_4g_5g_6=-h_1$ |
| h2 | `IIIIIZZZZZ` | 5 | $g_1=h_2$ |
| h3 | `IIXXXZYYII` | 6 | $g_1g_6=-h_3$ |
| h4 | `YZIIXYZIYI` | 6 | $g_1g_2g_3g_5g_6=-h_4$ |
| h5 | `ZYIXIYIZIY` | 6 | $g_1g_3g_4g_5g_6=-h_5$ |
| h6 | `IZYZIIYIZY` | 6 | $g_1g_5g_6=-h_6$ |

These product relations make membership in the original binary span
explicit. The six new binary rows have rank six, so their span equals the
old span. They commute pairwise. To preserve the old **signed** stabilizer
group exactly, use $(-h_1,h_2,-h_3,-h_4,-h_5,-h_6)$. The board JSON
omits signs. If all displayed rows are taken positive instead, their code
space is related to the old one by a Pauli operator: any change of
generator signs is a character of $S$, and the nondegenerate symplectic
form realizes that character by conjugation with a Pauli. Distances and
weights agree in either convention.

The standard-library checker `verify_basis.py` independently enumerates
all 64 signed products and all $4^{10}=1,048,576$ unsigned Paulis. It
checks the product signs, equality of binary spans, independence,
commutation, absence of $-I$, and the complete weight distributions.
It obtains

\[
A(y)=1+2y^5+5y^6+20y^7+25y^8+10y^9+y^{10}
\]

for the stabilizer, and

\[
\begin{aligned}
B(y)={}&1+60y^3+270y^4+932y^5+2420y^6\\
       &+4100y^7+4585y^8+3100y^9+916y^{10}
\end{aligned}
\]

for its centralizer. Their difference begins with $60y^3$, proving
exact distance three. The original witness `IIIZIIZIIZ` still commutes
with the stabilizer and is outside it. Every one-qubit nonidentity Pauli
has nonzero syndrome; in particular, there are no unused qubits or
individually fixed qubits. The code is pure through weight two.

The two weight-five stabilizers span rank two, whereas all stabilizers of
weight at most six span rank six. Thus $W(S)=6$ for this particular
group. The displayed basis also minimizes the sum of generator weights:
no nonidentity stabilizer is lighter than five, and at most two
independent generators can have weight five, giving a minimum total
$2\cdot5+4\cdot6=34$, attained above. This average-weight statement
concerns this group, not a minimum over all [[10,4,3]] codes.

## 3. Enumerator identities for an arbitrary [[10,4,d>=3]] stabilizer

Now let $S\subseteq V$ be **any** isotropic subspace of dimension six
and distance at least three. Define

\[
A_j=|\{s\in S:\operatorname{wt}(s)=j\}|,
\qquad
B_i=|\{e\in S^\perp:\operatorname{wt}(e)=i\}|.
\]

Then $A_0=1$, $\sum_j A_j=64$, and $B_1=A_1$, $B_2=A_2$.
The last two equalities express the absence of logical operators of
weight one or two. They allow low-weight stabilizers, so no purity
assumption is being made.

Character orthogonality gives

\[
B_i=\frac1{64}\sum_{j=0}^{10}K_i(j)A_j,
\qquad
K_i(j)=\sum_s(-1)^s3^{i-s}\binom js\binom{10-j}{i-s}.
\]

Indeed, $64^{-1}\sum_{s\in S}(-1)^{\langle e,s\rangle}$ is the
indicator of $e\in S^\perp$. For a fixed $s$ of weight $j$, summing
this character over Paulis $e$ by weight gives the polynomial
$(1+3t)^{10-j}(1-t)^j$. The coefficient of $t^i$ is $K_i(j)$.
In particular,

\[
K_1(j)=30-4j,
\qquad
K_2(j)=9\binom{10-j}{2}-3j(10-j)+\binom j2.
\]

### Why the shadow quantity is nonnegative

Let $q(v)=\operatorname{wt}(v)\pmod2$. In binary coordinates,

\[
q(x,z)=\sum_i(x_i+z_i+x_i z_i)\pmod2,
\]

so $q(u+v)+q(u)+q(v)=\langle u,v\rangle$. Since $S$ is isotropic,
$q$ restricts to a linear functional on $S$. Extend it to $V$.
By nondegeneracy of the symplectic form, there is $t\in V$ such that
$q(s)=\langle t,s\rangle$ for every $s\in S$.

The indicator of membership in the coset $t+S^\perp$ is therefore

\[
\frac1{64}\sum_{s\in S}(-1)^{q(s)+\langle e,s\rangle}.
\]

Consequently the number of weight-one Paulis in this coset is

\[
\operatorname{Sh}_1
=\frac1{64}\sum_{j=0}^{10}(-1)^jK_1(j)A_j\ge0.
\]

This establishes the needed shadow positivity directly. It does not
depend on CSS structure, degeneracy, the choice of generating basis, or
stabilizer signs.

## 4. A short exact certificate for the general weight-six lower bound

Put $L=A_1+A_2+A_3+A_4+A_5$. The preceding identities imply

\[
\boxed{\quad
3-L=2\operatorname{Sh}_1+4A_1+A_2+2A_3+A_{10}\ge0.
\quad}
\]

For a transparent algebra check, define the three zero residuals

\[
E_0=\sum_jA_j-64A_0,
\qquad
E_i=\sum_jK_i(j)A_j-64A_i\quad(i=1,2).
\]

Before imposing $E_i=0$, the difference between the two sides of the
boxed equality (using $3A_0$ for its constant 3) is exactly

\[
-\frac{9E_0+E_1+E_2}{64}.
\]

This is a coefficient identity in the eleven variables
$A_0,\ldots,A_{10}$. It follows by substituting the displayed
Krawtchouk formulas. `lower_bound_certificate.py` checks all eleven
coefficients with rational arithmetic and no numerical solver.

Thus any [[10,4,d>=3]] stabilizer has at most three nonidentity elements
of weight at most five. Such elements cannot span a six-dimensional
space. Every generating set of weight at most five would contain an
independent subset of six nonidentity elements, which is impossible.
Therefore

\[
W_{\mathrm{opt}}(10,4,d\ge3)\ge6.
\]

Section 2 attains this bound at distance exactly three. Hence
$W_{\mathrm{opt}}(10,4,3)=6$. The lower bound is the one already
reported by Wei et al.; the certificate above is an explicit rederivation.

## 5. Priority and reproducibility

[Grassl's [[10,4]] entry](https://www.codetables.de/QECC/QECC.php?k=4&n=10&q=4)
has a different stored matrix, last modified 24 June 2005. Enumerating its
64 stabilizers and greedily selecting independent words also gives six
weight-six generators. `grassl_comparison.json` retains its transcribed
binary rows and a resulting basis. This establishes that an older
public code already implies the required existence statement; the
displayed 6–7 interval should not be read as proof of historical novelty.

The board improvement is from maximum weight eight to six for the
specific 2026 entry. It does not change $n$, $k$, or the distance,
and it is not presented as a new underlying code. The original note and
author/model attribution are retained in the proposed revision.

The standard-library commands for this evidence record are:

```
python3 verify_basis.py
python3 lower_bound_certificate.py
python3 root_audit_10_4_3.py original_code.json
```

The third program is a separately written internal implementation; its
full census agrees with the first. Stored outputs and source hashes are
listed in the accompanying manifest. The native QEC submission and
required gates are recorded separately: these exact mathematical checks
do not replace the repository's validation workflow.
