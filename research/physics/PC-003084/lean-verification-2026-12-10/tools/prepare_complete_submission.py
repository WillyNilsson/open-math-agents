#!/usr/bin/env python3
"""Privately assemble PC-003084 with unchanged official definitions.

Usage: script WORKSPACE ORIGINAL_CHALLENGE DESTINATION

Only dependency-reachable local modules are included, in topological order.
Each source body is enclosed in its own Lean section so that local open scopes,
attributes and options do not leak across former module boundaries. Imports
are moved to the top without changing their order. The exact registered target
header is read from the authorized original Challenge.lean and receives only
the proved complete_counterexample term. The unused universal target is absent.

The resulting Solution.lean contains gated task definitions and must remain
private unless task distribution terms independently permit its release. This
script itself contains none of those definitions.
"""

import hashlib
import json
from pathlib import Path
import re
import sys

workspace, challenge_path, destination = [Path(p).resolve() for p in sys.argv[1:]]
roots = [workspace / "official_interface", workspace / "PC3084Extension",
         workspace / "PC3084Lean"]
challenge = challenge_path.read_text()
definitions_path = roots[0] / "OfficialDefinitions.lean"
original_prefix = challenge.split("\ntheorem thermalChaosBound", 1)[0].strip()
if not definitions_path.exists():
    definitions_path.parent.mkdir(parents=True, exist_ok=True)
    definitions_path.write_text(original_prefix + "\n\nend\nend PC003084\n")
definitions = definitions_path.read_text()
private_prefix = re.sub(r"\s*end\s+end PC003084\s*$", "", definitions).strip()
assert private_prefix == original_prefix, "Official definitions differ from original challenge prefix"
target_match = re.search(r"(theorem thermalChaosCounterexample\s*:[\s\S]*?)\s*:= by", challenge)
assert target_match, "Original target header not found"
target_header = target_match.group(1)

def sha256(data):
    return hashlib.sha256(data).hexdigest()

def resolve(module):
    relative = Path(*module.split(".")).with_suffix(".lean")
    matches = [root / relative for root in roots if (root / relative).is_file()]
    assert len(matches) <= 1, f"Ambiguous local module {module}"
    return matches[0] if matches else None

ordered, visiting, visited = [], set(), set()

def visit(module):
    if module in visited:
        return
    assert module not in visiting, f"Import cycle involving {module}"
    source = resolve(module)
    assert source, f"Missing local entry {module}"
    visiting.add(module)
    for imported in re.findall(r"^import\s+([^\s]+)\s*$", source.read_text(), re.M):
        if resolve(imported):
            visit(imported)
    visiting.remove(module)
    visited.add(module)
    ordered.append((module, source))

visit("OfficialFamily")
assert "OfficialDefinitions" in visited
assert "EngineeredChain" in visited
assert "OfficialLocality" in visited
ordered.sort(key=lambda pair: pair[0] != "OfficialDefinitions")
imports, bodies, records = [], [], []
for index, (module, source) in enumerate(ordered):
    raw = source.read_bytes()
    content = raw.decode()
    assert "theorem thermalChaosCounterexample" not in content
    assert "theorem complete_counterexample" in content or module != "OfficialFamily"
    body = []
    for line in content.splitlines():
        imported = re.fullmatch(r"import\s+([^\s]+)\s*", line)
        if imported:
            name = imported.group(1)
            if name in visited:
                continue
            assert name != "Challenge", "Importing challenge would import unproved placeholders"
            assert not resolve(name), f"Local import missed by dependency traversal: {name}"
            if line not in imports:
                imports.append(line)
        else:
            body.append(line)
    body = "\n".join(body)
    bodies.append(f"/- Source module: {module}; individual scope preserved. -/\n"
                  f"section PC3084BundleModule{index}\n{body}\n"
                  f"end PC3084BundleModule{index}\n")
    records.append({"module": module, "path": str(source), "sha256": sha256(raw),
                    "bytes": len(raw)})

alias = ("namespace PC003084\n\nnoncomputable section\n\n" + target_header +
         " := by\n  exact PC3084.OfficialFamily.complete_counterexample\n\n"
         "#print axioms thermalChaosCounterexample\n\nend\nend PC003084\n")
combined = "\n".join(imports) + "\n\n" + "\n\n".join(bodies) + "\n\n" + alias
code = re.sub(r"/-[\s\S]*?-/", " ", combined)
code = re.sub(r"--[^\n]*", " ", code)
for pattern in [r"\bsorry\b", r"\badmit\b", r"^\s*axiom\s", r"\bnative_decide\b",
                r"debug\.skipKernelTC", r"\bimport\s+Challenge\b"]:
    assert not re.search(pattern, code, re.M), f"Disallowed source construct: {pattern}"
assert len(combined.encode()) <= 2_000_000
destination.mkdir(parents=True, exist_ok=True)
(destination / "Solution.lean").write_text(combined)
receipt = {
    "scope": "Complete proved counterexample target; exact official definitions; unused universal target omitted",
    "privacy": "Contains gated task definitions; keep Solution.lean private",
    "original_challenge_sha256": sha256(challenge_path.read_bytes()),
    "official_definitions_exact_source_prefix": True,
    "official_target_header_sha256": sha256(target_header.encode()),
    "sources_in_dependency_order": records,
    "combined_solution_sha256": sha256(combined.encode()),
    "combined_solution_bytes": len(combined.encode()),
    "target": "PC003084.thermalChaosCounterexample",
    "unused_target": "PC003084.thermalChaosBound is deliberately absent",
    "proof_term": "PC3084.OfficialFamily.complete_counterexample",
}
(destination / "input_receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
print(json.dumps(receipt, indent=2))
