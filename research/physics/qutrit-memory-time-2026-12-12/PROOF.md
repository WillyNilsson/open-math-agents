# A rare-transition gauge and memory-time tradeoffs for the fixed qutrit chain

Research directed by Willy Nilsson; derivation, implementation and internal checks by ChatGPT, 12 December 2026.

## Result and scope

The explicit chain of EXPLICIT_QUTRIT_HIERARCHY.md has one boundary qubit and L≥1 qutrits, physical Hilbert dimension D=2*3^L, and exact first distinguishing transverse correlation order M=2^L. Its Hamiltonians H_0 and H_theta differ by a fixed boundary phase theta=pi/3; the boundary bond strength is g>0. All the previous exact modular selection rules continue to hold. This note gives a stronger rank-sensitive obstruction to achieving *large contrast* with a finite coherent memory. It does not impose that memory-sensitive restriction on unlimited freshly purified ancillas, irreversible resets, or discarded environment registers.

Write p_beta=||rho_beta||_op for the common largest eigenvalue of the two isospectral Gibbs states. Suppose a coherent boundary observer uses a private memory Hilbert space of dimension a, initialized in a common density tau, and put b=a||tau||_op≤a. The memory includes all registers retained for coherent control. The fixed finite protocol consists of common arbitrary unitary operations on the boundary and private memory, and nonnegative waits under the unknown Hamiltonian. Readout is on the private memory at the end. Intermediate measurements may be deferred if their entire dilation and records fit within this budget and the protocol admits a common evolution schedule. No arbitrary reset channel is silently included.

**Theorem 1 (correlations).** For every real finite beta and every r, the absolute contrast of an arbitrary ordered length-r transverse word, at arbitrary real times, is at most min(2,2 sqrt(3) r p_beta), and is exactly zero for r<M.

**Theorem 2 (coherent observer).** For k boundary-control rounds and total elapsed free-evolution time T, the reduced observer states have trace distance at most
min(1, 2 sqrt(3) k b p_beta, sqrt(3) g p_beta (|beta|+2 b T)).
The time bound also applies to fixed-schedule model-independent unital joint controls supported on the boundary and memory, because they cannot increase the operator norm of the joint density. The round bound here is proved for unitary controls. Trace distance uses one half of the trace norm.

In particular at beta=0, p_beta=1/D. A discrimination error at most epsilon<1/2 for equal priors requires
k ≥ (1−2 epsilon)3^L/(sqrt(3) b),
T ≥ (1−2 epsilon)3^L/(sqrt(3) b g).
For pure private memory b=a. For a maximally mixed private register b=1, regardless of its dimension. With one private ancilla qubit initialized pure, these bounds scale as 3^L, stronger than the previously established unrestricted 2^L scale. For a family of fixed-error protocols of total time O(2^L/g), the memory needs b=Omega((3/2)^L), hence at least L log_2(3/2)−O(1) private qubits when the memory is pure. This is a joint lower bound; a matching upper protocol is not claimed.

The theorem also shows that the supremum of contrast at the exact first nonzero correlation order M is at most sqrt(3)(2/3)^L at infinite temperature, even if its real-time arguments are arbitrarily large. This upper bound does not contradict the nonzero derivative-polynomial witness.

## 1. Unique rare residue

For a qutrit configuration x=(d_1,...,d_L) with d_i in {0,1,2}, put r(x)=sum_i 2^(i−1)d_i mod M, with representatives 0,...,M−1. Exactly one configuration has r=M−1: all digits equal one.

Proof: parity forces d_1=1. Divide the congruence by two after subtracting one; the remaining digits have residue 2^(L−1)−1. Induct. Conversely the all-one configuration has total charge M−1. Denote it x_*.

With boundary bit u, the conserved charge representative is c(u,x)=(u+r(x)) mod M. The diagonal unitary exp(i alpha c) commutes with H_0 for every real alpha. This holds because every physical forward or backward carry transition preserves c, and every onsite diagonal term commutes with it. Note that this unitary need not factorize into individual onsite rotations.

## 2. Common-drift gauge: local controls differ only on x_*

Let V_theta=exp(i theta n_boundary), H_theta=V_theta H_0 V_theta^dagger. Define W=exp(i theta c)V_theta^dagger. Then W H_theta W^dagger=H_0, and the actual Gibbs states are mapped to the same rho_beta. Thus the unknown model can equivalently be viewed as having common free evolution and two versions of the boundary controls.

On a basis state |u,x>, W acts by exp(i theta(c−u)). Since c−u=r except when u=1 and r=M−1, W is the product of an environment-only diagonal phase exp(i theta r) and the controlled boundary phase with multiplier z=exp(−i M theta) on |1,x_*>. The environment-only factor commutes with all boundary-memory operations. Consequently a boundary-memory gate G is unchanged on every x≠x_*; in the exceptional block it is conjugated by diag(I_a,z I_a) in boundary-bit coordinates. The difference between the two gates has rank at most 2a. In that block its diagonal subblocks vanish and its off-diagonal subblocks are (conj(z)−1)G_01 and (z−1)G_10. Each G_ij has operator norm at most one for unitary G, and the off-diagonal block matrix has operator norm equal to the maximum of the two subblock norms. Since |z−1|=sqrt(3) for theta=pi/3 and M=2^L, we obtain
||G_theta−G_0||_op≤sqrt(3), ||G_theta−G_0||_1≤2a sqrt(3).
Here ||.||_1 is the Schatten trace norm. The rank estimate is exact support, not an asymptotic approximation.

