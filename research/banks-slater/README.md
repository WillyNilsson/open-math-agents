# The Banks–Slater separation index is 14

[Complete proof, source code and verification data](./Banks-Slater-Minimum-14.zip) · [Order-13 reduction](./REDUCTION.md) · [Three-ballot checker](./check_three_ballots.py)

Paths in the reproduction commands refer to the extracted archive. This research and code were developed with AI assistance.

**Result.** Among majority tournaments with no pairwise ties, the smallest number of candidates for which the Banks set and the Slater set are disjoint is 14. The published 14-candidate example of Östergård and Vaskelainen attains the bound. This computer-assisted argument proves the missing universal lower bound by excluding all thirteen-candidate elections. The complete upper witness and all data needed for the lower proof are included.

The Banks set consists of candidates at the head of some inclusion-maximal transitive subset. The Slater set consists of candidates that can head a complete ranking minimizing the number of reversed majority comparisons. A choice set can have several winners. Disjointness means that there is no candidate in both sets.

## Proof outline

1. Enumerate every twelve-candidate tournament having even one Slater winner outside Banks. A root-based reduction classifies all possibilities using small tournament catalogues, rather than enumerating all twelve-candidate tournaments. The resulting catalogue has 20,797 isomorphism classes. Opposite-direction subset recurrences match, and the outsider records have been independently checked. The full reduction, inputs and results are in order12.
2. Add a candidate to each of those twelve-candidate tournaments in every way. All 85,184,512 extensions have a common winner, including 5,242,323 extensions that have an outside Slater winner as well.
3. Any thirteen-candidate counterexample without such a twelve-candidate deletion would have a Slater winner x beating seven, eight, or nine opponents. The last vertex of every optimal x-first ranking would be an essential incoming blocker satisfying a strict size condition. The order13/REDUCTION.md proof explains why these constraints are necessary, and why a ranking test on smaller subsets safely eliminates families of completions.
4. The remaining family at each of these three degrees was exhausted. Hence there is no thirteen-candidate counterexample. Adding a candidate who loses all comparisons preserves both winner sets, so there is no smaller example either.
5. In the published fourteen-candidate tournament, Banks winners are 1, 4, 5 and 13, and Slater selects 6 alone. A Slater-optimal order reverses 18 of the 91 comparisons. The supplied three strict ballots realize this exact majority tournament. Thus three voters suffice, and one voter or two voters with a tie-free strict majority relation can yield only a transitive majority ranking.

## Results from the residual families

At degree 7, all 456 seven-vertex backbone tournaments were used. Of 110,818,810 multisets satisfying the exact non-Banks condition, 20,001,225 admit the necessary final incoming candidate. The four-shard run performed 510,418,296 ordered-prefix checks after skipping equivalent permutations of repeated masks or masks whose complete orientation check had already run. It passed 91,359 distinct multisets to the full orientation solver and fully scored 33,817,104 records after its separate transitive-orientation prefilter. This found 728,865 rooted records with a Slater outsider. Every one had a common winner. The four exact logs are in order13/certificates/result-0 through result-3.

At degree 8, 6,880 backbone tournaments generated 110,403,173 retained multisets. Of these, 5,005,708 met the necessary last-candidate condition. A simpler restricted-prefix filter passed 31,645 multisets to the whole-tournament solver, which evaluated 759,480 orientations. None had the distinguished vertex as a Slater outsider.

At degree 9, the three incoming vertices have disjoint loser masks forming homogeneous cyclic groups. All 191,536 nine-vertex backbones were checked; 77,632 admit eligible groups. There were 162,368 admissible group multisets. All 974,208 transitive orientations failed to make x an outside Slater winner. By the transitive-orientation lemma in order12/README.md, this excludes the remaining orientations as well.

## Replay

The source uses exact integer arithmetic. The main C++ enumeration programs use a GNU-compatible compiler's 64-byte vector extension to check many independent cases in parallel. Python 3.10 or later suffices for the ballot and isomorphism checks. The full run takes materially longer than verifying the upper witness. The exact number of cases listed in the logs provides progress and correctness checks.

First run the commands in order12/README.md. They reproduce the outside-Slater catalogue records and independently test every exceptional record. From the top-level directory of this package, the following commands reproduce the rest.

~~~sh
g++ -O3 -std=c++20 -march=native order13/source/catalogue.cpp -o catalogue
for d in 6 7 8; do ./catalogue "$d" < "order12/tourn$d.txt"; done
./catalogue 9 < order13/catalogues/tourn9.txt

g++ -O3 -std=c++20 -march=native order13/source/canonical12.cpp -o canonical12
./canonical12 < order12/bottom-6.txt > catalog12.txt
cmp catalog12.txt order13/certificates/catalog12.txt

g++ -O3 -std=c++20 -march=native order13/source/augment.cpp -o extensions
./extensions 12 < catalog12.txt

g++ -O3 -std=c++20 -march=native order13/source/tail_main.cpp -o residual7
for part in 0 1 2 3; do
  ./residual7 7 "$part" 4 < order13/catalogues/tourn7.txt
done
g++ -O3 -std=c++20 -march=native order13/source/main.cpp -o residual
./residual 8 < order13/catalogues/tourn8.txt
g++ -O3 -std=c++20 -march=native order13/source/nine.cpp -o residual9
./residual9 < order13/catalogues/tourn9.txt

python3 order13/check_ballots.py
~~~

The catalogue validator computes exact canonical forms, sizes of automorphism groups, and orbit sums. All nine-vertex input representatives are pairwise nonisomorphic and their orbits cover the full 68,719,476,736 labeled tournaments. The smaller catalogues pass the same verification.

## Prior work

Östergård and Vaskelainen provided the 14-candidate construction and proved that 11 is the least size permitting a Slater winner outside Banks. The latter event can occur when both sets still have other winners in common. Brandt and Grundbacher's June 2025 article, subsequently appearing in Social Choice and Welfare vol. 66 (2026), states the prior separation range of 11–14. The tournament backbone lists were supplied by Brendan McKay. This package reports a reproducible computational proof, and has not undergone independent academic peer review.

- Östergård and Vaskelainen (2010). https://doi.org/10.1016/j.dam.2009.10.003
- Brandt and Grundbacher (2025/2026). https://doi.org/10.1007/s00355-025-01608-8
- McKay's catalogue. https://users.cecs.anu.edu.au/~bdm/data/digraphs.html
