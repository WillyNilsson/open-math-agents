#!/usr/bin/env python3
"""Compile and audit the attributed local-thermality counterexample.

Example:
  python3 verify_lean.py --lean-binary /path/to/lean \
      --dependency-root /path/to/PhysLean/.lake/packages

The dependency root must contain compatible Mathlib build outputs. This runner
does not download dependencies or run any Physics Commons checker.
"""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import subprocess
import time

ROOT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--lean-binary", required=True)
parser.add_argument("--dependency-root", required=True, type=Path)
args = parser.parse_args()
deps = sorted(args.dependency_root.glob("*/.lake/build/lib/lean"))
if not deps:
    parser.error("No */.lake/build/lib/lean dependency outputs found")
env = os.environ.copy()
env["LEAN_NUM_THREADS"] = "1"
env["LEAN_PATH"] = ":".join([str(ROOT)] + [str(p) for p in deps])
source = ROOT / "LocalThermalCode.lean"
src = source.read_text()
for forbidden in (r"\bsorry\b", r"\badmit\b", r"\baxiom\s", r"\bnative_decide\b", r"\bunsafe\b"):
    if re.search(forbidden, src):
        raise RuntimeError(f"Disallowed proof escape token: {forbidden}")
started = time.monotonic()
run = subprocess.run([args.lean_binary, "-j1", "-o", "LocalThermalCode.olean", source.name],
                     cwd=ROOT, env=env, text=True, stdout=subprocess.PIPE,
                     stderr=subprocess.STDOUT)
(ROOT / "LocalThermalCode.log").write_text(run.stdout)
print(run.stdout, end="")
if run.returncode:
    raise SystemExit(run.returncode)
names = re.findall(r"^(?:@\[[^\n]*\]\s*)?(?:abbrev|def|theorem|lemma)\s+([A-Za-z0-9_]+)", src, re.M)
namespace = "LandmarkExploration.LocalThermalCode."
audit = ROOT / "LocalThermalCodeAxiomAudit.lean"
audit.write_text("import LocalThermalCode\n" + "".join(
    f"#print axioms {namespace}{name}\n" for name in names))
checked = subprocess.run([args.lean_binary, "-j1", audit.name], cwd=ROOT, env=env,
                         text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
(ROOT / "LocalThermalCodeAxiomAudit.log").write_text(checked.stdout)
print(checked.stdout, end="")
if checked.returncode:
    raise SystemExit(checked.returncode)
allowed = {"propext", "Classical.choice", "Quot.sound"}
records = {}
for name in names:
    fullname = namespace + name
    found = re.search(re.escape(fullname) + r"' depends on axioms:\s*\[([^]]*)\]", checked.stdout)
    if found:
        axioms = {s.strip() for s in found.group(1).split(",") if s.strip()}
    elif f"'{fullname}' does not depend on any axioms" in checked.stdout:
        axioms = set()
    else:
        raise RuntimeError(f"No axiom audit record for {fullname}")
    if not axioms <= allowed:
        raise RuntimeError(f"Unexpected axioms for {fullname}: {axioms - allowed}")
    records[fullname] = sorted(axioms)
receipt = {
    "status": "Lean compilation and complete named-declaration axiom audit passed",
    "lean_version": subprocess.check_output([args.lean_binary, "--version"], env=env, text=True).strip(),
    "scope": "Attributed three-qutrit code: Gram normalization, matrix embedding, all three one-share marginals, and exact recovery from shares 0 and 1. No physical black-hole theorem or diamond-norm theorem is certified here.",
    "declaration_count": len(records),
    "declarations": records,
    "allowed_axioms": sorted(allowed),
    "source_sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
    "seconds": round(time.monotonic() - started, 3),
}
(ROOT / "lean_verification_receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
print(json.dumps({k: v for k, v in receipt.items() if k != "declarations"}, indent=2))
