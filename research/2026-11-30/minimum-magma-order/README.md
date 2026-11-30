# The minimum finite order for magma law E12820

A nontrivial finite magma satisfies

$$
x=y\diamond ((x\diamond (x\diamond (z\diamond z)))\diamond y)
$$

at a minimum order of **26**. Vlad Tsyrklevich provided a table of that order on 29 November 2024 and reported an exhaustive search through order 13. The Equational Theories Project blueprint left the minimum open. The argument below supplies the lower bound. It applies also to the dual law E33419 by reversing the two arguments of the magma operation. These are two orientations of the same minimum-order question. [Tsyrklevich’s table](https://leanprover-community.github.io/archive/stream/458659-Equational/topic/Some.20results.20from.20order.205.html) · [Equational Theories Project, chapter 20](https://teorth.github.io/equational_theories/blueprint/order-5-austin-laws.html)

## What the identity forces

Write $L_y(u)=y\diamond u$, $R_y(u)=u\diamond y$, and $P_z(x)=x\diamond (x\diamond (z\diamond z))$. The law gives $L_y R_y P_z=\mathrm{id}$. All three functions are permutations on a finite nonempty magma. Fixing $y$ shows that $P_z=(L_y R_y)^{-1}$ is independent of $z$. Cancelling $L_x$ twice in $P_z(x)=P_w(x)$ shows that all squares equal one element $e$.

Put $P=P_z$ and $B=P^{-1}$. Then

$$
y\diamond (x\diamond y)=Bx,\qquad x\diamond x=e,\qquad x\diamond e=Bx,\qquad e\diamond x=x,
\qquad B(x\diamond (Bx))=x.
$$

The third identity follows by setting $y=x$ in the first. The fourth follows by setting $y=e$ and using that $B$ is onto. If $x\diamond y=d$, the first identity gives $y\diamond d=Bx$, then $d\diamond (Bx)=By$, then $(Bx)\diamond (By)=Bd$. Thus $B$ is an automorphism and $Be=e$.

Only $e$ can lie on a cycle of $B$ of length less than five. For a fixed point $Bx=x$, the identity $B(x\diamond (Bx))=x$ gives $x=e$. For $B^2x=x$, applying injectivity of $B$ gives $x\diamond (Bx)=Bx=e\diamond (Bx)$, hence $x=e$. For $B^3x=x$, the same identity gives $x\diamond (Bx)=B^2x$. Therefore

$$
 Bx=(Bx)\diamond (x\diamond (Bx))=(Bx)\diamond (B^2x)=B(x\diamond (Bx))=x.
$$

For $B^4x=x$, first $x\diamond (Bx)=B^3x$. Cycling this equality gives $(Bx)\diamond (B^3x)=Bx$ and $(B^3x)\diamond (Bx)=B^2x$. Applying $B^2$ to the former equality gives $(B^3x)\diamond (Bx)=B^3x$, so $B^2x=B^3x$ and again $x=e$.

## Counting the shortest cycles

Let $r$ be the shortest $B$-cycle length among the elements other than $e$, so $r\ge5$. Restrict to the fixed points of $B^r$. These form a submagma by the automorphism property. Both translations on the submagma are injective and hence bijective. Every nonidentity element in the submagma lies on a cycle of length exactly $r$, since its period divides $r$. Write $m$ for the number of these cycles. There are $1+mr$ elements.

Choose a phase $c(a)$ in $\mathbb Z/r$ on each nonidentity cycle with $c(Ba)=c(a)+1$. Consider all triples $(a,b,d)$ of nonidentity elements satisfying $a\diamond b=d$, up to simultaneously applying $B$. The quantities $2(c(b)-c(a))$, $2(c(d)-c(b))$, and $2(c(a)-c(d))$ are well-defined on these orbits and sum to zero on each orbit.

The sum of doubled phase differences over *all* ordered nonidentity pair-orbits is zero. Interchanging the two coordinates negates each difference, so the sum of undoubled differences equals its negative. Projecting triples to $(a,b)$ omits exactly the diagonal, because $a\diamond a=e$ and rows are injective. Projecting to $(b,d)$ again omits the diagonal, because $e\diamond b=b$ and columns are bijective. Projecting to $(d,a)$ omits the pairs $(Ba,a)$, because $a\diamond e=Ba$ and rows are bijective. There is one such pair-orbit per nonidentity cycle, with doubled difference $-2$. Summing the three quantities therefore gives $2m=0$ in $\mathbb Z/r$.

This divisibility also has a classical interpretation. Defining $a+b=(B^{-1}a)\diamond b$ gives a loop with identity $e$, left inverse $Bb$ for $b$, and the crossed-inverse identity $(Bb)+(a+b)=a$. Its left- and right-inverse permutations are inverses of each other and have the same cycle lengths. Artzy proved $r\mid 2m$ in the wider setting of weak-inverse loops. The doubled-phase count above gives a direct proof for this magma. [R. Artzy, *Inverse-cycles in weak-inverse loops* (1978)](https://doi.org/10.1090/S0002-9939-1978-0463340-4)

Suppose the whole magma has at most 25 elements. Then $mr\le24$ and $r\mid2m$. For $r\ge7$ we would have $m\ge4$, giving $mr\ge28$. For $r=5$, divisibility forces $m\ge5$, giving $mr\ge25$. Only $r=6,m=3$ remains. The submagma would have order 19.

## Excluding the 19-element case

Write $c$ for phase modulo 6. On the orbits of the nonidentity triples, $T(a,b,d)=(b,d,Ba)$ is well-defined and $T^3$ is the identity because the simultaneous application of $B$ preserves each orbit. A fixed orbit would give $b=B^ka$, $d=B^kb$, $Ba=B^kd$, hence $3k\equiv1\pmod6$, which is impossible. Thus $T$ partitions the triple-orbits into groups of three.

Assign each triple-orbit the weight $1+6(c(b)-c(a))\pmod9$. It is well-defined because $6\cdot6$ is divisible by 9. The three weights in any group sum to $3+6(c(Ba)-c(a))=0\pmod9$. But triples project bijectively to ordered pair-orbits off the diagonal. With three cycle labels and six phases there are $3^2\cdot 6-3=51$ such orbits. For each ordered pair of cycle labels the six phase differences run through 0 to 5. Removing the diagonal subtracts only zero differences. The total weight is consequently

$$
 51 + 6\cdot 9\cdot (0+1+2+3+4+5)\equiv6\pmod9.
$$

This contradiction excludes the last case and proves the lower bound. The published table gives the matching upper bound. In that table $e=0$ and the first column records $B$. It fixes 0 and has five cycles of length five, exactly the first cycle configuration that attains the bound.

## Machine verification

The release contains nine Lean modules. The final module proves the minimum as a statement about the set of all finite nontrivial orders, and also states the general lower bound for an arbitrary finite nontrivial type. In the formal proof, an explicit modular certificate excludes order 19. The handwritten argument above explains the same obstruction with triple-orbit weights. The witness file packs the published table into integers. The accompanying JSON file presents the same entries as a square table.

| Lean declaration | Statement |
|---|---|
| `Minimum12820.minimum12820` | 26 is the least order of a nontrivial finite magma satisfying E12820. |
| `Minimum12820.minimum33419` | 26 is the least order for its opposite law E33419. |
| `Minimum12820.lowerBound` | For every finite nontrivial type and operation satisfying E12820, the type has at least 26 elements. |

A checkout needs Python 3.9 or newer and Lean installed via [elan](https://github.com/leanprover/elan). The toolchain file selects Lean 4.33.1. The Lake manifest pins Mathlib at commit `0df444a360eaa60ab8c11dca51a86af692955474` and pins its dependencies. In the directory containing this README, run

```sh
lake exe cache get
python3 replay.py
```

The replay creates an empty temporary proof-output directory, compiles the nine modules in dependency order, and checks the axiom report of all three theorems. It accepts exactly `propext`, `Classical.choice`, and `Quot.sound`. A local check of the numerical data also compares all 676 JSON entries with their Lean encoding, evaluates E12820 on all 17,576 ordered triples, and checks all 6,859 cases in the modular obstruction.

For an offline replay with Mathlib already available at the pinned revision, use `python3 replay.py --dependencies-from /path/to/lake/project`. The script verifies the dependency revisions against the release manifest and uses only the dependency search paths from that project. To run just the independent numerical checks, use `python3 check_tables.py`. A conventional Lake build is also available with `lake build`.

The proof, formalization and replay scripts were prepared with OpenAI ChatGPT (GPT-6 Astra Pro). The order-26 model is Vlad Tsyrklevich's 2024 table. The independent finite checks and the Lean proof can be replayed from this directory.
