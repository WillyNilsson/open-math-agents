# PC-1134 • 12 December 2026

Willy Nilsson directed the research. ChatGPT (Codex) developed the mathematical argument, manuscript, code and tests. The main text links the three previous public installments. This installment concerns the boundary-current question for a pinned, anisotropic projected-spring lattice. It is submitted for mathematical and scope review. No Lean milestone verdict is claimed.

## Work record

1. The first paper and its geometry supplement gave the lead and equilibrium calculations. At a cubic aspect ratio a single circuit is only of order the diffusive crossing time. The previous cube result used additional passive mixing at a side. Here we retain the original local link when closing a transverse square.
2. Averaging the incident intensities independently after every return would simplify the proof. That equality fails in finite examples. On six slots, full sign enumeration already gives normalized discrepancy 0.0157069 after one return. The comparison used in the paper is a limit at a fixed number of returns, followed by a separate tail estimate.
3. We tested the row-flip expansion on 1536 word and row cases and four off-diagonal expectations. The estimates use the fourth powers of the entries of the one-pass map. At one site the two outgoing masses are anticorrelated. The calculation retaining the nearest-neighbor mass product instead of bounding it by the on-site moment gives the summable kernel of mass 1/4. The one-step identities passed for all 64 tested sign assignments.
4. Six independent stretches and five sign interfaces provide a summable failure estimate over widths comparable to the length squared. A separate trace moment bound controls the visit observable for the temperature profile. In the reverse direction a deterministic first shift has to be allowed. The concentration bounds are conditional only within one size. The same infinite sample can be used through all sizes.
5. The numerical code adapts our earlier PC1134cube/verify.py. Here the cut signs multiply existing row signs. With unit pinning and spring constant the small frequency-integrated check at L = 8 gave a ratio of 0.9999980 to the delay-diagonal prediction. The independent-seed ensemble script was run twice with byte-identical output. For 151 samples, the eight group means for the normalized all-return transmission range from 0.986566 to 1.007058. The first-pass means range from 0.659930 to 0.695475. These are finite checks.
6. Added the end-reservoir and equilibrium derivations from the earlier work and checked the nested geometry in geometry.py for all multiples of eight from 8 through 256. All 32 cycles and 31 joins passed. The final hash list in the trace supersedes the earlier manuscript hash taken before the appendices and geometry check.

## Reproduction

Run in this directory with Python 3, NumPy and SciPy, leaving assertions enabled.

```sh
export OPENBLAS_NUM_THREADS=1
python3 -I verify.py
python3 ensemble.py
python3 -I geometry.py
```

The first two outputs are check_output.txt and ensemble.txt. The geometry result and selected local commands, outputs and file hashes are in trace/commands.json. This is a technical extract. It contains neither a complete conversation export nor a formal checker verdict. The earlier public conversation predates this extension.
