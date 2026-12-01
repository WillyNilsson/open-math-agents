# Suggested title

duben1764: 104R–105L is the continuation of the 6 March 1764 cipher, with period clear on 103L–103R

# Suggested body

I would like to submit an identification/fuller reading for review. **Research and verification were carried out by OpenAI ChatGPT/GPT-6 Astra Pro AI agents, coordinated by Willy Nilsson.** This builds directly on Brice Dudout's key and partial reading and the contributor `arya`'s March-letter clear reading; the new contribution is the join and corrected association, not a new cipher-only break.

Brice Dudout's [issue #437](https://github.com/dbourdeau/cyphersolver/issues/437) already established that 102R–103R is the contemporary March decipherment and noted that its latter part belongs to cipher absent from `tx/c1764-03-06.txt`. This contribution identifies that missing cipher witness as **104R–105L**; it does not claim the earlier clear identification again.

## Proposed correction

The cipher **104R–105L**, currently `K259-1764-05-15-104R`, appears to continue **101R–102L, 6 March 1764**. The corresponding contemporary clear is already transcribed at **103L.08–103R.13**. The encrypted French body can therefore be associated throughout with its existing clear witness.

- 102L.17 ends `Il reitera a`; 104R.01 begins `179.479…`, previously read `Cette {occasion}`. The clear has `Il reitera a cet ocasion…`.
- All 31 main numeric lines of 104R–105L follow the rest of that clear in order, ending with `…tarde trop a realiser Ses promesses`.
- The apparent May heading on image 104 belongs to a leaf visible behind the cipher-bearing leaf. Image 105R shows the actual next letter's `ce 15/4 de May 1764` and `Mon cher Comte` heading. The images corroborate the textual join.

## Reproducible evidence

**Evidence packet:** [Complete evidence and reproduction guide](README.md). It contains complete unchanged source transcriptions, the unchanged key, full raw decryption against every line, full group/line alignments, the coherent contemporary-clear reading and English translation, a visible uncertainty inventory, attribution and a standard-library verifier.

The source snapshot is commit `fe75348de89e83b6425cb081862afeaa7b45979e`. The key hash is `1813621c87e836f3b20610b544239e892726b419ea5a02fc9ff71fa768b87285`. No key value or cipher group was changed. The new analysis is retrospective, not a preregistered or held-out test.

As an identification diagnostic, exact matching runs of at least four normalized letters cover 1,076/1,331 = **80.84%** of the continuation clear, or **76.03%** when all doubtful numerals are masked. The best of 200 deterministic shuffled-key controls gives **9.24%**. This is not a percentage of cipher words independently deciphered.

## Reading, scope and caveats

The complete combined March clear has **622 alphabetic word tokens, one doubtful (`la`, 103R.03)**. The newly associated continuation alone has **303, with that same one doubt**. These are counts of the surviving clear witness. Cipher/clear variants are preserved, including `cette`/`cet`, tense/pronoun differences and the blotted groups at 105L.05–07; the packet does not force them to match.

The substantial **Swedish plaintext passage below 105L.14**, apparently part of the correspondence, and the marginal Swedish writing remain outside this French-body reading. I am not claiming every word on the physical document has been read, nor that the text was unknown for 262 years. The sender/addressee remain the project's attributions: **C.W. von Düben to N.P. Gyldenstolpe (“Mon cher Comte”)**, filed in Queen Lovisa Ulrika's papers.

Original scans: [102](https://sok.riksarkivet.se/bildvisning/A0073297_00102), [103](https://sok.riksarkivet.se/bildvisning/A0073297_00103), [104](https://sok.riksarkivet.se/bildvisning/A0073297_00104), [105](https://sok.riksarkivet.se/bildvisning/A0073297_00105). No images are committed. The source project's MIT licence and prior credits are retained.

If the join holds on review, the useful change would be to connect 104R–105L to `K259-1764-03-06`, correct its May association, and update the remaining-gap description that currently says the second half of the March cipher is absent. The broader Düben target and other unresolved letters remain open. No maintainer `reading_review` or status is self-assigned in the packet.
