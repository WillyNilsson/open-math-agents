#!/usr/bin/env python3
"""Fresh compilation and exhaustive named-declaration axiom audit of the kernel."""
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

ROOT = Path(__file__).resolve().parent
SOURCES = ['FourthKernelCurvature.lean', 'FourthKernel.lean']
STANDARD = {'propext', 'Classical.choice', 'Quot.sound'}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--lean-binary', type=Path, required=True)
    ap.add_argument('--mathlib-root', type=Path, required=True)
    ap.add_argument('--include', type=Path, action='append', required=True)
    ap.add_argument('--timeout', type=float, default=600)
    args = ap.parse_args()
    lean = args.lean_binary.resolve()
    mathlib = args.mathlib_root.resolve()
    includes = [p.resolve() for p in args.include]
    excluded = {ROOT, ROOT/'build/lib/lean', ROOT/'verified/lib/lean'}
    if excluded.intersection(includes):
        raise SystemExit('Do not supply this package or its output folders as import fallbacks')
    version = subprocess.check_output([str(lean), '--version'], text=True).strip()
    revision = subprocess.check_output(['git', '-C', str(mathlib), 'rev-parse', 'HEAD'],
                                       text=True).strip()
    if ('Lean (version 4.35.0,' not in version or
            revision != '56a005855ea17e0b0958f73ec801ae140b0a1679'):
        raise SystemExit(f'Wrong pinned toolchain: {version}; Mathlib {revision}')
    frozen = json.loads((ROOT/'source_manifest.json').read_text())['source_sha256']
    if set(frozen) != set(SOURCES):
        raise SystemExit('Manifest must contain exactly the proof-source allowlist')
    declarations = []
    hashes = {}
    for name in SOURCES:
        source = (ROOT/name).read_text()
        if sha(ROOT/name) != frozen[name]:
            raise SystemExit(f'Source hash mismatch: {name}')
        if re.search(r'\b(sorry|admit|axiom|native_decide)\b', source):
            raise SystemExit(f'Forbidden proof token in {name}')
        hashes[name] = sha(ROOT/name)
        for kind, declaration in re.findall(
                r'^(?:@\[[^\n]*\]\s*)*(theorem|lemma|def|abbrev|instance)\s+([A-Za-z0-9_]+)',
                source, re.MULTILINE):
            declarations.append({'name': 'ThermalOverlap.'+declaration,
                                 'kind': kind, 'source': name})
    if len({d['name'] for d in declarations}) != len(declarations):
        raise SystemExit('Duplicate declaration names')
    audit = ROOT/'FourthKernelAudit.lean'
    audit.write_text('import FourthKernel\n\n'+''.join(
        '#print axioms '+d['name']+'\n' for d in declarations))
    hashes[audit.name] = sha(audit)
    out = ROOT/'verified/lib/lean'
    if out.parent.parent.exists():
        shutil.rmtree(out.parent.parent)
    out.mkdir(parents=True)
    logs = ROOT/'verified/logs'
    logs.mkdir(parents=True)
    paths = [out, *includes, mathlib/'.lake/build/lib/lean']
    paths += sorted((mathlib/'.lake/packages').glob('*/.lake/build/lib/lean'))
    env = os.environ.copy()
    env['LEAN_PATH'] = os.pathsep.join(map(str, paths))
    env['LEAN_NUM_THREADS'] = '1'
    runs = []
    for name in [*SOURCES, audit.name]:
        started = time.monotonic()
        result = subprocess.run([str(lean), '-j1', '-o',
                                 str(out/Path(name).with_suffix('.olean')),
                                 str(ROOT/name)], cwd=ROOT, env=env, text=True,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                timeout=args.timeout)
        log = logs/Path(name).with_suffix('.log')
        log.write_text(result.stdout)
        runs.append({'source': name, 'exit_code': result.returncode,
                     'seconds': round(time.monotonic()-started, 3),
                     'warnings': result.stdout.count('warning:'),
                     'log': str(log.relative_to(ROOT)), 'log_sha256': sha(log)})
        print(f'{name}: {"PASS" if result.returncode == 0 else "FAIL"}', flush=True)
        if result.returncode:
            print(result.stdout, flush=True)
            break
    axioms = {}
    if len(runs) == 3 and runs[-1]['exit_code'] == 0:
        text = (logs/'FourthKernelAudit.log').read_text()
        for name, body in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", text):
            axioms[name] = [v.strip() for v in body.split(',') if v.strip()]
        for name in re.findall(r"'([^']+)' does not depend on any axioms", text):
            axioms[name] = []
    missing = [d['name'] for d in declarations if d['name'] not in axioms]
    unexpected = {name: sorted(set(values)-STANDARD) for name, values in axioms.items()
                  if set(values)-STANDARD}
    unchanged = all(sha(ROOT/name) == value for name, value in hashes.items())
    passed = (len(runs) == 3 and all(r['exit_code'] == 0 for r in runs)
              and not missing and not unexpected and unchanged)
    receipt = {'passed': passed, 'lean_version': version, 'mathlib_commit': revision,
               'fresh_build_of_both_new_modules': True, 'threads': 1,
               'manifest_sha256': sha(ROOT/'source_manifest.json'),
               'source_unchanged': unchanged, 'source_sha256': hashes,
               'declaration_count': len(declarations), 'declarations': declarations,
               'axioms': axioms, 'missing_audits': missing, 'unexpected_axioms': unexpected,
               'runs': runs,
               'dependency_oleans': {str(p): sha(p) for folder in includes
                                     for p in sorted(folder.glob('*.olean'))}}
    (ROOT/'kernel_verification.json').write_text(json.dumps(receipt, indent=2)+'\n')
    print(f'Audit: {len(axioms)}/{len(declarations)}; {"PASS" if passed else "FAIL"}', flush=True)
    return 0 if passed else 1


if __name__ == '__main__':
    raise SystemExit(main())
