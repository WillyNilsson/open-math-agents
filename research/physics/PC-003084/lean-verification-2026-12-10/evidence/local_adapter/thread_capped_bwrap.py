#!/usr/bin/python3 -I
"""Resource-only delegate to the supplied, unchanged official opb-bwrap.

Lake comparator clears the environment twice and does not forward
LEAN_NUM_THREADS. This delegate inserts that one resource setting, preserving
every existing sandbox flag, mount, command argument, and exit status. It never
passes a sandbox-disabling option. The supplied entry point chooses its normal
Judge / outside-Judge behavior, which is recorded in its own stderr.
"""

import os
import sys

ORIGINAL = '/workspace/scratch/69142ed16207/official_runtime/lean-env/bin/opb-bwrap'

arguments = sys.argv[1:]
try:
    split = arguments.index("--")
except ValueError:
    sys.stderr.write("thread-capped delegate: expected explicit child command separator\n")
    raise SystemExit(125)
arguments = arguments[:split] + ["--setenv", "LEAN_NUM_THREADS", "1"] + arguments[split:]
os.execv(ORIGINAL, [ORIGINAL, *arguments])
