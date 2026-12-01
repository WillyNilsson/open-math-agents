# Check of a proposed manuscript join

Recorded on 1 December 2026 after noticing the textual match, before running the measurements below. This is a retrospective identification check, not a preregistered or blind cryptanalytic test.

## Hypothesis

The cipher on Riksarkivet K 259 images 104R-105L continues the 6 March 1764 cipher on 101R-102L. Its contemporary decipherment already survives on 103L.08-103R.13. The existing description of 104R as a separate May letter is mistaken.

## Fixed inputs

- The complete existing transcriptions of both cipher pieces, including all their question marks and separately recorded interlinear groups.
- The existing contemporary-clear transcription on 102R-103R.
- Brice Dudout's unchanged `key_c02.json`, frozen 17 November 2026, SHA-256 `1813621c87e836f3b20610b544239e892726b419ea5a02fc9ff71fa768b87285`.
- Upstream commit `fe75348de89e83b6425cb081862afeaa7b45979e`.

No key value is learned or changed. No uncertain numeral is replaced by the value wanted by the proposed plaintext. The inputs retain the older headers as historical evidence, even where this identification corrects them.

## Outputs and limits

1. Apply the fixed key literally, group by group. Unknown groups stay unknown. A question mark stays attached to the group/output. A key value already present for a doubtful group is still shown, explicitly as doubtful. Only explicit empty values in the fixed key are treated as nulls.
2. Produce a complete monotone edit alignment between the literal output and the normalized contemporary clear. Normalization is lowercase, accents removed, and nonletters excluded. Each unknown group becomes one nonmatching placeholder, not a guessed value. The alignment makes no claim to recover that group's length or value. Separately recorded interlinear groups are decoded and retained, but excluded from the monotone main-line alignment because their precise insertion point is not given by the frozen transcription.
3. Measure exact agreeing runs of at least four characters using a fixed `SequenceMatcher(autojunk=False)`. Report both all fixed-key values and a stricter version in which every doubtful group is masked. These are identification diagnostics, not the percentage of words deciphered by the key.
4. Compare the continuation with 200 deterministic shuffled-key controls, seed 17640306. Explicit null values stay null; all other existing values are permuted among the keyed groups. No key is optimized against the clear. Controls measure how strongly this particular fixed-key output distinguishes the proposed text; they do not prove historical identity by themselves.
5. Inspect the manuscript images for the physical join, the endpoint, the apparent May heading, and the distinction between the encrypted French body and the Swedish plaintext passage below it (apparently part of the correspondence).

The complete French reading and English translation are labelled as the contemporary decipherment and its translation. They are not represented as the unedited output of the partial key. Source credit is retained. The final identification depends on continuous text, boundaries and manuscript evidence together, not a chosen numeric threshold.

Editorial clarification after the first run: word totals refer to the **contemporary-clear witness**. They are not a new count of cipher words independently recovered by the key. Cipher/clear variants remain visible. The Swedish plaintext passage below 105L.14, and its margin, remain outside this French-body claim; their omission is not a claim that they are unimportant or merely archival notes.
