# Proposed QOBLIB pull request

**Title**  
`[03-birkhoff] Certify the three remaining sparse optima at 100 over real weights`

**Body**

B100_100_7, B100_100_9 and B100_100_10 each require exactly 100 permutation matrices in a minimum Birkhoff decomposition. The 100-term feasible schedules are due to András Czégel. His study reports a lower bound of 99 on each of these three cases and proves 187 other sparse cases optimal. This submission supplies the three missing lower bounds and credits the existing schedules. [Paper](https://arxiv.org/abs/2610.25837) · [Published per-instance results](https://github.com/tg90000/rcs-birkhoff/blob/a9f1864f0104c26f2fd8434a44de79e4e6644602/results/final/summary.csv)

The proof uses the two-line bound from the earlier study. We enumerate balanced blocks of up to seven residual row entries and provide exact rational charges. For two instances, a branch tree determines which short blocks occur, with explicit integer inequalities at each leaf or an exhaustive partition check on a small residual. The proof applies to arbitrary real, nonnegative durations. The submission includes all three lower certificates, the verifier and the feasible upper witnesses in the native format. The official checker runs at zero tolerance. The CSV timing fields measure replay of the completed certificates.

**AI disclosure**  
Generated. ChatGPT, GPT-6 Astra Pro, produced the lower-bound search, arguments, proof certificates, verification code and documentation. The previously published method and upper-bound witnesses are credited to their author. QOBLIB requires a named human submitter to review and take responsibility for the reported result.
