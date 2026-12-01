#!/usr/bin/env python3
"""Reproduce a manuscript-join audit without changing a cipher group or key value.

Python standard library only. Run from any directory. All inputs are local and
SHA-256 checked. Outputs go to results/. No images are redistributed.
"""
from __future__ import annotations

import csv
import difflib
import hashlib
import json
import random
import re
import unicodedata
from pathlib import Path

BASE = Path(__file__).resolve().parent
SOURCE = BASE / "source"
OUT = BASE / "results"
EXPECTED_KEY = "1813621c87e836f3b20610b544239e892726b419ea5a02fc9ff71fa768b87285"


def norm(text):
    text = unicodedata.normalize("NFKD", text.lower())
    return "".join(c for c in text if "a" <= c <= "z")


def checked_inputs():
    manifest = json.loads((SOURCE / "manifest.json").read_text())
    for row in manifest["files"]:
        actual = hashlib.sha256((SOURCE / row["file"]).read_bytes()).hexdigest()
        if actual != row["sha256"]:
            raise ValueError(f"Input changed: {row['file']}: {actual}")
    actual = hashlib.sha256((SOURCE / "key_c02.json").read_bytes()).hexdigest()
    if actual != EXPECTED_KEY:
        raise ValueError("The historical frozen key has changed")
    return manifest


def cipher_rows():
    rows = []
    for file in ["cipher_101R-102L.txt", "cipher_104R-105L.txt"]:
        for raw in (SOURCE / file).read_text().splitlines():
            m = re.match(r"^(10[1245][LR])\.?([0-9]{2})(G?)\s+(.+)$", raw)
            if not m:
                continue
            label = m[1] + "." + m[2] + m[3]
            body = m[4]
            struck = re.findall(r"\[del:([^\]]*)\]", body)
            body_without_struck = re.sub(r"\[del:[^\]]*\]", "", body)
            tokens = []
            for n, token in enumerate(re.findall(r"\d+[?'’]*", body_without_struck), 1):
                digits = re.match(r"\d+", token)[0]
                tokens.append({"token": token, "code": str(int(digits)),
                               "doubt": "?" in token, "index": n})
            rows.append({"line": label, "cipher": m[4], "struck": struck,
                         "interlinear": bool(m[3]), "tokens": tokens,
                         "source_file": file})
    return rows


def clear_reference():
    chunks = []
    owners = []
    originals = []
    for raw in (SOURCE / "period_clear_102R-103R.txt").read_text().splitlines():
        m = re.match(r"^(10[23][LR]\.\d\d)\s+(.*)$", raw)
        if not m or "[archivist note]" in m[2]:
            continue
        body = re.sub(r"\[del:[^\]]*\]", "", m[2])
        body = re.sub(r"\{ins:([^}]*)\}", r"\1", body)
        body = body.replace("[?]", "")
        body = re.sub(r"\[[^\]]*\]", "", body)
        normalized = norm(body)
        chunks.append(normalized)
        owners.extend([m[1]] * len(normalized))
        originals.append((m[1], body))
    return "".join(chunks), owners, originals


def decode(rows, key, mask_doubts=False):
    pieces, char_lines, char_groups, group_records = [], [], [], []
    for row in rows:
        if row["interlinear"]:
            continue
        for token in row["tokens"]:
            value = key.get(token["code"])
            value = value[0] if value is not None else None
            if value is None:
                chars = "¤"
            elif mask_doubts and token["doubt"]:
                chars = "¤" * max(1, len(norm(value)))
            else:
                chars = norm(value)
            number = len(group_records)
            group_records.append({**token, "line": row["line"], "value": value,
                                  "start": len(char_lines), "length": len(chars)})
            pieces.append(chars)
            char_lines.extend([row["line"]] * len(chars))
            char_groups.extend([number] * len(chars))
    return "".join(pieces), char_lines, char_groups, group_records


