# The actual full-East harmonic count trial

12 December 2026. Mathematical proof and formalization: ChatGPT. Project
direction: Willy Nilsson. This note describes the exact bridge implemented
in the two accompanying Lean sources. Compilation status must be recorded
separately after the final integrated build.

Let n=N+1 be the physical size, q=1-c, K the actual excitation count and
g=K-nc. The full model keeps the left Bernoulli reservoir and all facilitated
interior heat-bath clocks, and adds adjacent excitation exchanges of rate
epsilon. Set h(k)=n H_k, with H_0=0 and H_k=sum_(j=1)^k 1/j.

## Product law and actual count-trial form

The natural count is the sum of the Boolean coordinate indicators. Its real
cast equals the previously defined physical count. Induction over the
recursive Bernoulli expectation, using the proved binomial convolution,
gives E_pi phi(K)=E_Bin(n,c) phi(k) for every function phi.

For every count trial h, exchanges preserve h(K) pointwise. The reservoir
form is cq E_Bin(n-1,c)[h(k+1)-h(k)]^2. Every facilitated interior bond
contributes c^2 q E_Bin(n-2,c)[h(k+2)-h(k+1)]^2. This identity is proved
for each actual adjacent position by induction after splitting the first
Bernoulli bit; it is not supplied as a conditional-distribution premise.

Summing the n-1 interior bonds and applying the existing binomial first
moment identity yields the exact actual-model form

\[
\mathcal E(h(K))=cq\,\mathbb E_{X\sim\mathrm{Bin}(n-1,c)}
 [(X+1)(h(X+1)-h(X))^2].
\]

This remains true algebraically for every real c and every epsilon; the
physical positivity restrictions enter the variational conclusion.

## Harmonic trial

For h(k)=n H_k, the forward difference is n/(k+1). The already proved
binomial reciprocal identity

\[
nc\,\mathbb E_{X\sim\mathrm{Bin}(n-1,c)}\frac1{X+1}=1-q^n
\]

gives E(h(K))=nq(1-q^n). The binomial centered Stein identity and count
pushforward give the equal covariance E_pi[g h(K)]=nq(1-q^n).

The full model already has a proved actual Poisson solution Hu=g for
H=-L. Its completed-square variational inequality therefore gives

\[
\langle g,u\rangle\ge
2\langle g,h(K)\rangle-\mathcal E(h(K))=nq(1-q^n).
\]

The actual generator-semigroup correlation is proved integrable and its
integral equals that Poisson pairing. Dividing by Var(K)=ncq proves

\[
\boxed{\tau_n(c,\epsilon)\ge\frac{1-(1-c)^n}{c}}
\]

for every physical n>=1, 0<c<1 and epsilon>0. Thus the already formalized
count-chain expression supplies an actual full-model lower bound without
requiring a formalized singular averaging limit.

The construction does not prove that the full generator preserves count
functions, nor does it assume such preservation. It calculates their
equilibrium form, which is exactly what the variational principle needs.

## Formal scope

`ConfigurationCountProjection.lean` defines the natural count, proves
the product-to-binomial pushforward, count preservation under exchanges,
and the full actual count-trial energy. `FullEastGeometricLower.lean`
evaluates harmonic covariance and energy, then connects the variational
bound to the actual normalized improper correlation integral. The final
hypotheses are only N in Nat, 0<c<1 and epsilon>0.

No additional sample-path probability space, fast-exchange convergence,
or infinite-volume theorem is claimed here.

## Checked strengthening and compilation record

The geometric expression dominates the previous count-energy bound.
The source proves `(1-c)^N(1+Nc)<=1` by induction, then derives

\[
\frac{N+1}{1+Nc}\le\frac{1-(1-c)^{N+1}}c.
\]

There are twenty theorem declarations in these two modules: thirteen
in the count-projection/form module and seven in the harmonic/lower-bound
module. There are also three definitions.

Both modules compiled successfully in clean GitHub Actions
[run 48981653303](https://github.com/WillyNilsson/open-math-agents/actions/runs/48981653303),
job 150655688939, at source commit
`5d2751b21408c690046bf324446a7fb8475540f6`. Each module's build took 4.4s.
That initial integrated run failed in the separate rate-comparison module,
so this records module compilation only. The final project-wide build and
exhaustive axiom audit must be identified by the coordinating receipt.

Frozen source hashes:

- `ConfigurationCountProjection.lean`:
  `9e5cb0a84564f0914ad15a60e6b1855102805e0d557749a8b6d4de391b4d3d33`.
- `FullEastGeometricLower.lean`:
  `45405a0962135a942fef12c98cd0dff10c8b5756d08e2526aea4d242d2e3ac94`.
