# Explicit fixed-alphabet qutrit correlation hierarchy at every finite temperature

Research directed by Willy Nilsson; derivation, implementation and internal checks by ChatGPT, 11 December 2026.

This replaces the previous generic-spectral-isolation hypothesis by an explicit elementary trace identity. The physical result is a complete written proof; supporting actual matrix block and exact integer-grading modules are separately tracked in Lean. No priority claim or resolution of a named benchmark problem is asserted.

## Main theorem

For every L≥1, use one boundary qubit and L qutrits. Set M=2^L. Let F=|1><0| on the boundary, S_i=|1><0|+|2><1| on qutrit i, T_i=(S_i†)^2=|0><2|, and P_i=|2><2|. For positive real coefficients a_0,...,a_L and nonzero real d, put

B=a_0 F† S_1 + sum_(i=1)^(L−1) a_i T_i S_(i+1) + a_L T_L,
H=d P_L−B−B†.

For θ=π/3 define H_θ=e^(iθ n) H e^(−iθ n), n=FF†. Use the same physical A=X=F+F† at the boundary, actual Gibbs states at any finite real β, arbitrary ordered multi-time words.

**The first distinguishing correlation order is exactly M=2^L, at every finite β including β=0.** The Hamiltonians have equal spectra including multiplicities. Only the first bond changes, and ||H_θ−H||=2 a_0 sin(θ/2)=a_0. Taking all a_i=d=1 gives a fixed finite interaction alphabet independent of L, including nonvanishing uniform off-diagonal strengths. All terms are genuinely onsite or two-site nearest-neighbor on the qubit/qutrit line. Each off-diagonal pair has norm a_i, because its directed operator is a partial isometry with disjoint domain and range. This theorem concerns a specified boundary probe; the earlier qubit-only symmetry obstruction is unchanged.

## 1. Exact lower order, all temperatures

The charge Q=n+sum_(i=1)^L 2^(i−1) N_i, N_i=diag(0,1,2), is preserved by all forward moves except top discharge, which subtracts M. Hence exp(2πiQ/M) commutes with H and its Gibbs state. In the base gauge A_θ=e^(−iθ)F+e^(iθ)F†, with raising/lowering charges ±1. The trace of any charged word is zero unless its charge is a multiple of M, by conjugation and trace cyclicity. Below order M only charge zero survives and its phase is one. At order M the only possibly phase-dependent terms are the all-raising and all-lowering terms.

## 2. Nonzero temperature: positivity in complex time

The directed computational moves of B are boundary transfer, qutrit carry (2,v)->(0,v+1) when v<2, and top discharge 2->0. They preserve the charge modulo M. Every valid configuration reaches its unique binary representative (boundary bit 0, all qutrit digits 0 or 1) by choosing the largest digit 2 to carry/discharge, or transferring the boundary bit if no digit 2 remains. The quantity 2 times total occupation plus boundary bit strictly decreases. Consequently the undirected graph in every charge sector is connected. This graph argument is already Lean-verified at finite-list level by QutritRoute.

Let E=e^(−βH/M). For β>0 the entries of E within each sector are strictly positive: shift −H by a sufficiently large scalar to get a nonnegative irreducible matrix, then use its exponential power series and a connecting path. Thus tr((E F)^M)>0, since F links the binary representatives cyclically through all sectors, and positive within-sector propagators close the path. Since H and F are real, E is symmetric, and trace cyclicity and transpose give tr((E F†)^M)=tr((E F)^M).

For β<0 define the integer potential
P=(2M−1)u+sum_(i=1)^L (M−2^(i−1)) d_i
 = M(2u+sum d_i)−Q
