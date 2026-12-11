# Formal completion of the finite-rank parity-response bound

11 December 2026. **Four source modules and 91 named declarations compile in Lean 4.35.0**, with an exhaustive axiom audit accepting only `propext`, `Classical.choice`, and `Quot.sound`. No proof placeholders, new axioms, or `native_decide` occur. All four proof compilation logs are empty. The count includes definitions and supporting lemmas.

This completes the universal bound that was previously supplied only as written mathematics in `2026-12-11-multiple-completions/rank_budget/PARITY_RESPONSE_THEOREM.md`. The new proof uses the concrete Jordan–Wigner matrices of the existing project. It does not assume the desired reflection law, commutator estimate, projection-rank identity, or response bound.

## Completed theorem

Let `N > 0`, and choose `k` orthonormal real vectors `u_r` in `R^(2N)`. Let `gamma(u_r)` be their actual Majorana fields on the `N`-qubit Fock space. Define

\[
P=\sum_{r=1}^k u_r u_r^T,\qquad
A=\eta_k\gamma(u_1)\cdots\gamma(u_k),
\]

where the formal phase is defined recursively by `eta_0=1` and `eta_(k+1)=i^k eta_k`. This is the usual Clifford phase `i^(k(k-1)/2)`. Lean proves that `A` is Hermitian and `A^2=I`, including the empty product.

For the actual on-site Pauli-Z matrices `Z_j`, and every positive semidefinite trace-one matrix `rho`,

\[
\boxed{
\sum_{j=1}^N\operatorname{Re}\operatorname{Tr}
\bigl(\sqrt\rho[A,Z_j]^\dagger\sqrt\rho[A,Z_j]\bigr)
\le\sum_{j=1}^N\|[A,Z_j]\|^2
\le4k\left(2-\frac{k}{N}\right).
}
\]

The norm is the operator norm. The positive square root is Mathlib's canonical `CFC.sqrt`; the response is the literal existing `sourceDensityResponse`, rather than a replacement scalar model. The same norm and response bounds hold for any unit complex phase multiplying the ordered product, even when that phase does not make the source Hermitian.

The state may be singular, nonthermal, non-Gaussian, and nonstationary. There is no locality restriction on the orthonormal Majorana directions. The integer `k` is the Majorana degree or real projection rank, not the Hilbert-space matrix rank of `A`.

For `k=2r`, the theorem gives

\[
\boxed{S_\rho(A)\le16r\left(1-\frac rN\right).}
\]

Every frame obtained by selecting distinct rows of an arbitrary real orthogonal Majorana rotation is formally included.

## Exact improvement for the prior rotated observable

The theorem `rotated_bilinear_all_state_bound` applies directly to the earlier definition `PC3084.MajoranaCompletion.rotatedSource`, for any real matrix `R` satisfying `R R^T=I` and any distinct selected coordinates:

\[
\boxed{S_\rho(\mathrm{rotatedSource}(R,a,b))\le16(1-1/N).}
\]

At `N=6`, the new threshold is `40/3`, improving the previous formal upper bound `16`. At `N=4`, it is `12`. The previously formalized static quadratic evolution is a member of this observable class, and the theorem also applies to an arbitrary orthogonal frame directly.

The new modules do not formalize a time-dependent Hamiltonian ODE. They establish the full algebraic observable class to which an independently proved dynamical bridge can be applied.

## How the operator proof works

The proof constructs the real coordinate map and verifies the CAR and exact field norm:

\[
\gamma(x)\gamma(y)+\gamma(y)\gamma(x)=2\langle x,y\rangle I,
\qquad \|\gamma(x)\|^2=\|x\|_2^2.
\]

For the actual ordered product `M`, induction derives

\[
M\gamma(x)M^\dagger=(-1)^k\gamma(x-2Px).
\]

Conjugating a bilinear target therefore reverses only its components crossing between `P` and `I-P`. For the two Majorana directions `e,f` at one site, the exact difference is

