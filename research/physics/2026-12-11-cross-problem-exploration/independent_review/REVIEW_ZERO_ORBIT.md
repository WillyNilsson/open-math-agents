# Independent review of the proposed bulk zero-orbit direction

**11 December 2026. Verdict: PASS for the stated exact operator, physical symmetry, periodic support and exclusion from the specified correction spaces.** This review does not certify positive semidefiniteness of a modified bulk operator, improve a coupling endpoint, or solve Physics Commons Problem 98.

Reviewed inputs were `quantum_scout/new_bulk_direction.json` and `quantum_scout/verify_zero_orbit.py`. The originally reviewed JSON SHA-256 was `7b721de0435cede5eb1dd1ae6340d6d4250a257c90e6f256e012fb4ab6ddda40`, retained in `initial_zero_orbit_independent_review.json`. Before publication the parent removed an obsolete floating-point slope field from that otherwise exact artifact. The Pauli dictionary, physical geometry and operator definitions are unchanged. A fresh standalone independent-checker replay records the published JSON hash in `zero_orbit_independent_review.json`; the slope plays no role in either exact checker. A fresh run of the supplied checker passed. A separately written checker, importing no candidate or prior reconstruction code, also passed; its receipt is `zero_orbit_independent_review.json`.

## 1. Actual Hermitian operator and indexing

Use the JSON's **physical-group/matrix indexing**, with the two spins inside each complete dimer numbered 0 and 1. Let S=Pauli/2, T_i=S_{i,0}+S_{i,1}, and Q_i=S_{i,0}·S_{i,1}+3I/4. The proposed operator is exactly

\[
R=P-N,\qquad
P=Q_5(T_3\cdot T_4)(T_6\cdot S_{2,1}),\qquad
N=Q_0(T_2\cdot T_1)(T_4\cdot S_{3,1}).
\]

The five dimer indices in each product are distinct. Their physical spin sites are also disjoint. Consequently the three factors in each seed are commuting Hermitian operators; no unspoken symmetrization is needed. With S=Pauli/2, each exchange contributes coefficients 1/4. Each Q contributes a scalar 3/4 and three two-site Pauli terms of coefficient 1/4.

The independent Cartesian-product expansion gives 288 terms in each seed: 72 four-site words with coefficient 3/64, and 216 six-site words with coefficient 1/64. The two word sets are disjoint, giving exactly the recorded 576 real-coefficient Pauli words after subtraction. No dense matrix approximation, floating calculation or noncommuting Pauli-product simplification is required for this reconstruction.

The operator is globally SU(2)-invariant and annihilates the all-dimer-singlet state, directly from its scalar-exchange factors. These statements do not imply positivity.

## 2. A direct physical symmetry relates the two seeds

Define the affine lattice symmetry

\[
g(x,y,z)=(y,1-x,1-z).
\]

On the groups appearing in P, it sends 3→2, 4→1, 6→4 and 5→0. It sends the actual tip site S_{2,1}, at (1,1,0), to S_{3,1}, at (1,0,1). Hence **g(P)=N exactly**, with no added translation, and R=P−g(P).

The declared 32 transformations are the same physical period-cell transformations as in the pinned prior decomposition, rather than a larger symmetry group invented for this calculation. This was checked in two ways.

First, I opened the pinned primary sources at commit `aa5f23e340e59e99b2567847d2fab73d1ba887b1`:

