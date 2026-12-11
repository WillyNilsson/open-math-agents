#!/usr/bin/env python3
"""Compile the independent trace bound and audit its theorem dependencies."""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import subprocess
import time

HERE = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument("--lean-binary", default="/workspace/scratch/69142ed16207/official_runtime/lean-env/elan/toolchains/leanprover--lean4---v4.35.0/bin/lean")
parser.add_argument("--dependency-root", type=Path, default=Path("/workspace/scratch/69142ed16207/official_runtime/lean-env/PhysLean/.lake/packages"))
args = parser.parse_args()
env = os.environ.copy()
env["LEAN_NUM_THREADS"] = "1"
env["LEAN_PATH"] = ":".join([str(HERE)] + [str(p) for p in sorted(args.dependency_root.glob("*/.lake/build/lib/lean"))])
source = HERE / "TraceBound.lean"
started = time.monotonic()
run = subprocess.run([args.lean_binary, "-j1", "-o", "TraceBound.olean", str(source)], cwd=HERE,
                     env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
(HERE / "TraceBound.log").write_text(run.stdout)
print(run.stdout, end="")
if run.returncode:
    raise SystemExit(run.returncode)
names = re.findall(r"^(?:theorem|lemma)\s+([A-Za-z0-9_]+)", source.read_text(), re.M)
audit = HERE / "TraceBoundAxiomAudit.lean"
audit.write_text("import TraceBound\n" + "".join("#print axioms PC3084.TraceBound." + name + "\n" for name in names))
checked = subprocess.run([args.lean_binary, "-j1", str(audit)], cwd=HERE, env=env,
                         text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
(HERE / "TraceBoundAxiomAudit.log").write_text(checked.stdout)
print(checked.stdout, end="")
if checked.returncode:
    raise SystemExit(checked.returncode)
axioms = re.findall(r"depends on axioms:\s*\[([^]]*)\]", checked.stdout)
allowed = {"propext", "Classical.choice", "Quot.sound"}
assert len(axioms) == len(names), (len(axioms), len(names))
for raw in axioms:
    assert {s.strip() for s in raw.split(",") if s.strip()} <= allowed, raw
receipt = {"status": "Lean compilation and complete declaration axiom audit passed",
           "lean_version": subprocess.check_output([args.lean_binary, "--version"], env=env, text=True).strip(),
           "scope": "See exact theorem statements; this does not verify the thermal Gaussian identity or the homogeneous-chain asymptotic theorem",
           "theorems": names, "allowed_axioms": sorted(allowed), "seconds": round(time.monotonic() - started, 3),
           "source_sha256": hashlib.sha256(source.read_bytes()).hexdigest()}
(HERE / "lean_verification_receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
print(json.dumps(receipt, indent=2))
