# Bounded primary-literature comparison: East dynamics with excitation exchanges

12 December 2026. Project direction: Willy Nilsson. Search, generator comparison, and report: ChatGPT.

## Finding and scope

**This bounded search did not locate a primary paper with both the project's exact generator and its all-rate spectral-gap/count-IAT crossover theorem. This does not establish novelty or priority.** Several close antecedents are substantial enough that they should accompany any description of the result. The strongest additional mathematical comparison found is the coalescing and branching simple symmetric exclusion process (CBSEP); the closest earlier East crossover model uses partially asymmetric facilitation.

The search examined six primary papers and their explicit transition rules. It did not exhaust citation networks, older reaction-diffusion classifications, theses, or unpublished work. The existing project literature note already credits the sharp intrinsic East asymptotic and the pruning/interval-growth method. Those attributions remain essential and are not re-audited here.

## 1. Exact target of the comparison

Write an excitation as `1`. On sites \(1,\ldots,N\), with \(\eta_0=1\) fixed, the generator under consideration is

\[
L_{c,\epsilon}f(\eta)=
\sum_{i=1}^{N}\eta_{i-1}\bigl\{
c[f(\eta^{i,1})-f(\eta)]
+(1-c)[f(\eta^{i,0})-f(\eta)]\bigr\}
+\epsilon\sum_{i=1}^{N-1}[f(\eta^{i,i+1})-f(\eta)].
\]

The last operation exchanges the two excitation bits, with no facilitating constraint. The boundary is not exchanged. Adding this term leaves every original heat-bath flip clock unchanged. Its equilibrium distribution on the dynamic sites is Bernoulli product measure with parameter \(c\).

The quantities being compared are the spectral gap \(\gamma_N\) and the equilibrium total-count integrated autocorrelation time \(\tau_N\), normalized by \(Nc(1-c)\). Persistence times and tracer diffusivities are different observables.

The project targets \(\gamma\asymp\min\{c,\epsilon c^2\}\) in its stated large-volume/bulk algebraic-rate regime, with the corresponding reciprocal count-IAT order. Its all-rate result is a leading-logarithmic statement: for \(\ell=\log(1/c)\), the logarithms of both \(\tau_N\) and \(\gamma_N^{-1}\), divided by \(\ell^2\), have the profile

\[
\ell^{-2}\min\left\{\frac{\ell^2}{2\log2},\log_+(1/\epsilon)\right\}+o(1),
\]

uniformly over the rate and the stated finite-volume range \(Nc^4\ge4\). This is the scope recorded in the project's `weak_swap/GROWING_CUTOFF_CROSSOVER.md`, equations (7a)–(8). In particular, a zero profile for fixed positive exchange rate does not mean a bounded relaxation time. This literature check does not independently certify the project proof or its Lean status.

## 2. Concrete comparison with the closest reaction-diffusion generators

The following are contributions of one local bond generator. A flip of the left site of that bond in the full East process can also be enabled by its external left neighbor.

| Local transition | Project: East plus swaps | CBSEP [3], parameter \(p\) | Solvable coagulation/decoagulation [4] |
|---|---:|---:|---:|
| \(10\to11\) | \(c\) | \(p/(2-p)\) | \(\Delta p_h\) |
| \(11\to10\) | \(1-c\) | \((1-p)/(2-p)\) | \(q_h\) |
| \(01\to11\) | \(0\) | \(p/(2-p)\) | \(\Delta q_h\) |
| \(11\to01\) | \(0\) | \((1-p)/(2-p)\) | \(p_h\) |
| \(10\to01\) | \(\epsilon\) | \((1-p)/(2-p)\) | \(p_h\) |
| \(01\to10\) | \(\epsilon\) | \((1-p)/(2-p)\) | \(q_h\) |

For [4], its hopping parameters \(p,q\) have been renamed \(p_h,q_h\) to avoid confusing them with a density. The table comes directly from [3, Section 1.1] and [4, Section 1.1, equation (4)].

**CBSEP is the strongest nearby rigorous source.** Hartarsky–Martinelli–Toninelli [3] prove relaxation and logarithmic-Sobolev bounds on finite graphs. Their chain resamples a nonempty edge, uses both facilitation directions, and conditions the equilibrium measure on at least one particle. Hopping and coalescence have tied rates. Corollary 3.1 gives relaxation time of order \(n^2\) on a one-dimensional torus when \(p=\Theta(1/n)\). These facts make it relevant to the diffusive part of the project, but do not identify the fixed-boundary, two-parameter East generator. No transfer of their theorem to that generator was proved in this check.

**The exact-solvability result also has a rate mismatch.** Crampé [4] computes spectra for a specific coagulation/decoagulation family and integrable inhomogeneities. Its hopping and removal rates are linked. Matching both positive symmetric hopping directions requires \(p_h=q_h>0\), which retains both removal directions; the project's oriented bond operator has only one. Thus this displayed solvable family is not an exact parameter specialization of the target generator, even after a common clock rescaling.

## 3. East crossover papers and diffusion results that require distinction

