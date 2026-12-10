#!/usr/bin/env python3
"""Rebuild and audit the complete public Lean source snapshot.

With a compatible Lean/mathlib installation:
    python3 verify_all.py --lean-binary /path/to/lean \
        --dependency-root /path/to/project/.lake/packages \
        --support-root ../PC3084Lean

Alternatively run this script in a configured `lake env`, with `lean` on PATH
and LEAN_PATH set by Lake. The four baseline modules and all thirteen extension
modules are rebuilt into a separate directory; old source-directory .olean
files are not added to the import path. No downloads or official task package
are needed. This is a public-source compilation and axiom audit, not the
registered challenge comparator.

Outputs: AllAxiomAudit.lean, AllAxiomAudit.log, all_verification_receipt.json,
and per-module logs/artifacts under all_verification_build/ (or --build-root).
The audit includes named `lemma` and `theorem` declarations, including
declarations with attributes on the same line. Definitions, generated helper
declarations, and Mathlib's declarations are not counted as source theorems.
"""

from __future__ import annotations

import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time


SUPPORT_MODULES = ("MatrixCore", "GrowthWindow", "TransferWindow", "ScalarWindow")
EXTENSION_MODULES = (
    "ExplicitWindow", "ParityGibbs", "SpinTransfer", "SpinNorms",
    "OneParticleTransfer", "WeightedTransferODE", "SpinDynamics",
    "EngineeredChain", "AssemblyBridge", "QubitConfiguration", "ReindexGibbs",
    "ChainPadding", "FullChainWindow",
)
ALLOWED_AXIOMS = frozenset(("propext", "Classical.choice", "Quot.sound"))


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def lean_code(text: str) -> str:
    """Mask nested comments and strings while preserving line positions."""
    result = list(text)
    i, depth = 0, 0
    while i < len(text):
        if depth:
            if text.startswith("/-", i):
                result[i:i + 2] = "  "
                depth += 1
                i += 2
            elif text.startswith("-/", i):
                result[i:i + 2] = "  "
                depth -= 1
                i += 2
            else:
                if text[i] != "\n":
                    result[i] = " "
                i += 1
        elif text.startswith("/-", i):
            result[i:i + 2] = "  "
            depth = 1
            i += 2
        elif text.startswith("--", i):
            end = text.find("\n", i)
            end = len(text) if end < 0 else end
            result[i:end] = " " * (end - i)
            i = end
        elif text[i] == '"':
            result[i] = " "
            i += 1
            while i < len(text):
                char = text[i]
                if char != "\n":
                    result[i] = " "
                i += 1
                if char == "\\" and i < len(text):
                    if text[i] != "\n":
                        result[i] = " "
                    i += 1
                elif char == '"':
                    break
        else:
            i += 1
    if depth:
        raise ValueError("Unclosed Lean block comment")
    return "".join(result)


def declaration_inventory(source: Path) -> tuple[list[dict], list[str]]:
    code = lean_code(source.read_text())
    forbidden = re.findall(r"(?<![\w.])(?:sorry|admit|axiom)(?![\w])", code)
    if forbidden:
        raise ValueError(f"{source.name}: forbidden source tokens: {forbidden}")
    frames: list[tuple[str, str]] = []
    declarations = []
    imports = []
    for line_number, raw in enumerate(code.splitlines(), 1):
        line = raw.strip()
        if line.startswith("import "):
            imports.extend(line.split()[1:])
        opening = re.fullmatch(r"(namespace|(?:noncomputable\s+)?section)(?:\s+(\S+))?", line)
        if opening:
            kind = "namespace" if opening[1] == "namespace" else "section"
            frames.append((kind, opening[2] or ""))
            continue
        closing = re.fullmatch(r"end(?:\s+(\S+))?", line)
        if closing:
            if not frames:
                raise ValueError(f"{source.name}:{line_number}: unmatched end")
            _, opened_name = frames.pop()
            if closing[1] and closing[1] != opened_name:
                raise ValueError(f"{source.name}:{line_number}: mismatched section/namespace end")
            continue
        # Attributes may precede the declaration on the same line or their own line.
        while line.startswith("@["):
            depth, end = 1, 2
            while depth and end < len(line):
                depth += (line[end] == "[") - (line[end] == "]")
                end += 1
            if depth:
                raise ValueError(f"{source.name}:{line_number}: multiline attribute requires review")
            line = line[end:].lstrip()
        match = re.match(
            r"(?:(?:protected|noncomputable)\s+)*(lemma|theorem)\s+([^\s(:{\[]+)", line
        )
        if match:
            name = match[2]
            prefix = ".".join(name for kind, name in frames if kind == "namespace")
            if name.startswith("_root_."):
                full_name = name.removeprefix("_root_.")
            else:
                full_name = ".".join(filter(None, (prefix, name)))
            declarations.append({"name": full_name, "kind": match[1], "line": line_number})
    if frames:
        raise ValueError(f"{source.name}: unclosed section/namespace")
    token_count = len(re.findall(r"(?<![\w.])(?:lemma|theorem)(?![\w])", code))
    if token_count != len(declarations):
        raise ValueError(
            f"{source.name}: found {token_count} declaration keywords but parsed "
            f"{len(declarations)} names; refusing an incomplete audit"
        )
    if any(name.startswith("Official") for name in imports):
        raise ValueError(f"{source.name}: official task imports are outside this public audit")
    return declarations, imports


