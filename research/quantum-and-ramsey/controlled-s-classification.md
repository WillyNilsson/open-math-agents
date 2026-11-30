# The stabilizer rank of a qubit tensored with a controlled-S state

Let φ be any nonzero pure qubit state with complex amplitudes, and let s = (1,1,1,i) denote CS|++⟩ up to normalization. Write χ for exact complex stabilizer rank, allowing entangled summands.

| Choice of φ, up to nonzero scalar | χ(φ ⊗ s) |
| --- | ---: |
| One of the six one-qubit stabilizer rays | 2 |
| One of the 24 one-qubit Clifford images of (1,1+i) | 3 |
| Every other pure qubit | 4 |

In particular (2,1) ⊗ s has rank four. This gives a small certificate for the two-copy CCZ and two-copy four-qubit controlled-Z benchmarks. The rank-three class is nonempty. For example (1,1+i) lies in that class. All other non-stabilizer real-amplitude ratios give rank four (the 24 exceptional ratios are nonreal). Global scaling has no effect on the answer.

## Proof

The target family is the two-dimensional linear subspace W of vectors (a s,b s) in eight-dimensional complex space. Every one-qubit vector is a sum of at most two computational basis vectors, and s=(1,1,1,1)+(i−1)(0,0,0,1) has a two-term stabilizer decomposition. Multiplying these expressions proves χ ≤ 4 everywhere. To decide every lower rank simultaneously, we intersect W with the spans of all triples of three-qubit stabilizer states. A nonzero intersection direction gives the actual amplitude pair (a,b), so the test covers even transcendental amplitudes.

Use the standard affine quadratic phase normal form of a qubit stabilizer state. Its support is an affine binary subspace. In affine coordinates u its amplitudes on that subspace are proportional to i raised to a sum of a linear function with coefficients modulo four and twice a square-free quadratic function with binary coefficients. The affine basis origin and a common phase can be fixed. Enumerating all such supports and phases gives exactly 1,080 distinct projective states. In a separate check, all the rays coincide with the dictionary used by the Unitary Foundation stabilizer-rank challenge.

Define Q(v)=(v₁−v₀,v₂−v₀,v₃−i v₀,v₅−v₄,v₆−v₄,v₇−i v₄), with indices starting at zero. Its kernel is W. None of the 1,080 columns v has Q(v)=0. Fix the first column A of a possible triple with increasing dictionary indices. Pick a nonzero coordinate j of Q(A). For every later column B form B′=Q(A)ⱼ B−Q(B)ⱼ A. These are ordinary invertible pivot operations for the span of A and its later columns. In any vector in W the coefficient of A in the new basis must vanish, since all the modified columns have zero in quotient coordinate j.

If Q(B′)=0, B′ itself gives the entire intersection coming from the pair A,B. For a triple A,B,C whose modified columns both have zero image, B′ and C′ could in principle give the whole pencil. The checker explicitly tests this case. In every such triple their directions in W coincide. If exactly one modified column has zero image, that column gives the only possible direction. If both images are nonzero, an intersection requires them to be proportional. Group them by their exact projective coordinates. For every pair in a group choose a nonzero image coordinate l and form Q(B′)ₗ C′−Q(C′)ₗ B′. A nonzero output is the unique intersection direction. A zero output means the original triple was dependent and contributes no further direction. Triples with nonproportional nonzero residual images have zero intersection.

The computation finds 90 proportional pairs of quotient columns and 141,814 pairs of proportional nonzero residual images over all anchors. The final list contains just six directions obtainable with two terms and an additional 24 directions obtainable with three terms. Every direction includes explicit dictionary indices. An independent Python check verifies each witness in the original eight coordinates and obtains both finite sets again by closing their stated representatives under H and S, which generate the one-qubit Clifford group. This determines all four-term cases by exclusion.

All arithmetic in the enumeration uses Gaussian integers. Projective keys multiply every entry by the conjugate of the first nonzero entry and divide by the real greatest common divisor of all coordinates, with the pivot positive. This procedure is exact for projective equivalence over the complex numbers. Arithmetic fits within a signed 64-bit integer. Entries of input columns have modulus at most 1, their images at most 2, first eliminated columns at most 4, their images at most 8, and final columns at most 64. The squared magnitude bound for any product used in canonicalizing the final direction is therefore 4,096.

## Replay

Use Python 3 and a C++17 compiler. No packages are required for the full classification.

```sh
python3 generate.py
c++ -O3 -std=c++17 classify.cpp -o classify
./classify dictionary.txt > reproduced.txt
diff -u classification.txt reproduced.txt
python3 verify_witnesses.py
```

For the optional independent dictionary comparison, use a checkout of unitaryfoundation/stabrank with its dependencies and run `python3 compare_upstream.py /path/to/stabrank`. The checks use the public affine normal form and the project's existing stabilizer dictionary. The 30-direction classification is the result established by this package. A separate inclusion in this release independently checks the (2,1) example by all triples from a commuting-Pauli dictionary.

[Dehaene and De Moor, 2003](https://doi.org/10.1103/PhysRevA.68.042318) · [Upstream stabilizer-rank challenge and controlled-S state](https://unitaryfoundation.github.io/stabrank/orbits/CS.html)

Prepared by Willy Nilsson with OpenAI ChatGPT (GPT-6 Astra Pro), November 30, 2026.

## Product theorem for arbitrarily many qubits

[Exact rank four for a rank-two pure qubit-register state tensored with a controlled phase flip](controlled-z-products.md) combines this classification, one additional four-qubit calculation, and an established single-copy reduction from any nonstabilizer pure state to a nonstabilizer qubit.
