# Medici 1521: research dossier for ASF MAP 137, doc. 734

## Result and scope

Document 734 has a near-complete **candidate** decipherment, with one uncertain letter-value AD = r and one unresolved final sign AC. See `READING.md`. This is a new local ciphertext-only investigation, not a claim of first-ever decipherment or publication.

Catalogue target 2395 groups documents 733 and 734, which use different ciphers. Only **734** has been worked through here. Its cipher has letter substitution, several homophones and three repeatedly occurring null signs. The linked upstream `targets/gramont1529/NOTES.md` is unrelated; it concerns French Gramont letters and should not receive these files.

## Source images

The authoritative images are the ASF IIIF files under:

`https://archiviodistatofirenze.cultura.gov.it/iipsrv/iipsrv.fcgi?IIIF=/data/iip-data/asfi/mediceo_avanti_principato/00100137/`

| Document and side | IIIF source basename | Local study image |
|---|---|---|
| 734 cipher recto | A0001673.ptif | 734-recto.jpg |
| 734 verso, blank with bleed-through | A0001674.ptif | 734-verso.jpg |
| 734 second recto, blank | A0001675.ptif | 734-2r.jpg |
| 734 address | A0001676.ptif | 734-address.jpg |
| 733 cipher recto | A0001669.ptif | 733-recto.jpg |
| 733 cipher continuation | A0001670.ptif | 733-verso.jpg |
| 733 clear closing and date | A0001671.ptif | 733-2r.jpg |
| 733 last verso, blank with bleed-through | A0001672.ptif | 733-2v.jpg |

Append `/full/full/0/default.jpg` to each basename after the common service URL. The 734 recto is 1272 × 1778 pixels. Image IDs on the archive viewer are 134189–134192 for 734 and 134185–134188 for 733.

Images were accessed as public archive study sources. The archive’s own current image-publication page and its access date are recorded in `IMAGE-USE.md`. The archive’s public access does not by itself establish permission to redistribute scans or derivatives. **No manuscript image or image derivative belongs in a proposed repository contribution**; link to the public originals. Local crops are analysis aids only. No external publication or message was made by this agent.

## What was read before work

Current upstream `CONTRIBUTING.md`, the README conventions, `lang/README.md`, target 2395 and the incorrectly linked Gramont notes were inspected. The project welcomes cipher solutions and fuller readings, including disclosed AI work, but requires honest provenance, separate unedited decryption and edited reading, uncertain signs marked, and maintainer review.

The work is kept outside the existing Gramont target because that directory’s documented scope is entirely different.

## Method

1. Downloaded and inspected the original cipher image. Transcribed shapes without a plaintext key into arbitrary labels A–AC, deliberately separating close forms.
2. The root agent checked all twelve lines against the image before seeing a candidate plaintext. This was an independent image check of the existing transcription, not a second transcription made without seeing it. See `independent-image-review.md`.
3. Used the project’s shared `lang/lm.py` engine to build a four-gram Italian model from four primary Machiavelli editions downloaded by the sibling agent. Official Gutenberg corpus requests returned HTTP503; the accessible period Italian editions were used instead.
4. The first unconstrained many-to-one search collapsed to a single letter; this failure is preserved in `candidate-4-1.json`. It was rejected.
5. An exploratory one-to-one search with provisional shape merges used **only lines01–09**. It recovered an unmistakable partial Italian reading beginning `nicolomarte / llipegletteresueintercepte` and later `messerhieronimo`. Its complete output is `candidate-4-2.json`. Neither an existing plaintext nor a historic cipher key was supplied.
6. Refined the key by coherent Italian, recurring signs and enlarged image checks. The root agent, without being told the token plaintexts, confirmed two shape corrections: line 03’s curved X is I, not the bowtie Y; line 06’s sixth sign is p-like N, not phi F. The line 08 post-deletion sign, independently flagged B/T, is treated as T. The small epsilon AD was separated from the taller L shape.
7. Decoded all lines with a fixed key. The last three lines were excluded from computational recovery but were subsequently inspected during the manual stage. **No sealed, preregistered holdout test is claimed.**
8. Ran a matched-design synthetic positive control and a post-discovery rerun. Both numerical recoveries succeeded; details and limits below.
9. Checked the proposed text against the training corpora to detect direct text leakage. The complete plaintext is absent from all four texts; the longest contiguous shared normalized run is23characters, `quandofussipossibileche`.

All decipherment, code and linguistic work was performed by OpenAI ChatGPT / GPT-6 Astra Pro agents. Willy Nilsson is the human coordinator, not represented as the person who manually deciphered the manuscript.

