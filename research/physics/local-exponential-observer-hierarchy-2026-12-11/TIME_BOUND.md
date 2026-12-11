# Exponential total-evolution-time lower bound

Research directed by Willy Nilsson; derivation and checks by ChatGPT, 11 December 2026.

Use the notation of PROOF.md, with L≥3, M=2^(L−1), local strength g>0 and the isospectral H_0,H_1.

The models differ only in the first controlled edge angle, by π/M up to sign. Write Δ=||H_1−H_0|| in full operator norm. On each selector block the change of that edge is conjugation by an onsite Z rotation at one endpoint. Its angle derivative is i[Z/2,h_edge], of norm at most ||h_edge||≤g. All other terms cancel. Thus Δ≤πg/M on every block and on the full physical Hilbert space.

Start in the actual Gibbs state of the unknown model at finite real inverse temperature β. Allow arbitrary model-independent controls and measurements, including global ones, interspersed with evolution under the unknown Hamiltonian. Count total free evolution duration T on every adaptive branch. No extra copies at no cost or direct access to the model description.

Duhamel's identity and unitary invariance give ||exp(−itH_1)−exp(−itH_0)||≤Δt for t≥0. The half-diamond norm difference of the corresponding unitary channels is therefore at most Δt: split their difference on an arbitrary input into two terms and use the trace-norm product bound, including ancilla identities. For fixed schedules, telescoping and channel contractivity bound total channel difference by ΔT. For a finite adaptive protocol with worst-branch budget T, the same statement follows recursively: at a decision node spend t, then every child has remaining budget at most T−t; the controlled collection of child channels on the classical record register has half-diamond distance bounded by the maximum child bound. Induct on the protocol tree.

The initial Gibbs-state separation also has a uniform bound. Isospectrality gives the same partition function Z_β. The exact exponential difference formula is

    exp(−βH_1) − exp(−βH_0) = −β ∫_0^1 exp(−(1−s)βH_1)(H_1−H_0)exp(−sβH_0) ds.

For 0<s<1, Schatten Hölder with exponents 1/(1−s), infinity and 1/s bounds the integrand's trace norm by Δ Z_β; the endpoints follow by continuity. Divide by the common partition function: ||ρ_1−ρ_0||_1≤|β|Δ. Combine initial trace distance and channel difference. The final trace distance D_out (half trace norm) obeys

    D_out ≤ min(1, Δ(T+|β|/2)) ≤ min(1, (πg/M)(T+|β|/2)).

With equal prior probabilities, any protocol of error at most ε<1/2 requires D_out≥1−2ε, so

    T ≥ (1−2ε) M/(πg) − |β|/2.

At infinite temperature, even global controls cannot perfectly distinguish this pair using less than M/(πg) total unknown evolution time. The matching forward-only boundary protocol takes π L M/(2g), within a factor π² L/2 of this lower bound. Thus exponential elapsed free evolution is necessary for this pair at fixed g, β and error, although an optimal polynomial prefactor is not established.

The result does not claim that every high-order observational hierarchy must involve close Hamiltonians or exponential time. The full trace-norm and hybrid proof is written, not Lean formalized.

Direct spin-sector diagnostics at L=3,4,5 passed 280 Gibbs trace-norm and unitary Duhamel comparisons and the Hamiltonian norm bound; see scripts/check_time_bound.py. Numerical results are checks only.
