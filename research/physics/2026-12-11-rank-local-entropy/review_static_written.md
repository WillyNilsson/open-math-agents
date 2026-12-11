# Independent internal review: static nearest-neighbor transfer and thermal response

**11 December 2026. Reviewer:** a separate ChatGPT (GPT-6 Astra Pro) agent from the note's author. Willy Nilsson directed the research. This is a review of a written universal proof and finite diagnostics. It is not a Lean verification of the arbitrary-size theorem or external referee acceptance.

## Finding and reviewed scope

**No mathematical gap was found in the stated arbitrary-even-size theorem.** I read the full `static_exploration/STATIC_CHAIN_THEOREM.md`, the full `verify_static.py`, and the saved `static_diagnostics.json`. I independently checked the Pauli signs and endpoint conventions, reversed coupling indices, binomial differential equation, thermal normalization, commutator norms, comparison budget, sufficient size and temperature conditions, and asymptotic distance bound. No substantive correction was needed. I made no edits to the source note or diagnostic.

The theorem applies to every even integer `N>=2`, its explicitly defined finite-dimensional spin Hamiltonian, every real finite inverse temperature beta, and the specified transfer time. Its state is the actual Gibbs state of the same Hamiltonian generating the evolution. The universal statement remains a written proof; the finite checks do not replace its quantified argument. A separately formalized fixed-size instance, if subsequently completed, has its own scope and evidence.

## 1. Pauli construction and local normalization

For even `N`, the last edge `N-2` is an XX edge. This is essential: it starts the motion of the last-site Z observable. Every XX or ZZ edge term is Hermitian, has norm one before multiplying by its scalar coupling, and commutes with the total on-site Z parity. The positive profile

\[
g_j=\frac2N\sqrt{(j+1)(N-1-j)},\qquad0\le j\le N-2,
\]

satisfies `0<g_j<=1`, because its two factors have sum `N`. A site meets at most two terms, giving the uniform incident-norm bound two. The endpoint coupling vanishes asymptotically; the note explicitly avoids a uniform positive lower-coupling claim.

Starting from `P_0=Z_(N-1)`, the recurrence `P_(r+1)=iG_(N-2-r)P_r` produces

\[
P_r=(-1)^{\lfloor r/2\rfloor}
\begin{cases}
Z_{N-1-r}Y_{N-r}\cdots Y_{N-1},&r\text{ even},\\
X_{N-1-r}Y_{N-r}\cdots Y_{N-1},&r\text{ odd}.
\end{cases}
\]

I checked both induction steps. At an even `r`, the forward XX edge acts on the endpoint Z and contributes `iXZ=Y`, giving the next X endpoint without changing the displayed sign. At an odd `r`, the forward ZZ edge acts on the endpoint X and contributes `iZX=-Y`, changing the sign. Thus the sign is exactly the stated floor function. At `r=N-1`, it is `(-1)^(N/2-1)` and the final string is `X_0Y_1...Y_(N-1)`.

For every `P_r`, only the forward and backward edges anticommute. Edges strictly inside the Y tail have two local anticommutations; edges outside the support have none. The backward recurrence gives `iG_(N-1-r)P_r=-P_(r-1)`. Terms with indices outside the chain are correctly omitted at the two endpoints.

## 2. Coupling reversal, ODE and exact transfer

Before using symmetry, the forward coefficient is `2g_(N-2-r)` and the backward coefficient is `-2g_(N-1-r)`. The identity `g_j=g_(N-2-j)` changes these to `2g_r` and `-2g_(r-1)`, respectively. There is no off-by-one reversal error.

For `m=N-1` and `theta=4t/N`, the proposed coefficients

\[
c_r(t)=\sqrt{\binom mr}\sin^r\theta\cos^{m-r}\theta
\]

solve

\[
c'_r=2g_{r-1}c_{r-1}-2g_rc_{r+1}.
\]

The derivative has the prefactor `4/N`, which equals the prefactor in `2g_j`. The two binomial identities in the note are correct. Their endpoint versions use only the surviving term. Direct differentiation of nonnegative integer powers avoids division by sine or cosine, so zeroes and arbitrary real times create no missing cases.

The initial coefficient vector is `(1,0,...,0)`. Consequently the operator-valued finite sum solves the same constant linear Heisenberg ODE and initial condition as the actual matrix-exponential evolution. Standard finite-dimensional ODE uniqueness proves the operator identity. At `t=pi*N/8`, `theta=pi/2`, and only the final coefficient survives, with value one. This proves the claimed exact final Pauli string.