on configuration (u,d_i), and J=diag((-1)^floor(P/M)). Every forward move decreases P by exactly M, so J flips the signs of B and B† and commutes with the diagonal D=d P_L. Consequently J H J=D+B+B†, whose exponential at positive time |β|/M has strictly positive within-sector entries. The source F increases P by 2M−1. Since P mod M=−Q mod M, the sign of JFJ relative to F is −1 on source sector zero and +1 on every other sector. Every nonzero closed product of M raising factors visits all M sectors exactly once, so the resulting trace has a common sign −1 and is strictly nonzero. Transpose again equates the all-lowering trace. This works for arbitrary diagonal D and positive amplitudes.

For complex time arguments t_j=i(j−1)β/M, the Gibbs word is exactly tr((E A_θ)^M)/Z after multiplying exponentials and cyclically moving the last factor. The charge-zero terms cancel when subtracting θ=0, while the two extreme-charge terms contribute
2(cos(Mθ)−1) tr((E F)^M)/Z.
Since cos(Mπ/3)=−1/2 for all L≥1, this is nonzero for β≠0. Finite matrix words are entire in the M independent time variables. If they agreed on all real times, the one-variable identity theorem applied successively in each variable would imply agreement on all complex times. Hence a distinguishing real-time word exists. The imaginary-time point is a proof device, not a physical observation protocol.

## 3. Infinite temperature: an exact homogeneous witness

Let ad_K X=[K,X]. For any source Y define recursively
R_0(K,Y)=Y,
R_(j+1)(K,Y)=(ad_K R_j(K,Y))^2.
Use the homogeneous operator polynomial
W(K,Y)=(ad_K^2 R_(L−1)(K,Y))^2.
It has exactly M source factors and 2M Hamiltonian factors in every monomial after expansion: R_j has 2^j source factors and 2(2^j−1) Hamiltonian factors. All these statements are about associative noncommutative polynomials. Because ad_H is a derivation, W(H,A) is a finite linear combination of products of exactly M derivatives of A(t) at zero, up to factors i^k. Thus a difference of its normalized traces implies a difference of actual M-time real words.

We prove the exact formula (unnormalized trace over the entire 2*3^L-dimensional space)

**tr W(H,F) = 2^(L+1) d product_(i=0)^L a_i^(2^(L−i)).**

This formula works for all positive a_i and all real d, without eigenvalue nonresonance.

### 3.1 Integer grading extracts one diagonal insertion

The potential P above changes by +2M−1 under F, −M under B, +M under B†, and zero under D. A monomial with M sources F and 2M Hamiltonian factors can have nonzero trace only if its total potential change is zero. If its expansion selects f forward, b backward, and c diagonal factors, then
f−b=2M−1, f+b+c=2M.
Therefore f=2M−1, b=0, c=1. In particular every term contributing to trace has exactly one D and no backward term. For H=D−B−B† the common sign of these forward factors is −1. Thus it suffices to compute minus the coefficient of t in tr W(B+tD,F). There is no assumption of independence or positivity of the original noncommutative expansion.

### 3.2 Upper triangular prefix blocks

For j=0,...,L−1 set P_j=R_j(B,F), acting on the prefix through qutrit j (j=0 is the boundary alone). This support follows inductively because only the next carry term can extend the support of a commutator. For j≥1 write C_j=[B,P_(j−1)] in 3x3 blocks indexed by the level of site j:
C_j= [[U,0,0],[V,U,0],[0,V,U]],
where U acts on the previous prefix and V=a_(j−1) K_(j−1), K_0=[F†,F], K_j=[T_j,P_j]. Since P_j=C_j^2, direct block multiplication gives
K_j=[[V²,UV+VU,0],[0,0,−(UV+VU)],[0,0,−V²]].
In particular its diagonal blocks are V²,0,−V², even if U and V do not commute. An upper triangular matrix has diagonal blocks of its p-th power equal to the p-th powers of its diagonal blocks, by induction. Hence for any positive even integer p,
tr_prefix_j K_j^p = 2 a_(j−1)^(2p) tr_prefix_(j−1) K_(j−1)^(2p).
The initial K_0 is diag(1,−1), so its even trace is 2. Iterating at j=L−1,p=2 gives
tr K_(L−1)^2=2^L product_(i=0)^(L−2) a_i^(2^(L−i)).
The empty product for L=1 is one. All traces in this formula refer to the indicated prefix, with no spectator multiplicity.

