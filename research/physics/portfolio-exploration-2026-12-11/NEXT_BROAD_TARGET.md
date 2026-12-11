# PC5540: a broad next target, with a precise first bridge

**Assessment, 11 December 2026.** This is a credible general-dynamics research direction, not a completed result. The public catalog marks PC-005540 **partially resolved**, with Lean verification. Its scope is finite-range one-dimensional chains of fixed local dimension, uniformly bounded local interaction strength, product initial states, and a single spatial cut. Constants must be independent of chain length, time and Rényi index; static and measurable driven Hamiltonians are separate classes. The public scoped upper-bound targets, after fixing the local energy scale, are

$$E_\alpha(t)\le K(t+\alpha^{-1})\quad\text{(static)},\qquad
E_\alpha(t)\le K(t/\alpha+\alpha^{-2})\quad\text{(driven)},\qquad0<\alpha<\tfrac12.$$

The broader question also asks for matching lower bounds. No gated task or checker was accessed for this assessment. [1]

## What is already known, and what remains

- **Fixed-index linear time growth is established.** Toniolo–Bose prove a chain-length-independent linear-in-time bound for every fixed positive Rényi index, starting from product states under strictly local dynamics. This alone does not control its constant sharply as the index tends to zero. [2]
- **The older joint estimate is weaker than the target.** Kim et al., §IX, Lemma 22 and equations (392)–(394), give static low-rank approximation with $\log D=\widetilde O(\sqrt{t\log(1/\epsilon)+t^2})$ and the associated $E_\alpha(t)=\widetilde O(t)/\alpha$ bound. Their instantaneous-rate threshold at $\alpha=1/2$ does not prevent finite-time bounds below that threshold. [3]
- **The September 2026 preprint supplies explicit joint bounds.** Specializing Mackay et al., §VIII, Lemma 37 and Theorem 6, to fixed local parameters and one cut, put $T=1+t$. For $0<\alpha<1/2$, its bounds imply, with size-independent $C$,

$$E_\alpha^{\rm st}\le C\left[T\log(e+T)+\alpha^{-1}\log^2(e+T+\alpha^{-1})\right],$$
$$E_\alpha^{\rm dr}\le C\left[T\log(e+T)+\frac T\alpha\log^2(e+T+T/\alpha)+\alpha^{-2}\log^3(e+T+\alpha^{-2})\right].$$

The driven theorem assumes strongly measurable, locally integrable local terms, uniformly bounded single-site strength and a spatial diameter-tail bound; finite range satisfies that spatial assumption. No temporal smoothness or assumed common operator basis is required. At fixed time, the remaining upper-bound losses are $\log^2(1/\alpha)$ and $\log^3(1/\alpha)$. [4]

**Quantitative remaining target:** remove these logarithms uniformly. The static/driven index distinction is prior work. Its matching lower constructions use exponentially decaying interactions of unbounded range; the driven construction also permits arbitrarily short switching stages. Their optimality therefore does not automatically transfer to the catalog's strictly finite-range subclass. [4]

## One concrete first lemma: count small Schmidt weights correctly

Let $p_j>0$ be the nonzero eigenvalues of a finite density matrix, with $\sum_jp_j=1$, write $E_\alpha=(1-\alpha)^{-1}\log\sum_jp_j^\alpha$, and define $N(x)=\#\{j:-\log p_j\le x\}$. A useful first formalization is the following elementary, dimension-independent implication:

$$N(x)\le e^{A+B\sqrt{x}}\ (x\ge0)
\quad\Longrightarrow\quad
E_\alpha\le2A+2\log2+B^2/\alpha\qquad(0<\alpha\le\tfrac12),$$

where $A,B\ge0$. Indeed,
$\operatorname{Tr}\rho^\alpha=\alpha\int_0^\infty e^{-\alpha x}N(x)\,dx$;
the inequality $B\sqrt{x}\le\alpha x/2+B^2/(2\alpha)$ bounds this by
$2e^{A+B^2/(2\alpha)}$. Taking its logarithm proves the claim. Likewise, replacing $B\sqrt{x}$ by $Bx^{2/3}$ gives
$E_\alpha\le2A+2\log2+32B^3/(27\alpha^2)$.

This explicitly identifies a sufficient static spectral estimate: $A=O(t+1)$ and $B=O(1)$ with **no logarithmic losses**. The elementary conversion is proved here in writing, not yet in Lean, and no novelty is claimed. Our finite-matrix exponential and positive-trace work makes its spectral formalization a sensible first deliverable. The difficult next statement is the counting bound for actual interacting chain dynamics. The completed collective Pauli-Z response bound does not imply it: a bounded summed response does not control all tiny Schmidt weights. Free-fermion calculations would test only a subclass and cannot settle the general driven target.

## Primary sources

1. [Public catalog, fixed snapshot, entry PC-005540](https://github.com/OpenRSI-Foundation/openrsi-physics/blob/ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5/data/commons_founding.json). Public statement and scoped target read directly.
2. D. Toniolo and S. Bose, [arXiv:2408.00743v4](https://arxiv.org/html/2408.00743v4), *Phys. Rev. X* **15**, 031046 (2025).
3. D. Kim et al., [arXiv:2509.12014v2, §IX](https://arxiv.org/html/2509.12014v2#S9); published [*Phys. Rev. X* **16**, 041035 (2026)](https://journals.aps.org/prx/abstract/10.1103/8fcr-5tf4). The cited equations were read in the preprint; no unverified equivalence of every published equation is assumed.
4. H. Mackay, D. Kim, T. Van Vu and T. Kuwahara, [arXiv:2609.27497](https://arxiv.org/abs/2609.27497), *Optimal low-rank compression of quantum dynamics* (2026). Read §I.2, Theorems 4 and 6, Lemma 37, and the lower-bound assumptions in §§IX.1 and X.1.
