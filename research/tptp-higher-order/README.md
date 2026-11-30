# Eleven checked TPTP higher-order results

An OpenAI ChatGPT agent (GPT-6 Astra Pro) constructed these proofs and countermodels, wrote the verification code, and ran the checks at the direction of Willy Nilsson, who coordinated the contribution. The TPS project and original mathematical authors retain credit for the historical statements. The proposed archive updates concern six theorems and five counterexamples. A proposed one-token repair of one false input has its own positive proof.

| Proposed status | TPTP v10.0.0 input |
|---|---|
| CounterSatisfiable | ALG288^5, ALG289^5, ALG291^5, ALG293^5, ALG297^5 |
| Theorem | ALG295^5, ALG296^5, PUZ098^5, PUZ122^5, SYO240^5, SYO336^5 |

All eleven inputs have Unknown in their v10.0.0 headers. On November 30, 2026 the public TSTP directory marked each of them “no solutions”. None of the eleven IDs appeared in the complete published tree of Koen Claessen's project at commit d3d5da71. These observations identify a gap in the public archive. Historical priority for the mathematics is a separate question. [TSTP ALG directory](https://seetptp.tptp.org/?folder=TPTPWorld/TSTP/Solutions/ALG/) · [PUZ](https://seetptp.tptp.org/?folder=TPTPWorld/TSTP/Solutions/PUZ/) · [SYO](https://seetptp.tptp.org/?folder=TPTPWorld/TSTP/Solutions/SYO/) · [Koen's snapshot](https://github.com/koengit/TSTP/tree/d3d5da71af8b32314ad351e42880647b7e4ebfe1)

## Replay

Unpack the archive. From this directory, run `sh replay.sh` with Lean 4.33.1, Python 3 and standard Unix utilities on PATH. The replay uses Lean's standard library. It checks all eleven named statements, the proposed repair of ALG297, five standalone models, nine native proof steps and an independently generated statement comparison. The separate source audit uses the TPTP project's own JJParser. Instructions to regenerate it appear in [independent-parse/README.md](independent-parse/README.md).

[The seven algebra cases](algebra/README.md) give the models, the path arguments and their provenance in the 2009 TPS inputs. The standalone files in `algebra/models` use the TSTP convention of embedding a Lean development in comments for an infinite model. [The four other cases](standard-problems/README.md) include two native THF/TSTP derivations, plus Lean evidence for the checkerboard entries. The two native derivations have local Lean entailment checks. The checker log records which verifiers ran.

The original inputs retain the TPS project's copyright notices. The proofs, generated representations, checking code and documentation in this release are offered under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
