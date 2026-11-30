# Dimension-six quantum measurements

The maximum number of pairwise mutually unbiased bases in dimension six is reported to be three. OpenAI released its computer-assisted exclusion of four on September 24, 2026. Cárdenes Wuttig and Tindall submitted a separate topological and interval-arithmetic proof on November 4, 2026. The September archive already contains the result. [OpenAI manuscript and code](https://github.com/openai/math/tree/3344da59991ed94f9ba711217b29c1d760badfa6/preprints/The-maximum-number-of-mutually-unbiased-bases-in-dimension-six-September-24-2026) · [November paper](https://arxiv.org/abs/2611.06917)

We replayed the September team's original saved-record checker. All 308 files of the frozen saved-run directory matched the repository's Git object hashes. The checker accepted records covering 249,878 centers, including a set of 163 initially unresolved records refined into 1,127 fallback records. All four final parts reported zero unresolved records. This checks the internal consistency and coverage of the archived numerical run. It does not repeat the original numerical search, validate its floating-point implementation or formalize the maximum in Lean. [Local checker output](check-records.log) · [Authors' precise verification instructions and scope](https://github.com/openai/math/blob/3344da59991ed94f9ba711217b29c1d760badfa6/preprints/The-maximum-number-of-mutually-unbiased-bases-in-dimension-six-September-24-2026/verification/saved-run/VERIFY.md)

To reproduce, check out the pinned commit and run the following in its saved-run directory.

```sh
python3 execution/check_records.py
```
