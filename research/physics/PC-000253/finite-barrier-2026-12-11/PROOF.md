# An exact four-face syndrome barrier on the 15-qubit tetrahedron

## Result and scope

For the specified 15-qubit tetrahedral gauge color code, start in the all-positive
Z-face gauge. Permit one physical Pauli X flip at each step, and stop at any
dressed logical X operator. The smallest possible peak number of negative
Z-face eigenvalues is exactly

\[
\boxed{B=4.}
\]

A three-step path proves the upper bound. A cut containing only five error
configurations proves the lower bound for **every** finite path, including
paths with repeated flips and paths to any allowed dressed endpoint.

This resolves the registered finite certificate milestone of
[PC-000253](https://openrsi.foundation/openrsi-physics/#commons/p/PC-253).
It does not determine the large-system finite-temperature retention time of
the noncommuting gauge color code Hamiltonian. The existing code geometry is
credited to the sources below; no claim of discovery of the code or of a new
self-correcting memory is made.

## 1. Public geometry and the exact objective

Daguerre and Kim list all 18 weight-four faces and four weight-eight cells in
Tables IV and V of [arXiv:2410.07327v3](https://arxiv.org/pdf/2410.07327v3),
pp. 4–5. The public paper uses these supports for a gauge-fixed Reed–Muller
code. Here the same face and cell supports specify the subsystem-code syndrome
problem in the registered milestone. All 18 face terms are counted: replacing
them by ten independent generators would change the objective.

There is a useful geometric coordinate system. Label each qubit by the
nonempty subset \(S\subseteq\{1,2,3,4\}\) of cells containing it. These are
exactly the 15 nonempty subsets. For a pair of different colors \(i,j\), the
three faces have the membership patterns

\[
(1,1),\qquad (1,0),\qquad (0,1)
\]

in those two colors. Each such face contains four vertices, giving
\(3\binom42=18\) faces in all. This is the four-cube subdivision of the
tetrahedron described geometrically in the
[qLDPC TetrahedralCode documentation](https://qldpc.readthedocs.io/_modules/qldpc/codes/quantum.html#TetrahedralCode).

An error configuration is a subset \(E\) of the qubits. Its syndrome height is

\[
w(E)=\sum_{f\text{ a face}}\bigl(|E\cap f|\bmod 2\bigr).
\]

A step replaces \(E\) by \(E\mathbin\triangle\{q\}\). The allowed endpoints are
the configurations satisfying

\[
|E|\equiv1\pmod2,
\qquad |E\cap c_i|\equiv0\pmod2\quad(i=1,2,3,4).
\tag{1}
\]

Thus the endpoint restores the cell stabilizers while changing the protected
logical bit. The objective is

\[
B=\min_{E_0=\varnothing,\ E_m\text{ satisfying }(1)}
\ \max_{0\le j\le m} w(E_j),
\]

where consecutive configurations differ on exactly one site.

For completeness, (1) is the full dressed logical coset, not just a selected
representative. Regard a binary support as a function on the nonzero elements
of \(\mathbb F_2^4\). The face supports span the ten functions \(x_i\) and
\(x_ix_j\), \(i<j\): an interior face is \(x_ix_j\), and adding it to a boundary
face gives \(x_i\). These ten functions are independent by evaluating first
on singletons and then on pairs. They all have even weight and even overlap
with each cell \(x_k\). The five constraints given by total parity and the
four cell parities are independent, so their common kernel has dimension
\(15-5=10\). It is therefore exactly the face span. The all-ones vector has
odd weight and even cell overlaps. Its coset by the face span is exactly (1),
and has \(2^{10}=1024\) elements.

## 2. A general first-exit certificate

Let a graph have a starting vertex \(s\), target set \(T\), and vertex height
\(w\). Suppose \(C\) contains \(s\), is disjoint from \(T\), and every neighbor
outside \(C\) of a vertex in \(C\) has height at least \(b\). Every finite path
from \(s\) to \(T\) has a first edge leaving \(C\). Its destination has height
at least \(b\), so the maximum height along that path is at least \(b\).

Consequently, a separating cut gives a lower bound, and any explicit path
gives an upper bound. When the bounds agree, these two finite objects certify
the exact optimum. The argument does not require the optimization algorithm
used to find the objects to be trusted.

## 3. The five-configuration cut

Choose

\[
C=\{\varnothing,\ \{\{1\}\},\ \{\{2\}\},\ \{\{3\}\},\ \{\{4\}\}\}.
\]

In words, it contains the empty error and the four single errors at the
tetrahedron's corners. None is a target: the empty configuration has even
weight, and a corner error violates the parity of its own cell.

A vertex belonging to \(k\) cells lies on

\[
d_k=\binom42-\binom{4-k}{2}
\]

faces. For \(k=1,2,3,4\), these numbers are respectively \(3,5,6,6\). A step
from the empty configuration to a state outside \(C\) therefore has height
at least five.

Now start at the corner error \(\{\{c\}\}\), and flip the vertex labelled by
\(S\), where \(|S|=k\). If \(S=\{c\}\), the step returns to the empty
configuration and stays in the cut. For every other vertex, the number of
faces shared with that corner is zero if \(c\notin S\), and \(4-k\) if
\(c\in S\). The new syndrome height is therefore

\[
w\bigl(\{\{c\},S\}\bigr)=
\begin{cases}
3+d_k,&c\notin S,\\
3+d_k-2(4-k),&c\in S.
\end{cases}
\]

The possibilities outside the cut are:

| Additional vertex | Height after the second flip |
|---|---:|
| Different corner | 6 |
| Edge midpoint incident to the corner | 4 |
| Edge midpoint not incident to the corner | 8 |
| Face center incident to the corner | 7 |
| Face center not incident to the corner | 9 |
| Tetrahedron center | 9 |

Every edge leaving the cut reaches height at least four. The first-exit
certificate proves \(B\ge4\).

## 4. A matching three-flip path

Take two colors \(a,b\), and flip, in order, the vertices

\[
\{a\},\qquad\{a,b\},\qquad\{b\}.
\]

The successive heights are \(0,3,4,3\). After all three flips, each of cells
\(a\) and \(b\) contains exactly two flipped vertices, and the other cells
contain none. The final weight is three. Thus the endpoint satisfies (1),
and the path proves \(B\le4\).

In the paper's numbering this path is \(X_1,X_2,X_3\). With site \(q\)
represented by binary bit \(q-1\), its masks are \(0,1,3,7\). The cut is

\[
\{0,1,4,16,16384\},
\]

corresponding to corners numbered \(1,3,5,15\). Combining the upper and lower
bounds gives the claimed exact value.

## 5. Reproduction, normalization, and limits

The submitted `certificate.json` contains only the three flip labels and five
cut masks. The unchanged released Python checker certifies lower and upper
bounds both equal to four, improving its recorded lower bound of three.
Its local verdict is `valid: true`, level `A`, milestone `L3`, score `4`.
The command, source hashes and raw verdict are recorded in
`checker_run_receipt.json`, `checker_stdout.txt`, and `checker_verdict.json`.
This is a local checker result; any Commons maintainer or expert acceptance
is a separate step.

Our own implementation reconstructs the geometry from public cell membership,
checks the certificate using integer arithmetic, and independently solves the
32,768-state minimax problem. The certificate verifier examines 75 directed
cut transitions, reaching 61 distinct boundary vertices. Their minimum height
is four. It also checks that the dressed-coset and cell-parity descriptions
agree for all error masks. Reproduction requires only Python's standard
library; the independent verifier does not import the private checker.

The count also has an exact energy-expectation meaning for the **full**
noncommuting Hamiltonian

\[
H=-J\sum_f(X_f+Z_f),\qquad J>0.
\]

Let \(\rho_0\) be any preparation supported in the common positive eigenspace
of all the \(Z_f\), and let \(\rho_E=X_E\rho_0X_E\). The Pauli operator
\(X_E\) commutes with every \(X_f\) and obeys
\(X_EZ_fX_E=(-1)^{|E\cap f|}Z_f\). Consequently,

\[
\begin{aligned}
\operatorname{Tr}(\rho_EH)-\operatorname{Tr}(\rho_0H)
&=-J\sum_f\left((-1)^{|E\cap f|}-1\right)
  \operatorname{Tr}(\rho_0Z_f)\\
&=J\sum_f\left(1-(-1)^{|E\cap f|}\right)
=2Jw(E).
\end{aligned}
\]

The X-face contributions cancel exactly, irrespective of their initial
expectations. Such preparations exist and can also satisfy all positive
X-cell stabilizers. An explicit pure state is the normalized uniform
superposition of the 16 binary words in the span of the four cell supports.
Each face has even overlap with every cell, so every word in this
superposition has positive Z-face eigenvalues. Each X-cell operator permutes
the 16 words and therefore fixes the superposition.

It follows that the minimum peak increase in **energy expectation along these
single-site-X Pauli orbits**, relative to this preparation, is exactly
\(8J\), for the full Hamiltonian. This statement does not require the
preparation to be a ground state or the intermediate states to be energy
eigenstates. It is not a spectral-barrier, spectral-gap or thermal
memory-lifetime theorem. The proof contains no system-size limit, no bath
dynamics and no retention-time bound. The Pauli energy calculation in this
section is a written argument; the accompanying Lean theorem certifies the
finite syndrome minimax value.

The research contribution here is the exact finite certificate, its elementary
all-path proof, and its reproducible verification. The underlying code,
incidence geometry, parity description, and general cut principle have prior
origins and are not presented as newly discovered physics.
