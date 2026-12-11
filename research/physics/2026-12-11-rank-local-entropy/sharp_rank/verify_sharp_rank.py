#!/usr/bin/env python3
"""Rebuild all sharp rank sources and exhaustively audit named declarations.

Requires the 26 public PC3084 prerequisites, Lean 4.35.0 and the pinned Mathlib
snapshot. The build directory contains only this runner's generated outputs.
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

SOURCES = ['RealMajoranaGeometry', 'RankReflection', 'SharpRankBudget', 'ParityRankCorollaries']
EXPECTED_MATHLIB = '56a005855ea17e0b0958f73ec801ae140b0a1679'
ALLOWED_AXIOMS = {'propext', 'Classical.choice', 'Quot.sound'}

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def lean_code(text):
    """Mask nested comments and strings while preserving line positions."""
    result = list(text)
    i, depth = 0, 0
    while i < len(text):
        if depth:
            if text.startswith('/-', i):
                result[i:i+2] = '  '; depth += 1; i += 2
            elif text.startswith('-/', i):
                result[i:i+2] = '  '; depth -= 1; i += 2
            else:
                if text[i] != '\n':
                    result[i] = ' '
                i += 1
        elif text.startswith('/-', i):
            result[i:i+2] = '  '; depth = 1; i += 2
        elif text.startswith('--', i):
            end = text.find('\n', i)
            end = len(text) if end < 0 else end
            result[i:end] = ' ' * (end-i); i = end
        elif text[i] == '"':
            result[i] = ' '; i += 1
            while i < len(text):
                char = text[i]
                if char != '\n':
                    result[i] = ' '
                i += 1
                if char == '\\' and i < len(text):
                    if text[i] != '\n':
                        result[i] = ' '
                    i += 1
                elif char == '"':
                    break
        else:
            i += 1
    if depth:
        raise ValueError('Unclosed block comment')
    return ''.join(result)


def inventory(source):
    code = lean_code(source.read_text())
    forbidden = re.findall(r'(?<![\w.])(?:sorry|admit|axiom|native_decide)(?![\w])', code)
    if forbidden:
        raise ValueError(f'Forbidden source tokens in {source.name}: {forbidden}')
    namespaces = re.findall(r'^\s*namespace\s+(\S+)\s*$', code, re.MULTILINE)
    if namespaces != ['PC3084.SharpRank']:
        raise ValueError('Namespace inventory requires review: ' + source.name)
    declarations = []
    for line_number, raw in enumerate(code.splitlines(), 1):
        line = raw.strip()
        while line.startswith('@['):
            depth, end = 1, 2
            while depth and end < len(line):
                depth += (line[end] == '[') - (line[end] == ']')
                end += 1
            if depth:
                raise ValueError('Multiline attribute requires review')
            line = line[end:].lstrip()
        match = re.match(r'(?:(?:noncomputable|protected)\s+)*(theorem|lemma|def|abbrev|instance)\s+([^\s(:{\[]+)', line)
        if match:
            declarations.append({'name': 'PC3084.SharpRank.' + match[2], 'kind': match[1], 'line': line_number})
    tokens = re.findall(r'(?<![\w.])(?:theorem|lemma|def|abbrev|instance)(?![\w])', code)
    if len(tokens) != len(declarations):
        raise ValueError('Incomplete named-declaration inventory: ' + source.name)
    return declarations



def main():
    root = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean-binary', type=Path, required=True)
    parser.add_argument('--mathlib-root', type=Path, required=True)
    parser.add_argument('--prerequisite-build', type=Path, required=True)
    args = parser.parse_args()
    lean, mathlib, pre = args.lean_binary.resolve(), args.mathlib_root.resolve(), args.prerequisite_build.resolve()
    output, logs = root/'build/lib/lean', root/'logs'
    receipt_path = root/'rank_verification.json'
    receipt = {'passed': False, 'threads': 1, 'source_modules': SOURCES,
               'runner_sha256': sha(Path(__file__)), 'runs': []}
    def save():
        receipt_path.write_text(json.dumps(receipt, indent=2)+'\n')
    try:
        manifest = json.loads((root/'source_manifest.json').read_text())
        initial = {name+'.lean': sha(root/(name+'.lean')) for name in SOURCES}
        if initial != manifest['source_sha256']:
            raise ValueError('Frozen source manifest mismatch')
        receipt['source_manifest_sha256'] = sha(root/'source_manifest.json')
        receipt['source_sha256'] = initial
        declarations = {name: inventory(root/(name+'.lean')) for name in SOURCES}
        names = [d['name'] for name in SOURCES for d in declarations[name]]
        if len(set(names)) != len(names):
            raise ValueError('Duplicate declaration names')
        receipt['declaration_inventory'] = declarations
        receipt['declaration_count'] = len(names)
        receipt['source_token_scan_passed'] = True
        version = subprocess.check_output([str(lean), '--version'], text=True).strip()
        commit = subprocess.check_output(['git', '-C', str(mathlib), 'rev-parse', 'HEAD'], text=True).strip()
        if 'version 4.35.0' not in version or commit != EXPECTED_MATHLIB:
            raise ValueError('Pinned Lean/Mathlib version mismatch')
        receipt['lean_version'], receipt['mathlib_commit'] = version, commit
        receipt['prerequisite_oleans'] = {p.name: sha(p) for p in sorted(pre.glob('*.olean'))}
        if not (pre/'OrthogonalSource.olean').is_file():
            raise FileNotFoundError('OrthogonalSource.olean prerequisite missing')
        if output.exists():
            shutil.rmtree(output)
        output.mkdir(parents=True)
        logs.mkdir(exist_ok=True)
        deps = [output, pre, mathlib/'.lake/build/lib/lean']
        deps += sorted((mathlib/'.lake/packages').glob('*/.lake/build/lib/lean'))
        env = os.environ.copy()
        env['LEAN_NUM_THREADS'] = '1'
        env['LEAN_PATH'] = os.pathsep.join(map(str, deps))
        env['PATH'] = str(lean.parent) + os.pathsep + env['PATH']
        audit = root/'RankAxiomAudit.lean'
        audit.write_text('import ParityRankCorollaries\n\n' + '\n'.join(
            '#print axioms '+name for name in names)+'\n')
        receipt['audit_source_sha256'] = sha(audit)
        for name in SOURCES + ['RankAxiomAudit']:
            source, log, out = root/(name+'.lean'), logs/(name+'.log'), output/(name+'.olean')
            start = time.monotonic()
            with log.open('w') as stream:
                result = subprocess.run([str(lean), '-j1', '-o', str(out), str(source)],
                    cwd=root, env=env, stdout=stream, stderr=subprocess.STDOUT, timeout=300)
            record = {'module': name, 'exit_code': result.returncode,
                      'seconds': round(time.monotonic()-start, 3), 'source_sha256': sha(source),
                      'log_sha256': sha(log), 'warnings': log.read_text().count('warning:')}
            if result.returncode == 0:
                record['olean_sha256'] = sha(out)
            receipt['runs'].append(record)
            save()
            print(f"{name}: {'PASS' if result.returncode == 0 else 'FAIL'}, {record['seconds']}s", flush=True)
            if result.returncode:
                print(log.read_text(), flush=True)
                raise RuntimeError('Compilation failed: '+name)
        text = (logs/'RankAxiomAudit.log').read_text()
        audited = {name: [a.strip() for a in raw.split(',') if a.strip()]
            for name, raw in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", text)}
        for name in re.findall(r"'([^']+)' does not depend on any axioms", text):
            audited[name] = []
        forbidden = {name: ax for name, ax in audited.items() if not set(ax) <= ALLOWED_AXIOMS}
        missing, unexpected = sorted(set(names)-set(audited)), sorted(set(audited)-set(names))
        drift = [name for name, value in initial.items() if sha(root/name) != value]
        receipt['axiom_audit'] = {'requested': len(names), 'audited': len(audited),
            'allowed_axioms': sorted(ALLOWED_AXIOMS), 'declarations': audited,
            'forbidden_dependencies': forbidden, 'missing': missing,
            'unexpected': unexpected, 'source_drift': drift}
        receipt['passed'] = not (forbidden or missing or unexpected or drift)
        print(f"Axiom audit {len(audited)}/{len(names)}; passed={receipt['passed']}", flush=True)
    except Exception as exc:
        receipt['error'] = f'{type(exc).__name__}: {exc}'
        print(receipt['error'], flush=True)
    finally:
        save()
    return 0 if receipt['passed'] else 1

if __name__ == '__main__':
    raise SystemExit(main())
