#!/usr/bin/env python3
"""Replay the bounded exploration checks without modifying frozen sources.

This verifies the reported finite identities and diagnostics, not the Physics
Commons grand-challenge statements. The magnet positivity search is explicitly
outside this bounded replay; its status is recorded separately.
"""
from __future__ import annotations
import argparse
import hashlib
import importlib.metadata
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import time


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--runtime-root", type=Path, required=True)
    ap.add_argument("--output", type=Path, required=True)
    ap.add_argument("--manifest-only", action="store_true")
    args = ap.parse_args()
    root = Path(__file__).resolve().parent
    output = args.output.resolve()
    runtime = args.runtime_root.resolve()
    manifest_path = root / "source_manifest.json"
    frozen = json.loads(manifest_path.read_text())["files"]
    bad = [r["path"] for r in frozen
           if not (root/r["path"]).is_file() or sha(root/r["path"]) != r["sha256"]]
    if bad:
        raise SystemExit("Frozen source mismatch: " + ", ".join(bad))
    print(f"Frozen verification files: {len(frozen)} verified", flush=True)
    if args.manifest_only:
        return 0
    if output.exists() or output == root or root in output.parents or output in root.parents:
        raise SystemExit("Supply a new output directory outside the package")
    output.mkdir(parents=True)
    working = output/"working"
    shutil.copytree(root, working, ignore=shutil.ignore_patterns("evidence", "__pycache__", "*.olean"))
    logs = output/"logs"
    logs.mkdir()
    lean = runtime/"lean-4.35.0-linux/bin/lean"
    mathlib = runtime/"packages/mathlib"
    stages = [
        ("exact_quantum_marginals", "area_law/check_three_families.py", [], "area_law/three_family_diagnostics.json"),
        ("billiard_formula_diagnostic", "billiards/check_billiard_linearization.py", [], "billiards/billiard_linearization_diagnostics.json"),
        ("phase_oracle_diagnostic", "qcd_and_heat/diagnose_phase_oracle.py", [], "qcd_and_heat/phase_oracle_diagnostic.json"),
        ("hamiltonian_lift_symbolics", "qcd_and_heat/fourier/check_lifts.py", [], "qcd_and_heat/fourier/lift_checks.json"),
        ("independent_area_billiard_check", "independent_review/audit_checks.py",
         ["--package-root", str(working), "--output", str(output/"independent_review.json")], None),
        ("magnet_exact_zero_orbit", "magnet/verify_zero_orbit.py",
         ["--output", str(output/"magnet_zero_orbit.json")], None),
        ("magnet_independent_algebra", "independent_review/check_zero_orbit_independent.py",
         [str(working/"magnet/new_bulk_direction.json"), "--output", str(output/"magnet_independent_review.json")], None),
        ("lean_finite_matrix_certificate", "area_law/verify_lean.py",
         ["--lean-binary", str(lean), "--mathlib-root", str(mathlib), "--output", str(output/"lean")], None),
    ]
    env = os.environ.copy()
    env["OPENBLAS_NUM_THREADS"] = "1"
    env["OMP_NUM_THREADS"] = "1"
    env["LEAN_NUM_THREADS"] = "1"
    env["PYTHONOPTIMIZE"] = "0"
    receipts = []
    for name, script, options, generated in stages:
        start = time.monotonic()
        try:
            run = subprocess.run([sys.executable, str(working/script), *options],
                                 cwd=working, env=env, text=True, stdout=subprocess.PIPE,
                                 stderr=subprocess.STDOUT, timeout=600)
            code, content = run.returncode, run.stdout
        except subprocess.TimeoutExpired as e:
            code, content = 124, e.stdout or ""
            if isinstance(content, bytes):
                content = content.decode(errors="replace")
            content += "\nTimed out after 600 seconds.\n"
        log = logs/f"{name}.log"
        log.write_text(content)
        receipts.append({"stage": name, "exit_code": code,
                         "seconds": round(time.monotonic()-start,3),
                         "log_sha256": sha(log)})
        if generated and (working/generated).is_file():
            shutil.copy2(working/generated, output/f"{name}.json")
        print(f"{name}: {'PASS' if code == 0 else 'FAIL'}", flush=True)
        if code:
            print(content, flush=True)
            break
    unchanged = all(sha(root/r["path"]) == r["sha256"] for r in frozen)
    passed = len(receipts) == len(stages) and all(r["exit_code"] == 0 for r in receipts) and unchanged
    summary = {"passed": passed, "scope": "Eight bounded identity/diagnostic/formal checks; no full grand-challenge or magnet-positivity certificate",
               "frozen_file_count": len(frozen), "source_manifest_sha256": sha(manifest_path),
               "sources_unchanged": unchanged, "python": platform.python_version(),
               "packages": {name: importlib.metadata.version(name) for name in ("sympy","mpmath","numpy","scipy")},
               "repository_commit": os.environ.get("GITHUB_SHA"), "stages": receipts}
    (output/"summary.json").write_text(json.dumps(summary,indent=2)+"\n")
    print(f"Exploration replay: {'PASS' if passed else 'FAIL'}", flush=True)
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
