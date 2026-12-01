# Worklog, 1 December 2026

This log describes the actual sequence; it is not a preregistration.

- Inspected current contribution guidance, README conventions, target 2395, and the unrelated linked Gramont notes.
- Downloaded 734 recto from ASF, then the remaining three sides and four sides of 733. No decipherment is visible on the three other sides of 734; the verso is blank with bleed-through, the second recto blank, and the last side the address.
- Made `transcription-initial.txt` and `signs-initial.tsv` without any recovered plaintext.
- Root agent checked all twelve lines, with no definite omission or reordering found. It flagged line 08 B/T, and possible C/R and I/Y variants, before seeing plaintext.
- Built a 4-gram Italian model from 5,562,307 normalized characters in four primary Machiavelli editions. The corpus contains modern editorial notes as well as period text.
- Initial unconstrained many-to-one annealing failed by collapsing all signs to i; rejected, preserved as candidate-4-1.
- Provisional merged-inventory permutation search on first nine lines produced candidate-4-2, a clear partial break naming Nicolo Martelli and intercepted letters.
- Refined homophones and nulls; inspected the entire decoded text. Lastthree lines were not input to numerical discovery, but were subsequently read during this refinement. No sealed holdout claim.
- Root independently rechecked 03.10 and 06.06 without token plaintext and supported the corrections Y→I and F→N. Its earlier post-deletion B/T flag was resolved as T by image plus reading. The single small epsilon was split as AD and its proposed r marked uncertain.
- Saved fixed provisional key, revised transcription and raw decoder output. The edited body is 44 words, with one uncertain word and a separate unresolved boundary sign.
- Ran same-design synthetic positive control:238 / 238 letters recovered. Post-discovery numerical rerun on first nine lines also recovered all proposed values; unchanged key read last three lines.
- Audited training-text overlap: full plaintext absent in all four editions, longest shared normalized substring 23 letters and formulaic.
- Produced reading/translation, per-token audit, key evidence, reproducibility scripts and this dossier.
- No external issue, pull request, email or message was posted by the child agent.

- Final isolated replay, with no upstream language code or book text present, passed both fixed-key verifiers and reproduced the 100% conditional synthetic-control recovery.
