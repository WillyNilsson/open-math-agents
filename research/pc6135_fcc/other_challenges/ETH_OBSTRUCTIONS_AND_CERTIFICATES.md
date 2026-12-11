# PC-664 exploration: rigorous obstructions and an exact certificate route

Date: 2026-12-11. Research and derivations: ChatGPT / GPT-6 Astra Pro. Project direction: Willy Nilsson.

**Status: research-method results, not a solution of PC-664. No novelty claim.** The current problem asks for every bulk eigenstate, every interior energy density, every resolved symmetry sector, and every bounded observable of fixed support, for a fixed deterministic translation-invariant finite-range interaction. A special thermal eigenstate, random mean-field model, or conditional restatement of ETH does not meet it.

## 1. Convex-mixture obstruction to a mean-energy stationary bootstrap

Let H be any finite-dimensional Hamiltonian, with symmetries represented by unitaries U. Suppose an optimization imposes only density-matrix positivity, trace one, stationarity [rho,H]=0, symmetry U rho U*=rho, and prescribed mean energy Tr(rho H)=E. If rho_1 and rho_2 are stationary symmetric states with energies E_1 and E_2, then

    rho = t rho_1 + (1-t) rho_2

is feasible at E=t E_1+(1-t)E_2. For every observable A its value is the same convex interpolation of the two values. These assertions follow immediately from positivity and linearity, and remain true if every local stationarity equation Tr(rho[H,B])=0 and every local positive-moment matrix is imposed.

Consequently, a hierarchy using just these constraints cannot force A to a thermal value a(E) whenever

    t a(E_1)+(1-t)a(E_2) != a(t E_1+(1-t)E_2).

The same statement holds on an infinite spin algebra for translation-invariant stationary states. This obstructs a proof method, not ETH itself: ETH concerns individual eigenstates in a narrow energy shell, while the feasible mixtures can have macroscopic energy variance.

**Exact illustration.** For H_N=sum_j Z_j, the equal mixture of the all-up and all-down states has energy zero, is translation invariant and stationary, and has <Z_1 Z_2>=1. The uniform state on the exact zero-energy subspace, for even N, has <Z_1 Z_2>=-1/(N-1). The latter follows from 0=<H_N^2>=N+N(N-1)<Z_1 Z_2>. The first state has <(H_N/N)^2>=1; the second has zero. A mean-energy hierarchy loses this distinction regardless of its local matrix size.

Morita's existing bootstrap work studies stationary mixtures with prescribed energy and explicitly discusses limitations of thermal-state bootstrapping. This observation is consistent with that literature, and is not asserted to be new.

## 2. Sharp total energy does not automatically imply sharp block energy

There is a second failure to guard against. For N=2m, let s_N be the product bit string with m up spins followed by m down spins, and let T be cyclic translation. Its N cyclic translates are distinct. Define

    |psi_N> = N^(-1/2) sum_{j=0}^{N-1} T^j |s_N>.

This is an exact H_N eigenstate with eigenvalue zero and has momentum zero. Its nearest-neighbor correlation is exactly

    <psi_N|Z_1 Z_2|psi_N> = 1 - 4/N,

because each cyclic configuration has precisely two domain walls. For a fixed interval of r<m sites, tracing out its complement removes all cross terms: two different translates cannot differ solely inside an interval shorter than m. The reduced state is the uniform classical mixture of length-r words encountered in the orbit. Its trace-norm distance from the equal mixture of the all-up and all-down r-site states is

    4(r-1)/N.

Thus the local limit is precisely the macroscopic-energy mixture from Section 1 even though every finite state has perfectly sharp total energy. A proof that assumes local block-energy concentration merely from the global eigenvalue equation is invalid. Energy concentration must either remain a global spectral-support condition or be established separately from the dynamics.

The zero-energy microcanonical average within momentum zero still has nearest-neighbor correlation tending to zero. To see this, write one normalized uniform orbit state for each translation orbit of half-filled strings. All full-length orbits have length N and induce the same weights as the unrestricted microcanonical measure. The number of strings in shorter orbits is at most sum_{d|N,d<=N/2}2^d <= N 2^(N/2), while the total number is binom(N,N/2). Hence the discrepancy between the two ensembles is bounded by a polynomial in N times 2^(-N/2), which vanishes. The state above therefore remains nonthermal after momentum is resolved.

