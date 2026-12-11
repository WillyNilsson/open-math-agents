#!/usr/bin/env python3
"""Fail-closed audit of every theorem declared in the five scoped Lean modules."""
import hashlib
import json
import os
import re
import subprocess
from pathlib import Path

evidence = Path('evidence')
evidence.mkdir(exist_ok=True)
sources = [Path('FCCFinite.lean'), Path('FCCBounds.lean'), Path('FCCGramBridge.lean'), Path('FCCRealBridge.lean'), Path('FCCCellWeights.lean')]
declared = {'PC6135.' + n for p in sources for n in re.findall(r'^theorem (\w+)', p.read_text(), re.M)}
wanted = set(re.findall(r'^#print axioms (\S+)\s*$', Path('AxiomAudit.lean').read_text(), re.M))
assert declared == wanted, (declared-wanted, wanted-declared)
proc = subprocess.run(['lake', 'env', 'lean', 'AxiomAudit.lean'], text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
(evidence/'axioms.log').write_text(proc.stdout)
print(proc.stdout, end='')
if proc.returncode:
    raise SystemExit(proc.returncode)
found = {}
for line in proc.stdout.splitlines():
    match = re.search(r"'([^']+)' depends on axioms: \[(.*?)\]", line)
    if match:
        found[match[1]] = set(filter(None, (s.strip() for s in match[2].split(','))))
    else:
        match = re.search(r"'([^']+)' does not depend on any axioms", line)
        if match:
            found[match[1]] = set()
assert set(found) == wanted, (wanted-set(found), set(found)-wanted)
allowed = {'propext', 'Classical.choice', 'Quot.sound'}
assert all(a <= allowed for a in found.values()), found
report = {
    'commit': os.getenv('GITHUB_SHA', 'local'),
    'run_id': os.getenv('GITHUB_RUN_ID'),
    'status': 'compiled_and_axiom_audited',
    'scope': 'Finite geometry, real-root Gram bridge, weighted-cell identities and conditional algebraic lemmas; not full crystallization theorem.',
    'audited_theorems': {n: sorted(a) for n,a in sorted(found.items())},
    'sha256': {str(p): hashlib.sha256(p.read_bytes()).hexdigest() for p in sources},
}
(evidence/'lean-verification.json').write_text(json.dumps(report, indent=2)+'\n')
print('PASS:', len(found), 'scoped Lean theorems; no nonstandard axioms.')
