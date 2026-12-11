# Exact correlation-order hierarchy for local quantum dynamics

Research directed by Willy Nilsson; derivation, implementation and checks by ChatGPT, 11 December 2026.

This note solves a precise correlation-order question for static nearest-neighbor quantum systems and a specified family of single-site transverse probes. It is not a classification of arbitrary measurements or a proof of chaos. The mathematical statements below are complete written proofs. CorrelationHierarchy.lean targets the actual finite matrix lower-order theorem, and ParityThermal.lean targets the elementary parity-conditioning algebra. The all-size upper witness and the thermal factorization are written bridges. References to Lean modules describe the companion formalization effort; the written argument is independently self-contained. See VERIFICATION.md for the precise current verification scope.

## 1. Main exact theorem

Let N=2k≥4 and label spins by Z/NZ. For g>0 define H_+=g sum_e Z_e Z_(e+1), and H_-=g sum_e s_e Z_e Z_(e+1), where s_e=+1 except s_(N−1)=−1. All bonds are nearest-neighbor, all magnitudes equal g, and both are time-independent commuting Hamiltonians on the same Hilbert space. Use the complete specified probe family X_j(t)=exp(itH) X_j exp(−itH), one physical single-site Pauli X per vertex, with normalized infinite-temperature trace tau.

For every word of m<N factors X_(j_l)(t_l), with arbitrary real times, arbitrary ordering, and arbitrary sites including repeats, the two normalized traces are identical. There is a word of exactly N factors at two times 0 and t*=pi/(4g) whose normalized traces differ in absolute value by 2. Thus the exact minimum distinguishing correlation order for this observation family is N. The difference is maximal because every factor is unitary.

### Proof of lower order

In the computational Z basis |z>, z_j=±1, the diagonal energy is E_s(z)=g sum_e s_e z_e z_(e+1). If z^j is z with coordinate j flipped, then

X_j(t)|z> = exp(it(E_s(z^j)−E_s(z))) |z^j>.

In particular only incident edge signs enter the phase. A word sends each basis state to the state obtained by flipping every site an odd number of times, times a phase of modulus one. If any site occurs an odd number of times, the diagonal of the word is zero, so both traces vanish. Otherwise every distinct observed site occurs at least twice, hence there are at most m/2<k distinct sites. The k disjoint matching edges (0,1),(2,3),...,(N−2,N−1) then include an edge r with neither endpoint observed.

A change of spin variables z_j -> eta_j z_j, eta_j=±1, corresponds to conjugation by the product of X_j on the sites with eta_j=−1. It fixes all X probes and changes each bond sign by eta_j eta_(j+1). For r=N−1 take the trivial change. Otherwise choose eta_j=−1 for j≤r and +1 for j>r. It flips exactly bonds r and N−1, moving the negative sign of H_- to r. (For r=N−1 all spins may also be flipped.) The remaining difference from H_+ is on an edge incident to none of the observed sites, so the individual observed Heisenberg operators agree exactly with those of H_+ after the gauge change: the kernel above uses only incident bonds. Conjugation preserves normalized trace. This proves equality for every word, without a time restriction, not just equality of two-point data.

### Proof of upper order

Take the alternating even-site set S={0,2,...,N−2}. Each ring edge has exactly one endpoint in S. For each v in S,

X_v(t) X_v(0)=exp(2it g sum_(edges e incident v) s_e Z_e Z_(e+1)).

This follows directly by applying the two flips to a Z-basis state. These pair products are all diagonal and commute. Therefore their product W_s(t), a word of 2k=N individual factors, equals exp(2it H_s). At t*=pi/(4g), each edge contributes exp(i pi s_e Z_e Z_(e+1)/2)=i s_e Z_e Z_(e+1). The product of all edge Pauli factors is identity because each vertex occurs twice. Thus

W_s(t*)=i^N (product_e s_e) I=(-1)^k (product_e s_e) I.

In particular the two normalized traces are opposite signs, with difference of magnitude 2. This operator identity is independent of the state.

No longer observation time is required; the witness uses a fixed time scale g^(-1). It does require a spatially distributed order-N product, and access to the specified non-time-ordered word. The reference and frustrated Hamiltonians are easy to distinguish if an observer is additionally given suitable Z probes or direct access to the Hamiltonian; the lower bound is not claimed for those different observation models.

## 2. Finite-temperature robust hierarchy

Let rho_s=exp(-beta H_s)/Tr exp(-beta H_s) for the corresponding model, at the same finite real beta. For every transverse word of order m<N,

**|Tr(rho_+ W_+)−Tr(rho_- W_-)| ≤ 2 |tanh(beta g)|^(N−m).**

At order N the same word above distinguishes the models by exactly 2 at every temperature.

Proof: odd net flips again have zero diagonal against a diagonal Gibbs state. For zero net flip, the diagonal phase is a function f(y_S) of only the touched edge variables y_e=s_e z_e z_(e+1), with |f|=1, identical as a function in the two models: successive flips simply multiply the incident y variables by −1, and the phase is an energy difference over those edges. If the word probes v distinct sites, the touched edge set has size s≤2v≤m. Let r=N−s≥N−m be the untouched count.

The map z -> y is exactly two-to-one onto configurations of edge signs with product ∏ y_e=∏ s_e. To see it, choose z_0 freely and use z_(j+1)=s_j y_j z_j; the closing constraint is precisely the product condition. Under Gibbs weights, the distribution of y is therefore a product of independent signs biased with mean mu=−tanh(beta g), conditioned on total product sigma=+1 or −1. (The factor of two cancels.) For touched variables y_S with product u, independence gives marginal multiplier

