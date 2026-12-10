#!/usr/bin/env python3
"""Compile the packaged support modules with ordinary Lean and record the results.

Run `lake exe cache get` first. This does not run Physics Commons' comparator.
Only Python's standard library is needed by this script.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parent
PERMITTED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
EXPECTED_LEAN = "4.35.0"
EXPECTED_LEAN_COMMIT = "eb6cafb7290e8bd5f2937522d8d804f58f02bafc"
EXPECTED_MATHLIB = "56a005855ea17e0b0958f73ec801ae140b0a1679"


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--timeout", type=int, default=600,
                        help="Maximum seconds for each module (default: 600)")
    args = parser.parse_args()
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    modules = json.loads((ROOT / "modules.json").read_text())["modules"]
    manifest = json.loads((ROOT / "lake-manifest.json").read_text())
    logs = ROOT / "checks"
    logs.mkdir(exist_ok=True)
    build_lib = ROOT / ".lake" / "build" / "lib" / "lean"
    build_lib.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env["LEAN_NUM_THREADS"] = "1"
    report = {
        "scope": "Ordinary Lean compilation of support modules only",
        "official_pc003084_targets_checked": False,
        "hosted_physics_commons_verdict": False,
        "dependency_revisions": [],
        "modules": [],
    }

    def save() -> None:
        (logs / "verification_report.json").write_text(
            json.dumps(report, indent=2) + "\n")

    try:
        version = subprocess.run(
            ["lake", "env", "lean", "--version"], cwd=ROOT, env=env,
            capture_output=True, text=True, timeout=args.timeout)
        report["compiler_version"] = version.stdout.strip()
        if (version.returncode != 0 or f"version {EXPECTED_LEAN}," not in version.stdout
                or EXPECTED_LEAN_COMMIT not in version.stdout):
            raise RuntimeError("Wrong or unavailable Lean compiler: " +
                               version.stdout + version.stderr)
        for package in manifest["packages"]:
            if package["type"] != "git":
                raise RuntimeError("Portable manifest contains a non-Git dependency")
            directory = ROOT / ".lake" / "packages" / package["name"]
            commit = subprocess.run(
                ["git", "-C", str(directory), "rev-parse", "HEAD"],
                capture_output=True, text=True, check=True).stdout.strip()
            if commit != package["rev"]:
                raise RuntimeError(f"Dependency revision mismatch: {package['name']}")
            clean = subprocess.run(["git", "-C", str(directory), "diff", "--quiet", "HEAD", "--"])
            if clean.returncode != 0:
                raise RuntimeError(f"Tracked dependency files changed: {package['name']}")
            if package["name"] == "mathlib" and commit != EXPECTED_MATHLIB:
                raise RuntimeError("Mathlib does not match the official task's pin")
            report["dependency_revisions"].append({
                "name": package["name"], "commit": commit,
            })

        failed = False
        for module in modules:
            source = ROOT / f"{module}.lean"
            entry = {"module": module, "source_sha256": sha256(source)}
            start = time.monotonic()
            print(f"Checking {module}.lean ...", flush=True)
            try:
                process = subprocess.run(
                    ["lake", "env", "lean", "-j1", "-o", str(build_lib / f"{module}.olean"),
                     f"{module}.lean"], cwd=ROOT, env=env,
                    capture_output=True, text=True, timeout=args.timeout)
                output = process.stdout + process.stderr
                entry["exit_code"] = process.returncode
            except subprocess.TimeoutExpired as exc:
                output = (exc.stdout or b"") + (exc.stderr or b"")
                if isinstance(output, bytes):
                    output = output.decode(errors="replace")
                entry["exit_code"] = None
                entry["timed_out"] = True
            entry["elapsed_seconds"] = round(time.monotonic() - start, 3)
            (logs / f"{module}.log").write_text(output)
            printed = re.findall(r"depends on axioms:\s*\[([^]]*)\]", output)
            axiom_names = sorted({name.strip() for group in printed
                                  for name in group.split(",") if name.strip()})
            entry["axioms_in_printed_reports"] = axiom_names
            unexpected = sorted(set(axiom_names) - PERMITTED_AXIOMS)
            entry["unexpected_axioms_in_printed_reports"] = unexpected
            sorry_warning = "sorryAx" in output or "uses 'sorry'" in output
            entry["sorry_warning"] = sorry_warning
            entry["passed"] = (entry["exit_code"] == 0 and not unexpected
                               and not sorry_warning)
            failed = failed or not entry["passed"]
            report["modules"].append(entry)
            save()
            print(output, end="" if output.endswith("\n") else "\n", flush=True)
            print(f"{module}: {'PASS' if entry['passed'] else 'FAIL'}", flush=True)
        report["all_support_modules_passed"] = not failed
        report["axiom_audit_scope"] = (
            "The script records the files' #print axioms output. "
            "It is not a replacement for the official comparator's environment audit.")
        save()
        return 1 if failed else 0
    except (OSError, RuntimeError, subprocess.SubprocessError) as exc:
        report["infrastructure_error"] = str(exc)
        report["all_support_modules_passed"] = False
        save()
        print(str(exc), file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
