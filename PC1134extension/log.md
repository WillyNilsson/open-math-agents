# Follow-up calculation on PC-1134

Willy Nilsson directed the research. ChatGPT (Codex) wrote the proof and code. This is a geometry supplement to issue 628.

The earlier variance estimate for a window counted every overlapping start as potentially correlated. The new calculation tracks several starting vectors through overlapping regions and uses their joint contraction at every step. The first tail argument would lose a square root and require extra width. Retaining the norm of the transmitted part of each truncated column fixes this loss.

For the temperature profile, pulses injected at interior sites can use occupied coordinates. Instead, propagate from boundary ports and sum local visit counts. Positivity and the total count from both ends supply matching bounds. To fold a transverse path into a physical lattice, connect small directed block cycles by exchanging edge targets along nested trees. Using distinct reserved edges allows the same construction at every size.

Run python3 -I verify.py (Python 3, NumPy 2.3.5, assertions enabled). The code checks the stated finite cycle, contraction, potential and occupation identities. These are local diagnostics only. The new estimates in the manuscript are analytic. The output is saved in check_output.txt. The trace is a selected computation record. A full redacted session export is still outstanding. There is no Lean claim or official check for this supplement.