P_sigma(y_S)/P(y_S) = (1+sigma mu^r u)/(1+sigma mu^N).

The difference of these multipliers is exactly 2 mu^r(u−mu^s)/(1−mu^(2N)). The unconditioned touched product u is a sign with mean mu^s, so E|u−mu^s|=1−mu^(2s), by summing its two possible values. The L1 distance between the two touched marginals is

2 |mu|^r (1−mu^(2s))/(1−mu^(2N)) ≤ 2 |mu|^r ≤ 2 |mu|^(N−m).

This also covers s=0 and beta=0 (r>0). The difference of any bounded phase expectation is at most the L1 distance by the triangle inequality. The order-N identity is a scalar matrix, so its contrast is exactly 2 in both Gibbs states. This proves the claimed finite-temperature robust result for arbitrary time order and time horizon. At fixed beta,g and m bounded away from N by a linear fraction, the maximum contrast is exponentially small. Under an adversarial additive scalar error of radius eta, when that contrast is ≤2 eta the two predictions admit a common midpoint for every allowed word. Thus even infinitely many lower-order queries do not guarantee discrimination in that error model. Independent stochastic noise and unrestricted joint measurements are different resources and are not covered by this statement.

## 3. General graph theorem: frustration girth determines minimum order

Let G be any finite simple undirected graph with strictly positive coupling magnitudes J_e. Compare the all-positive diagonal Ising Hamiltonian with a signed version, using the same single-site X probes and infinite-temperature normalized trace. Let ell be the length of the shortest simple cycle with product of signs −1, or infinity if none exists. Then the exact minimum distinguishing word order is 2 ceil(ell/2) for finite ell; when ell is infinite no word distinguishes the two.

Proof of the lower bound: for any nonzero trace word every vertex used occurs at least twice. If its touched edge subgraph has no negative-sign cycle, there is a gauge that makes every touched sign positive: choose a root per component, assign vertex signs by multiplying edge signs along any spanning-tree path, then every non-tree edge is consistent because its fundamental cycle has positive sign product. This gauge fixes the probes; the remaining unobserved edges do not affect them. Hence all such word traces agree. If the touched subgraph contains a negative-sign cycle, its length is at least ell. Every edge of that cycle must touch a probed vertex, so the probed vertices cover the cycle and there must be at least ceil(ell/2) of them. Thus m≥2 ceil(ell/2) is necessary. When no negative cycle exists this applies to every word.

For sufficiency choose a minimum vertex cover S of a negative cycle of minimum length ell. Its size is ceil(ell/2), attained by alternating vertices with one extra for an odd cycle. Take the product of X_v(t)X_v(0) for v in S. It equals the diagonal exp(2it sum_(touched e) c_e J_e s_e Z_u Z_v), where c_e is the number of endpoints in S, either 1 or 2. Under normalized trace its expansion is a sum over even subgraphs B of the touched edges:

sum_B i^|B| (product_(e in B) s_e sin(2t c_e J_e)) (product_(e not in B) cos(2t c_e J_e)),

where even means every vertex has even degree in B. This is obtained by expanding each diagonal exponential as cos+ i s_e Z_uZ_v sin and using independent uniform z signs. Every nonempty even subgraph decomposes into edge-disjoint simple cycles (follow unused edges until a cycle closes, remove and repeat). A negative-sign even subgraph must contain a negative-sign cycle, so it has at least ell edges. Subtract the signed trace from the all-positive trace: only negative-sign even subgraphs contribute, each with a factor 2. The leading Taylor term of order ell is

2 i^ell (2t)^ell sum_(B negative even, |B|=ell) product_(e in B) c_e J_e.

It is nonzero: the selected negative cycle is included, all summands have positive real product, and the same factor i^ell. Terms with larger B have higher order; cos factors equal 1+O(t²). Thus for sufficiently small nonzero t the traces differ. This establishes the exact order for any graph compared to the unfrustrated reference. Two arbitrary signed graphs with different frustration patterns need not obey this particular upper proof, because leading signed contributions might cancel; the lower gauge criterion still holds for their relative sign pattern.

## 4. Verification and limitations

CorrelationHierarchy.lean defines actual diagonal finite complex Hamiltonian matrices, explicit Heisenberg spin-flip kernels, their ordered products and traces; it targets the all-word trace formula, zero-net-flip support counting, actual local gauge equivalence, the ring cut gauge and the exact lower-order equality. The normalization is common and can be divided out. The upper-order phase product and thermal bias factorization are given above as written mathematics. ParityThermal.lean targets the actual normalized parity multiplier algebra and bounded expectation difference. The general graph even-subgraph upper proof is written, not Lean formalized.

scripts/correlation_hierarchy.py enumerates every short word at a two-time alphabet on small rings, compares arbitrary-time words at larger rings, checks full matrices at N=4, and verifies thermal bounds and high-order contrast. It also checks general graph minimum-order witnesses using deterministic finite graphs. Numerical checks are diagnostics; the proofs do not depend on them.

The sign-gauge transformation and high-temperature even-subgraph expansion are classical Ising methods, not new inventions. The exact all-real-time word-order result, finite-temperature observer-error estimate and frustration-girth formulation require focused literature comparison before any priority claim. No claim is made to solve a listed landmark problem. The scope is a specified observation family, not generic chaos or arbitrary tomography.

Attribution: Willy Nilsson directed research; ChatGPT performed derivation and implementation.
