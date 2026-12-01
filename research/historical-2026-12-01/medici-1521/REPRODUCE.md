# Reproducing the document 734 work

## What the replay bundle contains

The minimal bundle contains the transcriptions, candidate key, reading, audit, original research scripts and a **1.8 MB four-gram table**. It contains no archive image, analytical image crop, PDF or full book text.

The fixed-key decryption is fully reproducible using Python’s standard library:

```sh
python3 decode.py
python3 verify.py
```

These reproduce every proposed body letter, all null counts and the distinction between the active body, the deletion and the unresolved final sign. They do not prove that the manuscript interpretation or historical identity is correct.

For the conditional matched-design positive control and the post-discovery search rerun:

```sh
python3 -m pip install -r requirements.txt
python3 matched_control.py
```

The supplied model table permits these commands without fetching any book, contacting an archive, or importing copied upstream project code. These commands were rerun successfully in an isolated replay directory containing neither the upstream lang directory nor any book text. The scripts use an original minimal table reader. The matched-control code documents exactly which design assumptions it supplies to the search.

The initial exploratory permutation search can also be replayed:

```sh
python3 solve.py 4 2
```

Its provisional inventory was intentionally imperfect; it is retained as evidence of how the first partial reading arose, not as the final decoder.

## Tested environment

Python 3.12.14; NumPy 2.3.5; Numba 0.68.1; llvmlite 0.50.0. The dependency file pins the two direct numerical dependencies. No GPU or paid service is required.

## Training-model provenance

The four-gram table was built with the upstream cyphersolver shared `lang/lm.py` engine, using early-Italian normalization (lowercase, accents stripped, j→i, v→u, spaces removed). The upstream source is MIT licensed, copyright (c) 2026 Dan Bourdeau. Its notice is in `UPSTREAM-LICENSE.txt`. The table reader and annealing/replay scripts in this bundle were written during this investigation.

Training corpus: four primary Machiavelli editions, downloaded by the sibling research agent from the official Portale Machiavelli site, and extracted with pdftotext:

- Denis Fachard (ed.), *Legazioni, commissarie, scritti di governo*, VI (2011): [official PDF](https://portalemachiavelli.it/wp-content/uploads/2024/10/Legazioni-Scritti-di-governo_Tomo-6.pdf), extracted as `Legazioni-Scritti-di-governo_Tomo-6.txt`.
- Francesco Bausi (direction and coordination), *Lettere*, I (2022): [official PDF](https://portalemachiavelli.it/wp-content/uploads/2024/10/Lettere_Tomo-1.pdf), extracted as `Lettere_Tomo-1.txt`.
- Bausi, *Lettere*, II (2022): [official PDF](https://portalemachiavelli.it/wp-content/uploads/2024/10/Lettere_Tomo-2.pdf), extracted as `Lettere_Tomo-2.txt`.
- Bausi, *Lettere*, III (2022): [official PDF](https://portalemachiavelli.it/wp-content/uploads/2024/10/Lettere_Tomo-3.pdf), extracted as `Lettere_Tomo-3.txt`.

The corpus contained **5,562,307 normalized characters**, including some modern editorial headnotes and footnotes as well as period text. Source editions were at `https://portalemachiavelli.it/wp-content/uploads/2024/10/`; exact filenames and source URLs are documented by the sibling dossier and the model metadata. The replay bundle does not reproduce those books.

The original local source paths are in `model-machiavelli-4.json`. To rebuild the table from corpus rather than replay the provided matrix, obtain those sources, install the upstream MIT-licensed `lang/` engine and registry, and make the source paths available as documented in `solve.py`. Rebuilding is optional for verifying the fixed-key reading or rerunning the supplied numerical experiments.

## Limits

The original exploratory break used lines 01–09. The later key refinement looked at the entire text. The final control and last-three-line check are post-discovery and conditional on inferred homophone and null identities. They are useful reproducibility checks, not a preregistered independent test of the interpretation.

Checksums in `checkpoint-sha256.json` identify the source image, initial transcription, revised transcription and key used for this checkpoint. The source image itself is excluded from the shareable bundle; its public original URL is given in the dossier.
