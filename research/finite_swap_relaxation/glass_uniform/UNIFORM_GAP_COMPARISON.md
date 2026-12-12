# A uniform spectral gap at every positive finite swap rate

**Status:** a complete written comparison proof for the stochastic model stated
below. It removes the infinite-swap assumption from the round-two relaxation
bound. It does not solve the glass-transition problem PC-911. The comparator,
empty-set duality and spectral-comparison methods have established prior art;
priority for this specific synthesis has not been established.

Project direction: Willy Nilsson. Derivation, research and verification:
ChatGPT, GPT-6 Astra Pro. Date: 11 December 2026.

## 1. Quantified result

Let \(G=(V,E)\) be any finite connected simple graph, choose one orientation
\(x\to y\) of each edge, and choose one reservoir vertex \(a\in V\).
At every vertex the spin is \(\eta_x\in\{0,1\}\). Fix \(0<c<1\),
write \(q=1-c\), and let \(\epsilon>0\).

The continuous-time generator has three types of transitions:

1. At the reservoir, an unconstrained heat-bath flip: \(0\to1\) at rate
   \(c\), and \(1\to0\) at rate \(q\).
2. For every oriented edge \(x\to y\), a heat-bath flip at \(y\), at
   rates \(c\eta_x\) and \(q\eta_x\), respectively.
3. For every undirected edge, exchange the endpoint spins at rate
   \(\epsilon\). Identical spins do not change the configuration.

Contributions from different edges are **added**. On a graph with multiple
incoming edges, this is not a single flip clock with an OR constraint. No
division by degree is implicit in these rates.

The chain is reversible for product Bernoulli\((c)\) measure \(\pi_c\)
and irreducible. Let \(\gamma_G(c,\epsilon)\) be its spectral gap in
\(L^2(\pi_c)\). Define

\[
\lambda_\pm(c,\epsilon)
=\frac{1+2\epsilon\pm
\sqrt{(1-2\epsilon)^2+4\epsilon c}}2,
\qquad
\delta_c=\frac{(1-\sqrt{1-c})^2}{2-c}.
\]

Then

\[
\boxed{
\gamma_G(c,\epsilon)
\geq\lambda_-(c,\epsilon)\,\delta_c
=\frac{\epsilon(1-\sqrt{1-c})^2}{\lambda_+(c,\epsilon)}
\geq\frac{\epsilon c^2}{4(1+2\epsilon)}.
}\tag{1}
\]

The constants are independent of the number of vertices, graph diameter,
orientation and vertex degrees under the stated additive rate convention.
For every centered observable \(f\),

\[
\|e^{tL}f\|_{L^2(\pi_c)}
\leq e^{-\lambda_-\delta_ct}\|f\|_{L^2(\pi_c)},
\qquad
\frac{\langle f,(-L)^{-1}f\rangle_{\pi_c}}
     {\langle f,f\rangle_{\pi_c}}
\leq\frac{4(1+2\epsilon)}{\epsilon c^2}.
\tag{2}
\]

The inverse is on the centered space. The second quantity is a normalized
integrated autocorrelation time, not necessarily a threshold relaxation time.

### The original East chain is an exact special case

Take \(V=\{1,\ldots,N\}\), edges oriented \(i\to i+1\), and reservoir
\(a=1\). This is precisely the source model with an excited fixed boundary
\(\eta_0=1\), East heat-bath flips, and adjacent exchanges. Therefore (1)
holds for every \(N\geq1\) at the **actual finite swap rate** \(\epsilon\).
No fast-swap limit, size-dependent tuning, or extrapolation from small chains
appears in this proof.

For fixed \(\epsilon>0\), as \(c\downarrow0\), the sharper bound obeys

\[
\lambda_-\delta_c
=\left(\frac{\min(1,2\epsilon)}8+o(1)\right)c^2.
\tag{3}
\]

Equation (1) is a lower bound. By itself it does not prove a matching upper
bound or an exact prefactor for the original model.

## 2. A two-site positive-operator comparison

Use the reversible similarity transform from \(-L\) in \(L^2(\pi_c)\)
to a positive real symmetric matrix in the ordinary tensor-product inner
product. At one site put

