# What the landmark continuation actually completed

**11 December 2026. Research and derivations: ChatGPT (GPT-6 Astra Pro). Project direction: Willy Nilsson.**

The five branches in the original Physics Landmarks package now have sharper answers to their immediate mathematical questions. The glass calculation extends to every finite chain length and controls every observable in the limiting chain. The measurement calculation now includes the Hamiltonian and uses explicit local noise sources. The strong-CP sector sum has a sharp cutoff theorem. The Yang–Mills spectral-data route has an exact characterization of its limitations. The vacuum candidate has been put into a conventional gravitational action, which reveals physical problems hidden by its one-variable potential.

**No full landmark solution follows from these results.** The most constructive next research lead from this pass is the fast-swap glass model. The clearest correction to the previous direction is that the tiny positive vacuum minimum does not by itself constitute a viable cosmological-constant mechanism. Complete proofs and verification details are linked below; novelty remains an open literature question.

## 1. Glass: from two sites to every finite chain length

The starting package showed that swaps can substantially accelerate an East-model observable while preserving the equilibrium distribution. It supplied a two-site formula and finite numerical examples. The new calculation solves the infinite-swap limit for arbitrary finite chain length N.

Use the source model's fixed excited left boundary, equilibrium excitation probability 0<c<1, constrained single-site heat-bath flips, and unbiased nearest-neighbor swaps. At a fixed excitation count k, rapid swaps explore every arrangement equally. Averaging the original flips over that sector gives an exact birth–death generator with rates

\[
b_k=\frac{c(N-k)(k+1)}N,\qquad
d_k=\frac{(1-c)k^2}N.
\]

This reduced chain has the binomial equilibrium law. For the centered total count f(k)=k−Nc, the Poisson equation has a remarkably short solution: its successive increments are N/(k+1). Evaluating the resulting equilibrium correlation integral gives

\[
\boxed{\tau_\infty(N,c)=\frac{1-(1-c)^N}{c}.}
\]

The result recovers the earlier two-site value 2−c exactly. It also makes the size crossover explicit. When Nc is small, the relaxation time is approximately N. For fixed c and large N, it approaches 1/c. It never exceeds either N or 1/c. For N=8 and c=0.1, the limiting value is 5.6953279 in the model's flip-rate time units. The earlier finite-rate calculation had not reached that limit.

An observable-specific correlation time can miss slower modes, so the continuation also proves a spectral-gap bound for the whole reduced chain:

\[
\boxed{\frac{3+c(N-1)}{3N}\le\gamma_{N,c}
\le\frac{c}{1-(1-c)^N}.}
\]

In particular, its gap is at least c/3 for every N. The lower bound follows from an explicit positive supersolution for the gradient of the birth–death generator. It therefore controls every mean-zero observable of the limiting chain. This is stronger than extrapolating one favorable correlation curve.

The order of limits matters. The proof first fixes N and then sends the swap rate to infinity. It does not assert the same estimate uniformly for arbitrary system size at a fixed finite swap rate. It also describes an intentionally specified stochastic spin model, not the thermodynamic transition or microscopic dynamics of a structural glass. A route toward that broader problem needs additional physics.

**Proof and reproduction:** [FAST_SWAP_EAST.md](glass/FAST_SWAP_EAST.md), [exact verifier](glass/verify_fast_swap.py), [results](glass/fast_swap_results.json).

## 2. Measurement: implementable sources and the full dynamics

The original covariance optimization quantified dephasing and instantaneous energy disturbance. The continuation constructs the noise sources themselves. Independent channels supported on the edges of odd cycles have an exact worst-record dephasing rate: twice the smallest total cycle weight meeting any vertex. When every vertex receives the same weight, the design simultaneously attains the best worst-record rate per energy disturbance and the best selected-coherence rate available from two-site sources under that first optimality requirement. Equal transverse fields make the latter an unconditional optimum within the pair-source class.

This works for all odd rings, balanced triangle networks and Cartesian products of odd rings. It also exposes a genuine geometric limitation. Two triangles sharing a single vertex have a sharp worst-record optimum of 1/3 at unit covariance trace and maximal selected-coherence rate. The balanced five-vertex target would be 2/5. Merely including an odd cycle somewhere in the graph is insufficient.

