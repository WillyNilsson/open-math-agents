#!/usr/bin/env python3
"""Check the phase-generalized standalone proof and both theorem targets.

Generate submission/PhaseSolution.lean from an authorized local Challenge.lean first
using tools/prepare_submission.py --entry PhaseRegistered and the phase proof name.
Then run `lake exe cache get` and `python3 verify_phase.py`.
Only Python's standard library is needed. This is ordinary Lean verification;
it does not run Physics Commons' comparator or claim a hosted-judge verdict.
"""
from __future__ import annotations

import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import signal
import subprocess
import sys
import tempfile
import time


ROOT = Path(__file__).resolve().parent
SOURCE = Path("submission/PhaseSolution.lean")
TARGETS = (
    "PC003084.thermalChaosCounterexample",
    "PC3084.Next.PhaseFamily.arbitrary_rate_fixed_scale",
)
EXPECTED_LEAN = "4.35.0"
EXPECTED_LEAN_COMMIT = "eb6cafb7290e8bd5f2937522d8d804f58f02bafc"
EXPECTED_MATHLIB = "56a005855ea17e0b0958f73ec801ae140b0a1679"
PERMITTED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def as_text(value: str | bytes | None) -> str:
    if isinstance(value, bytes):
        return value.decode("utf-8", errors="replace")
    return value or ""