\[
\psi=\begin{pmatrix}\sqrt q\\\sqrt c\end{pmatrix},\qquad
v=\begin{pmatrix}\sqrt c\\-\sqrt q\end{pmatrix},\qquad
Q=|v\rangle\langle v|,\qquad
P_1=|1\rangle\langle1|.
\]

Thus \(Q\) is the symmetrized heat-bath operator. If \(S\) exchanges two
tensor factors, one oriented edge contributes

\[
h=P_1\otimes Q+\epsilon(I-S).
\tag{4}
\]

For the reversed orientation, exchange the two factors. Since
\(I-S=2|a_-\rangle\langle a_-|\), with
\(a_-=(|01\rangle-|10\rangle)/\sqrt2\), (4) is the sum of two positive
rank-one operators. Their normalized range vectors have squared overlap

\[
|\langle1\otimes v,a_-\rangle|^2=c/2.
\]

Consequently, its two nonzero eigenvalues are \(\lambda_\pm\). They are
positive because their sum is \(1+2\epsilon\) and their product is
\(\epsilon(2-c)>0\). Its kernel is

\[
\ker h=\operatorname{span}\{|00\rangle,\psi\otimes\psi\}.
\]

Define the normalized vector

\[
u=\frac{\sqrt q\,|01\rangle+\sqrt q\,|10\rangle+
               \sqrt c\,|11\rangle}{\sqrt{2-c}},
\]

and the orthogonal projector

\[
P=I-|00\rangle\langle00|-|u\rangle\langle u|.
\tag{5}
\]

This projects onto the orthogonal complement of the kernel of \(h\).
The spectral theorem gives the exact local inequality

\[
\boxed{h\geq\lambda_-P.}\tag{6}
\]

The inequality is unchanged by reversing the edge orientation, because
\(P\) is symmetric under exchange.

## 3. The known branching–coalescing comparator

After reversing the same similarity transform, \(P\) is the negative
generator of the following two-site process:

\[
10\leftrightarrow01\text{ at rate }r=\frac q{2-c},
\]

\[
10\to11,\ 01\to11\text{ at rate }b=\frac c{2-c},
\qquad
11\to10,\ 11\to01\text{ at rate }r.
\tag{7}
\]

These are exactly the standard normalized coalescing-and-branching simple
exclusion process (CBSEP) edge rates in Hartarsky–Martinelli–Toninelli [1].
Equivalently, a nonempty edge is resampled at unit rate from two-site
product Bernoulli\((c)\), conditioned on being nonempty. This comparator
is established, not a new stochastic process introduced here.

On the finite graph, add a reservoir at \(a\), now with birth rate \(b\)
and death rate \(r\). Its symmetrized operator is

\[
H_{\rm B}=\frac{Q_a}{2-c}+\sum_{e\in E}P_e.
\tag{8}
\]

It is reversible for the unconditioned product measure \(\pi_c\), and
the reservoir makes it irreducible. A particle can be moved through the
connected graph and removed at the reservoir; reversing those allowed
transitions builds any configuration.

The original symmetrized generator is
\(H=Q_a+\sum_eh_e\). Since \(0<\lambda_-\leq1\) and \(2-c>1\),
the boundary and edge inequalities together imply

\[
\boxed{H\geq\lambda_-H_{\rm B}.}\tag{9}
\]

Both operators have stationary vector \(\psi^{\otimes|V|}\). The
variational principle therefore reduces (1) to proving
\(\operatorname{gap}(H_{\rm B})\geq\delta_c\).

## 4. A complete all-observable gap proof for the comparator

For every subset \(A\subseteq V\), define the empty-set indicator and
its centered version

\[
D_A(\eta)=\prod_{x\in A}(1-\eta_x),\qquad
\phi_A(\eta)=D_A(\eta)-q^{|A|}.
\]

Set \(\phi_\varnothing=0\). The \(2^{|V|}-1\) functions
\(\phi_A\), for \(A\ne\varnothing\), form a basis for the entire
centered function space. Indeed, the uncentered products \(D_A\),
including \(D_\varnothing=1\), form a tensor-product basis; subtracting
their means removes exactly the constant direction.

This use of empty-set functions is related to the established empty-interval
and duality methods for branching–coalescing systems [1,2]. The elementary
generator identity needed here is proved directly below and applies on a
general finite graph.

