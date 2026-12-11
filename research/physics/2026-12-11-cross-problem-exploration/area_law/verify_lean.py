#!/usr/bin/env python3
"""Fresh Lean build and exhaustive named-declaration audit of the finite AME check."""
from __future__ import annotations
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import time

SOURCE = "ThreeFamilyObstruction.lean"
NAMESPACE = "CrossProblemExploration.ThreeFamily."
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
MATHLIB_COMMIT = "56a005855ea17e0b0958f73ec801ae140b0a1679"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--lean-binary", type=Path, required=True)
    ap.add_argument("--mathlib-root", type=Path, required=True)
    ap.add_argument("--output", type=Path, required=True)
    args = ap.parse_args()
    root = Path(__file__).resolve().parent
    output = args.output.resolve()
    lean = args.lean_binary.resolve()
    mathlib = args.mathlib_root.resolve()
    if output == root or root in output.parents:
        raise SystemExit("Output must be outside the source package")
    version = subprocess.check_output([lean, "--version"], text=True).strip()
    revision = subprocess.check_output(["git", "-C", mathlib, "rev-parse", "HEAD"], text=True).strip()
    if "Lean (version 4.35.0," not in version or revision != MATHLIB_COMMIT:
        raise SystemExit("Wrong pinned Lean/Mathlib toolchain")
    source = root / SOURCE
    text = source.read_text()
    if re.search(r"\b(sorry|admit|axiom|native_decide|unsafe)\b", text):
        raise SystemExit("Disallowed proof escape token")
    frozen = json.loads((root / "source_manifest.json").read_text())["source_sha256"]
    if frozen != {SOURCE: sha(source)}:
        raise SystemExit("Proof source does not match the frozen manifest")
    declarations = [NAMESPACE + x for x in re.findall(
        r"^(?:abbrev|def|theorem|lemma)\s+([A-Za-z0-9_]+)", text, re.M)]
    if not declarations or len(set(declarations)) != len(declarations):
        raise SystemExit("Missing or duplicate declaration inventory")
    if output.exists():
        raise SystemExit("Supply a new output directory for a fresh build")
    library = output / "lib/lean"
    logs = output / "logs"
    library.mkdir(parents=True)
    logs.mkdir()
    audit = output / "ThreeFamilyAxiomAudit.lean"
    audit.write_text("import ThreeFamilyObstruction\n" + "".join(
        f"#print axioms {name}\n" for name in declarations))
    paths = [library, mathlib / ".lake/build/lib/lean"]
    paths += sorted((mathlib / ".lake/packages").glob("*/.lake/build/lib/lean"))
    env = os.environ.copy()
    env["LEAN_PATH"] = os.pathsep.join(map(str, paths))
    env["LEAN_NUM_THREADS"] = "1"
    runs = []
    for path in (source, audit):
        start = time.monotonic()
        p = subprocess.run([lean, "-j1", "-o", library/path.with_suffix(".olean").name, path],
                           cwd=path.parent, env=env, text=True, stdout=subprocess.PIPE,
                           stderr=subprocess.STDOUT, timeout=300)
        log = logs / path.with_suffix(".log").name
        log.write_text(p.stdout)
        runs.append({"source": path.name, "exit_code": p.returncode,
                     "seconds": round(time.monotonic()-start,3),
                     "warnings": p.stdout.count("warning:"), "log_sha256": sha(log)})
        print(f"{path.name}: {'PASS' if p.returncode == 0 else 'FAIL'}", flush=True)
        if p.returncode:
            print(p.stdout, flush=True)
            break
    axioms = {}
    if len(runs) == 2 and runs[-1]["exit_code"] == 0:
        log = (logs/"ThreeFamilyAxiomAudit.log").read_text()
        for name, body in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", log):
            axioms[name] = sorted(x.strip() for x in body.split(",") if x.strip())
        for name in re.findall(r"'([^']+)' does not depend on any axioms", log):
            axioms[name] = []
    missing = sorted(set(declarations)-set(axioms))
    unexpected = {name: sorted(set(a)-ALLOWED) for name,a in axioms.items() if not set(a)<=ALLOWED}
    passed = (len(runs) == 2 and all(r["exit_code"] == 0 and r["warnings"] == 0 for r in runs)
              and not missing and not unexpected and frozen == {SOURCE: sha(source)})
    receipt = {"passed": passed, "lean_version": version, "mathlib_commit": revision,
               "source_sha256": frozen, "verifier_sha256": sha(Path(__file__)),
               "fresh_build": True, "source_folder_import_fallback": False,
               "declaration_count": len(declarations), "axioms": axioms,
               "missing_audits": missing, "unexpected_axioms": unexpected, "runs": runs,
               "scope": "Normalization and six integer partial-trace matrices; scalar entropy bookkeeping. No formal entropy or local-Hamiltonian theorem."}
    (output/"lean_verification.json").write_text(json.dumps(receipt,indent=2)+"\n")
    print(f"Axiom audit {len(axioms)}/{len(declarations)}: {'PASS' if passed else 'FAIL'}")
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