def terminate_owned_tree(process: subprocess.Popen) -> dict:
    """Stop only the process tree created for this verifier command."""
    if os.name == "posix":
        # Every command is launched in a new session, so this group is ours.
        try:
            os.killpg(process.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        return {"method": "SIGKILL to owned process group", "process_group": process.pid}
    if os.name == "nt":
        # taskkill is the Windows system utility for terminating a process tree.
        result = subprocess.run(["taskkill", "/PID", str(process.pid), "/T", "/F"],
                                capture_output=True, text=True, encoding="utf-8",
                                errors="replace", timeout=30)
        if result.returncode != 0 and process.poll() is None:
            process.kill()
        return {"method": "taskkill /T /F on owned process", "process_id": process.pid,
                "exit_code": result.returncode,
                "diagnostic": (result.stdout + result.stderr).strip()}
    process.kill()
    return {"method": "kill owned process", "process_id": process.pid}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--timeout", type=int, default=1800,
                        help="Maximum seconds for each command (default: 1800)")
    parser.add_argument("--lake", default="lake", help="Lake executable (default: lake)")
    args = parser.parse_args()
    if args.timeout <= 0:
        parser.error("--timeout must be positive")

    checks = ROOT / "checks"
    checks.mkdir(exist_ok=True)
    report_path = checks / "phase_verification_report.json"
    log_path = checks / "phase_verification.log"
    log_path.write_text("", encoding="utf-8")
    env = os.environ.copy()
    env["LEAN_NUM_THREADS"] = "1"
    report = {
        "scope": "Ordinary standalone phase-proof compilation, stronger-statement typecheck, and both target axiom audits",
        "targets": list(TARGETS),
        "stronger_statement_typechecked": False,
        "source": SOURCE.as_posix(),
        "started_at_utc": datetime.now(timezone.utc).isoformat(),
        "official_comparator_run": False,
        "hosted_physics_commons_verdict": False,
        "target_statement_compared_with_original_task": False,
        "dependency_revisions": [],
        "commands": [],
        "passed": False,
    }

    def save() -> None:
        report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

    def run(label: str, command: list[str]) -> tuple[dict, str]:
        print(f"{label} ...", flush=True)
        started = time.monotonic()
        entry = {"label": label, "command": command}
        process = None
        output = ""
        group_options = {"start_new_session": True} if os.name == "posix" else {}
        if os.name == "nt":
            group_options["creationflags"] = subprocess.CREATE_NEW_PROCESS_GROUP
        try:
            process = subprocess.Popen(command, cwd=ROOT, env=env, stdout=subprocess.PIPE,
                                       stderr=subprocess.PIPE, text=True, encoding="utf-8",
                                       errors="replace", **group_options)
            try:
                stdout, stderr = process.communicate(timeout=args.timeout)
            except subprocess.TimeoutExpired as exc:
                entry["timed_out"] = True
                output = as_text(exc.stdout) + as_text(exc.stderr)
                entry["timeout_cleanup"] = terminate_owned_tree(process)
                stdout, stderr = process.communicate(timeout=30)
            output = stdout + stderr
            entry["exit_code"] = process.returncode
        except (OSError, subprocess.SubprocessError) as exc:
            entry["exit_code"] = None
            entry["execution_error"] = str(exc)
            if isinstance(exc, subprocess.TimeoutExpired):
                entry["timed_out"] = True
                output = as_text(exc.stdout) + as_text(exc.stderr)
            if process is not None and process.poll() is None:
                try:
                    entry["error_cleanup"] = terminate_owned_tree(process)
                    process.wait(timeout=30)
                except (OSError, subprocess.SubprocessError) as cleanup_error:
                    entry["cleanup_error"] = str(cleanup_error)
        entry["elapsed_seconds"] = round(time.monotonic() - started, 3)
        report["commands"].append(entry)
        with log_path.open("a", encoding="utf-8") as handle:
            handle.write(f"\n=== {label} ===\n")
            handle.write("command: " + json.dumps(command) + "\n")
            handle.write(output)
            if output and not output.endswith("\n"):
                handle.write("\n")
            handle.write("execution: " + json.dumps(entry) + "\n")
        save()
        return entry, output

    def require_success(entry: dict, output: str) -> None:
        if entry["exit_code"] != 0 or entry.get("timed_out"):
            raise RuntimeError(f"{entry['label']} did not complete successfully. "
                               f"See {log_path.relative_to(ROOT)}. "
                               f"{entry.get('execution_error', '')}\n{output[-4000:]}")

    try:
        source = ROOT / SOURCE
        if not source.is_file():
            raise RuntimeError(f"Missing locally generated source: {SOURCE}. "
                               "Run tools/prepare_submission.py with your authorized original Challenge.lean first; "
                               "see PHASE_PROOF_BUILD.md. The gated task definitions are not distributed here.")
        report["source_sha256"] = sha256(source)
        toolchain = (ROOT / "lean-toolchain").read_text(encoding="utf-8").strip()
        report["toolchain"] = toolchain
        if toolchain != f"leanprover/lean4:v{EXPECTED_LEAN}":
            raise RuntimeError("lean-toolchain does not contain the pinned Lean release")

        entry, version = run("Pinned compiler", [args.lake, "env", "lean", "--version"])
        require_success(entry, version)
        report["compiler_version"] = version.strip()
        if f"version {EXPECTED_LEAN}," not in version or EXPECTED_LEAN_COMMIT not in version:
            raise RuntimeError("Compiler version or compiler commit does not match the pin")

        manifest_path = ROOT / "lake-manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        report["lake_manifest_sha256"] = sha256(manifest_path)
        packages_dir = Path(manifest.get("packagesDir", ".lake/packages"))
        if packages_dir.is_absolute() or ".." in packages_dir.parts:
            raise RuntimeError("Expected a project-relative Lake packages directory")
        mathlib_found = False
        for package in manifest["packages"]:
            if package["type"] != "git":
                raise RuntimeError("A dependency in the portable manifest is not Git-pinned")
            directory = packages_dir / package["name"]
            entry, output = run(f"Dependency revision: {package['name']}",
                                ["git", "-C", directory.as_posix(), "rev-parse", "HEAD"])
            require_success(entry, output)
            commit = output.strip()
            if commit != package["rev"]:
                raise RuntimeError(f"Dependency revision mismatch: {package['name']}")
            entry, output = run(f"Tracked dependency files: {package['name']}",
                                ["git", "-C", directory.as_posix(), "diff", "--quiet", "HEAD", "--"])
            require_success(entry, output)
            report["dependency_revisions"].append({"name": package["name"], "commit": commit})
            if package["name"] == "mathlib":
                mathlib_found = True
                if commit != EXPECTED_MATHLIB:
                    raise RuntimeError("Mathlib does not match the pinned official-task revision")
        if not mathlib_found:
            raise RuntimeError("Pinned Mathlib dependency is missing")

        object_file = Path(".lake/build/lib/lean/submission/PhaseSolution.olean")
        (ROOT / object_file).parent.mkdir(parents=True, exist_ok=True)
        entry, compile_output = run("Standalone phase-generalized proof", [args.lake, "env", "lean", "-j1",
                                    "-o", object_file.as_posix(), SOURCE.as_posix()])
        report["compilation"] = dict(entry)
        require_success(entry, compile_output)
        if "sorryAx" in compile_output or "uses 'sorry'" in compile_output:
            raise RuntimeError("The standalone compilation reported a sorry dependency")

        # A separate, generated source audits the freshly emitted object file.
        # This does not depend on the submission already including a #print command.
        with tempfile.TemporaryDirectory(prefix="full-axiom-audit-", dir=ROOT / ".lake") as temporary:
            audit = Path(temporary) / "Audit.lean"
            audit.write_text(
                "import submission.PhaseSolution\n\n"
                "example (R : ℝ) :\n"
                "    ∃ (F : PC003084.Family) (rate : ℝ),\n"
                "      R < rate ∧ PC3084.Next.PhaseFamily.HasFixedMicroscopicScale F ∧\n"
                "        ∀ T > 0, F.HasThermalGrowth T rate :=\n"
                "  PC3084.Next.PhaseFamily.arbitrary_rate_fixed_scale R\n\n"
                + "".join(f"#print axioms {target}\n" for target in TARGETS),
                encoding="utf-8")
            entry, audit_output = run("Stronger statement and both target axiom dependencies", [args.lake, "env", "lean",
                                     "-j1", audit.relative_to(ROOT).as_posix()])
        report["axiom_audit"] = dict(entry)
        require_success(entry, audit_output)
        target_axioms = {}
        unexpected_axioms = {}
        for target in TARGETS:
            pattern = rf"'{re.escape(target)}' depends on axioms:\s*\[([^]]*)\]"
            matches = re.findall(pattern, audit_output, flags=re.DOTALL)
            if len(matches) != 1:
                raise RuntimeError(f"Expected one explicit axiom report for {target}")
            axioms = sorted({item.strip() for item in matches[0].split(",") if item.strip()})
            target_axioms[target] = axioms
            unexpected_axioms[target] = sorted(set(axioms) - PERMITTED_AXIOMS)
        report["target_axioms"] = target_axioms
        report["unexpected_target_axioms"] = unexpected_axioms
        if any(unexpected_axioms.values()) or "sorryAx" in audit_output or "uses 'sorry'" in audit_output:
            raise RuntimeError("A phase-proof target depends on an unsupported axiom or sorry")
        report["stronger_statement_typechecked"] = True
        if sha256(source) != report["source_sha256"]:
            raise RuntimeError("The standalone source changed during verification")

        report["passed"] = True
        for target, axioms in target_axioms.items():
            print(f"PASS: {target}; axioms: {', '.join(axioms) or '(none)'}", flush=True)
        print(f"Report: {report_path.relative_to(ROOT)}", flush=True)
        return 0
    except (OSError, ValueError, KeyError, RuntimeError, subprocess.SubprocessError) as exc:
        report["failure"] = str(exc)
        print(str(exc), file=sys.stderr)
        return 1
    finally:
        report["finished_at_utc"] = datetime.now(timezone.utc).isoformat()
        save()


if __name__ == "__main__":
    raise SystemExit(main())