def edit_alignment(a, b):
    """Ordinary unit-cost global edit alignment; no fitted substitution values."""
    n = len(b)
    previous = list(range(n + 1))
    traces = [bytearray([2] * (n + 1))]
    for i, ca in enumerate(a, 1):
        current = [i] + [0] * n
        trace = bytearray(n + 1)
        trace[0] = 1
        for j, cb in enumerate(b, 1):
            diagonal = previous[j - 1] + (ca != cb)
            delete_source = previous[j] + 1
            insert_reference = current[j - 1] + 1
            if diagonal <= delete_source and diagonal <= insert_reference:
                current[j], trace[j] = diagonal, 0
            elif delete_source <= insert_reference:
                current[j], trace[j] = delete_source, 1
            else:
                current[j], trace[j] = insert_reference, 2
        traces.append(trace)
        previous = current
    distance = previous[n]
    i, j = len(a), len(b)
    pairs = []
    while i or j:
        move = traces[i][j]
        if i and j and move == 0:
            i -= 1
            j -= 1
            pairs.append((i, j, a[i] == b[j]))
        elif i and (move == 1 or j == 0):
            i -= 1
            pairs.append((i, None, False))
        else:
            j -= 1
            pairs.append((None, j, False))
    pairs.reverse()
    return distance, pairs


def run_agreement(decoded, reference):
    blocks = difflib.SequenceMatcher(None, decoded, reference, autojunk=False).get_matching_blocks()
    matched = sum(x.size for x in blocks if x.size >= 4)
    return {"matching_reference_characters_in_runs_ge_4": matched,
            "reference_characters": len(reference),
            "share": matched / len(reference)}


def write_tsv(path, fields, records):
    with path.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fields, delimiter="\t", lineterminator="\n")
        writer.writeheader()
        writer.writerows(records)