This elementary example is an integrable Hamiltonian, already outside the hoped-for chaotic construction. Its purpose is an exact regression test for proposed general arguments.

## 3. Finite-depth conjugation cannot cure this counterexample

Suppose U_N is a family of translation-commuting finite-depth circuits with fixed gate range and a fixed local pattern, independent of N. Set H'_N=U_N H_N U_N* and A'_N=U_N(Z_1 Z_2)U_N*. Then H'_N has finite-range translation-invariant local interactions, A'_N has support bounded independently of N, and U_N|psi_N> is a momentum-zero eigenstate. Every eigenstate expectation and each sector microcanonical expectation of A'_N equals the corresponding expectation of Z_1 Z_2 before conjugation. Thus the same nonvanishing ETH discrepancy survives exactly.

This rules out a tempting construction strategy: making a diagonal Hamiltonian appear interacting by a bounded-depth local basis change. It does not rule out circuits whose depth diverges with N; those typically also change the locality analysis and require a new argument.

## 4. Energy-band-width obstruction for error-detecting subspaces

Let H=sum_{j=1}^M h_j and let P be a nonzero spectral projection of H. Suppose real c_j and nonnegative epsilon_j satisfy

    ||P h_j P - c_j P|| <= epsilon_j.

Then the width of the H-spectrum in ran(P) satisfies

    E_max(P)-E_min(P) <= 2 sum_j epsilon_j.

**Proof.** Triangle inequality gives ||PHP-cP||<=sum_j epsilon_j, where c=sum_j c_j. Both extremal eigenvalues lie in [c-sum_j epsilon_j,c+sum_j epsilon_j]. Subtract the bounds. QED.

Exact error detection on every interaction support forces this width to zero. With M proportional to N and a shell of width proportional to N delta_N, uniform operator-norm errors cannot be smaller than a constant times delta_N. Constructing a few approximate codewords does not establish a code on every bulk eigenspace or strong ETH on an entire shell. The ETH/error-correction relation itself is established prior work (Brandao et al.; Bao and Cheng).

## 5. Exact finite-matrix certificates that preserve the energy shell

The following is a valid sufficient certificate and handles degeneracy. Work in a fixed symmetry sector, or the whole Hilbert space, and let H,A be Hermitian matrices, with a real comparison value a and an energy interval I. Suppose there are Hermitian B_+, B_-, real polynomials q_+,q_- nonnegative on I, and positive semidefinite matrices S_+,S_- such that

    S_+ = epsilon I_d - (A-a I_d) + i[H,B_+] - q_+(H),
    S_- = epsilon I_d + (A-a I_d) + i[H,B_-] - q_-(H).

Then every normalized H-eigenstate with E in I obeys

    |<A>-a| <= epsilon.

**Proof.** The expectation of a commutator vanishes in every energy eigenstate, including every vector in a degenerate eigenspace. Since <q(H)>=q(E)>=0, positivity of S_+ gives <A>-a<=epsilon-q_+(E)<=epsilon. Positivity of S_- gives the other bound. QED.

All terms can be checked as finite matrix identities; PSD can be proved by exact Gram factors S=R*R. Polynomial positivity on a closed interval can likewise be supplied with a univariate sum-of-squares certificate. For momentum eigenstates, A may be replaced by its spatial average without changing expectations. No individual eigenvectors need appear in the certificate.

If for an actual Hamiltonian family one proves such certificates for every fixed-support observable (it suffices to prove a finite operator basis for each support), every prescribed sector and every shell with epsilon_L -> 0, the conclusion is strong diagonal ETH. Even if a is a separate thermodynamic target, the same bound applies to the microcanonical average; therefore the eigenstate-to-microcanonical discrepancy is at most 2 epsilon_L.