The more consequential test was to restore the Hamiltonian. For any finite number of spins, nonzero transverse fields and positive dephasing of every distinct record pair, the full generator has one stationary density matrix: the maximally mixed state. Every initial ensemble converges to it. The note proves a positive quantitative spectral bound and keeps its distinction from an operator-norm contraction estimate explicit.

On the long time scale appropriate to strong noise, the populations converge to a classical independent-spin-flip process. Its rates are h_i²/C_ii in the rescaled time, with an explicit finite-time error bound proportional to the inverse noise strength. Two covariance designs with identical diagonals consequently have the same leading switching dynamics even when their selected macroscopic coherences decay at different rates. Finite-noise corrections can distinguish the designs; the verifier includes such an example.

This changes the physical interpretation of the original optimization. Suppressing a coherence faster does not automatically produce a more permanent record. Moreover, stochastic unitary evolution and a collapse-type conditioned state update can produce the same ensemble master equation. The note proves the Born-weighted record limit for the specified update law with zero transverse Hamiltonian, while making clear that selecting that law requires an additional physical assumption. These models therefore provide controlled noise engineering, but do not complete the measurement landmark.

**Proof and reproduction:** [LOCAL_SOURCES_AND_FULL_DYNAMICS.md](measurement/LOCAL_SOURCES_AND_FULL_DYNAMICS.md), [source verifier](measurement/verify_local_sources.py), [dynamical verifier](measurement/verify_full_dynamics.py).

## 3. Strong CP: a sharp answer to the sector-cutoff question

The source exploration used an exactly soluble dilute-instanton sector sum. Its full characteristic function is F_x(θ)=exp[x(cos θ−1)], with sector weights exp(−x)I_|q|(x). At θ=π, positive and negative sector contributions almost cancel. A truncation can therefore have tiny omitted probability mass and still give a very poor relative approximation to the partition function.

The earlier bound established a sufficient linear cutoff. The continuation determines the exact leading asymptotic for the worst relative error over every angle. Write m=K+1 for the first omitted positive sector and c=m/x. The critical slope is the unique positive solution of

\[
c\operatorname{arsinh}c-\sqrt{1+c^2}+1=2,
\qquad c_*=2.23342306374644159516\ldots.
\]

Below that limiting slope the relative error grows exponentially; above it the error decreases exponentially. At m=c_*x+O(1), the error decreases as x^−1/2. The logarithmic transition window is also determined:

\[
m=c_*x-\frac{\log x}{2t_*}+s_x,
\qquad t_*=1.5434046384\ldots,
\]

\[
R(x,K)=(1+o(1))\,0.42026385297\ldots\,e^{-t_*s_x}.
\]

The theorem retains integer-rounding effects. It proves that θ=π asymptotically attains the worst-angle error and identifies its sign. In the subcritical regime, odd cutoffs eventually yield a negative truncated value at that angle. Normalizing the truncated probability distribution does not remove this defect.

The proof uses exponential tilting, a uniform local Fourier estimate, a summable bound for the whole omitted tail and a global angular envelope. Supporting calculations use stable Bessel-tail evaluation at 100 decimal digits, 20 slope cases, four transition-window cases and four independent direct-sum comparisons. They are numerical diagnostics, not interval certificates. This completes the stated cutoff problem for the model. It does not explain the physical QCD angle or supply a strong-CP protection mechanism.

**Proof and reproduction:** [SHARP_CUTOFF.md](strong_cp/SHARP_CUTOFF.md), [verifier](strong_cp/verify_sharp_cutoff.py), [results](strong_cp/sharp_cutoff_results.json), [independent agent audit](strong_cp/AUDIT_SHARP_CUTOFF_YM_AGENT.md).

## 4. Yang–Mills: exactly which gaps finite correlators can support

The earlier transfer-operator certificate still needed control outside a measured finite dictionary. The continuation determines the complete ambiguity of generic finite matrix-valued correlator data, even when the observables jointly generate the entire excited-state Hilbert space.

Given exact moments M_0 through M_(2n+1), form the block Hankel matrices H_0=(M_(i+j)) and H_1=(M_(i+j+1)). Under the strict conditions H_1>0 and H_0−H_1>0, let ρ be the largest generalized eigenvalue of the pair (H_1,H_0). The possible spectral gaps among the specified transfer models are exactly

\[
\boxed{0\le\Delta\le-\log(\rho)/\tau.}
\]