def dependency_order(modules: dict) -> list[str]:
    order, active, finished = [], set(), set()

    def visit(name: str) -> None:
        if name in active:
            raise ValueError(f"Local import cycle at {name}")
        if name in finished:
            return
        active.add(name)
        for dependency in modules[name]["imports"]:
            if dependency in modules:
                visit(dependency)
            elif not dependency.startswith(("Mathlib.", "Mathlib", "Lean.", "Std.", "Init.")):
                raise ValueError(f"Unlisted public dependency: {name} imports {dependency}")
        active.remove(name)
        finished.add(name)
        order.append(name)

    for name in modules:
        visit(name)
    return order


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--lean-binary", default=shutil.which("lean") or "lean")
    parser.add_argument("--dependency-root", type=Path,
                        help="Existing compatible Lake packages directory")
    parser.add_argument("--support-root", type=Path,
                        default=Path(__file__).resolve().parent.parent / "PC3084Lean")
    parser.add_argument("--build-root", type=Path,
                        help="Dedicated build/log directory (default: all_verification_build)")
    parser.add_argument("--timeout", type=float, default=300,
                        help="Maximum seconds for each compiler process (default: 300)")
    args = parser.parse_args()
    project = Path(__file__).resolve().parent
    support = args.support_root.resolve()
    build = (args.build_root or project / "all_verification_build").resolve()
    output, logs = build / "lib" / "lean", build / "logs"
    output.mkdir(parents=True, exist_ok=True)
    logs.mkdir(parents=True, exist_ok=True)
    receipt_path = project / "all_verification_receipt.json"
    receipt = {
        "schema_version": 1,
        "scope": "All named source lemmas/theorems in the public baseline and extension modules",
        "official_task_package_included": False,
        "official_comparator": False,
        "started_at_utc": datetime.now(timezone.utc).isoformat(),
        "threads": 1,
        "runner_sha256": sha256(Path(__file__)),
        "passed": False,
        "status": "running",
        "modules": [],
    }

    def save_receipt() -> None:
        receipt_path.write_text(json.dumps(receipt, indent=2) + "\n")

    try:
        modules = {}
        for scope, names, root in (("baseline", SUPPORT_MODULES, support),
                                   ("extension", EXTENSION_MODULES, project)):
            for name in names:
                source = root / f"{name}.lean"
                declarations, imports = declaration_inventory(source)
                modules[name] = {"source": source, "scope": scope,
                                 "source_sha256": sha256(source),
                                 "declarations": declarations, "imports": imports}
        order = dependency_order(modules)
        all_names = [d["name"] for name in order for d in modules[name]["declarations"]]
        if len(set(all_names)) != len(all_names):
            raise ValueError("Duplicate qualified declaration names")
        receipt["compilation_order"] = order
        receipt["source_snapshot"] = {
            name: {k: v for k, v in info.items() if k != "source"}
            for name, info in modules.items()
        }
        env = os.environ.copy()
        env["LEAN_NUM_THREADS"] = "1"
        paths = [str(output)]
        if args.dependency_root:
            dependencies = args.dependency_root.resolve()
            if not dependencies.is_dir():
                raise ValueError("--dependency-root is not an existing directory")
            libraries = sorted(dependencies.glob("*/.lake/build/lib/lean"))
            if not libraries:
                raise ValueError("No cached package libraries found under --dependency-root")
            paths.extend(map(str, libraries))
            mathlib = dependencies / "mathlib"
            commit = subprocess.run(["git", "-C", str(mathlib), "rev-parse", "HEAD"],
                                    capture_output=True, text=True)
            if commit.returncode == 0:
                receipt["mathlib_commit"] = commit.stdout.strip()
        elif env.get("LEAN_PATH"):
            paths.append(env["LEAN_PATH"])
        env["LEAN_PATH"] = os.pathsep.join(paths)
        lean = [args.lean_binary, "-j1"]
        receipt["lean_version"] = subprocess.check_output(
            [args.lean_binary, "--version"], env=env, text=True, timeout=args.timeout
        ).strip()
        save_receipt()

        def compile_source(source: Path, olean: Path | None, log: Path) -> dict:
            command = lean + (["-o", str(olean)] if olean else []) + [str(source)]
            start = time.monotonic()
            try:
                run = subprocess.run(command, cwd=source.parent, env=env, text=True,
                                     stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                     timeout=args.timeout)
                text, returncode = run.stdout, run.returncode
            except subprocess.TimeoutExpired as exc:
                text = exc.stdout or ""
                if isinstance(text, bytes):
                    text = text.decode(errors="replace")
                text += f"\nVerification runner: compiler timed out after {args.timeout}s.\n"
                returncode = 124
            log.write_text(text)
            result = {"exit_code": returncode,
                      "elapsed_seconds": round(time.monotonic() - start, 3),
                      "log_sha256": sha256(log)}
            if olean and returncode == 0:
                result["olean_sha256"] = sha256(olean)
            return result

        print(f"Rebuilding {len(order)} public modules; auditing {len(all_names)} named declarations.",
              flush=True)
        for name in order:
            info = modules[name]
            source = info["source"]
            if sha256(source) != info["source_sha256"]:
                raise ValueError(f"Source changed before compilation: {name}")
            print(f"Compiling {name} ...", flush=True)
            log = logs / f"{name}.log"
            result = compile_source(source, output / f"{name}.olean", log)
            result.update({"module": name, "scope": info["scope"],
                           "source_sha256": info["source_sha256"],
                           "named_declarations": len(info["declarations"]),
                           "log": f"<build>/logs/{name}.log"})
            receipt["modules"].append(result)
            save_receipt()
            print(f"{name}: exit {result['exit_code']} ({result['elapsed_seconds']}s)", flush=True)
            if result["exit_code"]:
                print(log.read_text(), flush=True)
                raise RuntimeError(f"Compilation failed: {name}")
            if sha256(source) != info["source_sha256"]:
                raise ValueError(f"Source changed during compilation: {name}")

        audit = project / "AllAxiomAudit.lean"
        audit.write_text("\n".join(f"import {name}" for name in order) + "\n\n" +
                         "\n".join(f"#print axioms {name}" for name in all_names) + "\n")
        audit_log = project / "AllAxiomAudit.log"
        print("Compiling AllAxiomAudit ...", flush=True)
        audit_result = compile_source(audit, output / "AllAxiomAudit.olean", audit_log)
        text = audit_log.read_text()
        audited = {}
        for name, ax in re.findall(r"'([^']+)' depends on axioms:\s*\[([^\]]*)\]", text):
            if name in audited:
                raise ValueError(f"Duplicate audit output for {name}")
            audited[name] = [item.strip() for item in ax.split(",") if item.strip()]
        for name in re.findall(r"'([^']+)' does not depend on any axioms", text):
            if name in audited:
                raise ValueError(f"Duplicate audit output for {name}")
            audited[name] = []
        forbidden = {name: ax for name, ax in audited.items() if not set(ax) <= ALLOWED_AXIOMS}
        missing = sorted(set(all_names) - set(audited))
        unexpected = sorted(set(audited) - set(all_names))
        audit_result.update({
            "source_sha256": sha256(audit), "log": "AllAxiomAudit.log",
            "requested_declarations": len(all_names), "audited_declarations": len(audited),
            "allowed_axioms": sorted(ALLOWED_AXIOMS), "declarations": audited,
            "forbidden_dependencies": forbidden, "missing_declarations": missing,
            "unexpected_declarations": unexpected,
        })
        receipt["axiom_audit"] = audit_result
        changed = [name for name, info in modules.items()
                   if sha256(info["source"]) != info["source_sha256"]]
        receipt["source_drift"] = changed
        receipt["counts"] = {
            scope: {"modules": sum(info["scope"] == scope for info in modules.values()),
                    "named_declarations": sum(len(info["declarations"])
                                              for info in modules.values() if info["scope"] == scope)}
            for scope in ("baseline", "extension")
        }
        receipt["passed"] = (audit_result["exit_code"] == 0 and not forbidden and
                             not missing and not unexpected and not changed)
        receipt["status"] = "passed" if receipt["passed"] else "failed"
        print(f"Axiom audit: {len(audited)}/{len(all_names)}; passed={receipt['passed']}", flush=True)
        if not receipt["passed"]:
            print(json.dumps({"forbidden": forbidden, "missing": missing,
                              "unexpected": unexpected, "source_drift": changed}, indent=2))
    except Exception as exc:
        receipt["status"] = "failed"
        receipt["error"] = f"{type(exc).__name__}: {exc}"
        print(receipt["error"], file=sys.stderr, flush=True)
    finally:
        receipt["finished_at_utc"] = datetime.now(timezone.utc).isoformat()
        save_receipt()
    return 0 if receipt["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
