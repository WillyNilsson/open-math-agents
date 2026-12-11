#!/usr/bin/env python3
"""Compile the finite thermal moment proof and audit every named declaration.

Supply a compatible Lean binary and a package-cache root. No private checker,
prior project artifact, network access, or native_decide is used.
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
    if namespaces != ['ThermalOverlap']:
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
            declarations.append({'name': 'ThermalOverlap.' + match[2], 'kind': match[1], 'line': line_number})
    tokens = re.findall(r'(?<![\w.])(?:theorem|lemma|def|abbrev|instance)(?![\w])', code)
    if len(tokens) != len(declarations):
        raise ValueError('Incomplete named-declaration inventory: ' + source.name)
    return declarations


def main():
    root = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean-binary', default=shutil.which('lean') or 'lean')
    parser.add_argument('--mathlib-root', type=Path, required=True)
    args = parser.parse_args()
    output, logs = root/'build/lib/lean', root/'logs'
    output.mkdir(parents=True, exist_ok=True)
    logs.mkdir(exist_ok=True)
    modules = ['ThermalScalar', 'ThermalGibbs']
    receipt = {
        'scope': 'Convex thermal factor, finite Boltzmann spectral moment bound, and exact two-level saturation',
        'actual_boltzmann_weights': True,
        'arbitrary_nonnegative_transition_intensities': True,
        'all_finite_real_inverse_temperatures': True,
        'scalar_convexity_derived': True,
        'two_level_saturation': True,
        'matrix_change_of_basis_bridge_included': False,
        'threads': 1,
        'runner_sha256': sha(Path(__file__)),
        'modules': [],
        'passed': False
    }
    receipt_path = root/'thermal_verification.json'

    def save():
        receipt_path.write_text(json.dumps(receipt, indent=2)+'\n')

    try:
        initial = {name: sha(root/(name+'.lean')) for name in modules}
        declarations = {name: inventory(root/(name+'.lean')) for name in modules}
        receipt['declaration_inventory'] = declarations
        env = os.environ.copy()
        env['LEAN_NUM_THREADS'] = '1'
        mathlib_root = args.mathlib_root.resolve()
        dependencies = [mathlib_root/'.lake/build/lib/lean']
        dependencies += sorted((mathlib_root/'.lake/packages').glob('*/.lake/build/lib/lean'))
        if not dependencies:
            raise RuntimeError('No cached Lean package libraries found')
        env['LEAN_PATH'] = os.pathsep.join(map(str, [output, *dependencies]))
        receipt['lean_version'] = subprocess.check_output(
            [args.lean_binary, '--version'], env=env, text=True).strip()
        receipt['mathlib_commit'] = subprocess.check_output(
            ['git', '-C', str(mathlib_root), 'rev-parse', 'HEAD'], text=True).strip()

        def compile_one(name, source, log):
            started = time.monotonic()
            out = output/(name+'.olean')
            with log.open('w') as stream:
                run = subprocess.run([args.lean_binary, '-j1', '-o', str(out), str(source)],
                    cwd=source.parent, env=env, stdout=stream, stderr=subprocess.STDOUT, timeout=300)
            record = {'module': name, 'exit_code': run.returncode,
                      'seconds': round(time.monotonic()-started, 3),
                      'source_sha256': sha(source), 'log_sha256': sha(log)}
            if run.returncode == 0:
                record['olean_sha256'] = sha(out)
            receipt['modules'].append(record)
            save()
            print(f"{name}: exit {run.returncode}, {record['seconds']}s", flush=True)
            if run.returncode:
                print(log.read_text())
                raise RuntimeError('Compilation failed: '+name)

        for name in modules:
            compile_one(name, root/(name+'.lean'), logs/(name+'.log'))
        names = [entry['name'] for name in modules for entry in declarations[name]]
        audit = root/'ThermalAxiomAudit.lean'
        audit.write_text('\n'.join('import '+name for name in modules)+'\n\n'+
                         '\n'.join('#print axioms '+name for name in names)+'\n')
        audit_log = root/'ThermalAxiomAudit.log'
        compile_one('ThermalAxiomAudit', audit, audit_log)
        text = audit_log.read_text()
        audited = {name: [a.strip() for a in raw.split(',') if a.strip()]
            for name, raw in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", text)}
        for name in re.findall(r"'([^']+)' does not depend on any axioms", text):
            audited[name] = []
        allowed = {'propext', 'Classical.choice', 'Quot.sound'}
        forbidden = {name: ax for name, ax in audited.items() if not set(ax) <= allowed}
        missing, unexpected = sorted(set(names)-set(audited)), sorted(set(audited)-set(names))
        changed = [name for name in modules if sha(root/(name+'.lean')) != initial[name]]
        receipt['axiom_audit'] = {'requested': len(names), 'audited': len(audited),
            'allowed_axioms': sorted(allowed), 'declarations': audited,
            'forbidden_dependencies': forbidden, 'missing': missing,
            'unexpected': unexpected, 'source_drift': changed}
        receipt['passed'] = not (forbidden or missing or unexpected or changed)
        print(f"Axiom audit {len(audited)}/{len(names)}; passed={receipt['passed']}", flush=True)
    except Exception as exc:
        receipt['error'] = f'{type(exc).__name__}: {exc}'
        print(receipt['error'], flush=True)
    finally:
        save()
    return 0 if receipt['passed'] else 1


if __name__ == '__main__':
    raise SystemExit(main())
