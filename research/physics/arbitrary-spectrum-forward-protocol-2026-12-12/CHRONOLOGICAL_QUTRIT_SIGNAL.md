# Constructive chronological boundary discrimination in the actual fixed qutrit chain

Research directed by Willy Nilsson; written derivation and independent checks by ChatGPT, 12 December 2026.

This obtains a direct physical forward-time protocol without granting global routing. It solves the nonzero-advantage round-complexity scaling up to a factor of two, and gives a quantitative constant-error upper bound with independent fresh system preparations. The one-copy fixed-memory constant-error optimum remains unresolved.

## 1. Exact nonzero advantage in at most M rounds

Use the fixed unit-strength family H_0,H_theta of EXPLICIT_QUTRIT_HIERARCHY.md, theta=pi/3, D=2*3^L, M=2^L, L>=1. Let A=X be the boundary probe, and define the contrast f(t_1,...,t_M) between the two normalized Gibbs words A(t_1)...A(t_M).

The previously proved all-temperature exact first correlation order theorem asserts f is not identically zero on real times, and the earlier exact round bound says every finite adaptive observer with at most M/2 boundary interactions has identical output. These are used as earlier written theorems, not as whole-physical Lean theorems.

Finite matrix exponentials give a real-analytic (indeed entire) f in independent time variables. If it vanished on the nonempty open ordered simplex T>t_1>...>t_M>0 for any T>0, the real analytic identity theorem (or successive one-variable uniqueness on a contained box) would imply it vanishes everywhere. Thus there are strictly ordered real times within any positive horizon T with nonzero contrast. No lower bound on its magnitude follows from this analytic argument alone.

Prepare a single private ancilla in |+>. During common forward evolution, apply the controlled boundary gate X at times t_M,...,t_1 in this increasing chronological order, on ancilla branch one only. The interaction-picture overlap of the two ancilla branches is exactly the ordered Heisenberg word A(t_1)...A(t_M). Thus at the final ancilla readout the complex off-diagonal signal is that Gibbs word (up to conjugation and the factor 1/2), and the difference between the two ancilla output density matrices has trace distance |f|/2. Measuring the appropriate equatorial Pauli yields nonzero discrimination advantage. Only M boundary interactions, one private ancilla qubit and nonnegative waits are required. No controlled unknown evolution, inverse unknown wait, or additional system access.

Consequently, for any finite real inverse temperature, the minimum number of boundary interaction rounds needed for any nonzero discrimination advantage, allowing arbitrary finite private memory, lies between M/2+1 and M. The upper construction uses only one private qubit. This determines Theta(2^L) scaling, not the fixed-accuracy round optimum. The infimum of possible nonzero-signal horizons is zero; the signal itself can be arbitrarily tiny. This does not contradict any earlier time lower bound for fixed positive advantage.

## 2. Quantitative short-time signal at infinite temperature

We now give an explicit all-size lower bound on a nonzero signal with chronological times, for the fixed unit-strength family at beta=0.

Let s=2M, B=L+2, and Omega=2B M^2(s+1). The bound ||H_a||<=B follows by the sum of local term norms (L+1 unit off-diagonal pairs plus one projector). The earlier exact homogeneous witness
R_0=F, R_(j+1)=[H,R_j]^2,
W=([H,[H,R_(L-1)]])^2
has M source factors, exactly s=2M Hamiltonian factors, and tr W(H,F)=2^(L+1). Its contrast for the phase-rotated physical X probe is -3*2^(L+1)/D in normalized trace, by the modular charge selection and transpose argument. Each commutator is a derivation on a product. Therefore W(H,A) is a finite linear combination of derivatives of the length-M Heisenberg word at the common origin, all of total derivative order s (including the fixed powers of i). In particular the degree-s homogeneous Taylor polynomial of f at zero is nonzero.

Define the homogeneous directional derivative polynomial
P(v)=d^s/du^s f(u v_1,...,u v_M) at u=0.
It is nonzero by the preceding Taylor coefficient statement, and has degree at most s in every variable. For j=1,...,M choose
v_j in {(M-j)(s+1)+1,...,(M-j)(s+1)+s+1}.
These intervals each have s+1 distinct positive integers, and every such tuple is strictly decreasing. A nonzero multivariate polynomial of individual degree at most s cannot vanish on their entire Cartesian product. Proof by induction in the number of variables: as a univariate polynomial in the last variable it cannot have s+1 distinct roots unless every coefficient polynomial vanishes on the remaining product; apply induction. Thus some integer tuple v has P(v) nonzero. Its choice can be found by exact finite enumeration of directional derivatives, using polynomial arithmetic; no exponentially precise root or eigenvalue calculation is assumed.

Since the physical H_0 entries are integers and H_theta is obtained by conjugation by the sixth root z=exp(i pi/3) on the boundary bit, its entries are in Z[z], z^2-z+1=0. Heisenberg derivatives introduce factors i^k; the total order s is even, so their product contributes i^s in {+1,-1}. Multinomial coefficients and v_j are integers. Consequently D P(v) is a nonzero member of Z[z], which has form x+yz with integer x,y, with squared complex modulus x^2+xy+y^2. That positive integer is at least one. Hence |P(v)|>=1/D. (Equivalently the sixth-root integer ring has minimum nonzero complex modulus one.) This exact lattice estimate, rather than a generic spectral spacing estimate, is crucial.

