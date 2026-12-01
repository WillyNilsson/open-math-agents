# Düben, 6 March 1764: identification of the missing cipher continuation

**Proposed correction:** the numeric cipher on Riksarkivet K 259 images **104R–105L** continues the cipher on **101R–102L**, dated **6 March 1764**. Its contemporary decipherment already survives on **103L.08–103R.13**. The project currently describes 104R–105L as a separate letter of 15 May 1764 without a surviving decipherment. The text, page boundaries and images support joining it to the March letter instead.

This is an identification and a fuller reading **through an existing contemporary decipherment**. It is not a new cipher-only solution, a new key, or a claim that the text was unread for 262 years. The new work connects two previously separate project records and supplies reproducible evidence for that connection.

## Document identity and scope

The project attributes the March letter to **C.W. von Düben, St Petersburg, to N.P. Gyldenstolpe (addressed “Mon cher Comte”)**. Those names are inherited attributions, not newly established by this contribution. The material is filed among **Queen Lovisa Ulrika's papers**, Riksarkivet **SE/RA/710003/02/008/b/K 259**. The queen is the archival provenance and a subject of the correspondence; she is not being presented as this letter's author.

The proposed combined cipher witness comprises **101R, 102L, 104R and 105L, through numeric line 14**. The clear witness comprises **102R–103R**. On 105L there is also a substantial **Swedish plaintext passage, apparently part of the correspondence**, and Swedish marginal writing. They are outside the present French-body reading. Their presence prevents a claim that every word on the physical document has been read here.

Old document id **`K259-1764-05-15-104R`**, original line labels, transcriptions, dates and prior conclusions are preserved verbatim in `source/`. They remain auditable historical records. The proposed identity is the continuation of **`K259-1764-03-06`**. No existing source has been silently overwritten.

## Evidence for the join

1. **The unfinished sentence continues at the same point.** The cipher on 102L.17 ends with `Il reitera a`. The first groups of 104R.01 are `179.479`, giving `cette cca` under the unchanged partial key; the earlier reading already proposed `Cette occasion`. The clear at 103L.08 reads `Il reitera a cet ocasion les assuranses les plus fortes…`. Its continuation follows the 104R cipher in order. This is not a claim that the frozen key literally supplies every letter of the opening.
2. **Every subsequent cipher line follows the same clear.** The attached complete monotone alignment assigns the 31 main numeric lines of 104R–105L continuously to 103L.08–103R.13. It ends with the same `…tarde trop a realiser Ses promesses`, rather than merely matching a common salutation or political phrase. All disagreements remain in the output; the key is not refitted to make them disappear.
3. **The two other boundaries also fit.** The turn from 104R.17 to 105L.01 divides `re-volution`; the last line 105L.14 ends the French cipher at `ses promesses`. Numeric padding/signs after that remain explicitly unknown or null according to the frozen key.
4. **The supposed May heading belongs to a different visible leaf.** The upper edge of 104R exposes ink on a leaf behind the cipher-bearing leaf. Image 105R shows the actual `ce 15/4 de May 1764` heading and `Mon cher Comte` salutation on the next letter. Their faint appearance through/behind 104R is consistent with the earlier misassociation. The textual identification does not depend on resolving the precise optical cause.
5. **The fixed key strongly distinguishes this text.** With Brice Dudout's `key_c02.json` unchanged, matching runs of at least four normalized letters cover **1,076/1,331 = 80.84%** of the proposed continuation clear. Masking every doubtful cipher group still gives **1,012/1,331 = 76.03%**. The maximum over 200 deterministic shuffled-key controls is **9.24%**. These are retrospective identification diagnostics, not a held-out cryptanalytic test or a count of words deciphered by the key.

See [image_checks.md](image_checks.md) for precise source links and observations, [variants.md](variants.md) for differences that must not be forced into agreement, and [PROTOCOL.md](PROTOCOL.md) for the frozen-input procedure.

## Complete texts and reproduction

| File | Contents |
|---|---|
| `source/cipher_101R-102L.txt` | Complete inherited first-half transcription, unchanged |
| `source/cipher_104R-105L.txt` | Complete inherited continuation transcription, unchanged, including old May header, doubts and struck groups |
| `source/period_clear_102R-103R.txt` | Complete inherited diplomatic transcription of the contemporary clear |
| `source/key_c02.json` | Unchanged existing key, with its original SHA-256 |
| `results/raw_decryption.tsv` | Complete unedited fixed-key output against every cipher line, including separate interlinear rows |
| `results/line_alignment.tsv` | Complete main-line cipher-to-clear alignment, with clear line references |
| `results/group_alignment.tsv` | Every active cipher group, fixed value and diagnostic alignment; it does not propose new key values |
| `results/reading_fr.md` | Complete combined March letter in the contemporary-clear witness, inherited reading with attribution |
| `results/translation_en.md` | Complete inherited English translation of that witness, with uncertainty explained |
| `results/continuation_fr.md`, `results/continuation_en.md` | The newly associated continuation's clear passage and translation |
| `results/uncertainty_inventory.tsv` | Every inherited active transcription doubt and every absent key value; none silently settled |
| `results/metrics.json`, `results/shuffled_key_controls.tsv` | Counts, diagnostics and all controls |

