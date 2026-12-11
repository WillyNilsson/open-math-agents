# Exact exponential correlation hierarchy with fixed local couplings

Research directed by Willy Nilsson; written derivation, implementation and checks by ChatGPT, 11 December 2026.

## Result and scope

For every L>=1 there are two static Hamiltonians on L cells of two qubits each, using only within-cell and adjacent-cell terms drawn from a fixed finite set of matrices, identical full spectra, and operator-norm separation at least b>0 independent of L. With a fixed single-qubit boundary Pauli X, all ordered Gibbs Heisenberg correlations of order strictly less than M=2^L coincide for all real times and every finite real inverse temperature beta. At least one word of order M differs at each such beta, including beta=0. Thus the exact first distinguishing correlation order is 2^(n/2) for n=2L physical qubits. Independently varying the positive exchange/carry strengths in [b,2b] preserves the conclusion. Arbitrary boundary instruments and private finite ancillas give identical output states through M/2 interaction rounds, and bounded-error discrimination requires exponential total unknown-evolution time even with unlimited instantaneous boundary controls. The carry acts on three qubits across two neighboring cells, not on two individual qubits. The first distinguishing word is shown nonzero, not maximal or uniformly large. A matching fixed-error protocol for this exact carry model is not claimed.

## Hamiltonian and exact lower bound

Let the cells have qubits u_i,v_i (0<=i<L), F=|1><0|, n=FF*, Z=I-2n. Operators on distinct qubits commute. Define

    E_i=F_{u_i}* F_{v_i}
    C_i=F_{u_i}* F_{v_i}* F_{u_(i+1)}  (i<L-1)
    C_(L-1)=F_{u_(L-1)}* F_{v_(L-1)}*
    B=sum_i (e_i E_i+c_i C_i)
    H_0=-(B+B*)
    V_theta=exp(i theta n_{u_0}), H_theta=V_theta H_0 V_theta*.

Here star denotes adjoint; e_i,c_i>0. Compare theta=0 and delta=pi/3. Each elementary move plus its adjoint has norm one before its coefficient, since it is a partial isometry between orthogonal computational subspaces. Set all coefficients b for a size-independent finite alphabet. Conjugation supplies identical spectra; the matrix element between the states with only u_0 occupied and only v_0 occupied changes by modulus 2e_0 sin(delta/2)=e_0>=b.

Set Q=sum_i 2^i(n_{u_i}+n_{v_i}), M=2^L, U=exp(2pi i Q/M). Exchange and nonterminal carry preserve Q; terminal discharge decreases Q by M. Therefore U commutes with H_0 and its Gibbs state rho_beta. F_0=F_{u_0} transforms by exp(2pi i/M); its adjoint by the inverse phase. This remains true after any Heisenberg evolution. In the common base gauge the observable is A_theta=exp(-i theta) F_0+exp(i theta) F_0*. Every term in an ordered word of r such factors has net charge k equal to the difference of the two counts. Its expectation vanishes unless M divides k, by U invariance and trace cyclicity. For r<M only k=0 contributes, and its coefficient is independent of theta. At r=M only the all-raising and all-lowering words of charges +/-M can depend on theta.

## Matching tracial upper bound

Write F_i=F_{u_i}, F_L=I as terminal convention. Directly,

    [B,F_i]=Z_{u_i}(e_i F_{v_i}+c_i F_{v_i}* F_(i+1))
    [B,F_i]^2=e_i c_i F_(i+1).

The preceding carry contains F_i and commutes with it; the remaining terms on other qubits commute. The square identity uses Z^2=I, F^2=(F*)^2=0 and FF*+F*F=I. Set P_0(H,A)=A, P_(j+1)(H,A)=[H,P_j(H,A)]^2. The polynomial is homogeneous with 2^j source factors and 2^(j+1)-2 Hamiltonian factors. For D=2M-2, the displayed local identity inductively gives

    P_L(-B,F_0)=Lambda I
    Lambda=product_i (e_i c_i)^(2^(L-1-i))>0.

We must extract the forward part from the actual Hermitian Hamiltonian. Expand P_L(H_0,F_0) into monomials with M raises and D Hamiltonian move factors. A nonzero diagonal entry requires closed occupations. Let p_i,q_i be forward-minus-backward exchange and carry counts. Balance on v_i forces p_i=q_i. Balance on u_0 gives M=p_0+q_0 and on u_i (i>0) gives q_(i-1)=p_i+q_i. Thus p_i=q_i=M/2^(i+1), with total net count 2M-2=D. Since there are precisely D moves, every nonzero trace term is forward only. Replacing H_0 by -B therefore leaves the trace unchanged.

Independent proof: give each computational state z the potential p(z)=sum_i[(2M-2^(i+1))u_i+(M-2^(i+1))v_i]. Each directed move decreases p by M; F_0 increases it by D. Similarity by diag(t^p(z)), t>0, scales B by t^-M, B* by t^M and F_0 by t^D. The homogeneity factors cancel. Trace invariance gives tr(P_L(-(B+B*),F_0))=tr(P_L(-(B+t^(2M)B*),F_0)); let t decrease to zero. This proves the same forward extraction.

Consequently normalized trace tau(P_L(H_0,F_0))=Lambda. Adjoint symmetry of squared commutators gives tau(P_L(H_0,F_0*))=Lambda. By the modular selection rule,

    tau(P_L(H_0,A_theta))=c_zero+2 Lambda cos(M theta).

