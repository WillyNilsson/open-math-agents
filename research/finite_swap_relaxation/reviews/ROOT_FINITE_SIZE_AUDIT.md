# Independent audit of the finite cluster-start extension

12 December 2026. Project direction: Willy Nilsson. Mathematical review:
ChatGPT, in a separate pass from the agent that derived the extension.
Compilation and clean-run evidence are recorded separately. This audit
does not establish priority or external peer review.

## Result reviewed

The new note is [FINITE_CLUSTER_START_CROSSOVER.md](../weak_swap/FINITE_CLUSTER_START_CROSSOVER.md).
Its model is the unchanged N-site East generator, with a fixed excited
left boundary and additional adjacent exchanges of excitation bits.
For `0<c<=1/4`, `Nc>=4`, and every `epsilon>=0`, the reviewed witness bounds are

\[
\tau_N\ge(312c^4+288\epsilon c^2)^{-1},\qquad
\gamma_N\le312c^4+288\epsilon c^2.
\]

When `epsilon>=c^2`, the earlier all-size lower-gap comparison and these
new upper-gap/lower-IAT estimates give the finite crossover, with universal
constants 600 and 9216. No volume limit is taken in this deduction.

## Covariance and the density-size condition

I independently recomputed the generating function
`H(z)=1/(1-z+c(1-c)z^2)` for monotone binary words. Its values and derivative
at `z=1` give

\[
\sum_{r\ge1}h_{r+1}=p^{-1}-2,\qquad
\sum_{r\ge1}r h_{r+1}=p^{-2}-3p^{-1}+1,
\quad p=c(1-c).
\]

Writing `a_r=-h'_r`, the even-power expansion in `d=1-2c` proves `a_r>=0`.
The finite mean identity then permits extension of the weighted sum to
infinity in the required direction, since `(N-r)a_(r+1)<=0` for `r>N`.
The retained `a_r` terms also have the required sign. This is an actual
finite remainder estimate, with no unspecified density-dependent error.

Differentiation gives

\[
-\operatorname{Cov}(K,F_N)
\ge Nd/p-d(2-3p)/p^2.
\]

Using `Nc>=4` reduces the desired bound `-Cov>=N/(3c)` to
`2-7c-7c^2+18c^3>=0`. I checked the displayed positive representation in
`x=1-4c`. The generating-function differentiation is justified locally at
each positive density by geometric decay with polynomial factors. It is
used to bound the finite expression, not to exchange limits in N and c.

## Boundary correction and actual transition energies

The artificial mark at 0 matters. For an interior birth at i with an
all-one prefix, the left gap to the removed mark at i+1 is i+1, whereas a
naive capped occupied-run calculation would give i. I identified this
offset in review. The final proof uses `U+2`, explicitly retaining the
extra unit, and checks these prefixes in the finite transition enumerator.

The energy calculation counts one orientation of each reversible edge,
which matches `<F,-LF>` without a missing factor of two. I checked the
four interior swap changes using the triangular gap formula:

| Outside bits around `10 -> 01` | Change | Bounds used |
|---|---|---|
| `00` | `L-S` | `L<=U+Z+1`, `S<=W+1`; square bounded by `2L^2+2S^2` |
| `01` | `L+R-1` | `L<=U+Z+1`, `R<=V+W`; square bounded by `2L^2+2R^2` |
| `10` | `-LR` | `L<=U+2`, `R<=W+1`; disjoint left/right scans |
| `11` | `R-A` | `A<=U+2`, `R<=V+W`; square bounded by `2A^2+2R^2` |

The proof bounds squares by positive sums before applying run domination.
It therefore does not assume that separately truncating two cancelling
terms decreases their absolute difference. Independent extensions of the
disjoint finite scans provide the stated independent geometric variables.

At the left reservoir the left gap is exactly 2. At the left exchange
bond the two cases have changes `-2R` and `R-2`. At the right exchange
bond they have changes `L-1` and `-L`. These yield bounds smaller than the
uniform per-bond allowance. The N=1 and N=2 degeneracies are included.
The resulting inequalities are

\[
\mathcal E_A(F_N)\le32Nc+32/3,\qquad
\mathcal E_B(F_N)\le32N/c.
\]

## Variational constants and the finite crossover

Since `Nc>=4`, the first energy bound is at most `(104/3)Nc`. Combining
the covariance lower bound with `Var(K)=Nc(1-c)` yields the stronger
denominator `312(1-c)c^4+288(1-c)epsilon*c^2`; discarding `1-c<=1` gives
the advertised denominator. For `epsilon>=c^2`, its sum is at most
`600epsilon*c^2`.

The large-rate `1/c` lower scale uses the actual full-model count energy,

\[
\tau_N\ge\frac{N}{1+(N-1)c}
\ge\frac{N}{1+Nc}\ge\frac4{5c}.
\]

Thus the new finite crossover does not depend on proving convergence to
the averaged count chain. Its lower gap and upper IAT still depend on
the earlier written block comparison. The constant 600 is deliberately
conservative and is not an exact prefactor.

The epsilon=0 assertion is legitimate: the East chain alone is irreducible
at every `0<c<1` with this boundary. Fill sites with ones from left to right,
then remove desired zeros from right to left. This also establishes the
existence of the centered finite Poisson inverse used in the written
variational argument at zero exchange rate.

## Exact-checker review and scope

The checker computes witness values directly from binary states, then
accumulates actual allowed transition energies as integer population
polynomials before evaluating rational densities. Its mean/covariance
recurrence and symbolic certificates are separate calculations. The
test sizes are 1 through 10, 12 and 16, at four rational densities, with
additional exact covariance cases through N=256. These checks support the
arbitrary-size written argument; enumeration alone is not that proof.

Mathematical audit outcome: the finite witness argument, constants,
boundary cases, and stated parameter range pass this review. The finite
cluster witness, graph/block comparison, and assembled finite crossover
are not claimed to be formalized in Lean. The accompanying full-East
Lean development proves the separate all-size count-IAT comparison bounds.

## Limited literature check

The primary paper by Gutierrez, Garrahan and Jack,
[J. Stat. Mech. (2019) 094006, arXiv:1901.07797v2](https://arxiv.org/abs/1901.07797v2),
studies additional local softness variables and swap moves involving that
softness. The present generator exchanges the excitation bits themselves
and has no softness variables. This concrete model distinction prevents
identifying the two results solely from the phrase "East model with swaps".
The check is limited and does not establish that the present finite
inequalities or their ingredients are new in the literature.
