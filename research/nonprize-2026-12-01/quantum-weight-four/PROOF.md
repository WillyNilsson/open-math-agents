# An explicit weight-four [[10,1,4]] stabilizer

**Result:** W_opt(n,1,4) = 4 for every integer n >= 10.

**Attribution:** Construction, search, argument and verification by GPT-6 Astra
Pro, acting as an AI research agent. Willy Nilsson directed the project and
authorized submission; he is not represented as the mathematical solver.
Prepared 1 December 2026.

Here W_opt(n,k,d) is the smallest possible maximum generator weight among
stabilizer codes with parameters [[n,k,d]], allowing a choice of generating
set. This is Definition 1 of Wei et al., *Theory of low-weight quantum codes*,
[arXiv:2601.19848v2](https://arxiv.org/html/2601.19848v2).

## 1. Explicit construction

Take the simultaneous positive eigenspace of the following nine operators.
The letters, from left to right, act on qubits 0 through 9. All generator
signs are positive.

```text
XIIIIIZIZZ
IXZIZIIIIZ
IZXIIZZIII
IIXXXIIIZI
YIIIIXYZII
XIIZZIIXII
IXIXIYIYII
IIIIZYXIYI
ZIXIIIIYIY
```

Every operator has weight four. The operators commute pairwise. Their binary
symplectic rows have rank nine. These statements can be checked directly or
by the supplied checker. Since the generators are independent commuting
Hermitian Paulis, no nonempty generator product is a scalar. In particular
the generated group excludes minus identity. It therefore defines a
2^(10-9) = 2 dimensional code, encoding one qubit.

For additional sign verification, `verify_weight_four.py` multiplies literal
Pauli letters with phases in {1,i,-1,-i}. It obtains 512 distinct signed
elements and confirms that none is minus identity.

## 2. Distance is exactly four

For a Pauli error e, its syndrome is the nine-bit vector recording whether
it anticommutes with each displayed generator. We encode bit i with 2^i,
where generator i is zero-based. The single-qubit syndromes are:

| Qubit | X syndrome | Z syndrome | Y syndrome |
|---:|---:|---:|---:|
| 0 | 272 | 49 | 289 |
| 1 | 4 | 66 | 70 |
| 2 | 2 | 268 | 270 |
| 3 | 32 | 72 | 104 |
| 4 | 162 | 8 | 170 |
| 5 | 196 | 208 | 20 |
| 6 | 21 | 144 | 133 |
| 7 | 336 | 352 | 48 |
| 8 | 137 | 128 | 9 |
| 9 | 259 | 256 | 3 |

A multiqubit error has syndrome equal to the bitwise XOR of the syndromes
of its nonidentity factors. Exhausting choices from one, two or three
distinct table rows gives the following exact counts:

| Error weight | Errors examined | Zero syndrome |
|---:|---:|---:|
| 1 | 30 | 0 |
| 2 | 405 | 0 |
| 3 | 3,240 | 0 |

Thus no nonidentity Pauli of weight below four even centralizes the
stabilizer. In particular no such Pauli acts as a logical operator.

The two operators

```text
L_X = ZXIXIIXIII
L_Z = YIXXIIIIIX
```

both have weight four and zero syndrome. They anticommute. Hence neither
belongs to the stabilizer: every stabilizer commutes with every member of
its centralizer. This supplies a nontrivial logical of weight four and
proves that the distance is exactly four.

The supplied checker additionally examines every one of the 4^10 = 1,048,576
phase-free Pauli operators, without a search cutoff or floating arithmetic.
It finds 2,048 centralizer elements. Its exact weight enumerators are

    A(z) = 1 + 10 z^4 + 160 z^6 + 285 z^8 + 56 z^10
    B(z) = 1 + 50 z^4 + 72 z^5 + 440 z^6 + 240 z^7
             + 885 z^8 + 200 z^9 + 160 z^10,

for the stabilizer and centralizer respectively. Their difference has
40 weight-four logical operators. `verification_weight_four.json` records
the output. A separately implemented audit reproduced the rank, the
stabilizer enumerator, and the absence of lighter centralizing errors.

## 3. Optimality and extension to every n >= 10

The construction proves W_opt(10,1,4) <= 4. Wei et al., Theorem 2(iii), proves
the universal lower bound W_opt(n,k,d) >= 4 for k >= 1 and d >= 3; its proof
uses the impossibility of distance at least three with generator weight at
most three. Applying that established lower bound gives

    W_opt(10,1,4) = 4.

For n > 10, append n-10 qubits fixed in their positive Z eigenstate. Extend
the nine displayed generators by identities and add a single-qubit Z check
on each appended qubit. These n-1 independent generators commute, encode
one qubit and have maximum weight four.

Any nontrivial logical Pauli has only I or Z on an appended qubit. Its appended
Z factors can be removed by multiplying the new stabilizers. This produces
a nontrivial logical operator on the original ten qubits with weight no
larger than the starting operator: if the reduced operator were in the
original stabilizer, then the starting operator would be in the extended
stabilizer. Therefore the extended code has distance at least four.
Extending L_X by identities gives distance at most four, so the distance
is exactly four. The same universal lower bound then yields

    W_opt(n,1,4) = 4 for all n >= 10.

This attains the lower bound in the three 4–6 intervals at n = 10, 11, 12,
k = 1, d = 4 in Table 2 of the cited September 2026 revision. The n = 12
case was already achieved by the QEC Challenge's
[12-1-4-e entry](https://github.com/unitaryfoundation/qldpc-challenge/blob/553a18260e3a833a0c9adfabdca7b77e9d9c7402/codes/12-1-4-e.json),
submitted by @mathysrennela with model Beam 1.0 on 19 November 2026, with a
solver-tier exact-distance certificate. Accordingly, the new advance here
is at n = 10 and n = 11, lowering the start of the all-n construction from
12 to 10. The theorem does not depend on the graph-code classification used
to find the witness.

## 4. Construction provenance and scope

The discovery searched hyperplanes in the 3,990 length-ten graph stabilizers
in the [Danielsen–Parker database](https://www.codetables.de/larsed/vncorbits/).
The selected graph's adjacency-row bit masks are

    832, 532, 98, 736, 898, 780, 141, 856, 689, 443.

If its graph generators are X_i Z_(neighbors of i), take products selected
by coefficient masks

    1, 2, 4, 28, 97, 129, 170, 352, 644.

The phase-free products give exactly the nine displayed rows. Those masks
span the kernel of x -> parity(120 & x). The generator signs are then
chosen as displayed; distance and weight are independent of this consistent
eigenspace choice.

The parameters [[10,1,4]] were already known. The candidate contribution is
this all-weight-four realization and its consequence for W_opt. A scoped
review found no matching earlier realization, but does not establish
absolute historical priority. See `PRIORITY.md` for the sources and limits.

## 5. Reproduction

With ordinary Python 3 and no installed packages:

```sh
python verify_weight_four.py
python compare_2014_code.py
```

The first command recomputes the signed group and complete Pauli-space
enumeration. The second reconstructs a published 2014 [[10,1,4]] code and
distinguishes it by the rank of its weight-four subgroup. Assertions must
remain enabled; both scripts refuse Python's optimization mode.

The optional graph search requires a C++20 compiler and the data file named
in the priority ledger. The explicit witness and theorem can be verified
without downloading the classification database or rerunning the discovery.
