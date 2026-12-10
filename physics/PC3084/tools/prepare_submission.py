#!/usr/bin/env python3
"""Assemble a standalone PC-003084 Solution from verified source modules.

This is a source generator, not a proof checker. It never runs the comparator.
The original task interface is restricted; provide your own authorized copy via
--challenge. The generated Solution.lean is for your own permitted local use and
must not be committed or redistributed with the public source modules.
It reads the task supplied by the user, retains its functional definitions, omits
both original target proof placeholders, and flattens only our selected dependency
closure. Every file body is enclosed in an anonymous section to preserve its
original command-level namespace/open/scope/options isolation.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re
import sys

BASE = Path(__file__).resolve().parent.parent
DEFAULT_ROOTS = [BASE]
EXTERNAL_PREFIXES = ("Mathlib", "Init", "Lean", "Std", "Physlib", "PhyslibAlpha", "QuantumInfo")
TARGET = "PC003084.thermalChaosCounterexample"
EXPECTED_CHALLENGE_SHA256 = "662ddb6ba53852c920451ce0edf77e4868065f08fdd241845d5595357255dd73"


def digest(text: str) -> str:
    return hashlib.sha256(text.encode()).hexdigest()


def mask_comments_and_strings(text: str) -> str:
    """Preserve positions/newlines while masking nested Lean comments and strings."""
    out = list(text)
    i, depth = 0, 0
    while i < len(text):
        if depth:
            if text[i:i+2] == "/-":
                out[i:i+2] = "  "; depth += 1; i += 2
            elif text[i:i+2] == "-/":
                out[i:i+2] = "  "; depth -= 1; i += 2
            else:
                if text[i] != "\n": out[i] = " "
                i += 1
        elif text[i:i+2] == "/-":
            out[i:i+2] = "  "; depth = 1; i += 2
        elif text[i:i+2] == "--":
            j = text.find("\n", i)
            if j < 0: j = len(text)
            out[i:j] = " " * (j-i); i = j
        elif text[i] == '"':
            out[i] = " "; i += 1
            while i < len(text):
                c = text[i]
                if c != "\n": out[i] = " "
                i += 1
                if c == "\\" and i < len(text):
                    if text[i] != "\n": out[i] = " "
                    i += 1
                elif c == '"':
                    break
        else:
            i += 1
    if depth:
        raise ValueError("unterminated block comment")
    return "".join(out)


def parse_module(text: str) -> tuple[list[str], str]:
    """Collect imports and remove import/#print-axiom commands from the body."""
    mask = mask_comments_and_strings(text)
    imports: list[str] = []
    body = list(text)
    pattern = r"(?m)^[ \t]*(?:public[ \t]+)?import[ \t]+([^\n]+)$"
    for match in re.finditer(pattern, mask):
        names = match.group(1).split()
        for name in names:
            if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_'.]*", name):
                raise ValueError(f"unsupported import syntax: {name!r}")
            imports.append(name)
        body[match.start():match.end()] = " " * (match.end()-match.start())
    for match in re.finditer(r"(?m)^[ \t]*#print[ \t]+axioms[^\n]*$", mask):
        body[match.start():match.end()] = " " * (match.end()-match.start())
    return imports, "".join(body).strip() + "\n"


def check_source(text: str, label: str, allow_challenge_import: bool = False) -> None:
    code = mask_comments_and_strings(text)
    forbidden = {
        r"\b(?:sorry|admit|sorryAx|axiom|unsafe|native_decide|run_tac)\b": "untrusted/unfinished proof construct",
        r"\bdebug\.skipKernelTC\b": "kernel-check bypass option",
        r"\bLean\.Elab\.Command\b|\belab_rules\b|\bmacro_rules\b": "custom command elaborator or macro",
        r"@\[\s*(?:implemented_by|extern|command_elab)\b": "external/custom command implementation",
        r"(?m)^\s*(?:public\s+)?module\b": "unsupported module-system header for flattening",
        r"(?m)^\s*#(?:eval|run)\b": "executable command",
    }
    if not allow_challenge_import:
        forbidden[r"\bimport\s+Challenge\b"] = "Challenge import"
    for pattern, reason in forbidden.items():
        m = re.search(pattern, code)
        if m:
            line = code.count("\n", 0, m.start()) + 1
            raise ValueError(f"{label}:{line}: {reason}: {m.group()}")


