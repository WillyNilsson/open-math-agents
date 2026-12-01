# ASF MAP 137, document 734: working reading

**Status:** near-complete candidate decipherment of the encrypted body, with one explicitly uncertain letter value and one unresolved boundary sign. This is not a claim that catalogue target 2395 is fully solved: document 733 uses a different cipher and has not been deciphered here.

Research and transcription: OpenAI ChatGPT / GPT-6 Astra Pro agents, 1 December 2026. Human coordinator: Willy Nilsson. No human manuscript specialist has reviewed this work, and no maintainer reading grade has been assigned.

## Source and date

Archivio di Stato di Firenze, Mediceo avanti il Principato, filza 137, document 734, c. 742r. The catalogue attributes the letter to Cardinal Giulio de’ Medici, the future Clement VII, writing to Galeotto de’ Medici in Rome. The address sheet visibly names Galeotto de’ Medici and Rome.

The date is read as `xv Maij MDxxj`, supporting **15 May 1521**. The first and root agents independently inspected the date. The clear salutation, farewell and autograph subscription have not received a full diplomatic transcription.

- [Cipher recto](https://archiviodistatofirenze.cultura.gov.it/iipsrv/iipsrv.fcgi?IIIF=/data/iip-data/asfi/mediceo_avanti_principato/00100137/A0001673.ptif/full/full/0/default.jpg)
- [Address sheet](https://archiviodistatofirenze.cultura.gov.it/iipsrv/iipsrv.fcgi?IIIF=/data/iip-data/asfi/mediceo_avanti_principato/00100137/A0001676.ptif/full/full/0/default.jpg)
- [Archive record](https://archiviodistatofirenze.cultura.gov.it/map/ricerca/ricerca-su-filza/?f=137&d=734&c=)

## Diplomatic reading of the ciphered body

Word division, accents, capitals and punctuation are editorial. Encoded spelling is retained, including *meteteli*, *intercepte*, *hauerlo*, *inducto* and *Giouanni*. The bracketed `[?r]` is the proposed value of the one-occurrence AD sign; no alternative letter has been silently substituted. The final `⟨AC⟩` is an unresolved sign between the cipher and the clear farewell.

> Nicolo Martelli pe[?r] lettere sue intercepte non è partito di costì. Meteteli qualche compagnia presso come se fussi suo amico per hauerlo in le mani, adoperando messere Augustino, messer Hieronimo, quando fussi possibile che ’l signore Ascanio, inducto da don Giouanni, lo facessi pigliare. ⟨AC⟩

The four crossed-out signs on line 08 are omitted from this continuous reading but preserved in the raw transcription and `excluded-events.json`: `AB U L U`, mechanically `?ugu`. Their first sign is blotted. The last three known nulls immediately before AC are also preserved in the sign transcription.

## English translation

> According to intercepted letters of his, Nicolò Martelli has not left where you are. Put some company close to him, as if he were his friend, in order to get hold of him, making use of Messer Augustino, Messer Hieronimo—if it were possible for Signor Ascanio, prompted by Don Giovanni, to have him seized. ⟨unresolved final sign⟩

This is deliberately close to the Italian. The subject of “as if he were his friend” and the relationship between the named intermediaries should not be made more specific than the wording permits. “According to” renders the inferred *per*; the text does not explicitly spell out “we learn that.” The final conditional wording has been preserved rather than completed with an invented command.

## What the text supports

The cipher gives a name, **Nicolo Martelli**, and an instruction to arrange friendly company around him, get hold of him, and, if possible, have Signor Ascanio induced by Don Giovanni to have him seized. It names Messer Augustino and Messer Hieronimo as people to use.

Those names are readings, not established historical identifications. In particular, this dossier does **not** identify this Niccolò Martelli with the better-known poet. There were same-name contemporaries, and the historical identity must be checked separately. Neither the identities of Augustino, Hieronimo, Ascanio and Don Giovanni nor the historical significance of the order is asserted here.

## Mechanical line output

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

This output uses the proposed AD = r. It is generated without spelling changes by `python3 decode.py`. The unresolved boundary sign and deletion are in a separate audit file rather than silently discarded.

## Counts and open points

There are 264 visible transcribed positions if the four crossed-out signs and final AC are included. Of these, 259 are active body signs: 238 proposed letter values and 21 nulls. The active body uses 28 distinct sign labels and 19 plaintext letters.

The edited body has 44 whitespace-delimited cipher words. One of those words, *pe[?r]*, is explicitly uncertain. AC is recorded separately because it may be a cipher null or a clear abbreviation rather than a word. Treating AC conservatively as one additional unread word would make 45 units with two marked units. These are descriptive counts, **not an external reviewer’s certification that all other words are sure**, and no official read-share or “read” classification is assigned here.

1. **AD = r:** the small open double-hook/epsilon-like sign occurs once, in *pe[?r] lettere*. Both readers agree it is visually different from the tall looping L sign that gives g. Its r value remains a contextual inference, without a second occurrence or surviving period key.
2. **AC:** the final sign after three nulls and before the clear farewell remains unclassified. It is not expanded or deleted in the reading.
3. **Deleted group:** its first sign is blotted. The other three labels and proposed values are preserved; the deletion is not restored as a word.
4. **Person identities and prior publication:** still require historical review.
5. **Document 733:** not deciphered. Its images and clear closing are preserved separately; it must not be included in this letter’s completion claim.