## Transcription doubts

The initial transcript is retained unchanged. Changes in `transcription-revised.txt` are explicitly logged:

| Physical position, including deletion | Initial label | Revised label | Evidence |
|---|---|---|---|
| 02.06 | L | AD | Compact open double hook differs from tall looping zeta L; value r remains inferred |
| 03.10 | Y | I | Enlarged comparison shows an ordinary curved X; independently checked |
| 06.06 | F | N | Stem is at left of the loop, with little upper ascender; p/null form; independently checked |
| 08.22, first sign after deletion | B | T | Short-tail closed-eight form; B/T ambiguity was independently flagged before plaintext |

No other initial token was added, removed or reordered. Homophones retain independent labels; the raw transcription does not collapse them to their values. Initial and revised file hashes are in `checkpoint-sha256.json`.

AD is not silently made certain. AC and the crossed-out first sign AB remain unresolved. The root’s independent comparison is recorded in its own files. All key entries have observable occurrence counts in `KEY.tsv`, so single-occurrence assignments can be examined directly. A separate agent independently reimplemented the fixed-key decode and checked the counts and translation; its findings are in `INDEPENDENT_DECODE_REVIEW.md` and `independent-decode-verification.json`.

## Positive control and rerun

`python3 matched_control.py` makes a synthetic Italian control adapted from the nearby clear closing with an explicitly invented ending. It has 259 active signs, 238 plaintext characters and 21 nulls, matching734’s active length and cipher design.

The annealer recovered **238 / 238** control letters. A second run on the real first nine lines, with the corrected transcription, recovered all proposed training letters. The resulting key then gave the final three lines unchanged:

```
gnoreascanioinductoda
dongiouannilofacessi
pigliare
```

**Limit:** these tests supply the null identities and homophone-equivalence groups inferred during the real investigation. They validate the numerical search stage conditional on those design assumptions. They do not independently establish the assumptions, establish novelty, certify the single AD value, or turn the post-discovery last-three-line check into a preregistered validation. The raw first automatic candidate is preserved to show what was obtained before refinement.

No p-value is claimed, and a high language score alone is not treated as a successful decipherment.

## Prior-work audit

Checked 1 December 2026:

- The live target page still calls 2395 open and not yet attempted.
- The target’s own6 November vet had not checked Tomokiyo, Lasry or printed editions; it cannot support a global novelty claim.
- GitHub issue search for 2395 and PR searches for 2395 / Galeotto found no matching work. Giulio matches were unrelated targets. The first attempted `issues?q=` fetch ignored filtering and is not counted as a valid search; the dedicated search tools were used afterwards.
- The current Gramont notes describe unrelated material, not a previous solution to 734.
- Name/date/shelfmark web searches yielded the target and unrelated historical material, with no identified plaintext.
- George Lasry’s Cryptiana solution index was opened and searched for Giulio and Galeotto; no match.
- The root agent independently checked additional Cryptiana pages, a 1998 Edinburgh thesis and broader searches; see its prior-art files and summary. Printed editions have not been exhausted.

Permissible novelty statement: **“An AI-generated candidate reading of a 1521 cipher that this public project listed as unattempted, with no earlier reading identified in the searches made so far.”**

Do not say that nobody has read it for 505 years, that it is the first decipherment, that its historical content is new, or that it has been accepted or peer reviewed.

## Remaining gaps

- AD’s exact sign value: one-occurrence contextual r; seek a same-key letter or key sheet.
- Final AC: determine whether a null or clear abbreviation.
- Blotted first deleted sign: no restoration claimed.
- Full diplomatic transcription of salutation, farewell, subscription and address.
- Historians’ identification of the named people and context.
- Exhaustive prior-publication search.
- Document 733’s distinct cipher remains unworked.

## Escalation

A manuscript specialist or maintainer should inspect the handful of doubtful glyphs and judge the complete reading. A historian should identify the named people and check printed correspondence or archival scholarship. A further cipher analysis could seek same-key letters around 734. No outside contact has been made by this agent.

## Reproduction

From this directory:

```sh
python3 decode.py
python3 verify.py
python3 matched_control.py
```

The first two require only Python’s standard library. The numerical search additionally requires NumPy and Numba and the provided model file, or the four period corpus text files at the documented paths to rebuild it.

`decryption.txt` is unedited key output. `READING.md` is the editorial reading and translation. `decryption-tokens.tsv` and `excluded-events.json` expose every active value, null and excluded event. `KEY.tsv` lists shapes, values, evidence and counts. `solve.py`, the automatic candidates, control files and corpus-overlap audit preserve the research process.