- [problem-98-mixed/certificate.py](https://github.com/DTitovAI/physics-commons-research/blob/aa5f23e340e59e99b2567847d2fab73d1ba887b1/problem-98-mixed/certificate.py), blob `32cd7f95c21fb3baa36c95506617a4540717cee6`;
- [problem-98-mixed/mixed_cells.py](https://github.com/DTitovAI/physics-commons-research/blob/aa5f23e340e59e99b2567847d2fab73d1ba887b1/problem-98-mixed/mixed_cells.py), blob `2b539ed221a2b3e1fba34a121ead0974e0caa957`;
- [problem-98-seam/cells.py](https://github.com/DTitovAI/physics-commons-research/blob/aa5f23e340e59e99b2567847d2fab73d1ba887b1/problem-98-seam/cells.py) and the [translated-identity definition](https://github.com/DTitovAI/physics-commons-research/blob/aa5f23e340e59e99b2567847d2fab73d1ba887b1/problem-98-seam/proof.md#translated-operator-identity).

The local copies have exactly those first two Git blob hashes after restoring the renamed `prior_mixed_cells` import and removing the one extra final newline introduced by local copying.

Second, the independent checker derives the group from the physical pairing map

\[
m(x,y,z)=\bigl(x+(-1)^{y-z},\ y+(-1)^{x-z},\ z\bigr).
\]

Among the eight signed in-plane coordinate permutations, two z signs, and eight translation parities, exactly 32 affine transformations satisfy g∘m=m∘g. Checking the eight parity classes is sufficient for all integer sites: the displacement in m depends only on parity. These transformations form a group modulo Λ=2ℤ³; quotient closure was checked separately.

They also preserve the actual interaction classes. A signed planar coordinate permutation maps a unit square to a unit square, sends its selected diagonal dimer to another selected diagonal, and sends its complementary vertices to the two planar triangle tips. It cannot turn a planar triangle into a vertical exchange because z is never mixed with x or y. Two dimers in consecutive layers at the same planar anchor map to two consecutive-layer dimers with the same transformed anchor. Thus the vertical total-spin exchange class is also preserved. This uses the physical geometry, not only an abstract relabeling of seven dimers.

The independent exact Pauli calculation additionally recovered the original normalization

\[
\mathcal A(Q_i)=D,\qquad
\mathcal A(\text{one directed planar triangle})=B/2,\qquad
\mathcal A(\text{one vertical exchange})=V
\]

with coefficient 4/32=1/8 for each of the 32 period-cell representatives. This agrees with the prior energy decomposition K=D+gB+hV.

## 3. Exact global cancellation and arbitrary even boxes

Pass first to the vector space of finite Pauli words modulo translations by Λ. The normalization map in the candidate checker chooses one representative of each such class. In this quotient,

\[
\mathcal A(R)=\frac18\sum_{a\in G/\Lambda}
\bigl([aP]-[agP]\bigr)=0,
\]

because right multiplication by g permutes the 32 quotient classes. This is also verified by exact rational accumulation: the residual has zero words.

For a finite box with periods L_x,L_y,L_z all even, each even-translation equivalence class induces the same translated operator sum on the box. Therefore the quotient identity descends to that finite sum. **No assumption is needed that exchanging x and y is a global automorphism of a rectangular finite torus.** The symmetry calculation takes place on the infinite physical lattice, the cancellation is established modulo even translations, and only then are local operators projected onto the finite box.

For this candidate the actual support is the union of complete dimers 0 through 6, containing 14 physical sites. Its coordinate spans are (3,3,1), and every one of the 32 symmetry images has those same spans. If two distinct sites became equal modulo periods all at least four, their difference in every coordinate would be a multiple of that period. Since each coordinate difference has magnitude strictly less than four, all differences would have to vanish. This contradiction proves injectivity for **all** such boxes.

The candidate checker's 32 shortest-box tests therefore have a general justification; this is not an extrapolation from finitely many box sizes. Evenness is required for the periodic dimer pattern and even-translation summation. The span argument itself needs only periods at least four.

## 4. Two different exclusion statements

### Exclusion from the whole occupation-only algebra

For spin one-half, the swap U_i of the two spins of dimer i obeys Q_i=(I+U_i)/2. Hence U_i R U_i−R≠0 implies [R,Q_i]≠0. Direct exact word permutation finds this difference nonzero precisely at i=2 and i=3 among the nine complete dimers in the fragment.

For example, U_2 R U_2−R has coefficient 3/64 on

\[
X_{(0,0,0)}X_{(0,1,1)}X_{(1,-1,1)}X_{(1,2,0)}.
\]

The corresponding i=3 difference has coefficient −3/64 on

\[
X_{(-1,0,0)}X_{(0,0,0)}X_{(0,1,1)}X_{(1,-1,1)}.
\]

Every function of the mutually commuting triplet occupations commutes with every Q_i. These explicit nonzero differences therefore prove that R is outside the entire occupation-only algebra. This commutator argument alone would not exclude a family containing face exchanges.

### Exclusion from the variable span of the declared 71-variable family

The stronger exclusion follows instead from physical Pauli support. I opened the pinned [four-dimer family definition](https://github.com/DTitovAI/physics-commons-research/blob/aa5f23e340e59e99b2567847d2fab73d1ba887b1/problem-98-four-dimer/proof.md#bound-on-all-27-internal-corrections), blob `dd489886bb24870958fed104c25d2bf0d1311632`. Its variable bulk terms consist of site charges; operators on one of the specified four-dimer faces, including arbitrary face occupation functions, exchanges and their two possible spectator occupations; and four-dimer occupation differences. The coupling direction is a sum of planar exchanges. Therefore **every Pauli word in every variable bulk direction touches at most four distinct complete dimers**. Taking linear combinations cannot introduce a new word outside that set.

In contrast, 432 nonzero words of R touch five distinct full dimers, with multiplicities (1,1,1,1,2). Distinct physical Pauli words are linearly independent on the local tensor-product space. Thus R is outside the entire variable bulk span of that declared family, including its face exchanges, and adding (R,0) to its bulk/seam operator pair cannot be replicated by changing its 71 variables.

This compares variations of a **fixed affine family**. The parent M₀ is fixed, not an additional free direction. It does not claim that R is outside every possible decomposition family, nor that extending the family by R makes a PSD solution feasible. The argument is a written support proof based on the inspected exact family definition; it is not a replay of the prior 71-vector dual certificate.

## 5. Checker scope and reproducibility

Fresh supplied-checker replay returned `exact_identity_pass`, 576 words, zero orbit residual, 14 support sites, 432 five-dimer pattern words and noncommuting projector indices [2,3]. The independent checker returned the same facts and additionally checked the explicit seed symmetry, quotient closure and all three physical normalization identities.

Run the independent review with:

```bash
python -B check_zero_orbit_independent.py PATH_TO_new_bulk_direction.json --output review.json
```

It uses Python's standard library and exact rational arithmetic. It does not import the candidate checker, the prior numerical reconstruction, NumPy or SciPy. Its output and the supplied-checker replay are saved separately in this review directory.

One robustness issue in the inspected supplied checker was reported to the parent: it used Python `assert` statements without explicitly rejecting optimized mode. Normal runs with assertions enabled passed; `python -O` would bypass the checks. The independent review checker explicitly rejects that mode. The parent asked the source author to add the same guard. This issue does not invalidate the mathematical identity established above or the observed normal replay.

The JSON's floating functional slope was not used as evidence in this exact review. It does not prove a rigorous dual-functional inequality, a feasible coefficient for a PSD bulk operator, an improved certified endpoint, or the target ground-state claim at (0.63,0.09).