def task_definitions(challenge: Path) -> tuple[list[str], str, str, dict]:
    text = challenge.read_text(encoding="utf-8")
    mask = mask_comments_and_strings(text)
    marker = re.search(r"(?m)^theorem\s+thermalChaosBound\b", mask)
    target = re.search(r"(?m)^theorem\s+thermalChaosCounterexample\b", mask)
    if marker is None or target is None or marker.start() >= target.start():
        raise ValueError("expected official target declarations not found in supplied task")
    prefix = text[:marker.start()]
    imports, body = parse_module(prefix)
    # The supplied prefix opens the PC003084 namespace and one noncomputable section.
    if not re.search(r"(?m)^namespace PC003084\s*$", mask_comments_and_strings(body)):
        raise ValueError("unexpected official namespace")
    if not re.search(r"(?m)^noncomputable section\s*$", mask_comments_and_strings(body)):
        raise ValueError("unexpected official section structure")
    body = body.rstrip() + "\n\nend\nend PC003084\n"
    check_source(body, "official definitions")
    target_tail = text[target.start():]
    assignment = re.search(r":=\s*by\b", mask_comments_and_strings(target_tail))
    if assignment is None:
        raise ValueError("counterexample target signature has unexpected format")
    signature = target_tail[:assignment.start()].rstrip()
    check_source(signature, "official target signature")
    metadata = {
        "task_source_sha256": digest(text),
        "definitions_prefix_sha256": digest(prefix),
        "target_signature_sha256": digest(signature),
        "original_target_proof_bodies_included": False,
    }
    return imports, body, signature, metadata


