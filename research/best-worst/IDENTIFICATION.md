# How many latent rankings can best–worst choices identify?

A population is a probability distribution on strict rankings of a finite set of options. The observations are the exact joint frequencies of the best and worst option on each menu of at least two options. The support size is the number of distinct rankings given positive probability. A population is identified if every population generating its observations is the same distribution, including its weights. The competing population may have arbitrarily large support.

| Options | Largest support size for which every population is identified |
|---|---:|
| 1, 2, or 3 | All populations (respectively 1, 2, or 6 possible rankings) |
| 4 | 11 |
| 5 or more | 3 |

This is a worst-case threshold. Some populations with more ranking types are identifiable. In the last row the positive guarantee already follows from the menus with at most four options. The ambiguity at four ranking types persists even when every menu is observed.

## Four options and parity

With at most three options a report on the full menu describes the entire ranking, taking the one-option case as trivial. For four options, let h denote the signed difference of two distributions with identical observations. For four distinct labels a,b,c,d, full-menu observations give h(abcd) = −h(acbd), because these are exactly the two orders with a first and d last. A three-option response identifies all three ranks. The marginal mass for the order abc therefore gives

    h(dabc) + h(adbc) + h(abdc) + h(abcd) = 0.

The middle terms cancel by the full-menu identity. Thus a cyclic shift of the four positions also changes the sign. Conjugating the swap of positions 2 and 3 by cyclic shifts gives the neighboring swaps, each of which reverses the sign. Neighboring swaps generate every permutation. Hence h is proportional to the parity sign of the ranking. This is the four-option relation established by Doignon (2023).

Conversely the parity signs sum to zero in every observed cell. For a four-option menu, interchange the two middle positions. For each three-option order, the four insertions of the omitted label have alternating signs. Two-option observations are marginals of the three-option orders. The twelve even rankings and twelve odd ones therefore give identical observations when each group is weighted uniformly. For any nonzero difference h, its negative support contains twelve rankings, so no population with at most eleven support points can be changed without altering the data.

## Three types can always be recovered

Suppose a population P has at most three ranking types. Any restriction to four options still has at most three types. The preceding result identifies its entire ranking distribution on those four options, even against another population Q with unrestricted support. Restrictions to fewer options are also identified.

Encode a ranking by the binary comparisons it makes between every pair of labels. The joint law of any two comparison bits involves at most four labels. Therefore P and Q agree on all one-bit and two-bit distributions.

If the support of P is a singleton, each comparison is deterministic and Q must put its entire mass on the same ranking. Otherwise choose a comparison whose value differs between support points. For two or three support points, one of the two values occurs at exactly one ranking r. The probability of this comparison value is the mass of r. Conditional on that value, every other comparison has a fixed value under P. Its joint distribution with the chosen bit forces the same fixed value under Q. Since there are finitely many comparisons, Q has the same entire ranking on that event. Hence Q assigns exactly the mass P(r) to r. Remove this common atom and repeat with the remaining population (renormalizing if necessary). This proves equality of the distributions.

## Four types can be indistinguishable

Give probability one quarter to each ranking in one column below. Each string runs from best to worst. These populations have disjoint supports.

| Population I | Population II |
|---|---|
| ABCDE | ABCED |
| ACBED | ACBDE |
| BCEDA | BCDEA |
| CBDEA | CBEDA |

There is also a proof by inspection. Use three bits to say whether C precedes B, whether E precedes D, and whether A comes last rather than first. The B,C pair always precedes the D,E pair. The left column takes the four even-parity bit triples, the right the four odd ones. Any two bits have the same joint distribution in both columns. A menu omitting A depends only on the first two bits. If a menu includes A, the position bit determines which extreme A occupies. Conditional on that bit, the other extreme depends on at most one of the two pair-order bits, whose conditional value is equally likely each way in both populations. Thus the integer counts agree for every one of the 160 ordered best–worst cells on the 26 menus of size two or more. The included check enumerates them directly. To extend this example to any larger option set, append all extra labels to every ranking in the same fixed order. On mixed menus the worst is the lowest included extra label, and the best is determined by the original labels. The best-only marginals agree because the original joint best–worst frequencies agree. Menus consisting solely of extra labels are deterministic.

## When experiments use only small menus

For at least four options, menus of sizes two and three alone give a worst-case guarantee of one ranking type. A single ranking is identified by its pair comparisons. For a two-type ambiguity, arrange A and B above C and D in every ranking. First mix ABCD and BADC, each with weight one half. In a second population mix ABDC and BACD equally. Every three-option or smaller menu can contain both members of at most one of the variable pairs, so both experiments give the same responses. Fixed labels may be appended as above. Observing four-option menus together with smaller menus is enough to raise the guarantee to three types with at least five options.

## Sources and verification

The parity relation for four options is due to [Jean-Paul Doignon (2023)](https://doi.org/10.1016/j.jmp.2023.102769). The reduction to pairwise comparison laws, the sharp threshold for five or more, and the explicit pair of four-type populations are the results established here. These are identification statements about exact population probabilities. Observations from a finite sample introduce statistical uncertainty. This research note has not been peer reviewed.

Run `python3 check_identification.py` to check the two finite examples and the four-option parity populations by direct counting.