Reproduce with Python 3, standard library only:

```sh
python3 verify_join.py
```

The script checks every input SHA-256 before doing any analysis. It uses no network, learns no key values and changes no cipher groups. It rewrites only `results/`. Original public images are linked in [manuscript_sources.json](manuscript_sources.json), not included in this packet.

The 64 main lines across the combined cipher, plus four separately retained interlinear rows, have 1,237 active groups under this parser. The continuation has 31 main lines and **596 active groups**, including interlinear additions; **45** active group readings remain marked doubtful and **33** active groups are absent from the frozen key. Five struck groups in the continuation stay visible in the source but are not decoded as active text. These counts use a stated parser convention and should not be substituted without explanation for the older project's differently defined group totals.

## Reading counts and remaining uncertainty

| Witness scope | Alphabetic word tokens in the inherited clear reading | Unmarked | Doubtful |
|---|---:|---:|---:|
| Complete combined March letter | 622 | 621 | 1 |
| Continuation only, from `cet ocasion` | 303 | 302 | 1 |

The doubtful word is **`la`** at clear **103R.03**, in `je tachay de [?la] dissiper`. These are **clear-witness counts**, not a 99.8% or 99.7% cipher-word decipherment claim. The cipher and the clear differ at several places: for example `cette` / `cet`, the tense around `je tache` / `je tachay`, `m'est` / `m'étoit`, and a possible missing `de` before `l'Imperatrice`. The blotting and corrections at 105L.05–07 remain visible. A maintainer can assess the proper catalogue reading status after reviewing these witnesses.

The Swedish plaintext passage below 105L.14 and its margin are not fully transcribed or translated in the main reading. The earlier label “archival note” is not adopted as a finding. No new palaeographical expertise, independent human reading, or maintainer `reading_review` is claimed.

Two separate AI review notes are included in `reviews/`: the coordinating agent's targeted check of the join, heading and endpoint, and another agent's partial reading of the Swedish passage. The latter is not a complete diplomatic transcription; it supports treating the Swedish prose as correspondence rather than descriptive archival metadata. Neither review is a human or maintainer certification.

## Content and historical context

In the complete March letter, Düben reports Panin's explanation of supposed Danish–Russian coordination against a change in Sweden's form of government. In the continuation, Panin gives strong assurances that the Empress means to work with the King, restore his authority and remedy defects in Sweden's constitution. Düben perceives a fear of a total revolution behind those assurances, tries to quiet it and urges that the King's security should take precedence over friendship with the Empress if she delays fulfilling her promises.

The narrative is already present in the contemporary clear and in the project's earlier French reading and English translation. The contribution makes its cipher witness identifiable and corrects the formerly separate May attribution.

## Prior work, authorship and venue

Brice Dudout's existing key reconstruction, two-pass cipher transcription, partial reading, controls and later refinements made this check possible. The contributor recorded as **`arya`** had already placed the first half of the March cipher against its clear, checked the clear reading and supplied its English translation. Bryan Payne's inventory and related work, and the project's integration work, retain their credits. Full details and immutable source links are in [CREDITS.md](CREDITS.md) and `source/manifest.json`.

In particular, [issue #437](https://github.com/dbourdeau/cyphersolver/issues/437), opened by Brice Dudout on 11 November 2026 with Claude Opus 5.5 credit, already identified 102R–103R as the March letter's contemporary decipherment and noted that the rest of that clear belongs to cipher absent from `tx/c1764-03-06.txt`. The present contribution goes beyond that observation by identifying **which surviving cipher pages** supply the continuation. It does not claim Dudout's earlier recognition of the clear.

**New contribution:** identifying 104R–105L as the missing March continuation; documenting the mistaken May association; making a complete fixed-key alignment with visible uncertainties and controls; packaging the already-existing clear witness with the newly associated cipher. **Research, code and draft by OpenAI ChatGPT/GPT-6 Astra Pro AI agents; coordinated by Willy Nilsson.** The coordinator is not presented as having personally deciphered the manuscript.

Cyphersolver explicitly welcomes fuller readings, identifications and AI-assisted contributions in [CONTRIBUTING.md](https://github.com/dbourdeau/cyphersolver/blob/fe75348de89e83b6425cb081862afeaa7b45979e/CONTRIBUTING.md) and its [contribution page](https://cyphersolver.com/contribute.html). Before this work, searches of open issues and pull requests for `duben` or `1616` returned no overlapping open item. This is a bounded repository novelty check, not a claim that no archivist or earlier scholar ever recognized the join.

The input snapshot is commit **`fe75348de89e83b6425cb081862afeaa7b45979e`** of 1 December 2026. Its repository MIT licence is retained verbatim in [LICENSE](LICENSE). No manuscript image is redistributed. No generated site files or maintainer review records are changed.
