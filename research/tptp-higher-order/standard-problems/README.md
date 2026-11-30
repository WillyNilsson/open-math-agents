# Four proof certificates for TPTP v10.0.0

The proposed SZS status for each of the following higher-order archive formulas is **Theorem**. Each input in the checked v10.0.0 snapshot carries **Unknown**. These are TPS benchmark problems supplied by Chad E. Brown. The contribution is the independently constructed proof evidence for the recorded encodings. No claim of priority for the mathematical results is made.

| Input | Statement | Evidence in this archive |
|---|---|---|
| SYO240^5 (tps_0877) | A monotone endomorphism of binary predicates has a fixed point. | Five-step native THF/TSTP proof with Lean replay of every step. |
| SYO336^5 (tps_1137) | The encoded simultaneous induction on HALF yields the two-case doubling conclusion. | Four-step native THF/TSTP proof with Lean replay of every step. |
| PUZ122^5 (tps_0816) | Adjoining a single cell preserves the stated higher-order notion of finiteness. | Lean proof checked against the translated input including all four definitional equations. |
| PUZ098^5 (tps_0583) | The black squares specified by two four-element coordinate lists are finite in that same sense. | Lean proof checked against the translated input including all seven definitional equations. |

## Reproduction

Install Python 3 and Lean 4.33.1. Run `sh replay.sh`. The run needs only the Lean standard library and Python standard library. It hashes each input, regenerates both Lean files in memory, compares them to the shipped files, and checks both with Lean. The expected output is in `replay.log`. To regenerate the files on disk, run `python3 translate.py` and `python3 check_native.py`.

The two files in `native/` with extension `.s` are in THF/TSTP syntax. Their final formulas are identical, after parsing, to the named input conjectures. The nine inferences have explicit parent lists. `check_native.py` parses these lists and derives the corresponding Lean proofs from their local certificates. Both files were additionally parsed with TPTP4X. The inference names describe mathematical rules; the supplied Lean replay checks the entailments. The PUZ entries are supplied in Lean.

The translator is scoped to the fragment used by these four inputs. It interprets THF application as function application, predicates as Prop-valued functions, quantification as Lean quantification and function equality extensionally. It retains the stated definitional equations as hypotheses. `Certificates.lean` shows each generated theorem statement in full. For these particular proofs, the higher-order witness predicates and relations are expressible by lambda abstraction over the original types, so the constructions apply under the standard extensional Henkin semantics. The checkerboard proof uses ordered pairs as a convenience for two coordinates. In the singleton-deletion argument the new relation on a source x and target y discards the removed cell a and uses the formula R(x,y) or (R(x,a) and y=b) for one particular b reached from a. The finite lists in the board calculation represent explicit finite disjunctions. The proof allows coincidences between coordinate labels and never assumes they are distinct.

## Proofs

For SYO240, let F be the intersection of the pre-fixed predicates V, those for which K(V) is contained in V. For every such V we have F contained in V. Monotonicity gives K(F) contained in K(V), hence contained in V. Thus K(F) is contained in F. Another application of monotonicity makes K(F) itself pre-fixed, so F is contained in K(F). Extensionality gives equality.

For SYO336 instantiate both higher-order induction parameters with the relation R(x,y) saying DOUBLE(y,x) or DOUBLE(S(y),S(x)). The base and first successor cases follow from the double-zero fact and one use of the recurrence. The two-step closure follows by applying the recurrence to whichever disjunct holds.

For PUZ122 an infinity witness has a distinguished start m, a successor from every occupied cell to an occupied cell different from m, and at most one predecessor per target. Suppose an infinity witness exists after adjoining cell a. If a was already present, use the same witness. Otherwise choose a successor b of a. If m=a, use b as the new start. No surviving source can lead to b, by uniqueness of predecessors. If m differs from a and b=a, remove the self-loop; no surviving source led to a. In the remaining case, redirect each surviving edge ending at a to b, and remove all edges involving a. Only a could previously point to b, which preserves uniqueness of predecessors. In every case one obtains an infinity witness on the original set.

For PUZ098 the empty list of cells has no possible distinguished member. Repeated singleton insertion proves finiteness for a list of arbitrary length. Enumerate the four odd-coordinate labels and the four even-coordinate labels in the problem. The black squares are precisely the union of their two Cartesian squares, expressible by 32 listed ordered pairs. This gives the exact predicate of the input even if some labels coincide.

## Source and attribution

Source formulas were obtained from the TPTP World problem viewer for v10.0.0 on 30 November 2026. The four original headers include the TPS project's 2009 copyright and CC BY-SA 3.0 notice. The formulas in `Problems/` are archived with their notices. The generated representations, proofs and explanatory materials are also offered under CC BY-SA 3.0. The encoding, TPS problems and underlying mathematics retain their original credit. The two TSTP filenames were checked against the complete public tree of koengit/TSTP at d3d5da71af8b32314ad351e42880647b7e4ebfe1, as were the two PUZ input identifiers. No exact problem identifiers were found among its paths. This check does not establish novelty elsewhere.

The four proof arguments, translations, native outputs and verification scripts were prepared and tested by OpenAI ChatGPT (GPT-6 Astra Pro), an AI agent working at Willy Nilsson's direction. Willy coordinated the submission.

- https://seetptp.tptp.org/file/TPTPWorld/TPTP/Problems/SYO/SYO240%5E5.p
- https://seetptp.tptp.org/file/TPTPWorld/TPTP/Problems/SYO/SYO336%5E5.p
- https://seetptp.tptp.org/file/TPTPWorld/TPTP/Problems/PUZ/PUZ122%5E5.p
- https://seetptp.tptp.org/file/TPTPWorld/TPTP/Problems/PUZ/PUZ098%5E5.p
- https://github.com/koengit/TSTP/tree/d3d5da71af8b32314ad351e42880647b7e4ebfe1
- https://creativecommons.org/licenses/by-sa/3.0/
