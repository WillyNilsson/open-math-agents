# Attribution and provenance

## Existing work retained

- **The unidentified contemporary decipherer/copyist** supplied the clear witness on Riksarkivet images 102R–103R. This is the ultimate source for the coherent French reading, not newly generated plaintext from a modern model.
- **Brice Dudout / Europe chiffrée, with Claude Opus 5.5 AI agents as recorded upstream:** reconstruction of system A keys, including the unchanged `key_c02.json`; identification of the March letter's contemporary clear and observation that its latter part lacks corresponding cipher in the project's `tx/c1764-03-06.txt` ([issue #437](https://github.com/dbourdeau/cyphersolver/issues/437), 11 November 2026); first two-pass transcription and partial reading of 104R–105L; independent digit-form checks; the 27 November 2026 fuller partial reading; later strict March-letter counts. This contribution does not claim that work again.
- **`arya`, the contributor id used by the project:** 14 November 2026 identification of 100R as the end of letter 96, placement of the first half of the 6 March cipher, comparison of the period clear with the images, the complete French reading and English translation reproduced here. No expansion of this contributor id into a person's name is inferred.
- **Bryan Payne, with OpenAI Codex as recorded upstream:** prior volume inventory, May-letter and related source work. His earlier inventory did not supply the 104R–105L reading, which is Dudout's contribution.
- **Daniel Bourdeau and the Cyphersolver project:** repository, catalogue, evidence conventions, integration and review. Prior credit records are not removed.
- **Riksarkivet:** custody and public digital access to K 259. The manuscript images remain linked at their source.

The exact upstream credit records are in [profile.json at the frozen commit](https://github.com/dbourdeau/cyphersolver/blob/fe75348de89e83b6425cb081862afeaa7b45979e/targets/duben1764/profile.json). The exact prior statements and files are preserved by the URLs and SHA-256 hashes in `source/manifest.json`.

## This contribution

**Willy Nilsson: coordinator. OpenAI ChatGPT/GPT-6 Astra Pro AI agents: research, manuscript comparison, proposed join, script, checks, drafting and evidence packaging, 1 December 2026.** This does not claim a personal human decipherment or human palaeographical verification.

The new contribution is the connection **101R–102L + 104R–105L ↔ 102R–103R**, the corrected date association for 104R–105L, and its reproducible audit. No key is recovered or extended here. No first reading of the French clear, first partial reading of the cipher, or first identification of the surrounding historical persons is claimed.

## Reuse and licensing

The source repository's [MIT licence](https://github.com/dbourdeau/cyphersolver/blob/fe75348de89e83b6425cb081862afeaa7b45979e/LICENSE), copyright 2026 Dan Bourdeau, is copied verbatim to `LICENSE` for the inherited project files and documentation. No differing file-level licence was found in the copied text files. Original author credit is retained in addition to the licence notice.

The public site's contribution-page footer also labels its text [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The inherited French reading and English translation are attributed to their project source and credited contributors, with immutable links, and the limited presentation changes are described. The original source files are unmodified; no exclusive new authorship over the inherited texts is claimed.

The images were ordinary public Riksarkivet IIIF responses, not privately ordered reproductions; no personal access, purchase or special order agreement was used. The [archive's IIIF manifest](https://lbiiif.riksarkivet.se/arkis!A0073297/manifest), checked 1 December 2026, has a metadata field “Rättigheter för digital reproduktion” / “Rights” whose value is `http://creativecommons.org/publicdomain/mark/1.0/` (Public Domain Mark). This packet nevertheless contains links and hashes, not the images. The rights statement is recorded in `manuscript_sources.json`.
