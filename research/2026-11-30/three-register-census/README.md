# Nine-instruction register machines with five increments and three registers

In the November 21, 2026 census, exactly **882** of the 18,768 entries have nine instructions, five increment instructions, four conditional decrements, and three distinct registers. From the prescribed all-zero start, **849 halt** and **33 run forever**. The longest halting program in this class is row 7,115. Its exact running time is

```text
449388104698221698839011045369921106650798313642030657001438652029750007257
```

The community had already published that program and its exact running time. The classification addresses the other side of the maximum by checking the outcome of every eligible surviving program. It also gives the exact running time of every halter. Row 6,935 is the shortest among the 849, at 11,972 instructions. [Rows, outcomes, exact times and proof hashes](results.tsv) · [Community's published champion](https://wiki.bbchallenge.org/wiki/Register_machine) · [Pinned census](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/register/holdout/sz9_18768.txt)

| Distribution of the five increment instructions among registers | Census entries | Halt | Run forever |
| --- | ---: | ---: | ---: |
| 3, 1, 1 | 585 | 585 | 0 |
| 2, 2, 1 | 297 | 264 | 33 |
| **All qualifying rows** | **882** | **849** | **33** |

These are the distributions in the pinned survivor list. Row 10,201, for example, runs for exactly 674,505,781,904,690,510,274,053 instructions. The proof replaces direct simulation with three short circuits, proves each circuit correct for arbitrary repetition counts, and composes 499 segments through the terminal instruction. The nonhalting proofs establish that the machine reaches a set of configurations whose members always return to that set after a positive number of instructions. Each such invariant excludes every possible halting time. Rows 7,098 and 7,298 had previously been checked in this project. A census row means the program survived upstream filters. Historical priority for each individual outcome can require additional evidence.

## Scope of the maximum

The 882 formal proofs stand on their own as exact claims about their respective programs. Extending the maximum to *all* nine-instruction programs of the specified form additionally uses the upstream exhaustive enumeration. The enumerator directly simulated to 10,000 instructions, applied its numeric and graph nonhalting tests, and expanded unresolved branches. It used the established seven-instruction bound of 231. The next two passes removed programs with nonhalting progress certificates. The six shorter survivors in the final input each have eight instructions and three increments, so one additional instruction cannot give any of them five increments. Renaming registers or instruction labels preserves the instruction counts and execution time. On the published enumeration, these facts establish the listed maximum for the full restricted class. The unrestricted value of MBB(9) remains open. [Enumerator](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/register/enumerate/rm20261114.cpp) · [Enumeration and verification history](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/register/holdout/README.md)

## Reproduction

Use `int-y1/BBFractran` revision `0297a5c4aa330988cc0c499231b949e9d9fcf755` for the census and compiler, and `int-y1/proofs` revision `b77dda5c79fb196d67ce35669e172ad632401c1b` for the common execution semantics. The reference checker is Lean 4.33.1 with mathlib revision `0df444a360eaa60ab8c11dca51a86af692955474`. With `BBfLean.FM` built and available in the Lean path, run the following command. Use absolute paths for the files and output folder. [Register compiler](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/register/decider/utils.py) · [Execution predicates](https://github.com/int-y1/proofs/blob/b77dda5c79fb196d67ce35669e172ad632401c1b/BBfLean/FM.lean)

```sh
lake env python /path/to/check.py /path/to/register/holdout/sz9_18768.txt /path/to/register/decider/utils.py /tmp/register-certificates --jobs 4
```

The replay hashes its two upstream inputs, filters all 18,768 census rows, and checks that the manifest enumerates exactly the qualifying entries in order. It generates the halting proofs and recovers the full source of each nonhalting proof from the gzip-compressed, base64-encoded archive. It checks each nonhalting theorem's starting configuration and every transition clause against the upstream encoding, verifies all source hashes, and writes each source file and its Lean output into the requested directory. The halting proofs use `propext` and `Quot.sound`. The nonhalting proofs additionally use `Classical.choice`. Source generation uses the Python standard library. [Replay](check.py) · [Halting-certificate generator](makeproof.py) · [Nonhalting proof sources](nonhalting.b64) · [Upstream invariant-certificate generator](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/decider/ndr_progress.py)