The upper endpoint is attained by a finite polynomial-space construction. Every smaller gap is attained by adding a carefully weighted continuous spectral component and reconstructing the residual moments. At gap zero there is no second vacuum eigenvector. The observable family is jointly cyclic, so the low-energy states are observable rather than hidden in an unrelated added sector.

The exact two-observable example has ρ=4/5. Its four supplied noncommuting matrix moments agree for a gapped model and a gapless model. All identities and positivity certificates are rational. The theorem also shows that uniformly accurate absolute correlator data at every time cannot robustly exclude an arbitrarily light, sufficiently small spectral contribution. Singular boundary moment data are an explicit exception to the generic ambiguity.

These countermodels have not been shown to satisfy four-dimensional Yang–Mills locality or gauge dynamics. They establish the limits of the proposed inference procedure. A Yang–Mills completion still requires an independent estimate using the actual theory to exclude the remaining all-state possibilities.

**Proof and reproduction:** [MATRIX_GAP_ENVELOPE.md](yang_mills/MATRIX_GAP_ENVELOPE.md), [exact verifier](yang_mills/verify_matrix_gap_envelope.py), [results](yang_mills/matrix_gap_results.json).

## 5. Vacuum energy: the minimum survives mathematically, but its completion has problems

The original two-threshold potential has a rigorously enclosed positive local minimum. The new work derives the ordinary five-dimensional Einstein-frame reduction and supplies a healthy free matter sector producing the desired relative winding terms. It therefore answers two concrete questions that were previously assumptions.

That derivation also fixes the scalar controlling the compact dimension, called the radion. Its mass relative to the Hubble scale associated with the minimum is 353.5626627…, independent of the overall potential amplitude. If the vacuum scale is cosmological, the radion remains very light. With ordinary minimally coupled brane matter, its unscreened linear gravitational response has PPN parameter γ=1/2, in conflict with the Cassini measurement near one. An independently derived screening or stabilization mechanism could change that response; the potential alone does not provide it.

The density calculation is global for the specified function. Adding conserved rest-mass density ρ produces the effective potential V_eff=Fv(x)+ρ√(x_0/x). The analytic and interval argument proves

\[
382.94<\frac{\rho_{\rm crit}}{V_0}<384.
\]

For ρ≥384V_0 the derivative is negative for every positive radius: no homogeneous stationary point remains. Analytic inequalities handle the two infinite tails of the radius domain, and 149 interval cells certify the remaining compact interval. This does not establish decompactification inside finite objects, whose gradients and boundary conditions must also be solved.

Finally, an allowed local bulk vacuum counterterm changes the minimized energy with strictly positive derivative L_ref²/L_min. The radion cannot cancel that infinitesimal vacuum shift by readjusting its radius. An explicit conventional one-loop threshold from the chosen free fields is roughly 1.7×10^55 times the tiny toy minimum in magnitude before its finite cosmological counterterm is chosen. That comparison is scheme dependent as an absolute vacuum-energy prediction, but makes the missing protection concrete.

The separate projectable-lapse proposal imposes a constraint absent from ordinary dimensional reduction. Its cancellation rule and the conventional local radion cannot be combined without deriving a common theory. The next viable step must resolve that action-level question, rather than further tuning the one-variable minimum.

**Proof and reproduction:** [RADION_COMPLETION_AUDIT.md](vacuum/RADION_COMPLETION_AUDIT.md), [interval verifier](vacuum/verify_radion_completion.py), [results](vacuum/radion_completion_results.json).

## Verification and publication standard

The package provides complete written proofs for the stated model results and six self-contained verification scripts. Rational certificates, interval calculations and ordinary numerical diagnostics are identified separately. All six scripts passed both locally and in [clean GitHub Actions run 48806222472](https://github.com/WillyNilsson/open-math-agents/actions/runs/48806222472), using the pinned dependencies. The [verification receipt](verification/GITHUB_ACTIONS_RECEIPT.md) identifies the exact tested commit and retained artifact. The accompanying review record describes the independent agent checks and their limits.

This publication preserves the work as reviewable research with precise claims. It supplies neither external scientific acceptance nor a new Lean formalization of these analytic theorems. Any later full-landmark submission must include the presently missing physical argument, together with a fresh check of the target problem's exact requirements.
