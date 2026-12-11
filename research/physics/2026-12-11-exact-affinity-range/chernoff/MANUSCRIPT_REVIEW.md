# Review of the completed Chernoff manuscript

**Date:** 11 December 2026. **Status:** mathematical and scope review PASS; one minor diagnostic-description correction below. No frozen source was edited.

Reviewed file: `research/physics/2026-12-11-exact-affinity-range/chernoff/CHERNOFF_THEOREM.md`.

Reviewed SHA-256: `33fffab9d566a4b1be701033c2e4a01b7a29f2a1c72815b189148fe29800b0b6`.

## Main findings

1. **The stronger logarithmic-width theorem is supported by a complete written proof.** For `Y=log σ`, `L=log ρ−log σ` and `B=M I−L`, the matrix `B` is positive semidefinite with spectrum in `[0,M−m]`. Stahl's theorem therefore supplies the positive measure on the asserted interval. Multiplication by `exp(tM)` and the pushforward `u=M−v` give the integral representation on `[m,M]` with the correct sign. Only nonnegative transform arguments are used. No analytic continuation, finite atomicity, or commutation hypothesis is being smuggled into this step.

2. **The normalization and overlap comparison are correct.** The measure has total mass `Z(0)=Tr σ=1` and exponential mean `Z(1)=Tr ρ=1`. The scalar lemma is explicitly stated and proved for a general probability measure, so it accommodates the continuous part of the BMV measure. Golden–Thompson gives `Z(s)≤Q_s` in exactly the direction needed. The endpoint and zero-width cases are covered by the scalar lemma.

3. **The relationship between widths and the Gibbs corollary are correct.** Operator monotonicity of logarithm gives `log a I≤L≤log b I`, hence `D≤h`; there is no invalid inference that matrix exponential preserves operator order. For Gibbs states, the scalar normalization term drops out of spectral width, and negative beta is correctly handled by `|beta|`. Symmetric commuting qubits attain both width-only bounds. The stated small- and large-width asymptotics are correct.

4. **The direct Hilbert-distance proof still passes.** It uses actual positive semidefinite prepared states, the correct Lieb-concavity direction, and the correct scalar constants. Common-support compression completes the finite-distance singular case. Unequal supports make the original formulation trivial, as stated.

5. **The verification and priority language is appropriately limited.** The manuscript distinguishes a written proof using established trace theorems from the adjoining Lean affinity certificates, calls the reviewers internal AI reviewers, and does not claim continued openness or priority. I found no mathematical overclaim in the theorem statements.

## Source context independently checked

- Stahl, arXiv:1107.4875v3: Theorems 1–2 and equation (1.15) explicitly give positivity and support inside the spectral interval of `B`. The hypothesis is positive semidefinite `B`; the temporary positive-definite assumption in the proof is removed by Lemma 3. This covers the manuscript's singular `B=M I−L`.
- Rey-Bellet's downloaded author manuscript: Lemma 4.7, equation (48), printed pages 25–26, states the probability-measure representation for `Tr exp(log σ+tL)` on the spectral interval, credits Stahl and Heinävaara, and permits a continuous component. Its title and 9 November 2026 date match the citation. The actual PDF SHA-256 independently matches `43c2393f7992a3b814c090db39d42355d16148b36c0bcdd16690c4a77c8a8012`. The new theorem does not depend on the other claims of that recent manuscript because Stahl is applied directly.
- Hiai–Mosonyi, arXiv:1604.03089v4: Example 4.5 explicitly gives `Tr(σ #_s ρ)≤Tr(ρ^s σ^(1−s))` for `0<s<1`, consistent with the cited comparison. The citation is contextual, not a missing step in the binary proof.
- Thompson's 1965 primary paper states the required Golden–Thompson trace inequality. The original RKW conjecture and Lieb citation were also checked in the earlier review in this directory.

## Minor editorial correction

Section 6 currently says the root diagnostic checks “25 orders each, including optimized Chernoff parameters.” The script actually uses **25 fixed grid orders for the two comparison inequalities, plus a separate scalar minimization for the Chernoff bounds**. Suggested wording: “at 25 fixed orders per pair, with separate numerical minimization over the Chernoff parameter.” The recorded 10,500 grid comparisons, 420 state pairs, and 70 high-precision scalar cases are accurate. This is a reporting precision issue, not a mathematical blocker.
