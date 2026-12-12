#!/usr/bin/env python3
"""Compile an exhaustive public-theorem axiom audit and fail closed.

All modules use the single namespace FiniteSwap. The audit derives its list
from the source rather than maintaining a hand-selected theorem list.
"""
from pathlib import Path
import hashlib
import json
import os
import re
import subprocess

ROOT = Path(__file__).resolve().parent
os.chdir(ROOT)
EVIDENCE = ROOT / 'evidence'
EVIDENCE.mkdir(exist_ok=True)


def without_comments(source):
    out = []
    i = 0
    depth = 0
    while i < len(source):
        if depth:
            if source.startswith('/-', i):
                depth += 1
                i += 2
            elif source.startswith('-/', i):
                depth -= 1
                i += 2
            else:
                out.append('\n' if source[i] == '\n' else ' ')
                i += 1
        elif source.startswith('/-', i):
            depth = 1
            i += 2
        elif source.startswith('--', i):
            end = source.find('\n', i)
            i = len(source) if end < 0 else end
        else:
            out.append(source[i])
            i += 1
    assert depth == 0, 'Unterminated block comment'
    return ''.join(out)


sources = sorted((ROOT / 'FiniteSwap').glob('*.lean'))
assert sources, 'No formal modules found'
declared = set()
for path in sources:
    text = without_comments(path.read_text())
    assert re.findall(r'^namespace\s+(\S+)', text, re.M) == ['FiniteSwap'], path
    assert not re.search(r'\b(sorry|admit|axiom|unsafe|native_decide)\b', text), path
    assert not re.search(r'^\s*(opaque|constant|private\s+(theorem|lemma))\b', text, re.M), path
    names = re.findall(r"^(?:theorem|lemma)\s+([\w.']+)", text, re.M)
    assert names, f'No audited declarations in {path}'
    all_named = re.findall(r"\b(?:theorem|lemma)\s+([\w.']+)", text)
    assert sorted(all_named) == sorted(names), f'Unaudited declaration syntax in {path}'
    for name in names:
        full = 'FiniteSwap.' + name
        assert full not in declared, f'Duplicate theorem {full}'
        declared.add(full)

audit = ROOT / 'AxiomAudit.lean'
audit.write_text('import FiniteSwap\n\n' + ''.join(
    '#print axioms ' + name + '\n' for name in sorted(declared)
))
proc = subprocess.run(['lake', 'env', 'lean', str(audit)], text=True,
                      stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
(EVIDENCE / 'axioms.log').write_text(proc.stdout)
print(proc.stdout, end='')
if proc.returncode:
    raise SystemExit(proc.returncode)
found = {}
for name, axioms in re.findall(r"'([^']+)' depends on axioms: \[(.*?)\]", proc.stdout, re.S):
    found[name] = set(filter(None, (x.strip() for x in axioms.split(','))))
for name in re.findall(r"'([^']+)' does not depend on any axioms", proc.stdout):
    found[name] = set()
assert set(found) == declared, (declared - set(found), set(found) - declared)
allowed = {'propext', 'Classical.choice', 'Quot.sound'}
assert all(a <= allowed for a in found.values()), found
tracked = sources + [ROOT / x for x in (
    'FiniteSwap.lean', 'lean-toolchain', 'lakefile.toml',
    'lake-manifest.json', 'audit_lean.py', 'AxiomAudit.lean')]
report = {
    'commit': os.getenv('GITHUB_SHA', 'local'),
    'run_id': os.getenv('GITHUB_RUN_ID'),
    'status': 'compiled_and_axiom_audited',
    'scope': ('Actual finite averaged-count and reservoir-plus-swap generator '
              'flows and normalized improper correlation integrals, plus actual '
              'full-East geometric count IAT bounds, rate monotonicity and convexity, '
              'fixed-size fast-swap limit and C/epsilon error, fixed-size dilute limit '
              'and exact density supremum with explicit O(c) error envelope, derived '
              'through explicit equilibrium laws, Dirichlet forms, Poisson '
              'solutions and a finite-dimensional spectral integral theorem; '
              'also variational/comparison identities and the earlier local '
              'and weighted-row results. Also the actual integer-lattice protected-marker '
              'recursion, two-buffer isolation, causal truncation and arbitrary-cutoff '
              'pivotal seed barrier, actual finite-cylinder Bernoulli pivotal probability, '
              'canonical window equivalence, and actual product-law density derivatives, '
              'count covariance and signed/absolute influence identities. Full process averaging, the full '
              'East-plus-swap crossover, factorial certificate count, renewal, '
              'finite witness covariance and energy estimates, block comparisons, bulk passage and '
              'uniform corrector estimates remain written proofs.'),
    'audited_theorems': {n: sorted(a) for n, a in sorted(found.items())},
    'allowed_standard_axioms': sorted(allowed),
    'sha256': {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
               for p in tracked},
}
(EVIDENCE / 'lean-verification.json').write_text(json.dumps(report, indent=2) + '\n')
print('PASS:', len(found), 'scoped Lean theorems; no nonstandard axioms.')