def main():
    manifest = checked_inputs()
    OUT.mkdir(exist_ok=True)
    key = json.loads((SOURCE / "key_c02.json").read_text())
    rows = cipher_rows()
    reference, reference_owners, reference_originals = clear_reference()
    decoded, char_lines, char_groups, groups = decode(rows, key)
    distance, pairs = edit_alignment(decoded, reference)

    raw_rows = []
    for row in rows:
        values = []
        for token in row["tokens"]:
            value = key.get(token["code"])
            display = ("[" + token["code"] + ":unknown]") if value is None else (value[0] or "[null]")
            if token["doubt"]:
                display = "[?" + token["code"] + ":" + display + "]"
            values.append(display)
        raw_rows.append({"line": row["line"], "interlinear": row["interlinear"],
                         "ciphertext": row["cipher"], "unedited_fixed_key_output": " ".join(values)})
    write_tsv(OUT / "raw_decryption.tsv", raw_rows[0].keys(), raw_rows)

    doubts = []
    for row in rows:
        for token in row["tokens"]:
            if token["doubt"] or token["code"] not in key:
                doubts.append({"line": row["line"], "active_group_index": token["index"],
                    "written_group": token["token"], "doubtful_transcription": token["doubt"],
                    "absent_from_frozen_key": token["code"] not in key,
                    "fixed_key_value": key.get(token["code"], [None])[0],
                    "new_image_adjudication": "none; inherited mark retained"})
    write_tsv(OUT / "uncertainty_inventory.tsv", doubts[0].keys(), doubts)

    # Assign inserted reference characters to the adjacent source line. This
    # partitions the reference for review; it does not invent an unknown key value.
    ref_source_line = {}
    source_to_ref = {}
    exact_reference = set()
    previous_source = 0
    for si, ri, match in pairs:
        if si is not None:
            previous_source = si
        if ri is not None:
            ref_source_line[ri] = char_lines[previous_source]
        if si is not None and ri is not None:
            source_to_ref[si] = ri
        if match and ri is not None:
            exact_reference.add(ri)
    lines = []
    for row in rows:
        positions = [j for j in range(len(reference)) if ref_source_line[j] == row["line"]]
        if not positions:
            lines.append({"cipher_line": row["line"], "clear_lines": "", "reference_start": "",
                          "reference_end": "", "normalized_period_clear": "",
                          "exact_aligned_characters": "", "note": "interlinear row; see raw decryption"})
            continue
        lo, hi = min(positions), max(positions) + 1
        lines.append({"cipher_line": row["line"],
                      "clear_lines": ",".join(dict.fromkeys(reference_owners[lo:hi])),
                      "reference_start": lo, "reference_end": hi,
                      "normalized_period_clear": reference[lo:hi],
                      "exact_aligned_characters": len(set(positions) & exact_reference),
                      "note": "alignment is not a recovered key; see all mismatches in group_alignment.tsv"})
    write_tsv(OUT / "line_alignment.tsv", lines[0].keys(), lines)

    group_rows = []
    for g in groups:
        places = [source_to_ref[x] for x in range(g["start"], g["start"] + g["length"]) if x in source_to_ref]
        lo = min(places) if places else None
        hi = max(places) + 1 if places else None
        group_rows.append({"line": g["line"], "group_index": g["index"], "written_group": g["token"],
                           "doubtful": g["doubt"], "fixed_key_value": g["value"],
                           "reference_start": lo, "reference_end": hi,
                           "aligned_reference_characters": "" if lo is None else reference[lo:hi],
                           "exact_aligned_letters": sum(decoded[x] == reference[source_to_ref[x]]
                               for x in range(g["start"], g["start"] + g["length"]) if x in source_to_ref)})
    write_tsv(OUT / "group_alignment.tsv", group_rows[0].keys(), group_rows)

    # The boundary is fixed by the observed incomplete sentence, not optimized.
    reference_break = reference.index("cetocasion")
    continuation_rows = [r for r in rows if r["line"].startswith(("104", "105"))]
    continuation = decode(continuation_rows, key)[0]
    continuation_strict = decode(continuation_rows, key, mask_doubts=True)[0]
    continuation_reference = reference[reference_break:]
    agreement = run_agreement(continuation, continuation_reference)
    strict_agreement = run_agreement(continuation_strict, continuation_reference)
    rng = random.Random(17640306)
    valued = [k for k, v in key.items() if v[0]]
    controls = []
    for trial in range(200):
        values = [key[k] for k in valued]
        rng.shuffle(values)
        shuffled = {**key, **dict(zip(valued, values))}
        score = run_agreement(decode(continuation_rows, shuffled)[0], continuation_reference)
        controls.append({"trial": trial + 1, **score})
    write_tsv(OUT / "shuffled_key_controls.tsv", controls[0].keys(), controls)

    prior = (SOURCE / "prior_reading_6March.md").read_text()
    reading = prior.split("## Reading\n", 1)[1].split("## Strict count", 1)[0].strip()
    translation = prior.split("## English translation\n", 1)[1].split("## Summary and context", 1)[0].strip()
    reading = reading.replace("la(?)", "[?la]")
    words = re.findall(r"[^\W\d_]+", reading, re.UNICODE)
    holes = sum(len(re.findall(r"[^\W\d_]+", x, re.UNICODE)) for x in re.findall(r"\[\?([^]]+)\]", reading))
    fragment_reading = reading[reading.index("cet ocasion"):]
    fragment_words = re.findall(r"[^\W\d_]+", fragment_reading, re.UNICODE)
    (OUT / "reading_fr.md").write_text(
        "# 6 March 1764: complete contemporary-clear witness of the encrypted French body\n\n"
        "The text below is the surviving contemporary decipherment on images 102R-103R, as transcribed and "
        "edited in the earlier project work; it is not the unedited output of key_c02. The identification in this "
        "contribution joins cipher 104R-105L to 101R-102L and supplies the previously unrecognized witness for the "
        "second half. Period spelling is retained; cancelled clear-text words are excluded and interlinear additions "
        "included. `[?la]` is the one doubtful word in that clear. Cipher/clear variants are listed separately. "
        "The Swedish plaintext passage below 105L.14 (apparently part of the correspondence), and its margin, "
        "are outside this French-body reading. This text is the clear witness, not a reconstruction that "
        "silently resolves every difference from the cipher. Attribution: project contributor `arya`, "
        "14 November 2026; see CREDITS.md and the verbatim source.\n\n"
        + reading + "\n")
    (OUT / "continuation_fr.md").write_text(
        "# 104R-105L: corresponding passage in the contemporary-clear witness\n\n"
        "This is the continuation beginning at clear 103L.08 and ending at 103R.13. "
        "The preceding cipher page ends `Il reitera a`; the passage here starts mid-sentence. "
        "There are 303 alphabetic word tokens in this clear passage, one doubtful (`[?la]`). "
        "These are clear-witness counts, not a claim that the fixed key recovers 302 cipher words. "
        "See the full reading for attribution and variants.md for cipher/clear differences.\n\n"
        + fragment_reading + "\n")
    (OUT / "translation_en.md").write_text(
        "# English translation of the contemporary decipherment\n\n"
        "This is the earlier project's complete translation, retained with credit; the new contribution is the "
        "identification of the corresponding continuation. At the one doubtful word, the meaning does not depend "
        "on the possible extra pronoun. The French phrase `je tachay de [?la] dissiper` is rendered "
        "as 'that I tried to dispel'; the doubtful `la` is a possibly redundant 'it', not a missing "
        "historical fact. See the French reading and the cipher/clear variants. "
        "Attribution: project contributor `arya`, 14 November 2026; see CREDITS.md.\n\n"
        + translation + "\n")
    continuation_translation = translation[translation.index("On this occasion he repeated"):]
    (OUT / "continuation_en.md").write_text(
        "# English translation of the continuation's contemporary-clear witness\n\n"
        "The opening English clause includes 'he repeated' from the end of 102L for grammatical "
        "continuity; the newly associated cipher starts with 'this occasion'. This is the earlier "
        "project translation (`arya`, 14 November 2026), not a new cipher-only reading. "
        "The doubtful French `la` in 'je tachay de [?la] dissiper' would be a redundant 'it'; "
        "that uncertainty does not change the translation's meaning.\n\n"
        + continuation_translation + "\n")
    (OUT / "period_clear_clean.txt").write_text("\n".join(label + " " + body for label, body in reference_originals) + "\n")

    all_tokens = [t for r in rows for t in r["tokens"]]
    continuation_tokens = [t for r in continuation_rows for t in r["tokens"]]
    metrics = {"input_manifest_commit": manifest["upstream_commit"], "fixed_key_sha256": EXPECTED_KEY,
        "cipher_main_lines": sum(not r["interlinear"] for r in rows),
        "interlinear_rows_separately_retained": [r["line"] for r in rows if r["interlinear"]],
        "cipher_groups_including_interlinear": len(all_tokens),
        "doubtful_transcribed_groups_retained": sum(t["doubt"] for t in all_tokens),
        "groups_absent_from_frozen_key": sum(t["code"] not in key for t in all_tokens),
        "continuation_cipher_inventory": {
            "main_lines": sum(not r["interlinear"] for r in continuation_rows),
            "active_groups_including_interlinear": len(continuation_tokens),
            "active_doubtful_groups": sum(t["doubt"] for t in continuation_tokens),
            "active_groups_absent_from_frozen_key": sum(t["code"] not in key for t in continuation_tokens),
            "struck_groups_retained_only_in_source": sum(len(r["struck"]) for r in continuation_rows),
            "note": "Counts exclude struck numerals, include explicit nulls and interlinear rows; older counts used other conventions."
        },
        "global_fixed_key_edit_distance": distance, "decoded_characters_including_unknown_placeholders": len(decoded),
        "reference_characters": len(reference), "continuation_reference_start": reference_break,
        "continuation_fixed_key_agreement": agreement,
        "continuation_doubtful_groups_masked_agreement": strict_agreement,
        "shuffled_controls": {"n": len(controls), "seed": 17640306,
                               "maximum": max(r["share"] for r in controls),
                               "mean": sum(r["share"] for r in controls) / len(controls)},
        "complete_period_clear_reading": {"clear_word_tokens": len(words), "doubtful_clear_words": holes,
                                          "unmarked_clear_words": len(words) - holes,
                                          "unmarked_clear_share": 1 - holes / len(words),
                                          "basis": "complete combined March letter: existing contemporary-clear witness, not key output or a cipher-word read score"},
        "continuation_period_clear_reading": {"clear_word_tokens": len(fragment_words), "doubtful_clear_words": holes,
                                             "unmarked_clear_words": len(fragment_words) - holes,
                                             "unmarked_clear_share": 1 - holes / len(fragment_words),
                                             "basis": "104R-105L passage: existing contemporary-clear witness, not key output or a cipher-word read score"},
        "scope_limit": "Swedish plaintext passage below 105L.14 (apparently part of the correspondence), and its margin, are not part of this encrypted French-body claim",
        "no_key_value_changed": True, "no_cipher_group_changed": True,
        "diagnostic_not_preregistered_test": True}
    (OUT / "metrics.json").write_text(json.dumps(metrics, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps(metrics, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
