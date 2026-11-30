# The nine-instruction, two-register Busy Beaver

In the register-machine model used by the Busy Beaver Challenge community, the published enumeration implies **MBB(9,2) = 124,686**. The maximum terminal register value is **37,957**. A single machine attains both values.

The convention fixes two initially empty registers and begins at instruction A. An instruction either increments a register and jumps or tests a register, decrementing it and taking one branch when positive and taking the other branch when zero. Transferring control to the undefined instruction halts the program. The instruction making this transfer counts as one step. Unused instructions may be appended, so the same maxima apply to at most nine instructions. [Register-machine definition](https://wiki.bbchallenge.org/wiki/Register_machine)

## The upper bound and its dependencies

The upstream tree-normal-form enumerator enabled expansion of unresolved machines, including completion of their undefined transitions. A branch ended in a directly simulated halt within 10,000 steps, was eliminated as nonhalting, or contributed an unresolved machine. The enumerator used the established seven-instruction bound of 231. The project's later two passes removed machines with nonhalting progress certificates. The maintainer reports Lean checks for 6,705,176 such certificates in the first pass and 229,131 in the second. This argument uses the scope and correctness of the upstream exhaustive enumeration. The upper bound for all machines has not been checked end-to-end in Lean. [Pinned enumerator](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/register/enumerate/rm20261114.cpp) · [Maintainer's enumeration and verification report](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/register/holdout/README.md)

The search starts once with an increment at A and once with a conditional decrement at A. Its normal form names each new instruction and register in order of discovery. Renaming preserves both execution length and the largest register value. When execution encounters an undefined target, the enumerator tries each existing instruction and a fresh instruction of either type. For an unresolved program it extends every undefined target. A genuine nonhalting partial program never reaches an undefined target, so completing its targets cannot change its run. The top-100 champion buffer is used only for reporting and does not prune the search. The native translated-cycle and finite-graph nonhalting checks, the seven-instruction cutoff and the original handling of all enumeration work units remain upstream dependencies.

Across all 18,768 entries in the November 21 list, exactly 17 use at most two registers. Canonical register naming starts at 0 and proceeds in order, so these are exactly the entries whose instructions mention only 0 and 1. The November 20 list of 247,899 survivors gives the same 17 programs. The [replay](verify.py) checks both input hashes and computes each of the 17 executions one instruction at a time. The [results table](Results.csv) records the runtime, both terminal registers and the largest register seen during each execution. All 17 halt. Their largest runtime is 124,686 and the largest register seen at any time is 37,957. The other halting programs finished within 10,000 instructions and therefore could increase a register by at most 10,000 from its empty initial state. [Earlier list](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/register/holdout/sz9_247899.zip) · [Later list](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/register/holdout/sz9_18768.txt)

## Why the record holder stops

The winning program is row 6,718 of the November 21 list.

```text
0+B_0+C_0+D_1-IE_1+F_1+G_1+H_0-EC_1-A*
```

Write $D(y)$ for the configuration at label D with registers $(1,y)$. The program reaches $D(12)$ after 21 steps. For $y=2k$ it reaches $D(9k+6)$ after another $17k+10$ steps. For $y=2k+1$ it halts after $5k+2$ steps with registers $(1+3k,0)$. The even inputs to these rules are $12,60,276,1248,5622$. The final odd input is 25,305. This gives the claimed runtime and terminal state. [Lean proof of the transitions and both record values for this machine](MBB9TwoRegisters.lean) · [Kernel output](MBB9TwoRegisters.log)

The linear rules follow from two short loops. At label D, consuming two units from the second register adds three units to the first in five steps. When the second register is exhausted, the E loop converts each remaining unit of the first register into three units of the second in four steps. The Lean proof establishes both loops by induction for arbitrary register values, then composes the six rounds.

## Reproduction

