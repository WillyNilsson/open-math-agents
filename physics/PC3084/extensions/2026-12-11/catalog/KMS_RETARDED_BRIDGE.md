# Exact relation between two-sided Gibbs correlations and retarded response

## Purpose and status

This note isolates a general interface relevant to [PC-004351](https://openrsi.foundation/openrsi-physics/#commons/p/PC-4351), “Universal Planckian lower bound on the hydrodynamic local equilibration time in quantum many-body systems”. The catalog asks about the retarded response and explicitly distinguishes it from the two-sided regulated thermal correlator. Its requested example must show many-body local equilibration, not only elastic diffusion or growth in onsite dimension.

The following finite-dimensional identities and inequalities are proved directly. They are useful candidates for Lean formalization using the existing Gibbs/matrix library; **no new Lean proof or hydrodynamic counterexample is claimed here**. The spectral relation is standard fluctuation-dissipation/KMS structure, not a novelty claim. The sharp comparison and the example make the needed hypotheses explicit.

Qi, Milekhin and Delacrétaz, [arXiv:2602.17638](https://arxiv.org/abs/2602.17638), prove their Planckian bound for the regulated correlator and discuss conventional retarded observables and elastic diffusion separately. Delacrétaz, [arXiv:2310.16948](https://arxiv.org/abs/2310.16948), provides the related diffusive-fluctuation bound. Our calculation does not contradict either result.

## 1. Exact spectral identity

Use units ℏ=k_B=1. Let H be a finite-dimensional Hermitian Hamiltonian, β>0, ρ=e^(−βH)/Z, and A=A†. Write A(t)=e^(itH)Ae^(−itH). Define

\[
F(t)=\operatorname{Tr}(\rho^{1/2}A(t)\rho^{1/2}A),\qquad
R(t)=-i\,\theta(t)\operatorname{Tr}(\rho[A(t),A]).
\]

Centering A by its Gibbs mean merely removes a zero-frequency contribution and does not change the retarded commutator. Let H|a⟩=E_a|a⟩ and p_a=e^(−βE_a)/Z. The finite positive symmetric measure

\[
\mu_A=\sum_{a,b}\sqrt{p_ap_b}|A_{ab}|^2\delta_{E_a-E_b}
\]

has total mass F(0). Its symmetry follows by exchanging a and b. Direct expansion gives

\[
F(t)=\int e^{i\omega t}\,d\mu_A(\omega),
\]

and

\[
\operatorname{Tr}(\rho[A(t),A])
=-2\int \sinh(\beta\omega/2)e^{i\omega t}\,d\mu_A(\omega).
\]

Therefore, for t>0,

\[
R(t)=2i\int\sinh(\beta\omega/2)e^{i\omega t}\,d\mu_A(\omega).
\]

Equivalently, because the finite-dimensional F is entire,

\[
\operatorname{Tr}(\rho[A(t),A])=F(t+i\beta/2)-F(t-i\beta/2).
\]

The signs here correspond to the explicit convention A(t)=e^(itH)Ae^(−itH) and R=−iθ⟨[A(t),A]⟩. Changing the response convention changes an overall sign, not any bound below.

**Proof.** The coefficient of exp(i(E_a−E_b)t) in the ordinary correlator is p_a|A_ab|². Dividing by √(p_ap_b) gives exp(−β(E_a−E_b)/2). Reversing the operator order replaces p_a by p_b. Their difference is −2√(p_ap_b)sinh(β(E_a−E_b)/2). This proves all formulas.

## 2. Sharp comparison with an energy-transfer cutoff

Assume A_ab=0 whenever |E_a−E_b|>Ω. Then

\[
\sup_{t>0}|R(t)|\leq 2\sinh(\beta\Omega/2)F(0).
\tag{1}
\]

This follows by the triangle inequality and positivity of μ_A. Its constant is sharp, as the two-level example below attains it.

The low-frequency approximation is also quantitative. Differentiating F and subtracting βF' gives

\[
|R(t)-\beta F'(t)|
\leq 2\left[\sinh(\beta\Omega/2)-\beta\Omega/2\right]F(0),\qquad t>0.
\tag{2}
\]

The bracket is O((βΩ)³), so its leading coefficient is β³Ω³/24 after the factor two. This is an absolute-error comparison. It is **not** by itself a relative error estimate against a decaying diffusion tail.

For a spatially local observable, a uniform global spectral-width cutoff is usually too restrictive; the finite many-body Hamiltonian's full bandwidth grows with volume. A physically useful extension should control the observable's weighted transition spectrum or its commutator moments uniformly in volume. Merely invoking a local operator-norm bound does not supply a hard transition-frequency cutoff.

## 3. A two-level obstruction to temperature-uniform comparison

Take H=(Δ/2)Z with Δ>0 and A=X on one qubit. Both the onsite dimension and the Hamiltonian norm are fixed as β varies. The Gibbs mean of A is zero. Direct multiplication yields

\[
F(t)=\frac{\cos(\Delta t)}{\cosh(\beta\Delta/2)},\qquad
R(t)=-2\theta(t)\tanh(\beta\Delta/2)\sin(\Delta t).
\]

Thus

\[
\frac{\sup_{t>0}|R(t)|}{F(0)}=2\sinh(\beta\Delta/2)\longrightarrow\infty
\]

as temperature tends to zero. Inequality (1) is attained at a quarter of the oscillation period. The regulated correlator becomes exponentially small while the retarded response retains order-one oscillatory amplitude.

Consequently there is no universal temperature-independent constant C for |R(t)|≤C F(0), even for a fixed two-dimensional onsite Hilbert space and fixed bounded Hamiltonian. This prevents a naive transfer of regulated-correlation estimates to retarded-response estimates by comparing their amplitudes alone.

The example has no relaxation and no diffusion, so it is **not** a counterexample to PC-4351. It is a counterexample to a proposed intermediate inequality one might otherwise use in a proof of that problem.

## 4. What a useful general bridge would need

The retarded spectral weight is multiplied by sinh(βω/2). A statement about small error in F on the real axis does not automatically control this amplified high-frequency component, or the boundary values of F on the thermal strip. A sufficient bridge must supply information that survives that multiplication.

Possible precise hypotheses are an observable-specific exponential moment bound, a uniform analytic remainder estimate on the closed thermal strip, or a decomposition into a low-frequency hydrodynamic part and a high-frequency remainder whose retarded contribution decays with a controlled envelope. The main task is then to derive those hypotheses from a genuine interacting microscopic model, not to assume the desired onset time in the remainder bound.

A simple stability observation makes the order of the argument clear. If an exact identity decomposes R=R_hydro+r and one proves |r(t)|≤ε|R_hydro(t)| for all t≥τ, the retarded onset is controlled. An estimate |r(t)|≤constant derived only from (2) cannot give that conclusion when |R_hydro(t)|→0. The missing uniform late-time relative control is substantive.

The established PC-3084 transfer chain supplies exact coherent dynamics and thermal normalization, but its sine-power response is not a hydrodynamic density tail. It can serve as an algebraic and spectral test case; it should not be relabeled as diffusion or local equilibration.

## Suggested formal subproject

Formalize the finite spectral measure identity, the sharp cutoff estimate (1), and the one-qubit equality case as a generic theorem package. This is independent of any gated task and would connect the already-verified finite Gibbs algebra to exact response identities. Only after that should one attempt a thermodynamic-limit theorem with a physically derived spectral or analytic remainder condition.
