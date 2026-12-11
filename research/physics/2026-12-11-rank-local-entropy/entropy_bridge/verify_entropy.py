#!/usr/bin/env python3
"""Rebuild the four frozen entropy modules and audit every named declaration.

Usage: python3 verify_entropy.py --lean-binary /path/to/lean --mathlib-root /path/to/mathlib
No earlier project modules or precompiled project artifacts are required.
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

SOURCES = ['SpectralCounting.lean', 'RenyiCounting.lean', 'FiniteSpectrum.lean', 'CountingConverse.lean']
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}

def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main() -> int:
    root = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean-binary', type=Path, required=True)
    parser.add_argument('--mathlib-root', type=Path, required=True)
    args = parser.parse_args()
    lean = args.lean_binary.resolve()
    mathlib = args.mathlib_root.resolve()
    manifest_path = root / 'source_manifest.json'
    manifest = json.loads(manifest_path.read_text())
    if list(manifest['sources']) != SOURCES:
        raise RuntimeError('Source inventory differs from the frozen module order')
    for name in SOURCES:
        if sha(root / name) != manifest['sources'][name]['sha256']:
            raise RuntimeError(f'Source hash mismatch: {name}')
        code = (root / name).read_text()
        code = re.sub(r'/\-.*?\-/', '', code, flags=re.S)
        code = re.sub(r'--[^\n]*', '', code)
        if re.search(r'\b(?:sorry|admit|axiom|native_decide)\b', code):
            raise RuntimeError(f'Forbidden proof token in {name}')
    build = root / 'build'
    if build.exists():
        shutil.rmtree(build)
    lib = build / 'lib' / 'lean'
    logs = root / 'verification_logs'
    lib.mkdir(parents=True)
    logs.mkdir(exist_ok=True)
    libraries = [lib, mathlib / '.lake/build/lib/lean']
    libraries.extend(sorted((mathlib / '.lake/packages').glob('*/.lake/build/lib/lean')))
    env = os.environ.copy()
    env['LEAN_NUM_THREADS'] = '1'
    env['LEAN_PATH'] = os.pathsep.join(map(str, libraries))
    env['PATH'] = str(lean.parent) + os.pathsep + env['PATH']
    version = subprocess.run([str(lean), '--version'], check=True, text=True, capture_output=True).stdout.strip()
    if 'version 4.35.0' not in version:
        raise RuntimeError(f'Unexpected compiler: {version}')
    expected_mathlib = '56a005855ea17e0b0958f73ec801ae140b0a1679'
    actual_mathlib = subprocess.run(['git', '-C', str(mathlib), 'rev-parse', 'HEAD'], check=True,
                                    text=True, capture_output=True).stdout.strip()
    if actual_mathlib != expected_mathlib:
        raise RuntimeError(f'Mathlib revision mismatch: {actual_mathlib}')
    receipts = []
    def compile_source(path: Path):
        output = lib / (path.stem + '.olean')
        log = logs / (path.stem + '.log')
        started = time.monotonic()
        command = [str(lean), '-j1', '-o', str(output), str(path)]
        with log.open('w') as stream:
            run = subprocess.run(command, cwd=root, env=env, stdout=stream, stderr=subprocess.STDOUT,
                                 timeout=300)
        rec = {'module': path.stem, 'exit_code': run.returncode, 'seconds': round(time.monotonic()-started, 3),
               'source_sha256': sha(path), 'log_sha256': sha(log), 'log': str(log.relative_to(root))}
        if output.exists():
            rec['olean_sha256'] = sha(output)
        receipts.append(rec)
        if run.returncode:
            print(log.read_text())
            raise RuntimeError(f'Compilation failed: {path.name}')
        if 'warning:' in log.read_text():
            raise RuntimeError(f'Compilation warning: {path.name}')
    for name in SOURCES:
        compile_source(root / name)
    names = [name for source in SOURCES for name in manifest['sources'][source]['declarations']]
    if len(set(names)) != len(names):
        raise RuntimeError('Repeated declaration name')
    audit = root / 'EntropyAxiomAudit.lean'
    audit.write_text('import CountingConverse\n\n' + '\n'.join('#print axioms ' + n for n in names) + '\n')
    compile_source(audit)
    audit_text = (logs / 'EntropyAxiomAudit.log').read_text()
    axiom_results = {}
    pattern = re.compile(r"'([^']+)' (?:depends on axioms: \[(.*?)\]|does not depend on any axioms)", re.S)
    for name, axiom_text in pattern.findall(audit_text):
        axioms = [a.strip() for a in axiom_text.split(',') if a.strip()]
        if not set(axioms) <= ALLOWED:
            raise RuntimeError(f'Unexpected axioms for {name}: {axioms}')
        axiom_results[name] = axioms
    if set(axiom_results) != set(names):
        raise RuntimeError('Axiom inventory incomplete')
    for name in SOURCES:
        if sha(root / name) != manifest['sources'][name]['sha256']:
            raise RuntimeError(f'Source changed during verification: {name}')
    receipt = {'passed': True, 'lean_version': version, 'mathlib_commit': actual_mathlib,
               'manifest_sha256': sha(manifest_path), 'source_modules': len(SOURCES),
               'named_declarations': len(names), 'allowed_axioms': sorted(ALLOWED),
               'fresh_project_build': True, 'source_drift': False, 'source_scan_passed': True,
               'compilations': receipts, 'axiom_results': axiom_results}
    (root / 'entropy_verification.json').write_text(json.dumps(receipt, indent=2) + '\n')
    print(f'PASS: {len(SOURCES)} source modules; {len(names)} declarations audited; standard axioms only.')
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
