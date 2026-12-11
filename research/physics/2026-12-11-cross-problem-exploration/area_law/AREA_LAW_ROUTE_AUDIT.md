# PC-000254: what fails in a direct higher-dimensional extension

## Result and scope

The public target asks for a von Neumann area law for unique, uniformly gapped ground states of bounded finite-range spin Hamiltonians in every fixed spatial dimension at least two. The September 2026 OpenAI manuscript states a result for finite induced subgraphs of the **square lattice**. Its two-family entropy cancellation is valid as stated. We tested two natural extensions of that proof. Neither works unchanged:

1. Replacing two geometrical families by three invalidates the entropy cancellation. An established quantum secret-sharing state gives an exact counterexample to that proposed intermediate inequality.
2. Substituting the surface cardinality of a higher-dimensional cube into the manuscript's row parameter makes its explicitly chosen collar wider than the cube's linear scale.

These are limitations of those particular extensions. They are **not counterexamples to the area law**, a finding of an error in the two-dimensional manuscript, or a proof that every extension of its method must fail. No new grand-challenge completion is asserted.

## 1. The source step being tested

In Section 11, "Two families of regions and the area bound," the manuscript partitions a region into a discarded set and two ordered families:

\[
A=D\mathbin{\dot\cup}\bigcup_{i\in\mathcal I_0}X_i
\mathbin{\dot\cup}\bigcup_{i\in\mathcal I_1}X_i,
\qquad B=\Lambda\setminus A.
\]

For a pure global state it assumes

\[
I\left(X_i:B\cup\bigcup_{j<i,\ j\in\mathcal I_f}X_j\right)
\le\epsilon_i.
\]

Its conclusion is

\[
S(A)\le S(D)+\tfrac12\sum_i\epsilon_i.
\]

The cancellation uses the fact that the complement of one family consists of the other family and the discarded set. If a geometric construction in three dimensions needs three or more families, that algebra cannot simply be reused.

## 2. Exact counterexample to three-family cancellation

Use the known four-qutrit absolutely maximally entangled state

\[
|\Psi\rangle=\frac13\sum_{i,j\in\mathbb Z_3}
|i\rangle_B|j\rangle_{A_0}|i+j\rangle_{A_1}|i+2j\rangle_{A_2}.
\]

This is the purification of an instance of the three-qutrit quantum secret-sharing construction of Cleve, Gottesman and Lo (1999). It connects directly to the code checked in our earlier black-hole information assumption audit. We are reusing an established construction, not claiming a new code.

Every projection from the nine pairs \((i,j)\) to any two of the four displayed coordinates is a bijection of \(\mathbb Z_3^2\). The complementary projection is also a bijection. Thus tracing any two parties removes every off-diagonal term and gives \(I_9/9\) on the other two. Consequently

\[
S(B)=S(A_f)=\log3,
\qquad S(BA_f)=2\log3,
\qquad I(B:A_f)=0\quad(f=0,1,2).
\]

Purity gives \(S(A_0A_1A_2)=S(B)=\log3>0\). Put \(D=\varnothing\), and put one region in each of the three families. All the proposed information-error terms vanish. The proposed conclusion would be \(\log3\le0\), which is false. Changing the constant multiplying the errors cannot repair it.

Tensor powers give the same obstruction with exterior entropy \(N\log3\) and all three individual mutual informations still zero. Thus a size-independent additive allowance also cannot recover a universal version of the proposed inequality.

The physical interpretation is precise: each family alone is independent of the exterior, while their joint correlations encode the exterior's entanglement. An estimate that controls each family's mutual information separately need not control this joint information.

## 3. The exact missing information term

There is a useful identity for any pure state on \(B A_1\cdots A_k\), with no discarded subsystem. Write

\[
\operatorname{TC}(A_1{:}\cdots{:}A_k)
=\sum_f S(A_f)-S(A_1\cdots A_k),
\]

\[
\operatorname{DTC}(A_1{:}\cdots{:}A_k)
=\sum_f S(A_{\ne f})-(k-1)S(A_1\cdots A_k).
\]

Expanding the definitions and using \(S(BA_f)=S(A_{\ne f})\) gives

\[
\boxed{\quad 2S(B)=\sum_f I(B:A_f)
+\operatorname{DTC}(A_1{:}\cdots{:}A_k)
-\operatorname{TC}(A_1{:}\cdots{:}A_k).\quad}
\]

For two families, TC and DTC coincide, so the extra term vanishes. For the four-qutrit state they are \(2\log3\) and \(4\log3\), respectively. Their difference accounts for all of the exterior entropy.