class Graph:
    def __init__(self, roots: list[Path]):
        self.roots = roots
        self.order: list[tuple[str, Path, str]] = []
        self.external: list[str] = []
        self.seen: set[str] = set()
        self.active: set[str] = set()

    def local_path(self, name: str) -> Path | None:
        rel = Path(*name.split(".")).with_suffix(".lean")
        for root in self.roots:
            p = root / rel
            if p.is_file(): return p
        return None

    def visit(self, name: str) -> None:
        if name == "Challenge": return
        if name in self.seen: return
        if name in self.active: raise ValueError(f"cyclic local module import: {name}")
        p = self.local_path(name)
        if p is None:
            if any(name == pre or name.startswith(pre + ".") for pre in EXTERNAL_PREFIXES):
                if name not in self.external: self.external.append(name)
                self.seen.add(name)
                return
            raise ValueError(f"local dependency source not found: {name}")
        raw = p.read_text(encoding="utf-8")
        check_source(raw, str(p), allow_challenge_import=True)
        imports, body = parse_module(raw)
        self.active.add(name)
        for dependency in imports: self.visit(dependency)
        self.active.remove(name)
        self.seen.add(name)
        self.order.append((name, p, body))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--entry", default="FullCounterexample", help="local module whose dependency closure to flatten")
    parser.add_argument("--proof-name", default="PC3084.FullCounterexample.counterexample", help="fully qualified, completed local proof of the exact counterexample proposition")
    parser.add_argument("--challenge", type=Path, required=True, help="authorized local copy of the supplied Challenge.lean; never downloaded or redistributed by this script")
    parser.add_argument("--allow-other-challenge", action="store_true", help="explicitly allow a different task-source hash; canonical verification records then do not apply")
    parser.add_argument("--source-root", type=Path, action="append")
    parser.add_argument("--output", type=Path, default=BASE / "submission/Solution.lean")
    parser.add_argument("--plan", action="store_true", help="audit sources and list closure without writing a solution")
    args = parser.parse_args()
    challenge_sha = hashlib.sha256(args.challenge.read_bytes()).hexdigest()
    if challenge_sha != EXPECTED_CHALLENGE_SHA256 and not args.allow_other_challenge:
        raise ValueError("task source hash differs from the verified revision: " + challenge_sha +
                         "; use the recorded authorized task revision, or explicitly pass --allow-other-challenge and independently review/recheck the changed interface")
    graph = Graph(args.source_root or DEFAULT_ROOTS)
    graph.visit(args.entry)
    task_imports, definitions, target_signature, task_meta = task_definitions(args.challenge)
    manifest = {
        "purpose": "Source assembly only; no compilation or checker invocation",
        "target": TARGET,
        "proof_name": args.proof_name,
        "matches_verified_challenge_hash": challenge_sha == EXPECTED_CHALLENGE_SHA256,
        "source_modules": [
            {"module": name, "source_file": p.name, "source_sha256": digest(p.read_text(encoding="utf-8"))}
            for name, p, body in graph.order
        ],
        **task_meta,
    }
    if args.plan:
        print(json.dumps(manifest, indent=2))
        return 0
    if not args.proof_name or not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_'.]*", args.proof_name):
        raise ValueError("provide --proof-name for the completed local counterexample theorem")
    if args.proof_name in (TARGET, "PC003084.thermalChaosBound"):
        raise ValueError("local proof must have a distinct name from the task's original targets")
    combined_code = "\n".join(mask_comments_and_strings(body) for _, _, body in graph.order)
    if re.search(r"\b(?:PC003084\.)?thermalChaos(?:Bound|Counterexample)\b", combined_code):
        raise ValueError("a helper source refers to or redeclares an original target")
    leaf = args.proof_name.rsplit(".", 1)[-1]
    if not re.search(r"\b(?:theorem|lemma)\s+(?:" + re.escape(args.proof_name) + "|" + re.escape(leaf) + r")\b", combined_code):
        raise ValueError("the requested proof theorem was not found in the selected source closure")
    imports = list(dict.fromkeys(task_imports + graph.external))
    if "Mathlib" in imports:
        imports = [name for name in imports if not name.startswith("Mathlib.")]
    pieces = ["\n".join("import " + name for name in imports) + "\n\n"]
    pieces.append("/- Standalone PC-003084 candidate. Functional definitions follow the supplied\n"
                  "registered interface as required by its submission format. Original target\n"
                  "proof placeholders and the private checker package are not included. -/\n\n")
    pieces.append("section\n" + definitions + "end\n\n")
    for name, p, body in graph.order:
        pieces.append("/- Source module: " + name + ".lean -/\nsection\n" + body + "end\n\n")
    pieces.append("namespace PC003084\n\n" + target_signature + " := by\n  exact " + args.proof_name + "\n\nend PC003084\n\n")
    pieces.append("#print axioms " + TARGET + "\n")
    solution = "".join(pieces)
    check_source(solution, "assembled Solution.lean")
    if len(solution.encode()) > 2_000_000:
        raise ValueError("assembled source exceeds the registered 2,000,000-byte limit")
    manifest["solution_sha256"] = digest(solution)
    manifest["solution_bytes"] = len(solution.encode())
    manifest["official_target_checked"] = False
    manifest["hosted_verdict"] = False
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(solution, encoding="utf-8")
    manifest_path = args.output.with_name("assembly_manifest.json")
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"solution": str(args.output), "manifest": str(manifest_path), "bytes": len(solution.encode()), "modules": len(graph.order)}, indent=2))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (ValueError, OSError) as exc:
        print("assembly failed: " + str(exc), file=sys.stderr)
        raise SystemExit(1)
