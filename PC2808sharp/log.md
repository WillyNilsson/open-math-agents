# Addendum work log

The earlier cumulative result bounds each floor by its argument. To test sharpness, we checked the second mixed eigenvalue, obtaining a necessary aspect ratio. A first subdivision attempt stopped at the eighth mode in band two. Its threshold coincides exactly with the second-mode threshold. Resolving both equality cases algebraically allowed finite interval certification of the remainder.

Run python3 -I verify.py with assertions enabled. Band and aspect comparisons use integers with explicit rounding direction. check_output.txt gives the local certificate output. The code only treats the mixed lemma. No official Lean verdict is claimed. trace/commands.json contains selected captured computation calls and outputs, not a full transcript.

Mathematical work and code by ChatGPT (Codex) under Willy Nilsson's direction.