This gives a concrete conditional route for further work. If a higher-dimensional spatial decomposition controls the individual family information errors and also bounds the positive part of \(\operatorname{DTC}-\operatorname{TC}\) by a constant times boundary size, the identity yields the desired area estimate. Alternatively, a genuinely two-family decomposition with all the necessary collar estimates would preserve the original cancellation. We have proved neither new geometric/physical estimate. The identity is a diagnostic reformulation, not an independent area-law proof.

## 4. A separate dimensional scaling failure

The source scanner uses an integer parameter \(n\) bounding the number of sites in a depth row and makes the explicit choice

\[
L=\lfloor n^{1-\ell}\rfloor,
\qquad \ell=10^{-5}.
\]

The templates used in the theorem must have linear piece scale \(s_0\) at least \(L\). For a square of side comparable to \(r\), a depth row has order \(r\) sites, so choosing \(n\) of order \(r\) makes \(L=o(r)\).

For a filled cube in dimension \(D\), an outer row has order \(r^{D-1}\) sites. Substitution of this row count into the unchanged choice gives

\[
L\asymp r^{(D-1)(1-\ell)}.
\]

For \(D\ge3\), its exponent is greater than one. The prescribed collar then exceeds \(s_0\asymp r\) at large scales, violating the template condition. The amplification estimate also does not supply a sublinear physical-radius guarantee under this substitution.

This excludes direct substitution of cube surface size into the existing parameter scheme. It does not exclude different templates, a different scanner, parallel local restoration, or a stronger information estimate. A serious next attempt should state one of those new ingredients explicitly.

An independent review gives a stronger check of the unchanged scanner conditions. For a cube of integer side \(r\ge1\), its outer depth row at \(j=L\ge1\) has cardinality

\[
(r+2L)^D-(r+2L-2)^D\ge2D L^{D-1}.
\]

The scanner requires **every** row through depth \(L\) to have at most \(n\) sites. At large \(n\), its prescribed \(L\) is at least \(\tfrac12n^{1-\ell}\). Those two requirements would imply \(n\ge c_D n^{(D-1)(1-\ell)}\), which fails at arbitrarily large scales for \(D\ge3\). Choosing a larger padded row parameter cannot repair that literal transplant, because it also increases the required collar. This remains a statement about the unchanged parameterization.

## 5. Verification and limitations

`check_three_families.py` checks all 16 subsystem matrices using exact integer arithmetic with common normalization denominator 9. Each matrix has the predicted trace and satisfies an exact quadratic relation determining its nonzero eigenvalue; all six two-party matrices are exactly the identity before division by 9. This establishes the entropy values without floating-point eigensolvers.

`ThreeFamilyObstruction.lean` separately verifies normalization and all six two-party reduced-matrix identities using kernel-evaluated finite arithmetic. It also checks the three-family algebraic identity and its contradictory entropy pattern for a positive entropy scale. The Lean file does not define quantum von Neumann entropy or prove that the provided real variables are entropies; that identification is the written spectral argument above. It does not formalize the source paper or construct a gapped local Hamiltonian.

The source two-dimensional proof is used as a conditional baseline. Its complete proof and the external formalization claims were not independently replayed in this exploration. The 2026 counterexamples to Rényi area laws below order one concern a different entropy; they cannot be substituted for a counterexample to the von Neumann target.

## Primary sources and provenance

- OpenAI, *A two-dimensional area law from a global spectral gap* (24 September 2026), [public source directory](https://github.com/openai/math/tree/main/preprints/A-two-dimensional-area-law-from-a-global-spectral-gap-September-24-2026). We read the introduction and Sections 9–11. Exact source blob identifiers: introduction `7358b19bfe22251ce7156c86b46ea7e8adde373a`; scanner `950011ecf44b542c454d81e55aff08b3dce5b841`; amplification `052b7a2de02c0593e417bacf48ac185985e8de56`; geometry `c65533a50402f6bcdbd4969fcbe03eec93b3bb5e`.
- Cleve, Gottesman and Lo, *How to share a quantum secret*, Physical Review Letters **83**, 648–651 (1999), [primary preprint](https://arxiv.org/abs/quant-ph/9901025).
- Kuwahara, *The Rényi area law conjecture is false below α=1 in high dimensions* (10 October 2026), [primary preprint](https://arxiv.org/abs/2610.15199). Only its abstract and scope were used here.
- The exact PC-000254 public statement was read from the founding catalogue, source blob `d2e87be58171659c87ff0433c083f5bcbcb787f3`, retrieved 11 December 2026.

ChatGPT performed this route audit and formalization. Willy Nilsson directed the project. Original code is Apache-2.0; original explanatory text is CC BY 4.0. The quantum code and prior two-dimensional theorem remain attributed to their original sources.
