#!/usr/bin/env python3
"""Fresh, manifest-locked Lean build and exhaustive standard-axiom audit.

All runtime and dependency locations must be supplied explicitly. The source
folder and previous local build outputs cannot be fallback import paths.
"""
from __future__ import annotations
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time

SOURCES = [
    "AffinityStrict.lean",
    "TwoAtomAlgebra.lean",
    "AffinityRange.lean",
    "ScalarAffinityEnvelope.lean",
]
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
LEAN_VERSION = "4.35.0"
MATHLIB_COMMIT = "56a005855ea17e0b0958f73ec801ae140b0a1679"


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--lean-binary", type=Path, required=True)
    ap.add_argument("--mathlib-root", type=Path, required=True)
    ap.add_argument("--include", type=Path, action="append", required=True)
    ap.add_argument("--timeout", type=float, default=600)
    args = ap.parse_args()
    root = Path(__file__).resolve().parent
    lean = args.lean_binary.resolve()
    mathlib = args.mathlib_root.resolve()
    version = subprocess.check_output([str(lean), "--version"], text=True).strip()
    revision = subprocess.check_output(
        ["git", "-C", str(mathlib), "rev-parse", "HEAD"], text=True).strip()
    if f"Lean (version {LEAN_VERSION}," not in version or revision != MATHLIB_COMMIT:
        raise SystemExit(f"Wrong toolchain: {version}; Mathlib {revision}")
    frozen = json.loads((root / "source_manifest.json").read_text())["source_sha256"]
    if set(frozen) != set(SOURCES):
        raise SystemExit("Manifest does not exactly match the proof-source allowlist")
    declarations = []
    for name in SOURCES:
        path = root / name
        if sha(path) != frozen[name]:
            raise SystemExit(f"Source hash mismatch: {name}")
        source = path.read_text()
        if re.search(r"\b(sorry|admit|axiom|native_decide)\b", source):
            raise SystemExit(f"Forbidden proof token in {name}")
        namespace = ""
        for line in source.splitlines():
            ns = re.match(r"^namespace\s+([A-Za-z0-9_]+)", line)
            if ns:
                namespace = ns.group(1)
            found = re.match(
                r"^(?:@\[[^\n]*\]\s*)*(?:local\s+)?"
                r"(theorem|lemma|def|abbrev|instance)\s+([A-Za-z0-9_]+)", line)
            if found:
                if namespace != "ThermalAffinityRange":
                    raise SystemExit("Unknown declaration namespace")
                kind, declaration = found.groups()
                declarations.append({
                    "name": namespace + "." + declaration,
                    "kind": kind, "source": name})
    if len({d["name"] for d in declarations}) != len(declarations):
        raise SystemExit("Duplicate declaration names")
    audit = root / "ScalarRangeAxiomAudit.lean"
    audit.write_text(
        "import ScalarAffinityEnvelope\n\n" +
        "\n".join("#print axioms " + d["name"] for d in declarations) + "\n")
    source_hashes = {**frozen, audit.name: sha(audit)}
    includes = [p.resolve() for p in args.include]
    forbidden = {root, root / "build/lib/lean", root / "verified/lib/lean"}
    if any(p in forbidden for p in includes):
        raise SystemExit("Do not add this package or old outputs as an import fallback")
    build = root / "verified"
    if build.exists():
        shutil.rmtree(build)
    library = build / "lib/lean"
    library.mkdir(parents=True)
    logs = build / "logs"
    logs.mkdir()
    paths = [library, *includes, mathlib / ".lake/build/lib/lean"]
    paths.extend(sorted((mathlib / ".lake/packages").glob("*/.lake/build/lib/lean")))
    env = os.environ.copy()
    env["LEAN_NUM_THREADS"] = "1"
    env["LEAN_PATH"] = os.pathsep.join(map(str, paths))
    env["PATH"] = str(lean.parent) + os.pathsep + env["PATH"]
    runs = []
    for name in [*SOURCES, audit.name]:
        source = root / name
        log = logs / source.with_suffix(".log").name
        output = library / source.with_suffix(".olean").name
        start = time.monotonic()
        timed_out = False
        try:
            run = subprocess.run(
                [str(lean), "-j1", "-o", str(output), str(source)],
                cwd=root, env=env, text=True, stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT, timeout=args.timeout)
            code, content = run.returncode, run.stdout
        except subprocess.TimeoutExpired as err:
            timed_out = True
            code = 124
            content = err.stdout or ""
            if isinstance(content, bytes):
                content = content.decode(errors="replace")
            content += f"\nVerifier timeout after {args.timeout} seconds.\n"
        log.write_text(content)
        rec = {
            "source": name, "exit_code": code, "timed_out": timed_out,
            "seconds": round(time.monotonic() - start, 3),
            "log": str(log.relative_to(root)), "log_sha256": sha(log),
            "warnings": content.count("warning:"),
        }
        if code == 0:
            rec["olean_sha256"] = sha(output)
        runs.append(rec)
        print(f'{name}: {"PASS" if code == 0 else "FAIL"}', flush=True)
        if code:
            print(content, flush=True)
            break
    axioms = {}
    if len(runs) == len(SOURCES) + 1 and runs[-1]["exit_code"] == 0:
        content = (logs / "ScalarRangeAxiomAudit.log").read_text()
        for name, body in re.findall(
                r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", content):
            axioms[name] = [x.strip() for x in body.split(",") if x.strip()]
        for name in re.findall(r"'([^']+)' does not depend on any axioms", content):
            axioms[name] = []
    missing = [d["name"] for d in declarations if d["name"] not in axioms]
    unexpected = {
        name: sorted(set(values) - ALLOWED)
        for name, values in axioms.items() if set(values) - ALLOWED
    }
    unchanged = all(sha(root / name) == digest for name, digest in source_hashes.items())
    passed = (
        len(runs) == len(SOURCES) + 1
        and all(r["exit_code"] == 0 and r["warnings"] == 0 for r in runs)
        and not missing and not unexpected and unchanged
    )
    receipt = {
        "passed": passed, "lean_version": version, "mathlib_commit": revision,
        "threads": 1, "source_sha256": source_hashes, "source_unchanged": unchanged,
        "source_manifest_sha256": sha(root / "source_manifest.json"),
        "verifier_sha256": sha(Path(__file__)),
        "fresh_build": True, "source_token_scan": True,
        "no_source_folder_fallback": True,
        "runs": runs, "declarations": declarations,
        "declaration_count": len(declarations), "axioms": axioms,
        "missing_audits": missing, "unexpected_axioms": unexpected,
        "dependency_oleans": {
            str(p): sha(p) for folder in includes for p in sorted(folder.glob("*.olean"))
        },
    }
    (root / "scalar_range_verification.json").write_text(json.dumps(receipt, indent=2) + "\n")
    print(f'Audit: {len(axioms)}/{len(declarations)}; {"PASS" if passed else "FAIL"}')
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