I independently read the primary Christandl–Datta–Ekert–Landahl preprint, [arXiv:quant-ph/0309131v2](https://arxiv.org/html/quant-ph/0309131v2), particularly equations (12)–(17). Its engineered spin representation has off-diagonal entries `(lambda/2)sqrt(n(N-n))`. Here the effective operator-chain entries are `2g_j`, corresponding to `lambda=8/N` after a phase change of basis, hence the same transfer scale `pi/lambda=pi*N/8`. This supports the note's attribution of the perfect-transfer mechanism. It does not by itself supply the present thermal response argument, which the note derives separately.

## 3. Actual same-Hamiltonian Gibbs response

The final Hermitian unitary `A` anticommutes with every local target `Z_j`. Therefore its actual commutator is `2AZ_j`, and `U_j=AZ_j` is unitary. Its anti-Hermiticity is harmless: the previously verified unitary Gibbs-overlap theorem requires unitarity, not Hermiticity. Each response term is exactly four times the affinity of `U_j`.

The final `A` anticommutes only with `G_0`: it has one X/Y anticommutation with that first XX edge and two with every subsequent XX edge. It has two Y/Z anticommutations with every ZZ edge. Each `Z_j` anticommutes with precisely the XX edge on its own even/odd site pair. As a result:

- `U_0` and `U_1` commute with every Hamiltonian term. Their Gibbs affinities are exactly one, including for all real inverse temperatures.
- For a site on pair `q>=1`, `U_j` anticommutes only with `G_0` and `G_(2q)`. Thus
  \[
  [H_N,U_j]=2(g_0G_0+g_{2q}G_{2q})U_j,
  \qquad \|[H_N,U_j]\|\le2(g_0+g_{2q})\le4.
  \]

The sharp finite-matrix Gibbs inequality applies to the actual normalized matrix exponential of `H_N` for every real beta. Monotonicity of sech on the nonnegative axis then yields the pair-resolved lower bound and its uniform simplification

\[
8+4(N-2)\operatorname{sech}(2|\beta|)\le S_{N,\beta}(A)\le4N.
\]

The prefactors eight and four are correct: there are two exactly conserved unitary channels and `N-2` remaining channels, each multiplied by four. At beta zero the upper and lower bounds coincide at `4N`. For `N=2`, the sum over remaining channels is empty and the response is exactly eight at every temperature. Negative finite beta is also valid by the Gibbs theorem's actual scope and the absolute-value dependence; the diagnostic happens to sample only nonnegative beta.

## 4. Robust exclusion and asymptotic claims

The completed Lean rank theorem applies to the fixed, standard on-site density/Majorana coordinate system and gives `16(1-1/N)` for every orthogonally rotated normalized bilinear in any state. The density used in this comparison may therefore be the same interacting Gibbs state as above.

The previously formalized response continuity theorem with `N` norm-one targets gives the displayed distance bound after monotonicity of square root. Its right side is allowed to be negative; the note explicitly uses it for exclusion only when positive. It is a distance from the specified observable orbit, not from arbitrary quadratic linear combinations or from every alternative fermionic representation.

The sufficient size condition is correct. If the even integer `N` is at least `2+2cosh(2|beta|)`, the lower response bound is at least sixteen, whereas the finite-size quadratic budget is strictly smaller than sixteen. For fixed finite beta, writing `s=sech(2|beta|)>0`, the first term of the distance bound is `sqrt(s+(2-2s)/N)` and the subtracted term is `2sqrt(1-1/N)/sqrt(N)`. The asserted limit `sqrt(s)>0` follows.

For positive `T>=2`, `2|beta|<=1` and `cosh(1)<2`. For even `N>=4`, the lower response is strictly greater than `2N+4`. The comparison difference is exactly `2(N-2)(N-4)/N>=0`, so strict exclusion also holds at `N=4`. The case `N=2` is appropriately excluded from this strict-separation assertion.

The construction is engineered and analytically solvable on the relevant operator subspace. The note correctly makes no chaos, optimal propagation-time, or representation-independent nonintegrability claim. Its extensive response occurs at a time linear in the chain length, with uniformly bounded local interaction strength; it does not assert fixed-time extensive response in an infinite system.

## 5. Diagnostic review

The script's integer-phase Pauli multiplication table has the correct six ordered cross-products. Its exact checks verify anticommutation and forward/backward signs for every pair of chain basis element and edge at `N=2,4,6,8`, totalling 100 such checks. The final string is checked against an independently written sign/string expression.

The floating-point portion constructs the full `2^N` Hamiltonian, diagonalizes that actual matrix, evolves the actual final-site Z under `exp(+itH)`, and compares against the binomial operator expression at four times. It constructs the actual Gibbs weights in that eigenbasis, with a harmless energy shift for stable exponentiation. The weighted squared-modulus matrix formula is exactly the regularized affinity. The normalization by two before checking channel unitarity is correct. The stronger exact channel-norm formula tested numerically follows because the two involved XX edges are disjoint commuting involutions with common extremal eigenspaces; the written theorem only needs the triangle-inequality upper bound.

The saved output reports all assertions passed. The largest saved transfer Frobenius error is about `1.5952e-13`, consistent with the note's “below 2e-13” summary. At `N=6,beta=1/2`, the diagnostic response is approximately `21.846304423766`, above the written uniform lower bound `8+16sech(1)` and the quadratic budget `40/3`. These are floating-point diagnostics, not exact numerical certificates or a proof for all sizes. I inspected the implementation and saved results; I did not rerun an equivalent numerical test because the universal algebra was checked directly above.

## Frozen review hashes

The hashes below identify the source version reviewed. Later editorial or mathematical changes require a corresponding review update.

- `STATIC_CHAIN_THEOREM.md`: `5f51cdd472815a99c87c7a020439ecab68e774dd2bd1dd3dddd20d1a6a195274`
- `verify_static.py`: `fe7182bba0eca2adb61c66f5ba81bbb87189949db4ebbdaebb6293ecf2f332f0`
- `static_diagnostics.json`: `0f9498c8a0f0e0f548c3a491288f3216892794ea2258573558df2f832bbe6f40`
