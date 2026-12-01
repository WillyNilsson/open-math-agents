# Independent audit of the weight-five obstruction for [[10,2,4]]

Audit date: 1 December 2026. Performed by a separately tasked ChatGPT agent. This is an independent mathematical and arithmetic audit, not outside human peer review.

## Conclusion

The proposed argument excluding eight independent commuting stabilizer generators of weight at most five is valid. It treats arbitrary binary stabilizer codes, with no CSS assumption and no nondegeneracy assumption. The enumerator identity itself forces the absence of all nonidentity stabilizers below weight five.

## Exact arithmetic

Let A be the stabilizer weight enumerator, B that of its symplectic dual, and T that of its shadow coset, all as actual integer element counts. The stabilizer has 256 elements. For n=10 use

K_i(j)=sum_r (-1)^r 3^(i-r) binom(j,r) binom(10-j,i-r),

B_i=(1/256)sum_j K_i(j)A_j, and T_i=(1/256)sum_j (-1)^j K_i(j)A_j.

The independently derived coefficient identity is

8A0−2A1−4A2−4A3−2A4−A5−8T0−4T1
=−28(B0−A0)−12(B1−A1)−4(B2−A2)−(B3−A3).

For distance at least four the right side is zero. Since A0=1, rearrangement gives the identity in the proposed proof. Eight independent generators of weight at most five give A1+…+A5≥8; nonnegativity forces A1=A2=A3=A4=T0=T1=0 and A5=8.

Exact Gaussian elimination using B0=1, B1=B2=B3=0, T0=T1=0 yields a unique solution for A6,…,A10:

A=[1,0,0,0,0,8,50,80,55,40,22].

Its transforms are

B=[1,0,0,0,90,248,560,1040,1165,760,232],

T=[0,0,5,0,80,216,730,720,1480,600,265].

Thus the shadow has exactly five elements of weight two. The supplied independent Python script checks all eleven coefficients of the identity, the rank-five linear system and these transforms using exact fractions.

## Shadow interpretation and geometric step

Work with phase-free Pauli operators, identified with F2^20 and its nondegenerate symplectic form. The stabilizer S is an eight-dimensional isotropic subspace. The function wt(s) mod2 is linear on S, because its quadratic polar form is the symplectic form and that form vanishes on S. Therefore the equations <h,s>=wt(s) mod2 specify one coset T of S-perp. The Fourier-character formula above counts its actual elements; there is no normalization ambiguity in T2=5.

Two distinct weight-two elements h_i,h_j of this coset have sum in S-perp. If their supports overlapped, their nonzero sum would have weight at most three. Such a vector is impossible: distance≥4 excludes low-weight vectors outside S, and A1=A2=A3=0 excludes them inside S. Hence the five supports are disjoint and partition the ten coordinates.

The five h_i are consequently linearly independent and mutually symplectically orthogonal. Their even-coefficient span E has dimension four, lies in S-perp, and is isotropic. The quotient S-perp/S is a nondegenerate symplectic space of dimension four. The image of E in this quotient is isotropic and therefore has dimension at most two. Rank-nullity gives dim(E intersect S)≥2.

In the coefficient representation by h_1,…,h_5, a nonzero vector of E has coefficient weight two or four, hence physical Pauli weight four or eight. Weight four is excluded by A4=0. Thus every nonzero vector of E intersect S would have coefficient weight four. This is impossible for a binary subspace of dimension at least two: two distinct weight-four vectors of length five have sum of weight two.

The contradiction is complete. A known valid weight-six generating basis supplies the separate upper bound needed for the equality Wopt(10,2,4)=6. This audit reviewed the lower bound; the construction and historical-priority checks belong to the main quantum package.