Write \(R=r+b=1/(2-c)\), so \(r=qR\). If an edge has both endpoints
inside \(A\), its internal moves cannot change whether \(A\) is empty:
they do not remove its last particle. An edge wholly outside \(A\) also
does not contribute. For a cut edge \(\{x,y\}\), with \(x\in A\) and
\(y\notin A\), direct evaluation of (7) gives

\[
L_{\rm B}^{\{x,y\}}D_A
=R(D_{A\cup\{y\}}-D_A)
 +r(D_{A\setminus\{x\}}-D_A).
\tag{10}
\]

To check the coefficients: a particle at \(y\) enters an empty \(A\)
by either a hop or a branch, giving total rate \(R\); a particle at
\(x\) leaves \(A\) by a hop at rate \(r\), including coalescence if
\(y\) is already occupied. Other moves do not alter the indicator.

If \(a\in A\), the reservoir contributes

\[
L_{\rm B}^{a}D_A=rD_{A\setminus\{a\}}-RD_A.
\tag{11}
\]

The product means cancel in (10), because
\(Rq+r/q-(R+r)=0\), and in (11), because \(r/q=R\).
Thus (10)–(11) remain true with every \(D\) replaced by \(\phi\).

These identities represent the generator on the complete centered basis
as a matrix \(M\) with nonnegative off-diagonal entries. Distinct cut
edges leading to the same subset simply add their positive coefficients.
Its eigenvalues are exactly the nonzero eigenvalues of \(L_{\rm B}\).

Now use positive weights

\[
w_A=q^{|A|/2},\qquad A\ne\varnothing.
\]

In \(\widetilde M=\operatorname{diag}(w)^{-1}M\operatorname{diag}(w)\),
a cut edge has row-sum contribution at most

\[
R\sqrt q+\frac r{\sqrt q}-(R+r)
=-R(1-\sqrt q)^2=-\delta_c.
\tag{12}
\]

If deleting \(x\) gives the empty set, the corresponding off-diagonal
term is absent because \(\phi_\varnothing=0\); (12) is then an upper
bound, with an even more negative actual row sum. This endpoint distinction
is necessary and only strengthens the estimate.

For \(a\in A\), the reservoir row-sum contribution is at most

\[
\frac r{\sqrt q}-R
=-R(1-\sqrt q)\leq-\delta_c.
\tag{13}
\]

Again, the term to the empty set is omitted if \(A=\{a\}\).
Every nonempty proper subset of a connected graph has at least one cut
edge. The only remaining subset, \(A=V\), contains the reservoir.
Therefore every row of \(\widetilde M\) has sum at most
\(-\delta_c\).

Since its off-diagonal entries are nonnegative, Gershgorin's row estimate
puts every eigenvalue in the half-plane
\(\operatorname{Re}\lambda\leq-\delta_c\). One can equivalently apply
the eigenvalue equation at a component of maximal absolute value.
Reversibility makes these eigenvalues real. Thus

\[
\boxed{\operatorname{gap}(H_{\rm B})\geq\delta_c.}\tag{14}
\]

This proves an all-observable bound: no selected-correlator assumption or
unobserved complementary sector appears. No exact free-fermion spectrum is
asserted or needed.

## 5. Completing the constants

Combining (9) and (14) proves the first inequality in (1). Rationalizing
the smaller local eigenvalue gives

\[
\lambda_-\lambda_+=\epsilon(2-c),\qquad
\lambda_-\delta_c
=\frac{\epsilon(1-\sqrt q)^2}{\lambda_+}.
\]

Finally, \(\lambda_+\leq1+2\epsilon\) and
\(1-\sqrt q=c/(1+\sqrt q)\geq c/2\), giving the explicit final lower
bound in (1). This derivation also avoids subtractive cancellation when
evaluating \(\lambda_-\) numerically.

The semigroup and correlation bounds (2) follow from the spectral theorem
for a reversible generator. Uniformity of the spectral gap does **not**
mean a worst-initial-state total-variation mixing time independent of graph
size. The initial density's \(L^2(\pi_c)\) norm can grow with the volume,
and propagation from an almost empty configuration can take time.

## 6. Infinite-volume product-measure corollary