\[
M\gamma(e)\gamma(f)M^\dagger-\gamma(e)\gamma(f)
=-2\bigl(\gamma(Pe)\gamma((I-P)f)-\gamma(Pf)\gamma((I-P)e)\bigr).
\]

The triangle inequality, the exact field norm and two-dimensional Cauchy–Schwarz give

\[
\|[A,Z_j]\|^2\le4w_j(2-w_j),\qquad
w_j=\|Pe_j\|^2+\|Pf_j\|^2.
\]

Lean derives `0 <= w_j <= 2` and `sum_j w_j = k` from orthonormality. A second Cauchy–Schwarz bound yields

\[
\sum_j4w_j(2-w_j)
=8k-4\sum_jw_j^2
\le4k(2-k/N).
\]

Finally, the previously verified all-state trace estimate bounds each literal regularized response by its operator-norm square. This proof includes all finite sizes and degrees allowed by the stated orthonormal family.

## Sources and theorem map

| Source | Named declarations | Main content |
|---|---:|---|
| `RealMajoranaGeometry.lean` | 47 | Concrete real Majoranas; linearity, CAR, exact norm; orthogonal projection and Pythagoras |
| `RankReflection.lean` | 14 | Actual ordered product, unitarity, arbitrary-degree reflection law |
| `SharpRankBudget.lean` | 12 | Exact cross-projection formula, pair-resolved bound, total rank budget, literal all-state response |
| `ParityRankCorollaries.lean` | 18 | Hermitian phase-normalized source, involution, even degree, orthogonal frames, exact prior rotated observable |

Main declarations are `PC3084.SharpRank.collective_norm_rank_bound`, `all_state_rank_bound`, `parity_observable_and_rank_bound`, `even_parity_all_state_bound`, `orthogonal_parity_all_state_bound`, and `rotated_bilinear_all_state_bound`.

The earlier written note also contains an even-degree saturation construction for the sum of operator-norm squares and an exact pair-norm formula. Those additional statements have not been formalized in these four modules. No simultaneous saturation of the regularized all-state response is claimed. The completed upper bound and its physical observable semantics are the formal claims here. Literature priority is not asserted.

## Reproduction

Use Lean **4.35.0**, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. Rebuild the 26 public PC3084 prerequisite modules using the preceding formal-completions package's `reproduction/rebuild_prerequisites.py`; its `REPRODUCE.md` gives complete toolchain installation and source rebuild commands. Only those public prerequisites are needed. No gated task or private checker is used.

Then run:

```bash
python3 verify_sharp_rank.py \
  --lean-binary /absolute/path/to/lean-4.35.0-linux/bin/lean \
  --mathlib-root /absolute/path/to/pinned/mathlib \
  --prerequisite-build /absolute/path/to/reproduction/build/lib/lean
```

The verifier checks the frozen source manifest, the Lean and Mathlib pins, and a complete named-declaration inventory. It scans executable Lean source for forbidden proof placeholders or native evaluation, clears its own generated output directory, rebuilds every new module, and executes `#print axioms` for all 91 names. It checks every audit result against the three permitted foundational axioms and checks for source drift during execution.

The machine-readable result is `rank_verification.json`; the complete audit is `RankAxiomAudit.lean` and `logs/RankAxiomAudit.log`; `source_manifest.json` fixes the four new proof-source hashes. A successful reproduction must exit zero with `"passed": true` and no missing or unexpected axiom results. The receipt includes hashes of all supplied prerequisite `.olean` files, which the prior public-source runner reproduces.

## Attribution and license

Willy Nilsson directed and orchestrated the research. ChatGPT (GPT-6 Astra Pro) performed the mathematical derivation, formalization, implementation and internal checks. This is an internal formal-verification record, not external referee acceptance. Original code is Apache-2.0; original explanatory text is CC BY 4.0; dependencies retain their existing licenses.