Set h(x)=f(x v_1/Omega,...,x v_M/Omega). For real x and every k>=0, |h^(k)(x)|<=2: a kth derivative of each Heisenberg factor has norm at most (2 B v_j/Omega)^k, and the multinomial Leibniz rule bounds the kth derivative of each unitary word by (sum_j 2B v_j/Omega)^k<=1. Subtract the two normalized traces. In particular |h^(s)(0)|>=1/(D Omega^s). Its Taylor polynomial Q_N of degree N>=s has degree-s coefficient magnitude >= A=1/(D s! Omega^s). On [0,1] the integral Taylor remainder gives |h-Q_N|<=2/(N+1)!.

## 3. Interpolation gives an explicit sampled signal

For a degree-N polynomial Q (complex coefficients), interpolate at x_i=i/N, i=0,...,N. The Lagrange basis polynomial at i is
prod_(j≠i)(x-j/N) / prod_(j≠i)((i-j)/N).
The sum of absolute coefficients of the numerator is at most prod_(j≠i)(1+j/N)<=2^N; the denominator magnitude is i!(N-i)!/N^N. Therefore the sum over i of the absolute values of the degree-s Lagrange coefficients is at most
2^N N^N sum_i 1/(i!(N-i)!) = 4^N N^N/N! <= (4e)^N <12^N.
The factorial inequality N! >=(N/e)^N follows, for example, by comparing sum_(j=1)^N log j with integral_1^N log x dx. It follows that
A <= 12^N(max_i |h(i/N)|+2/(N+1)!).
Take N=256s. To check explicitly that the tail term is <=A/2, use s>=4, D<=s^2, B<=s, Omega<=4s^4. Thus D s! Omega^s <= (4s^6)^s. Also (N+1)! >= (N/2)^(N/2), so
(N+1)! / 12^N >= ((8/9)s)^(128s) >= (s/2)^(128s) >= s^(64s) >= 4(4s^6)^s.
Every comparison holds for s>=4. Hence there exists a positive node i/N with
|h(i/N)| >= 1/(2 D s! Omega^s 12^N).
The zero node gives f=0, so a nonzero node is positive. Its physical times t_j=i v_j/(N Omega) are strictly ordered, nonnegative, and at most v_1/Omega <=1/(2B) (indeed <=1/(2BM)). This is a rigorously finite short-time experiment, with very small guaranteed signal. Define the conservative signal c=1/(4 D s! Omega^s 12^N), half the existence bound. The node search can use certified matrix exponential approximations until a contrast of at least c is certified; the strict slack ensures termination. The two candidate matrices are known descriptions, so the protocol can be precomputed without querying the unknown system.

## 4. Reliable discrimination with fresh independent system preparations

The chronological ancilla experiment above has memory trace distance at least c/2. Choose either its X or Y readout, whichever gives the larger absolute difference of mean outcomes; this difference is at least c/sqrt(2). The choice and the midpoint threshold are computable from the known models, with arbitrarily small extra precision and slack in c if needed. For R independent fresh preparations of the system at beta=0 and fresh pure ancilla preparations, average the +/-1 outcomes. Hoeffding's inequality bounds either hypothesis's midpoint-threshold error by exp(-R c^2/16). Thus R=ceil(16 c^(-2) log(1/eta)) experiments suffice for error at most eta, assuming exact threshold/readout selection; increasing the constant absorbs certified classical rounding. Since log(c^(-1))=O(s log(s)+s log(Omega)+N)=O(L 2^L), the repetition count, total boundary gate count and total unknown evolution time (summing these short runs) are exp(O(L 2^L)) at any fixed target error.

**Access distinction:** fresh independent system preparations and pure ancilla resets are not the earlier one-copy coherent-memory model. Preparation cost is not included in this upper bound. Repeating the circuit on one disturbed system is not justified by this proof. The result is a direct constructive upper for a repeated-preparation observation model and a weak-signal single-copy protocol; it does not match the physical fixed-error 3^L/a lower bound in the original model. The previous very conservative one-copy forward-only synthesis upper bound remains the known fixed-memory bound in this investigation. No claim of efficient classical precomputation, exact nonzero signal under arbitrary perturbations, or asymptotically optimal repetitions is made.

## 5. Independent diagnostics and formalization

The actual full physical matrices were tested at L=1,2,3. A finite-field directional derivative search modulo the prime 1009 (sixth root 375) found nonzero exact directional derivatives, and independent real-time chronological word and controlled-gate Ramsey simulations agreed. For representative time directions, a numerical search over horizons <=10 found contrasts 0.5057792561, 0.1667234012 and 0.01200826536 respectively. These are illustrative finite-size values and not the tiny certified general lower bound or an optimality claim. Reproduction code accompanies the public note.

ForwardSignal.lean targets the exact lattice norm, ordered time-grid construction and finite interpolation certificate. The physical derivative identity, finite polynomial nonvanishing, Taylor and Lagrange estimates, and statistical inference remain written proofs. Lagrange interpolation, the real analytic identity theorem and Hoeffding's inequality are standard. This is standalone research, not a priority or external-review claim.
