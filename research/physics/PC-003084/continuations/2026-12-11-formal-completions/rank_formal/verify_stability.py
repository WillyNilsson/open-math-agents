#!/usr/bin/env python3
"""Compile the witness plus response stability and audit every named declaration.

Requires the published PC3084 prerequisite modules compiled with the same
Lean/mathlib snapshot. No network access or private task data is used.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import time

SOURCES = ["QuenchAlgebra.lean", "InteractingWitness.lean", "ResponseStability.lean"]
NAMESPACES = {"QuenchAlgebra.lean": "PC3084.InteractingWitness.",
              "InteractingWitness.lean": "PC3084.InteractingWitness.",
              "ResponseStability.lean": "PC3084.ResponseStability."}
ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lean-binary", type=Path, required=True)
    parser.add_argument("--mathlib-root", type=Path, required=True)
    parser.add_argument("--prerequisite-build", type=Path, required=True)
    parser.add_argument("--timeout", type=float, default=300)
    args = parser.parse_args()
    root = Path(__file__).resolve().parent
    lean = args.lean_binary.resolve()
    mathlib = args.mathlib_root.resolve()
    pre = args.prerequisite_build.resolve()
    build = root / "build/lib/lean"
    logs = root / "logs"
    build.mkdir(parents=True, exist_ok=True)
    logs.mkdir(exist_ok=True)
    paths = [build, pre, mathlib / ".lake/build/lib/lean"]
    paths.extend(sorted((mathlib / ".lake/packages").glob("*/.lake/build/lib/lean")))
    env = os.environ.copy()
    env["LEAN_NUM_THREADS"] = "1"
    env["LEAN_PATH"] = os.pathsep.join(map(str, paths))
    env["PATH"] = str(lean.parent) + os.pathsep + env["PATH"]
    decls = []
    source_hashes = {}
    for source in SOURCES:
        path = root / source
        text = path.read_text()
        source_hashes[source] = sha(path)
        for kind, name in re.findall(
            r"^(?:local\s+)?(theorem|lemma|def|abbrev|instance)\s+([A-Za-z0-9_]+)",
            text, re.MULTILINE,
        ):
            decls.append({"name": NAMESPACES[source] + name, "kind": kind, "source": source})
    audit = root / "StabilityAxiomAudit.lean"
    audit.write_text("import ResponseStability\n\n" + "\n".join(
        "#print axioms " + d["name"] for d in decls
    ) + "\n")
    source_hashes[audit.name] = sha(audit)
    runs = []
    for source in SOURCES + [audit.name]:
        path = root / source
        log = logs / path.with_suffix(".log").name
        output = build / path.with_suffix(".olean").name
        command = [str(lean), "-j1", "-o", str(output), str(path)]
        start = time.monotonic()
        result = subprocess.run(command, cwd=root, env=env, text=True,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                timeout=args.timeout)
        log.write_text(result.stdout)
        run = {"source": source, "exit_code": result.returncode,
               "seconds": round(time.monotonic() - start, 3),
               "log": str(log.relative_to(root)), "log_sha256": sha(log),
               "warnings": result.stdout.count("warning:")}
        if result.returncode == 0:
            run["olean_sha256"] = sha(output)
        runs.append(run)
        print(f"{source}: {'PASS' if result.returncode == 0 else 'FAIL'}")
        if result.returncode:
            print(result.stdout)
            break
    audit_log = logs / "StabilityAxiomAudit.log"
    axioms = {}
    if len(runs) == len(SOURCES) + 1 and runs[-1]["exit_code"] == 0:
        audit_text = audit_log.read_text()
        for name, body in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", audit_text):
            axioms[name] = [x.strip() for x in body.split(",") if x.strip()]
        for name in re.findall(r"'([^']+)' does not depend on any axioms", audit_text):
            axioms[name] = []
    missing = [d["name"] for d in decls if d["name"] not in axioms]
    unexpected = {name: sorted(set(values) - ALLOWED_AXIOMS)
                  for name, values in axioms.items() if set(values) - ALLOWED_AXIOMS}
    unchanged = all(sha(root / p) == h for p, h in source_hashes.items())
    passed = (len(runs) == len(SOURCES) + 1 and all(r["exit_code"] == 0 for r in runs)
              and not missing and not unexpected and unchanged)
    receipt = {"passed": passed, "lean_version": subprocess.check_output(
                    [str(lean), "--version"], text=True).strip(),
               "mathlib_commit": subprocess.check_output(
                    ["git", "-C", str(mathlib), "rev-parse", "HEAD"], text=True).strip(),
               "threads": 1, "source_sha256": source_hashes,
               "source_unchanged": unchanged, "runs": runs,
               "declarations": decls, "declaration_count": len(decls),
               "axioms": axioms, "missing_audits": missing,
               "unexpected_axioms": unexpected,
               "prerequisite_oleans": {p.name: sha(p) for p in sorted(pre.glob("*.olean"))}}
    (root / "stability_verification.json").write_text(json.dumps(receipt, indent=2) + "\n")
    print(f"Audit: {len(axioms)}/{len(decls)} declarations; {'PASS' if passed else 'FAIL'}")
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