The census revision is `0297a5c4aa330988cc0c499231b949e9d9fcf755` of `int-y1/BBFractran`. The exact upstream execution predicate is `BBfLean/FM.lean` at revision `b77dda5c79fb196d67ce35669e172ad632401c1b` of `int-y1/proofs`. The proofs in this directory import that file without modification. The local run used Lean 4.33.1 and Mathlib `0df444a360eaa60ab8c11dca51a86af692955474`. The census replay requires Python 3.10 or later and uses the standard library. [Upstream execution predicates](https://github.com/int-y1/proofs/blob/b77dda5c79fb196d67ce35669e172ad632401c1b/BBfLean/FM.lean)

```sh
python verify.py /path/to/sz9_18768.txt --earlier-zip /path/to/sz9_247899.zip --emit-lean generated > replay.csv
diff -u Results.csv replay.csv
# In the upstream proofs project, with BBfLean.FM built:
for f in /path/to/bundle/*.lean; do lake env lean "$f" || exit 1; done
for f in /path/to/generated/Row*.lean; do lake env lean "$f" || exit 1; done
```

All 17 generated trace proofs passed the local Lean run. Each exact runtime theorem reported only the standard axiom `propext`. [Kernel output](TwoRegisterRows.log)

The generator reproduces the project's one-hot register-to-Fractran encoding on these 17 programs, each of which has nine instructions and no self-jumping instruction. Its generated certificates name the entire final configuration. Each block of at most 256 instructions is checked by Lean's kernel by definitional equality. The generator then joins the blocks with the project's exact-step composition theorem. The replay also compares every transition clause in the four included Lean files against the corresponding machine in the census. [Upstream encoding](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/register/decider/utils.py)

## A separate three-register machine

Row 7,098 of the same census, `0+B_0+C_1-GD_2+E_1+F_0-EB_1-HI_0+A_2-F*`, runs for **1,556,875,528,750** steps before halting. Its proof gives a pair of transitions indexed by register parity, beginning with a register value of three and ending after 59 nonterminal rounds. [Lean proof](MBB9Row7098.lean) · [Kernel output](Row7098.log)

## Two machines that run forever

Both proofs use the project's nonhalting theorem. It suffices to exhibit a reachable set of configurations in which every member returns to the set after a positive number of instructions. Applying this property repeatedly rules out a finite halt. Both certificates were generated using the maintainer's `ndr_progress_cert` and `nd_progress_to_lean` and checked locally. Each row number below is one-based in the pinned 18,768-entry snapshot. [Certificate generation](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/decider/ndr_progress.py) · [Translation to Lean](https://github.com/int-y1/BBFractran/blob/0297a5c4aa330988cc0c499231b949e9d9fcf755/decider/nd_progress_to_lean.py)

| Row | Program | Reachable set and positive return |
| --- | --- | --- |
| 3,317 | `0-GB_0+C_1+D_2-BE_2+F_3-IG_1-EH_3+I_0-A*` | After 623 instructions it reaches E with registers (9,0,17,0). Every E configuration (j,0,l,0) with odd j and l, j ≥ 9 and l ≥ j+8, returns to that set. [Proof](Nonhalt3317.lean) · [Kernel output](Nonhalt3317.log) |
| 7,298 | `0+B_0+C_1-ID_0-EH_2+F_2+G_1+D_2-AG_2-H*` | After 92 instructions it reaches E with registers (0,9,14). Every E configuration (0,k,l) with k ≥ 3 and even l ≥ 7 returns to that set. [Proof](Nonhalt7298.lean) · [Kernel output](Nonhalt7298.log) |

The witnesses inside these proofs give explicit descriptions of the infinite executions. For row 3,317 the return sends $(j,l)$ to $(l-j+1,l+2)$. Taking that return twice sends $(j,l)$ to $(j+2,l+4)$. For row 7,298 write the registers as $(0,k,2m)$. The return in the case $k\ge m$ sends $(k,m)$ to $(k+m+2,2m+1)$, increasing $k-m$ by one. Since the starting pair is $(9,7)$, it stays in that case forever. After $n$ such returns its parameters are $m=8\cdot 2^n-1$ and $k=8\cdot 2^n+n+1$. These expressions describe returns to the indicated family at label E.

The nine-instruction two-register result is a deduction from an existing published census. Whether these two numerical values have already been tabulated elsewhere remains unestablished. A snapshot records the machines surviving its particular verification pipeline and may include programs that were analyzed independently. The two individual nonhalting theorems and the exact halting-time theorems for the individual machines do not depend on the exhaustiveness of the census.