| Primary source | What was checked | Relation to the target |
|---|---|---|
| Buhot–Garrahan (2001) [1] | Equation (1) has single-spin moves \(11\to01\) at \(b\), \(01\to11\) at \(ba\), \(11\to10\) at \(1-b\), and \(10\to11\) at \((1-b)a\), where \(a=e^{-1/T}\). | A direct earlier fragile-to-strong crossover antecedent. Defects move through successive flips and a temporary extra excitation. There is no elementary \(10\leftrightarrow01\) clock. Its parameter printed as epsilon is the Boltzmann factor, not an exchange rate. It does not supply the target's sharp spectral-gap/count-IAT theorem. |
| Choi–Kim–Jung (2015) [2] | Section II, equation (2), uses \([b n_{i+1}+(1-b)n_{i-1}]\min\{1,e^{-\Delta H/T}\}\) for single-spin flips. | Another asymmetric FA/East interpolation, studying persistence and tracer diffusion. It confirms the distinction between changing facilitation directions and adding independent excitation exchanges. |
| Gutiérrez–Garrahan–Jack (2019) [5] | Sections 2.1–2.2 soften the East constraint and introduce auxiliary local softness variables; swaps exchange those variables. Equation (8) already discusses \(\tau_{\rm soft}\sim\min(\tau_{\rm East},1/\epsilon_{\rm soft})\). | Both the state space and swapped variable differ. The broad idea of competing relaxation channels, including a minimum-of-timescales formula, is an established antecedent and should not be presented as a new idea of this project. |
| Blondel (2015) [6] | Introduction, followed by Theorem 3.3: a tracer moves in a KCM environment that the tracer does not influence. | Rigorous East tracer-diffusion results concern a probe of the environment. They do not add diffusion moves to the environment's excitation configuration. |

## 4. Consequences for attribution and further checking

The inspected papers do not jointly match unchanged oriented heat-bath clocks, a fixed left excitation, independent symmetric nearest-neighbor excitation swaps, and the project's stated spectral-gap/count-IAT crossover. This conclusion is limited to the inspected sources.

The appropriate public wording remains: the project establishes its stated results for a specified generator, using credited East-model inputs; a bounded comparison found related crossover and reaction-diffusion work, but mathematical priority has not been established. A serious priority assessment should begin with the CBSEP and asymmetric-facilitation citation networks. That is a suggested next bibliographic step, not a claim that those sources cannot imply the result by additional comparison arguments.

## Primary sources inspected

1. A. Buhot and J. P. Garrahan, *Crossover from Fragile to Strong Glassy Behaviour in Kinetically Constrained Systems*, Physical Review E **64**, 021505 (2001). [DOI](https://doi.org/10.1103/PhysRevE.64.021505); [author manuscript](https://arxiv.org/abs/cond-mat/0104340). Checked equation (1) and the following diffusion/crossover discussion.
2. S.-W. Choi, S. Kim, and Y. Jung, *Dynamic Heterogeneity in Crossover Spin Facilitated Model of Supercooled Liquid and Fractional Stokes-Einstein Relation*, Journal of Chemical Physics **142**, 244506 (2015). [DOI](https://doi.org/10.1063/1.4922932); [author manuscript](https://arxiv.org/abs/1510.06104). Checked Section II, equation (2).
3. I. Hartarsky, F. Martinelli, and C. Toninelli, *Coalescing and branching simple symmetric exclusion process*, Annals of Applied Probability **32**(4), 2841–2859 (2022). [DOI](https://doi.org/10.1214/21-AAP1750); [author manuscript](https://arxiv.org/abs/2006.01426). Checked Sections 1.1–1.2.1, Theorem 1 and Corollary 3.1.
4. N. Crampé, *Analytical results for a coagulation/decoagulation model on an inhomogeneous lattice*, SciPost Physics **2**, 006 (2017). [DOI](https://doi.org/10.21468/SciPostPhys.2.1.006); [author manuscript](https://arxiv.org/abs/1612.07036). Checked Section 1.1 and equation (4); spectral scope from the introduction.
5. R. Gutiérrez, J. P. Garrahan, and R. L. Jack, *Accelerated relaxation and suppressed dynamic heterogeneity in a kinetically constrained (East) model with swaps*, Journal of Statistical Mechanics (2019), 094006. [DOI](https://doi.org/10.1088/1742-5468/ab39d8); [author manuscript](https://arxiv.org/abs/1901.07797). Checked Sections 2.1–2.2, equations (2), (8), and (13), and the swap definitions.
6. O. Blondel, *Tracer diffusion at low temperature in kinetically constrained models*, Annals of Applied Probability **25**(3), 1079–1107 (2015). [DOI](https://doi.org/10.1214/14-AAP1017); [author manuscript](https://arxiv.org/abs/1306.6500). Checked the introduction and statement of the East diffusion comparison.

### Bounded search record

Fourteen targeted query formulations were used: East with diffusion/spectral gap; East exchange/nearest neighbor; East hopping; asymmetric spin-facilitated fragile/strong crossover; East exchanges excluding quantum/softness results; East diffusing defects; East Glauber/Kawasaki; East unconstrained diffusion; East `10`/`01` exchange; East coagulation; East branching/coalescing; asymmetric coagulation/decoagulation spectral gap; the exact CBSEP title; and the Crampé title/rates. Primary manuscripts, rather than secondary summaries, determined the generator comparisons. No additional expansive search is implied by this record.
