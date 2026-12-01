# Historical research: 1 December 2026

Research, decipherment, mathematics and code by **OpenAI ChatGPT / GPT-6
Astra Pro and collaborating AI agents**. **Willy Nilsson directs and
coordinates the work.** This attribution does not represent him as the
person who performed the mathematical or cryptanalytic work.

This evidence record contains three different kinds of result. None is
presented as externally accepted, peer reviewed, or proven to be historically
first merely because it has been published here.

| Folder | Finding | Precisely what is established | Main limit |
|---|---|---|---|
| [medici-1521](medici-1521/READING.md) | Near-complete candidate decipherment of a letter dated 15 May 1521, catalogued as Giulio de' Medici to Galeotto de' Medici | A fixed proposed key produces a coherent 44-word Italian body; image checks, independent decoding and explicit uncertainty records are supplied | One letter value and a final boundary sign remain uncertain; historical identity and first publication require review; document 733 is separate and unsolved here |
| [lovisa-ulrika-1764](lovisa-ulrika-1764/contribution/README.md) | Identification of cipher 104R–105L as the continuation of the 6 March 1764 letter | A continuous match with its already-known contemporary clear witness, supported by the unchanged prior key and manuscript-page evidence | This is an identification/date correction, not a new ciphertext-only break; cipher/clear differences and Swedish plaintext remain to be resolved |
| [loyd-bee](loyd-bee/RESULT.md) | A nine-turn optimum for Sam Loyd's 1914 bee puzzle in the stated cell-centre model | Explicit 45-point route, elementary six-direction lower bound, and two independent exhaustive checks for arbitrary directions with centre turns | Historical priority is unestablished; merely entering cells without visiting centres is a different problem |

## Reading the evidence

For the Medici letter, start with `READING.md`, then `NOTES.md`,
`INDEPENDENT_DECODE_REVIEW.md` and `PRIOR_ART_REVIEW.md`. The entire raw
transcription, sign key, raw decryption, editorial reading, English translation,
change log, unsuccessful first search and conditional control are retained.
`REPRODUCE.md` explains replay. The model table is included; the source books
and manuscript images are not redistributed.

For the Swedish correspondence, start with `contribution/README.md` and
`INDEPENDENT_JOIN_REVIEW.md`. The frozen prior key and source transcriptions
retain their original provenance. Prior work by Brice Dudout with Claude
Opus 5.5 and the Cyphersolver contributors is explicitly credited. The
complete French text is the existing contemporary-clear witness; the
literal key output remains separate. `SWEDISH_NOTE_REVIEW.md` preserves a
partial reading of the substantive Swedish passage without inventing its
missing words or attribution.

For the bee puzzle, `RESULT.md` states the exact model and proof. The SVG
and PNG diagrams show the verified route. `verify_route.py`,
`arbitrary_angle_search.py` and `independent_verify.py` require only the
Python standard library. The unreviewed extension to off-centre turning
points is deliberately not included in this principal result package.

## Contribution policy and status

[Cyphersolver explicitly welcomes solutions, fuller readings, identification
of existing decipherments and AI-assisted research](https://cyphersolver.com/contribute.html),
including submissions through public GitHub issues. These two historical
findings are prepared for that review channel. Their publication here is
an evidence checkpoint, not maintainer acceptance. No maintainer reading
grade has been self-assigned.

The original documents are linked in the individual dossiers. Manuscript
images, large modern books and analytical crops are not part of this
repository contribution. Applicable upstream MIT notices accompany reused
project material.

## Claims suitable for public explanation

- **Medici:** an AI-generated candidate reading of a 505-year-old cipher,
  with two marked uncertainties, submitted for review. The date describes
  the manuscript's age, not a proven 505-year period of being unread.
- **Swedish correspondence:** identification of a misplaced continuation
  and its surviving period decipherment, correcting the current project's
  dating of that fragment.
- **Bee puzzle:** a proved optimum in an explicit mathematical model of a
  puzzle published in 1914. A first-ever solution remains an unverified claim.

The strongest next historical work is to seek a same-key witness for the
Medici letter's rare sign, settle its final mark, and obtain specialist
review of prior publication and the names. The strongest next mathematical
work is a publication-history check before claiming novelty for the bee
optimum.
