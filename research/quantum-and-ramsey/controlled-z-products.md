# Controlled-Z resource states multiply every rank-two qubit state to rank four

For k ≥ 3, let Gₖ be the k-qubit state obtained by applying one controlled phase flip to |+⟩ on all k qubits. Its unnormalized amplitudes are +1 everywhere except at the all-ones string, where the amplitude is −1. Let ψ be a pure state on any positive number of qubits, and χ its exact complex stabilizer rank. Entangled stabilizer terms on the full tensor product are allowed.

**Theorem.** If χ(ψ)=2, then χ(ψ ⊗ Gₖ)=4. More generally, χ(ψ ⊗ Gₖ) ≥ 4 for every nonstabilizer pure ψ. If ψ is a stabilizer state, the product has rank 2.

This includes two independent multi-controlled phase flips on blocks of any sizes at least three, any single-qubit nonstabilizer state tensored with such a block, and any entangled rank-two input. It does not determine higher tensor powers in general.

## Reduction to one exceptional four-qubit state

A Clifford unitary followed by stabilizer postselection takes each stabilizer summand to a stabilizer state or the zero vector. A nonzero resulting state therefore has no greater rank than the original. By Reichardt's single-copy reduction, any pure nonstabilizer ψ can be mapped in this way to a single-qubit pure nonstabilizer φ. The result is proved in Appendix B of [Improved magic states distillation for quantum universality](https://arxiv.org/pdf/quant-ph/0411036). Postselect k−3 of the phase-flip block's qubits onto |1⟩ to reduce Gₖ to G₃=CCZ|+++⟩.

If necessary, contract one qubit of G₃ with the stabilizer bra (1,−i). The amplitude at remaining bits (y,z) is 1−i(−1)ʸᶻ. Thus the residual vector is (1−i)(1,1,1,i), proportional to the controlled-S state. By [the complete classification](controlled-s-classification.md), φ ⊗ G₃ already has rank at least four unless φ belongs to the one-qubit Clifford orbit of (1,1+i). For that orbit it suffices to test a single representative, since the Clifford acts only on φ.

## Exact four-qubit test

Set t=(1,1+i) ⊗ (1,1,1,1,1,1,1,−1). Enumerate the 36,720 four-qubit stabilizer rays in affine phase normal form. Over the finite field of 65,537 elements set i=256, as 256²=−1 there. The dictionary entries are 0 or fourth roots of unity. Ranks of matrices made of at most three such columns and t are identical over the complex numbers and over this finite field. To see this, a nonzero Gaussian integer that vanishes under reduction has norm at least 65,537, as its norm reduces to zero modulo 65,537. By Hadamard's inequality any four-by-four minor involving t has absolute value at most 2³√8, and hence norm at most 512. The corresponding bounds for smaller minors and minors without t are smaller. All zero and nonzero minors relevant to the rank test are therefore preserved.

The symmetry reduction has a short independent description. For the last three bits let F(x)=x₀x₁x₂ and D|x⟩=(−1)^F(x)|x⟩. For any affine permutation L of these bits, D L D fixes G₃. We use the two adjacent bit swaps, a controlled-NOT, and one bit flip as generators. Each conjugated generator is Clifford. Swapping bits leaves F invariant; replacing x₁ by x₁+x₀ changes F by x₀x₂; flipping x₀ changes F by x₁x₂. Quadratic sign phases and affine basis permutations are Clifford operations. These operators fix t, so the question of whether a particular stabilizer ray can be the first term in a three-term span is constant along each orbit. Traversing the permutation graph on the full dictionary gives 210 orbits. One representative of every orbit is checked against every possible pair of remaining columns.

The checker projects the dictionary along t and normalizes each image projectively. No projected column vanishes and no two projected columns coincide. Therefore one or two terms cannot span t. Fix an orbit representative A, then project the other columns again along the projected A and group proportional results. Only pairs in the same group can give a triple whose span contains t. For every such pair the program checks whether the original three columns are independent before reporting a cover. If they were dependent, their span would already be spanned by two columns, previously excluded. This exhausts the triples, including all pairs of columns across different symmetry orbits. The replay finds zero three-term covers. The four-term upper bound for this state follows from the product of two rank-two decompositions.

We have proved χ(ψ ⊗ Gₖ) ≥ 4 for every pure nonstabilizer ψ. For the upper bound, Gₖ is the sum of the all-plus vector and a multiple of the all-ones basis state, so χ(Gₖ) ≤ 2. It has rank at least two because it projects to the nonstabilizer controlled-S state. When χ(ψ)=2, multiplying the two decompositions gives the claimed equality. Tensoring with a stabilizer factor preserves rank, giving the final case in the statement.

## Replay

First run the three-qubit classification and witness replay in README.md. Then run the following with Python 3 and a C++17 compiler.

```sh
python3 ccz_symmetry.py
c++ -O3 -std=c++17 ccz_product.cpp -o ccz_product
./ccz_product dictionary4.txt anchors.txt
```

The expected output reports 210 orbits and the absence of a rank-three cover. The optional compare_upstream.py command in README.md checks both dictionaries against the Unitary Foundation's challenge code. The separately packaged proof of the two ranked QArena cases also checks those particular lower bounds by a different route.

Prepared with OpenAI ChatGPT for Willy Nilsson, November 30, 2026.

The independent checker `python3 independent_exceptional.py /path/to/stabrank` uses the pinned native dictionary module and exact Gaussian-integer elimination. It generates all 1,344 affine maps directly, repartitions the four-qubit dictionary into 210 orbits, and finds zero independent covers and 149,100 dependent candidate triples across orbit representatives. Its transcript is in independent-results.txt.