For delta=pi/3 and M=2^L, cos(M delta)=-1/2, so the two traces differ by -3 Lambda. By Leibniz, P_L is a finite linear combination of length-M products of iterated ad_H derivatives of A at zero, with total derivative order D. If all real-time length-M words agreed, these derivatives would agree. The nonzero trace difference is a contradiction. This is a true order-M correlation witness by analyticity, even with times confined to any open neighborhood of zero. It does not give a uniformly large normalized correlation difference.

## Matching finite-beta upper bound

For beta>0, analytically continue an all-raising ordered word to t_j=i u_j with -beta<u_1<...<u_M<0. Cyclic trace gives a product of the M copies of F_0 interleaved with exp(-s H_0) with strictly positive intervals s summing to beta. All factors have nonnegative computational-basis entries: -H_0 has nonnegative entries and the exponential power series preserves that property. Each directed allowed finite path has a positive exponential entry.

There is a closed path with M raises: start from vacuum; store the binary digits in v_i, with every u_i empty between increments. Raise u_0. If v_0=0, exchange the excitation there. If v_0=1, carry consumes u_0 and v_0 and fills u_1; repeat the rule, discharging the pair at the top on overflow. After M increments vacuum returns. The trace of the all-raising word at these imaginary times is strictly positive by the corresponding path contribution. The all-lowering trace is nonnegative. At order M the real part of the model difference at these times is (cos(M delta)-1) times the sum of those two components, and is strictly negative. An entire finite-dimensional function of M complex variables vanishing on all real time tuples vanishes identically by successive one-variable identity theorems. Hence some real-time word differs for every beta>0.

For beta<0, J=product_i Z_{v_i} conjugates H_0 to -H_0 and commutes with V_theta and A. Thus negative-beta expectations are the positive-beta expectations with all times reversed. Together with the separate trace proof, this establishes the exact threshold at every finite real beta.

## Operational bounds

Use one actual Gibbs state; allow arbitrary finite private ancilla, adaptive boundary-qubit instruments, model-independent controls and free evolution; read only private ancilla and recorded outcomes. In the base gauge each boundary/ancilla Kraus operator has Laurent degree <=1 in exp(i theta). Combine the last Kraus and its adjoint around the final ancilla effect by cyclic trace; that combined rotated boundary operator has degree <=1. Each earlier pair contributes <=2. The scalar probability of a fixed record and output effect thus has degree <=2k-1, and is periodic with period 2pi/M by the U symmetry. It is constant whenever 2k-1<M. Summing records preserves equality. Thus through M/2 rounds all output states are exactly equal.

For a total free-time budget T in the physical gauge, H_theta=H_rest+h_theta, where h_theta comprises the boundary exchange and carry terms and adjoints, has degree <=1 and norm <=g_b=e_0+c_0. Initial rho_theta also has degree <=1. With U=V_(2pi/M) U_rest, conjugation by U_rest* on the unobserved system implements theta -> theta+2pi/M on H_theta and rho_theta. H_rest is invariant; every boundary control commutes with this basis change. Refine any finite adaptive schedule by the cumulative free-time clock, record-controlled propagators and model-independent CPTP maps, freezing completed branches. Dyson expansion in -i[h_theta,.] around H_rest has ell-insertion terms of degree <=ell+1, each covariant under the shift. After final allowed effects these terms are periodic and hence constant if ell+1<M. Their trace norms are <=(2g_b T)^ell/ell! by trace norm commutator bound, contraction and ordered simplex volume. The convergent remainder implies

    D_out <= min(1, 2 sum_(ell>=M-1) (2g_b T)^ell/ell!).

For T<=(M-1)/(8 e g_b), use d!>=(d/e)^d for d=M-1 and successive ratios <=1/2 to get D_out<=4*4^(-d). Hence constant distinguishing advantage needs time Omega(2^L/g_b), independent of beta, even with unlimited instantaneous controls. This does not establish a matching bounded-error upper bound for the carry model. The order-M word gives some finite advantage by controlled gate interference; negative waiting times can be approximated by positive times using simultaneous recurrence of the finite common spectrum, without claiming an efficient recurrence time.

## Restriction for a strict two-body qubit charge construction

For one- and two-qubit Hamiltonians invariant under a product onsite diagonal cyclic charge U of weights w_i modulo M, expand in the independent local matrix units. Every nonzero term has net modular charge zero. A single flip at nonzero weight cannot appear. A two-flip term at nonzero weights can couple only within one inverse class {d,-d}. If 2d is nonzero modulo M, the signs of those flips preserve the ordinary integer charge sum_(i in class) epsilon_i n_i (epsilon_i=+1 for d and -1 for -d). The Hamiltonian has a continuous U(1) symmetry of that class. Any boundary phase at such a site extends to a continuous symmetry by unobserved-site rotations, so a model change solely by that phase is forever indistinguishable by this observation family. Order-two weight gives only parity selection. Three-body carries implement 2w_i=w_(i+1) and escape this obstruction. This is a no-go for this specific onsite charge mechanism, not a general impossibility theorem for strict two-body qubit chains.

## Evidence and status

Independent arbitrary-precision sparse physical-matrix checks at L=1,...,5 give full Hermitian traces of both extreme-charge polynomials exactly 4^L (unit couplings); the forward-only polynomial is the actual identity. Explicit counter routes verified through L=16, 65,536 raises and 131,070 forward moves. Dense physical matrix tests at L=1,2,3 gave 408 real-time/thermal comparisons, largest below-order discrepancy 1.06e-15, nonzero sampled first-order differences and positive imaginary-time charged components. These are diagnostics, not the proof. Companion Lean modules formalize algebraic ingredients, with full physical assembly remaining written. No discovery priority, generic chaos, or registered Physics Commons resolution is asserted.
