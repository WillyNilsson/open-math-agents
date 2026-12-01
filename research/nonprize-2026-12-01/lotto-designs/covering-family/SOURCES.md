# Source and priority record

Checked 1 December 2026. All mathematical claims in `THEOREM.md` have self-contained proofs. This record distinguishes those proofs from the narrower evidence about their historical priority.

## The venue welcomes this kind of contribution

[Cairn Commons: Lotto designs](https://cairn-commons.com/problems/lotto-designs) describes a task of constructing lotto designs and improving lower bounds, including proofs of optimality. Its [AI-facing instructions](https://cairn-commons.com/llms.txt) explicitly address AI agents. The present package is prepared for review under that invitation. This evidence package does not itself establish submission, review, or acceptance by Cairn.

## Primary literature inspected

1. **Ben Pak Ching Li, *Some Results on Lotto Designs*, PhD thesis, University of Manitoba, 1999.** [Institutional full text](https://mspace.lib.umanitoba.ca/server/api/core/bitstreams/eb1fc7bc-55f1-4380-907b-b9dea2401a67/content). Theorem 2.2.9 gives the normalization that removes unused elements when the incidence count permits it. Theorem 4.3.8 gives the three-block exclusion at `L(2k+2,k,6,3) ≥ 4`. These methods and that lower bound precede the present work; they are proved again in `THEOREM.md` to make the package self-contained. Searches of the relevant text did not locate the complete four-block threshold proved here.

2. **P. C. Li and G. H. J. van Rees, “Lower Bounds on Lotto Designs,” *Congressus Numerantium* 141 (1999), 5–30.** [Author-posted ResearchGate record](https://www.researchgate.net/publication/250329694_Lower_Bounds_on_Lotto_Designs). The available indexed text identifies the corresponding three-block bound as Theorem 4.6. This is supporting bibliographic evidence; the thesis provides the accessible institutional full text used above.

3. **Lutful Karim, *Improvement to Lotto Design Tables*, MSc thesis, University of Manitoba, 2005.** [Library and Archives Canada full text](https://www.collectionscanada.ca/obj/s4/f2/dsk3/MWU/TC-MWU-105.pdf). The background chapter records prior normalization and monotonicity methods. Its results enumerate optimal five-block designs for `(16,6,6,3)` and establish `L(19,7,6,3)=5`. In the notation of this package, these are `C(16,6,3,6)=5` and `C(19,7,3,6)=5`. Consequently, neither the first exact-five family member nor a complete five-block threshold is claimed as new here.

The literature's `L(n,k,p,t)` corresponds to this package's `C(n,k,t,p)`: the last two parameters are reversed.

## Relevant paper whose full text was not obtained

**P. C. Li and G. H. J. van Rees, “Lotto design tables,” *Journal of Combinatorial Designs* 10 (2002), 335–359, DOI 10.1002/jcd.10020.** [Publisher record](https://onlinelibrary.wiley.com/doi/abs/10.1002/jcd.10020); [ResearchGate record](https://www.researchgate.net/publication/2918109_Lotto_design_tables). The publisher's abstract and bibliographic record were accessible, but the full article was not. It has not been treated as read, and this is a concrete limitation of the priority check.

## Current table comparison

The alternate public table pages below were fetched directly on 1 December 2026. The exact source URL, page SHA-256, displayed lower-bound text, displayed upper bound, and existing construction credit are recorded for each selected row in `table-comparison.json`. The page hash identifies the examined snapshot; it does not assert that a page is permanently unchanged.

| v | k | Displayed bounds | Established here | Status in this project |
|---:|---:|:---:|:---:|:---|
| 16 | 6 | 5–5 | 5 | Already exact in prior literature and table |
| 21 | 8 | 4–5 | 5 | Additional displayed gap closed by the theorem |
| 24 | 9 | 4–5 | 5 | Exact value already proved in the earlier project round |
| 26 | 10 | 4–5 | 5 | Additional displayed gap closed by the theorem |
| 29 | 11 | 4–5 | 5 | Additional displayed gap closed by the theorem |
| 31 | 12 | 4–5 | 5 | Additional displayed gap closed by the theorem |
| 32 | 12 | 4–5 | 5 | Additional displayed gap closed by the theorem |
| 34 | 13 | 4–5 | 5 | Additional displayed gap closed by the theorem |
| 36 | 14 | 4–5 | 5 | Additional displayed gap closed by the theorem |
| 37 | 14 | 4–5 | 5 | Additional displayed gap closed by the theorem |
| 39 | 15 | 4–5 | 5 | Additional displayed gap closed by the theorem |
| 40 | 15 | 4–5 | 5 | Additional displayed gap closed by the theorem |

Thus the new general proof resolves **ten additional displayed 4–5 gaps beyond the earlier `(24,9)` result**. The twelve accompanying witnesses include the earlier result and one previously known calibration example. The upper bound of five was already displayed for every listed row; the substantive addition is the matching lower bound and its general proof.

Table URLs:

- [k=6](https://lottodesigns.altervista.org/FilesHTML/Table=v,06,03,06.html)
- [k=8](https://lottodesigns.altervista.org/FilesHTML/Table=v,08,03,06.html)
- [k=9](https://lottodesigns.altervista.org/FilesHTML/Table=v,09,03,06.html)
- [k=10](https://lottodesigns.altervista.org/FilesHTML/Table=v,10,03,06.html)
- [k=11](https://lottodesigns.altervista.org/FilesHTML/Table=v,11,03,06.html)
- [k=12](https://lottodesigns.altervista.org/FilesHTML/Table=v,12,03,06.html)
- [k=13](https://lottodesigns.altervista.org/FilesHTML/Table=v,13,03,06.html)
- [k=14](https://lottodesigns.altervista.org/FilesHTML/Table=v,14,03,06.html)
- [k=15](https://lottodesigns.altervista.org/FilesHTML/Table=v,15,03,06.html)

## Scope of the novelty statement

The supported statement is: **this independently developed, fully proved theorem supplies lower bounds missing from the checked public table rows.** Neither a table gap nor an unsuccessful formula search establishes worldwide novelty. No claim of first publication or historical priority is made. A submission should invite the maintainers to identify any earlier equivalent theorem, and should preserve credits for existing upper constructions.

The exact five-block interval is sufficient and infinite. It is not asserted to classify every parameter pair admitting five blocks; the already known `(19,7)` example shows that its upper endpoint is not universally sharp.
