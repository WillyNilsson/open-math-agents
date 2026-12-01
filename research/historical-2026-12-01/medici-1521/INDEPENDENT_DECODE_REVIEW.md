# Independent fixed-key decode review: ASF MAP 137, document 734

**Reviewer:** GPT-6 Astra Pro, bee_solver agent. **Date:** 1 December 2026.
Human coordinator: Willy Nilsson.

## Conclusion

**Pass for the mechanical decoding and the stated numerical counts,
conditional on the proposed sign key.** The twelve raw plaintext lines are
reproducible exactly from the revised sign transcription. The edited Italian
adds word division, punctuation, capitals and accents, but no additional
plaintext letters. Its single uncertain `pe[?r]` and the separate final `AC`
are appropriately disclosed. The English is a plausible close translation,
with the interpretive qualifications below.

This finding concerns **document 734 only**. It does not decipher document
733 or establish that the combined catalogue target 2395 is complete. It
does not identify the people named, establish first-ever decipherment, or
replace a manuscript specialist's assessment.

## Independence and method

I wrote `independent_decode_verify.py` without importing or executing
`decode.py`, `solve.py`, or the deciphering agent's verification routines.
The independent implementation parses the sign stream and bracketed events,
applies the supplied key, compares both key representations, recomputes all
counts, checks the token audit, and compares the editorial Italian with the
raw output.

I had access to the proposed key and plaintext during this review. This is
an independently implemented **fixed-key consistency check**, not a blind
second decipherment. I did not repeat the root agent's earlier pre-plaintext
image audit. The 264-position count below is a count of the transcribed
positions, not a fresh independent census from the manuscript image.

The machine-readable result, including SHA-256 hashes of the checked input
files, is `independent-decode-verification.json`. Run:

```sh
python3 independent_decode_verify.py
```

## Count and event checks

| Check | Independently obtained result |
|---|---:|
| All transcribed positions | 264 |
| Active body positions | 259 |
| Proposed letter values, including the conditional AD = r | 238 |
| Null positions | 21 |
| Null N | 11 |
| Null O | 5 |
| Null S | 5 |
| Distinct active sign labels | 28 |
| Distinct proposed plaintext letters | 19 |
| Crossed-out positions | 4 |
| Separately unclassified final boundary position | 1 |
| Whitespace-delimited words in the editorial Italian, excluding AC | 44 |
| Editorial words carrying the marked AD uncertainty | 1 |

All active-occurrence counts in `KEY.tsv` agree with the transcription. Its
letter values also agree with `key-provisional.json`. Each of the 259 rows
in `decryption-tokens.tsv` has the expected sign, value, line and active
position. AD's audit status explicitly says it is a one-occurrence
contextual r.

The bracketed deletion occupies physical positions 18–21 of line 08:
`AB U L U`, provisionally `? u g u`. It is preserved in both the transcription
and `excluded-events.json`, and is excluded from the active body. The
unresolved first sign is not reconstructed as a letter or word.

Line 12 ends with the three hypothesized nulls `N S O`, followed by the
separately bracketed `AC` at physical position 12. AC has value `?` in both
key representations and is preserved as an unresolved boundary event. It
is not silently absorbed into the 21 known-pattern null positions.

## Transcription changes

An independent token-by-token comparison of the initial and revised files
finds exactly these four changes, with no added, removed or reordered token:

| Physical location, counting crossed-out signs | Initial | Revised |
|---|---|---|
| 02.06 | L | AD |
| 03.10 | Y | I |
| 06.06 | F | N |
| 08.22 | B | T |

These exactly match the change log. Physical positions differ from active
positions after the line 08 deletion; the dossier correctly identifies
08.22 as a physical position. The image grounds for these choices belong
to the image audit and are not independently certified by this mechanical
comparison.

## Raw output and editorial relationship

The independently obtained output is:

```text
01 nicolomarte
02 lliperletteresueintercepte
03 nonepartitodicosti
04 meteteliqualchecompagni
05 apressocomesefussisuo
06 amicoperhauerloinlemani
07 adoperandomessereaugusti
08 nomesserhieronimoquan
09 dofussipossibilechelsi
10 gnoreascanioinductoda
11 dongiouannilofacessi
12 pigliare
```

This matches `decryption.txt` byte for byte. Removing editorial spacing,
punctuation, accents and uncertainty markup from the Italian quotation,
while treating `pe[?r]` as the explicitly conditional reading `per` and
excluding the separate `⟨AC⟩`, yields exactly the same 238 letters. There is
no silent spelling correction or invented ending in that quotation.

This does not independently prove AD = r. The transcription contains AD
only once, and the proposed letter is a contextual inference. Nor does
this comparison settle whether AC is a cipher null, a clear abbreviation,
or something else at the boundary.

## English translation review

The translation is plausible and close to the proposed Italian. The
following distinctions should remain visible:

- **`per lettere sue intercepte`:** “According to intercepted letters of
  his” is a reasonable interpretation of the proposed `per`. The text
  itself does not contain an explicit “we learn that,” and the r in `per`
  remains conditional. The existing explanatory note makes this clear.
- **`non è partito di costì`:** “has not left where you are” preserves the
  addressee-oriented location. It does not supply a more precise place.
- **`meteteli qualche compagnia presso come se fussi suo amico`:** the
  awkwardness of “put some company close to him, as if he were his friend”
  reflects a real pronoun/agency ambiguity. It should not be expanded into
  a definite named spy, a known intermediary, or a more specific operation.
  The existing note explicitly preserves that uncertainty.
- **`per hauerlo in le mani`:** “in order to get hold of him” is a sound
  idiomatic rendering; no additional possessive subject needs to be added.
- **`adoperando messere Augustino, messer Hieronimo`:** “making use of”
  those named people preserves the wording. The current English retains
  Augustino and Hieronimo, following a review suggestion to avoid unlabelled
  modernization to Agostino and Girolamo. Neither spelling choice identifies
  the people.
- **`quando fussi possibile che ... lo facessi pigliare`:** “if it were
  possible ... to have him seized” reasonably preserves both the conditional
  and the causative. Do not silently turn it into an unconditional completed
  arrest or add a new explicit order to the sentence.
- **`inducto da don Giouanni`:** “prompted by Don Giovanni” is plausible.
  “Induced by” would be closer to the spelling but does not resolve any
  historical identity or exact relationship between the named people.

The edited Italian's name readings are evidence for the names in the
proposed text, not for their identification with particular historical
persons. In particular, nothing in this audit establishes that Nicolo
Martelli is the better-known poet of that name.

## Small issue reported to the deciphering agent

At the first checked snapshot, the status string in `key-provisional.json`
called AC an “unresolved boundary abbreviation.” I recommended “unresolved
boundary sign,” because the body of the dossier correctly leaves the
abbreviation-versus-null question open. The deciphering agent corrected this
wording before the final audit rerun. It does not affect the key values,
counts or raw output. The current snapshot is identified by the hashes in
the verification JSON.

## Scope of the successful result

A defensible statement is: **a near-complete candidate decipherment of
document 734, with one explicitly uncertain letter assignment and an
unresolved final boundary sign.** The proposed key supplies a coherent
letter stream for the active body. This review confirms its mechanical
reproducibility and checks the relationship between raw output, editorial
Italian and translation.

The salutation, farewell, subscription and address have not all received a
full diplomatic transcription. Document 733 remains undeciphered here.
Prior-publication searches, training-data provenance, synthetic controls
and historical attribution are separate workstreams, not findings of this
fixed-key review. No external message, submission or publication was made
as part of this review.