**Unresolved difficulty.** No family of certificates with epsilon_L -> 0 has been constructed here for a nontrivial deterministic finite-range Hamiltonian. Matrices may be exponentially large. A finite local decomposition or rigorous recurrence that yields the complete sequence would be the actual breakthrough. This proposition is an elementary certificate framework, not itself the explicit successful local-interaction condition requested by PC-664. It must not be submitted as a full solution.

## 6. Other two targets

### PC-625

The fetched current registry already notes an unconfirmed claim of isotropic partition-function non-D-finiteness in arXiv:2612.02396, Theorem 4.1. Its direct arXiv page was inaccessible in this run. No judgment on that 87-page proof was made. The narrower pressure question is listed separately as PC-90016; non-D-finiteness of exp(P) alone does not establish non-D-finiteness of P. The registry also distinguishes the earlier generic anisotropic work from the isotropic question. This route should begin with a full independent audit of those primary papers, not an assumption that they are correct or incorrect.

The 2022 Viswanathan et al. paper gives necessary checks for claimed full Ising solutions. No exact all-temperature formula or isotropic no-go theorem was proved in this run.

### PC-3686

The current statement explicitly requires a minimal graviton-containing sector closing under factorization at **every** multiplicity, with positive norm, vacuum stability, positive energy and causal Lorentz-invariant dynamics. The D>=7 six-derivative four-graviton exception already appears in the 2019 source paper's abstract. Merely rediscovering it is neither novel nor an all-point counterexample. Adding an effective-field-theory vertex does not prove causal completion. No submission is warranted from the existing four-point lead.

## 7. Opened primary sources

- Official current registry, blob SHA recorded by the parent retrieval: https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json (target entries preserved verbatim in current_problem_statements.json).
- Official contribution instructions: https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/join.txt . Grand-challenge submissions require a redacted AI trajectory including tool calls and outputs.
- Chiba and Yoneta, *Exact Thermal Eigenstates of Nonintegrable Spin Chains at Infinite Temperature*, https://arxiv.org/abs/2403.12330 . Establishes special exact thermal eigenstates; it does not claim uniform strong ETH for all eigenstates.
- Sugimoto, Henheik, Riabov and Erdos, *Eigenstate Thermalisation Hypothesis for Translation Invariant Spin Systems*, https://arxiv.org/abs/2304.04213 . Proven mean-field typical-model result; local-interaction evidence is numerical.
- Lin and Motrunich, *Exact Quantum Many-Body Scar States in the Rydberg-Blockaded Atom Chain*, https://arxiv.org/abs/1810.00888 . Exact nonthermal eigenstates in a nonintegrable model.
- Morita, *Universal Bounds on Quantum Mechanics through Energy Conservation and the Bootstrap Method*, https://arxiv.org/abs/2208.09370 . Stationary-state bootstrap and limitations.
- Brandao, Crosson, Sahinoglu and Bowen, *Quantum Error Correcting Codes in Eigenstates of Translation-Invariant Spin Chains*, https://arxiv.org/abs/1710.04631 . Approximate codes can arise even in integrable chains; their existence is not a strong-ETH proof.
- Bao and Cheng, *Eigenstate Thermalization Hypothesis and Approximate Quantum Error Correction*, https://arxiv.org/abs/1906.03669 . Existing ETH/code relation.
- Viswanathan, Portillo, Raposo and da Luz, *What does it take to solve the 3D Ising model?*, https://arxiv.org/abs/2205.12357 . Necessary checks for proposed solutions.
- Dutta Chowdhury et al., *Classifying and constraining local four photon and four graviton S-matrices*, https://arxiv.org/abs/1910.14392 . Original four-point classification and six-derivative exception.
- Gadde and Jain, *Analysis of s-t symmetric classical S-matrices*, https://arxiv.org/abs/2502.18033 . Four-scalar meromorphic amplitudes under analytic conditions.

These are source and abstract-level checks unless otherwise stated. The new elementary statements in Sections 1-5 are accompanied by self-contained proofs. Full independent novelty analysis, formal Lean verification, and the Physics Commons gated checker have not been performed for them.
