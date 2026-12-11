# Mathematical scope and review

## Assumptions of the main declaration

`FaithfulAffinity.faithful_state_affinity` assumes:

- A finite index type with decidable equality.
- Two complex square matrices on that same index type.
- Actual positive definiteness of each matrix.
- The complex trace of each matrix equals one.

The theorem's conclusion uses the actual CFC matrix logarithms and positive square roots. The index type need not be separately declared nonempty: the proof eliminates its empty case using trace-one normalization. Positivity, trace normalization, and matching of the block moment are not hidden in a custom structure or supplied as extra analytic hypotheses.

## Matrix identities that must be checked

Set `L = log rho - log sigma`. The explicit doubled Hamiltonian has blocks `-log rho` and `-log sigma`, so its beta-one exponential has blocks `rho` and `sigma`. The partition is therefore exactly two. This fixes both factors of two in the proof:

- The density is `diag(rho,sigma)/2`.
- The half density is `diag(sqrt rho,sqrt sigma)/sqrt 2`.

The commutator with the swap is `diag(-L,L) U`. Both `C†C` and `CC†` equal `diag(L²,L²)`. Consequently its trace response is

\[
\tfrac12\operatorname{ReTr}\left[\tfrac12\operatorname{diag}(\rho,\sigma)
\left(2\operatorname{diag}(L^2,L^2)\right)\right]
=\tfrac12\operatorname{Tr}[(\rho+\sigma)L^2]=M.
\]

The swap's ordinary response is one, so the existing Gibbs theorem divides by one and yields `sech(sqrt M/2)` at beta one. The overlap trace equals

\[
\tfrac12\left(\operatorname{Tr}\sqrt\rho\sqrt\sigma+
\operatorname{Tr}\sqrt\sigma\sqrt\rho\right)
=\operatorname{Tr}\sqrt\rho\sqrt\sigma.
\]

Cyclicity of trace establishes the last equality even when the states do not commute.

## Norm convention and comparison

Every norm-bearing statement is elaborated with `Matrix.Norms.L2Operator`, the finite Hilbert-space operator norm. A scoped norm used inside a norm-free exponential helper has no norm occurrence in its conclusion and does not change the norm in the affinity theorem.

The proof does not assume or need a norm identity for block matrices. It proves the second moment bound directly: for a positive trace-one matrix `tau` and Hermitian `L`, the actual symmetric trace response is `ReTr(tau L²)` and is at most `norm L ^ 2`. Applying this separately to `rho` and `sigma` and averaging gives `0 <= M <= norm L ^ 2`. This also avoids any inference that the logarithms commute.

## Reality of traces

The mathematical trace expressions are real. In Lean this is made explicit by separate theorems: the trace of a product of two Hermitian matrices has zero imaginary part; this applies to `sqrt rho * sqrt sigma` and to `(rho+sigma) * L²`. Thus use of `.trace.re` does not discard an unaccounted-for imaginary part.

## Limits

The theorem covers faithful finite states. It makes no claim about singular logarithms, unbounded operators, infinite-dimensional states, or novelty. Quantum affinity is distinct from Uhlmann fidelity: the package's observable is the trace of the product of the positive square roots, not the trace norm of that product. Equality classification and optimality are outside this package's claims.

Compilation and exhaustive dependency-audit evidence are recorded in `faithful_verification.json`; the source manifest identifies the exact reviewed sources.

## Fourth modular-moment extension

The second module proves the additional ordered-product identity. If `P=log rho`, `Q=log sigma`, and `L=P-Q`, then `T=P L-L Q=P²-2PQ+Q²`. Its adjoint is `L P-Q L`; this ordering is preserved throughout. The double commutator with the actual block Hamiltonian and swap is `diag(T,T†) U`. It is Hermitian, and its two squared moduli both equal `diag(TT†,T†T)`. Thus its Gibbs trace response is exactly

\[
W=\tfrac12\operatorname{Tr}[\rho TT^\dagger+\sigma T^\dagger T].
\]

The already checked fourth-moment matrix theorem then gives

\[
A\le1-\frac{M^2}{W}\left[1-\operatorname{sech}\left(\tfrac12\sqrt{W/M}\right)\right].
\]

The package separately derives `W >= 0` and `M² <= W` for the actual states, proves reality of the fourth-moment trace, and combines the upper and lower bounds without imposing a nonempty-dimension hypothesis on the final declaration. The formula includes zero moments: when `M=0`, totalized real division makes its deficit term zero, yielding the ordinary upper bound one.

This ordered fourth modular moment is not identified with a fourth power of `L`. Such an identification would be invalid in general for noncommuting states. The proof does not formalize sharpness within the class of faithful state pairs, strictness away from the boundary, an equality classification, or a full attainable range; those remain separate mathematical questions or written derivations.

## Frozen verification scope

The final package has two sources, `FaithfulAffinityAll.lean` and `FaithfulFourth.lean`, with 58 and 17 named declarations respectively. The fresh verifier compiled these two sources and the generated exhaustive audit successfully. All 75 declarations were audited, with zero warnings and only the permitted standard three axioms. The receipt confirms that the sources remained unchanged during the run, and the manifest records their exact hashes. Earlier separate development modules are outside the final package and are not an import fallback.

An independent collaborator reviewed both the initial lower-proof sections and all 17 fourth-moment declarations, finding no semantic defect. That review is separate from the machine-verification receipt and from any later hosted CI result.
