#!/usr/bin/env python3
"""Compile the scalar continuation and audit every named theorem.

Example:
  python3 verify_lean.py --lean /path/to/lean \
    --dependency-root /path/to/PhysLean/.lake/packages \
    --support-root /path/to/pinned-package/PC3084Lean

The support source is the public TransferWindow.lean from original commit
59ac4e4084cba843a5591224c73bc580f4380b82. No gated task files are used.
"""
from __future__ import annotations
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import time

EXPECTED_SUPPORT = '7bf5b38af9ed9d1b817fd8e0346f6a96c957d9643436bb1904181dfc58c3b3a4'
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean', required=True)
    parser.add_argument('--dependency-root', type=Path, required=True)
    parser.add_argument('--support-root', type=Path, required=True)
    args = parser.parse_args()
    root = Path(__file__).resolve().parent
    support = args.support_root.resolve() / 'TransferWindow.lean'
    if sha(support) != EXPECTED_SUPPORT:
        raise SystemExit('Support source differs from the pinned public proof.')
    build = root / 'build'
    build.mkdir(exist_ok=True)
    env = dict(os.environ, LEAN_NUM_THREADS='1')
    env['LEAN_PATH'] = ':'.join(str(p) for p in
        [build, *sorted(args.dependency_root.resolve().glob('*/.lake/build/lib/lean'))])
    receipt = {'scope': 'Public scalar tangent-window estimates only',
               'lean_version': '4.35.0', 'mathlib_commit': '56a005855ea17e0b0958f73ec801ae140b0a1679',
               'threads': 1, 'official_comparator': False, 'modules': [], 'passed': False}
    for source in [support, root / 'TangentWindow.lean']:
        start = time.monotonic()
        proc = subprocess.run([args.lean, '-j1', '-o', str(build / f'{source.stem}.olean'), str(source)],
                              cwd=source.parent, env=env, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, text=True, timeout=300)
        log = build / f'{source.stem}.log'
        log.write_text(proc.stdout)
        item = {'module': source.stem, 'exit_code': proc.returncode,
                'seconds': round(time.monotonic() - start, 3),
                'source_sha256': sha(source), 'log_sha256': sha(log)}
        receipt['modules'].append(item)
        if proc.returncode:
            (root / 'rebuild_receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
            raise SystemExit(proc.stdout)
        if source.stem == 'TangentWindow':
            names = re.findall(r'^theorem (\w+)', source.read_text(), re.M)
            axioms = {name: sorted(a.strip() for a in raw.split(',') if a.strip())
                      for name, raw in re.findall(r"'([^']+)' depends on axioms: \[(.*?)\]", proc.stdout, re.S)}
            expected = {'PC3084.TangentWindow.' + name for name in names}
            item['axiom_audit'] = axioms
            item['audit_passed'] = set(axioms) == expected and all(set(x) <= ALLOWED for x in axioms.values())
            if not item['audit_passed']:
                raise SystemExit('Incomplete or unexpected axiom audit.')
    receipt['passed'] = True
    (root / 'rebuild_receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    print(json.dumps(receipt, indent=2))

if __name__ == '__main__':
    main()
