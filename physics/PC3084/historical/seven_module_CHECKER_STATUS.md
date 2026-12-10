# Local checker status

**The original checker was attempted on the actual partial submission. It returned no JSON verdict before the local run was stopped.** This is an incomplete local execution after its initial timeout budget, not a proof rejection, a proof acceptance, or a hosted Physics Commons score.

## What ran

The supplied `tests/verifier/check.py` and supplied `opb-bwrap` wrapper were used without edits. The self-contained input was `submission/Solution.lean`. An outer mount sandbox exposed the installed, pinned environment read-only at `/opt/lean-env` and supplied a private `/tmp`. The command with its private workspace prefix redacted, file hashes, timeout settings, and execution observations are preserved in [checks/checker_execution_receipt.json](checks/checker_execution_receipt.json).

The first comparator budget was set to 240 seconds. The outer operator watchdog was set to 600 seconds. After the first budget had elapsed without any checker output, the operator stopped only the owned execution session at the coordinating agent's request. The recorded elapsed time at that request was **393.851 seconds**, measured from creation of the still-empty output file. This is not a precise subprocess-start measurement. The outer 600-second watchdog was not reached. Subsequent polling found the execution session closed; a process scan in the available namespace found no process matching both the exact checker and submission paths. No final subprocess exit code was recovered, so none is claimed.

`check_output.txt` preserves the literal combined checker stdout and stderr. It is **0 bytes**. There is no `checker_result.json`, because the checker did not return JSON. The checker captures its comparator subprocess output internally, so the empty outer output does not establish which internal stage was reached or whether any mathematical comparison completed. No result or score has been synthesized.

## Local infrastructure limitation

The exact Lean 4.35.0 compiler and pinned Mathlib dependency were available. Full namespace isolation with `bwrap --unshare-all` failed in this workspace with `NETLINK_ROUTE socket: Operation not permitted`. The original wrapper documents a local-work-container fallback; this is separate from the hosted Judge. No inner fallback message was returned during this attempt, so the actual inner path is not asserted. The optional full Physlib artifact restore had also hit a disk-space limit. These limitations prevent treating this reconstructed local environment as equivalent to a completed hosted run.

## What has been verified separately

All seven supporting Lean modules compiled successfully with exact Lean 4.35.0 and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. Their portable validation report is [checks/verification_report.json](checks/verification_report.json). The assembled `submission/Solution.lean` also compiled successfully with exit code 0 in **11.764 seconds**; see [checks/Solution_lean435_result.json](checks/Solution_lean435_result.json) and [checks/Solution_lean435.log](checks/Solution_lean435.log). Its printed axiom reports contain only `propext`, `Classical.choice`, and `Quot.sound`.

Those are ordinary Lean checks of supporting mathematics. The submission does not declare or prove either complete physical Hamiltonian target. The remaining physics construction and bridge to the official statement are explicit research gaps. This package is suitable for presenting checked partial progress, not claiming a solved challenge.