### 3.3 The top projector insertion

Set P_*=P_(L−1), C=[B,P_*], E=[B,C], J_D=[D,C]. The recursion R_(L−1)(B+tD,F) is exactly P_* independently of t, because D is supported on the as-yet-unreached last qutrit. Also [D,P_*]=0, so ad_(B+tD)^2 P_*=E+tJ_D. In last-site blocks, C has the same ladder form with V=a_(L−1)K_(L−1). The final forward generator has block form
B=[[B_0,0,a_L I],[B_1,B_0,0],[0,B_1,B_0]]
for prefix matrices B_0,B_1. The diagonal D has only (2,2) block d I. Therefore J_D has only (2,1) block d V (indices 0,1,2), and E has (1,2) block −a_L V. The full trace of E J_D+J_D E is consequently −2 d a_L tr(V²); no other entries contribute. Section 3.1 changes the common sign, giving
tr W(H,F)=2 d a_L a_(L−1)^2 tr K_(L−1)^2
=2^(L+1) d product_i a_i^(2^(L−i)).
This proves the formula. The same derivation for L=1 starts directly from P_*=F and K_0.

### 3.4 From the charged witness to the single physical X probe

For real symmetric H, transpose reverses the commutator sign and reverses multiplication. The squares in R_j remove that sign, and ad_H^2 also removes it, so W(H,F†)=W(H,F)^T. The two traces are equal. When W(H,A_θ) is expanded in the M source factors, modular charge selection leaves only net 0 or ±M. Net-zero terms are independent of θ. Hence
tr W(H,A_θ)−tr W(H,A_0)
 =2(cos(Mθ)−1) tr W(H,F).
At θ=π/3 this is exactly −3 times the displayed nonzero trace. In particular for unit a_i=d=1 the normalized derivative-polynomial contrast at β=0 is −3(2/3)^L. Since W is a linear combination of derivatives of length-M words, their real-time functions cannot be all identical. Together with the exact lower bound, this finishes the main theorem for every finite β.

The normalized polynomial value is not a uniform lower bound on the magnitude of an individual real-time correlation or its experimental signal; its derivative order grows exponentially. No fixed-error upper protocol is inferred from it.

## 4. Observer implications and limitations

The same exact modular charge mechanism yields the already proved lower bound of M/2 boundary interaction rounds for any finite adaptive boundary protocol with arbitrary finite private ancilla (the last Kraus pair groups to one boundary operator). The previous perturbative time lower bound also applies since the angle-dependent boundary term is bounded and all low Laurent harmonics cancel. Those conclusions require the previously specified restricted-access model. This new work closes the genericity and fixed-alphabet gaps for the qutrit order theorem, not the general strict-qubit problem or fixed-error upper-bound problem.

## 5. Formalization and evidence

QutritCarryBlocks.lean targets actual noncommutative 3x3 block carry multiplication, upper triangular powers and trace, mixed top insertion identity, and scalar all-size trace recurrence. QutritPotential.lean targets actual digit-move integer grading and the closed-word insertion count. Earlier QutritRoute, BoundarySymmetry and ChargeSelection passed private workflow 48814619269 (365 declarations; only standard axioms). The physical tensor identification, trace expansion of W, finite-temperature exponential positivity and analytic time continuation are given in writing; the whole theorem is not claimed to be a Lean conclusion.

The independent script scripts/explicit_qutrit.py checks exact modular full-matrix witnesses, including nonuniform integer amplitudes and a nonzero top projector, separately from the analytic proof. Arithmetic residues are checks of exact identities, not floating-point estimates. Related local-probe Hamiltonian learning literature includes Liu et al., arXiv:2610.02157 (a connected reference backbone is assumed); this is a different access model. No novelty priority or external review claim is made.