Let \(G\) now be a connected, locally finite infinite graph with uniformly
bounded degree, one fixed orientation per edge, and the same finite positive
\(c,\epsilon\). Consider the same additive facilitating flips and swaps,
**without requiring any physical reservoir**. Bounded degree makes the
per-vertex rates bounded and permits the usual graphical construction.
Use product Bernoulli\((c)\) as the reference reversible measure.

For a cylinder function \(f\), choose a finite connected subgraph \(F\)
that contains its support and an additional vertex \(a\) outside that
support. Such a subgraph exists because the infinite graph is connected.
Apply the finite theorem on \(F\), temporarily putting its reservoir at
\(a\). That reservoir has zero Dirichlet contribution on \(f\), since
\(f\) does not depend on \(\eta_a\). Product variance is unchanged, and
the remaining finite-subgraph edge contributions are a subset of the full
nonnegative infinite-volume Dirichlet form. Hence

\[
\operatorname{Var}_{\pi_c}(f)
\leq\frac1{\lambda_-\delta_c}\,\mathcal E_\infty(f,f).
\tag{15}
\]

By closure of the cylinder Dirichlet form, (15) extends to its form domain
and establishes the same positive \(L^2(\pi_c)\) spectral-gap bound for
the associated reversible infinite-volume dynamics.

This is a product-equilibrium spectral statement. In the system without a
reservoir the all-zero configuration is still absorbing and has zero
\(\pi_c\)-measure. The theorem does not claim convergence from that
configuration, uniqueness among every possible invariant measure, or
uniform convergence from arbitrary initial configurations.

## 7. What has and has not been closed

The round-two result took \(\epsilon\to\infty\) at fixed \(N\). The
present theorem proves a positive quantitative all-observable gap at every fixed
\(\epsilon>0\), uniformly in \(N\), and extends it to the specified
infinite-volume product-equilibrium process. This resolves the remaining
order-of-limits obstruction to a uniform relaxation bound in this model.

The bound scales as \(c^2\) at low density for fixed swap rate. A matching
upper bound requires an additional argument; it is not inferred from these
lower bounds or from small-system eigenvalues. The \(\epsilon\downarrow0\)
degeneration of our estimate is also not a claim that the unswapped East
gap is zero.

This remains a kinetic model with a specified product equilibrium measure.
It does not derive the rules from molecular interactions or identify the
mechanism, existence or universality class of a three-dimensional glass
transition. The general-graph extension uses additive edge facilitation;
other clocks, degree normalizations and OR constraints require their own
comparison factors.

## 8. Prior art and verification

The following primary sources were opened during this continuation:

1. I. Hartarsky, F. Martinelli and C. Toninelli, *Coalescing and branching
   simple symmetric exclusion process*, arXiv:2006.01426, v2 (2021),
   https://arxiv.org/pdf/2006.01426 . Section 1.1 defines exactly the
   normalized edge rates (7), without our reservoir, and discusses
   reversibility and the relationship to branching–coalescing walks.
   Section 1.2.1 gives comparisons with FA-1f. Those established structures
   motivate the comparator; their finite-volume conditioned equilibrium
   must not be silently substituted for our reservoir/product setup.
2. B. Garrod, R. Tribe and O. Zaboronski, *Examples of Interacting Particle
   Systems on Z as Pfaffian Point Processes: Coalescing–Branching Random
   Walks and Annihilating Random Walks with Immigration*, Annales Henri
   Poincaré **21** (2020), 885–908,
   https://doi.org/10.1007/s00023-019-00877-1 . The article explicitly uses
   empty-interval duality and a square-root weighting for branching–coalescing
   systems. Our proof gives the required centered empty-set identities on
   general graphs directly; it does not claim those methods are new.

This focused comparison does not establish priority for (1) or its
general-graph formulation. The proof is self-contained and does not rely on
an unverified exact-spectrum conjecture.

Run the accompanying verifier from the package root:

```bash
python3 glass_uniform/verify_uniform_gap.py
```

It uses only SymPy and the standard library, writes
`glass_uniform/uniform_gap_results.json`, and verifies the local projector
and characteristic-polynomial identities symbolically. It also constructs
the complete original and comparator generators, centered empty-set basis,
and dual matrix for several finite paths and non-path graphs, checking all
generator identities, stationarity, reversibility and weighted row bounds
with exact arithmetic. Those finite certificates check the implementation;
Sections 2–6 are the arbitrary-size proof.