For a common density sigma, the half trace-norm difference of the two unitary channels on that input is at most ||G_theta−G_0||_1 ||sigma||_op: split the difference as (G_theta−G_0)sigma G_theta^dagger + G_0 sigma(G_theta−G_0)^dagger, use the Schatten product inequality and divide by two. Every coherent history has ||sigma||_op=p_beta||tau||_op. Telescope the k gate differences using unitary invariance and contractivity under final partial trace. Common free waits contribute no error in this gauge. Thus D_out≤2 sqrt(3) k b p_beta.

For the bare Pauli X, the same computation with a=1 shows ||A_theta−A_0||_1=2 sqrt(3). At any time its evolution is by the same H_0, so that trace norm is unchanged. Telescope a product of r unitary observables, obtaining trace-norm difference at most 2 sqrt(3) r. The common expectation functional has norm p_beta in trace-norm duality. This gives Theorem 1, with exact zero below M by the previous charge-selection theorem and the trivial contrast cap two.

## 3. Environment-only gauge: Hamiltonians differ on one rank-two link

Instead use S=exp(i theta r), supported entirely on the unobserved qutrits. It commutes with every permitted boundary-memory operation and leaves observer readout unchanged. Conjugate H_theta by S. Every bulk carry or top discharge preserves r, and the diagonal term is unchanged. The forward boundary transfer F^dagger S_1 lowers the boundary bit and raises the qutrit residue by one. Its coefficient in H_theta has phase exp(−i theta), which the new gauge cancels unless r=M−1, where the residual multiplier is z.

The only source configuration with u=1 and r=M−1 has x=x_*. The forward transfer sends it to the single state u=0, d_1=2, all other digits 1. Consequently H'_theta=S H_theta S^dagger differs from H_0 by precisely one Hermitian off-diagonal two-state link, with nonzero singular values both g|z−1|=sqrt(3)g. Thus
||H'_theta−H_0||_op=sqrt(3)g, ||H'_theta−H_0||_1=2 sqrt(3)g.
The *raw* physical Hamiltonian difference before this environment gauge has norm g, not an exponentially small value.

At beta=0 the initial physical Gibbs states coincide. For any finite real beta, isospectrality gives the same partition function Z and the same extremal exponential norm. Duhamel's formula
e^(−beta H'_theta)−e^(−beta H_0)
 = −beta integral_0^1 e^(−(1−s)beta H'_theta)(H'_theta−H_0)e^(−s beta H_0) ds
and the trace-norm product inequality bound the initial trace-norm difference by |beta| p_beta ||H'_theta−H_0||_1 after dividing by Z. Indeed each product of the two exponential operator norms equals the common extremal Boltzmann weight. Tensoring with tau does not change this trace norm. The initial half-distance is therefore ≤sqrt(3)g |beta| p_beta.

For a joint state rho(t) under either free evolution, its operator norm is constant. The commutator difference satisfies
||[(H'_theta−H_0) tensor I_a,rho(t)]||_1
 ≤ 2 a ||H'_theta−H_0||_1 ||rho(t)||_op.
Integrate the interaction-picture difference (or use Duhamel on the Liouvillian) and divide by two. Along each interval the half-distance increment is at most 2 sqrt(3)g b p_beta times its duration. Common controls are contractions; common unital CPTP controls also preserve the bound ||rho||_op≤p_beta||tau||_op since 0≤rho≤cI implies 0≤Phi(rho)≤cI. Summing intervals, adding the initial-state distance and taking the partial trace proves the time part of Theorem 2.

Neither bound assumes a restriction on local pulse strength, but the memory-sensitive time proof assumes no uncounted entropy export or refreshed pure memory. For general finite adaptive instruments with unrestricted retained or discarded memory, use the earlier exact M/2 round lower bound and Omega(M/g) time lower bound from modular harmonic cancellation, not the stronger 3^L conclusion.

## 4. Checks and prior work

The independent script check_rare_gauge.py constructs actual spin matrices and exact modular phase conjugations over F_1009. It tests the unique residue count through L=16, exact matrix support in both gauges through L=5, thermal initial-distance bounds through L=4 at five inverse temperatures, and 30 random coherent observer protocols with two- and four-dimensional private registers at L=1,2,3. All local checks passed. The largest observed reduced-ancilla distance among the random protocols was 0.025431917501351705. These numerical values are diagnostics, not the proof.

RareCharge.lean targets the unique maximal residue; RareGate.lean targets the actual matrix exceptional-block identity and finite supported trace bound; ObserverBudget.lean targets finite hybrid and scalar resource implications. The full physical gauge and Schatten-norm argument are written mathematics.

Related existing work includes Chen, Li and Slote, Lower Bounds for Hamiltonian Parameter Learning from Time Evolution, arXiv:2509.20665 (different oracle/learning objective); Arunachalam, Dutt and Escudero Gutiérrez, Testing and learning structured quantum Hamiltonians, STOC 2025, doi:10.1145/3717823.3718289 (quantum-memory variants of global evolution queries); Liu et al., Learning Many-Body Hamiltonians Using a Local Probe, arXiv:2610.02157 (a connected reference backbone is available in that model). The rare-gauge/initial-density/retained-memory combination requires focused independent priority review. No external acceptance or generic Hamiltonian-learning lower bound is claimed.
