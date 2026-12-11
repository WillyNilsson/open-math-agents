#!/usr/bin/env python3
"""Freshly compile the actual finite-matrix Gibbs bound and audit every named declaration.

No prior project olean, private checker, network operation, native_decide, or
unproved spectral/normalization hypothesis is used. Supply a compatible Lean
binary and cached mathlib checkout. The scalar package is a sibling by default.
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

MATHLIB_COMMIT = '56a005855ea17e0b0958f73ec801ae140b0a1679'
TRACE_HASH = '3a070eef09a92bd77a4b3bcfa9e43f490c30f5286208a9f340bd60b1b1272f3e'
SCALAR_HASHES = {
    'ThermalScalar': 'c31056545ccf60a891a975945902a9da989464b29053a9dc88bfceee60eebecd',
    'ThermalGibbs': 'a45f7ac0c724c9fa1db90d066942bb0d93ce1da9d84b7a7a4dbd47a8590691db',
}
MAIN_MODULES = ['DiagonalThermalMatrix', 'UnitaryThermalMatrix', 'GibbsMatrixBound',
                'ThermalUnitaryBound', 'ThermalMatrixSharpness']
ALLOWED_AXIOMS = {'propext', 'Classical.choice', 'Quot.sound'}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def lean_code(text):
    """Mask nested comments and strings without changing line positions."""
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


def inventory(source, namespace):
    code = lean_code(source.read_text())
    forbidden = re.findall(r'(?<![\w.])(?:sorry|admit|axiom|native_decide)(?![\w])', code)
    if forbidden:
        raise ValueError(f'Forbidden source tokens in {source.name}: {forbidden}')
    namespaces = re.findall(r'^\s*namespace\s+(\S+)\s*$', code, re.MULTILINE)
    if namespaces != [namespace]:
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
            declarations.append({'name': namespace+'.'+match[2], 'kind': match[1], 'line': line_number})
    tokens = re.findall(r'(?<![\w.])(?:theorem|lemma|def|abbrev|instance)(?![\w])', code)
    if len(tokens) != len(declarations):
        raise ValueError('Incomplete named-declaration inventory: ' + source.name)
    return declarations


def main():
    root = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean-binary', default=shutil.which('lean') or 'lean')
    parser.add_argument('--mathlib-root', type=Path, required=True)
    parser.add_argument('--thermal-root', type=Path, default=root.parent/'thermal_formal')
    parser.add_argument('--trace-source', type=Path, default=root/'dependencies/TraceBound.lean')
    parser.add_argument('--timeout', type=int, default=300)
    args = parser.parse_args()
    output, logs = root/'build/lib/lean', root/'logs'
    output.mkdir(parents=True, exist_ok=True)
    logs.mkdir(exist_ok=True)
    thermal = args.thermal_root.resolve()
    sources = [('TraceBound', args.trace_source.resolve(), 'PC3084.TraceBound', 'published dependency')]
    sources += [(name, thermal/(name+'.lean'), 'ThermalOverlap', 'scalar dependency')
                for name in SCALAR_HASHES]
    sources += [(name, root/(name+'.lean'), 'ThermalMatrix', 'matrix bridge')
                for name in MAIN_MODULES]
    receipt = {
        'scope': 'Sharp finite-matrix Gibbs moment and unitary commutator-norm bounds',
        'actual_matrix_exponential_gibbs_density': True,
        'canonical_positive_square_root': True,
        'arbitrary_hermitian_hamiltonian': True,
        'arbitrary_complex_probe_for_moment_bound': True,
        'unitary_probe_for_operator_norm_bound': True,
        'all_finite_real_inverse_temperatures': True,
        'arbitrary_nonzero_finite_dimension': True,
        'spectral_transport_derived': True,
        'normalization_derived': True,
        'two_level_operator_norm_and_moment_saturation': True,
        'zero_response_case_included_with_total_real_division': True,
        'threads': 1,
        'runner_sha256': sha(Path(__file__)),
        'source_order': [name for name, *_ in sources],
        'modules': [],
        'passed': False
    }
    receipt_path = root/'thermal_matrix_verification.json'

    def save():
        receipt_path.write_text(json.dumps(receipt, indent=2)+'\n')

    try:
        initial = {name: sha(source) for name, source, *_ in sources}
        if initial['TraceBound'] != TRACE_HASH:
            raise ValueError('Published TraceBound dependency hash differs from frozen source')
        for name, expected in SCALAR_HASHES.items():
            if initial[name] != expected:
                raise ValueError('Scalar dependency hash differs from frozen source: '+name)
        declarations = {name: inventory(source, namespace)
                        for name, source, namespace, _ in sources}
        receipt['declaration_inventory'] = declarations
        receipt['new_matrix_declaration_count'] = sum(len(declarations[name]) for name in MAIN_MODULES)
        receipt['dependency_declaration_count'] = sum(len(entries) for name, entries in declarations.items()
                                                     if name not in MAIN_MODULES)
        env = os.environ.copy()
        env['LEAN_NUM_THREADS'] = '1'
        mathlib_root = args.mathlib_root.resolve()
        dependencies = [mathlib_root/'.lake/build/lib/lean']
        dependencies += sorted((mathlib_root/'.lake/packages').glob('*/.lake/build/lib/lean'))
        if not dependencies[0].is_dir():
            raise RuntimeError('No cached mathlib library found')
        # Source directories and all previously built project libraries are excluded.
        env['LEAN_PATH'] = os.pathsep.join(map(str, [output, *dependencies]))
        receipt['lean_version'] = subprocess.check_output(
            [args.lean_binary, '--version'], env=env, text=True).strip()
        receipt['mathlib_commit'] = subprocess.check_output(
            ['git', '-C', str(mathlib_root), 'rev-parse', 'HEAD'], text=True).strip()
        if not re.search(r'\bversion 4\.35\.0(?:,|\s|$)', receipt['lean_version']):
            raise ValueError('This snapshot requires Lean 4.35.0')
        if receipt['mathlib_commit'] != MATHLIB_COMMIT:
            raise ValueError('Mathlib checkout is not the pinned commit')
        receipt['lean_path'] = [str(output), *map(str, dependencies)]
        # Remove every project output before the build, preventing stale imports.
        for name, *_ in sources:
            (output/(name+'.olean')).unlink(missing_ok=True)
        (output/'ThermalMatrixAxiomAudit.olean').unlink(missing_ok=True)

        def compile_one(name, source, log, role):
            started = time.monotonic()
            out = output/(name+'.olean')
            command = [args.lean_binary, '-j1', '-o', str(out), str(source)]
            with log.open('w') as stream:
                run = subprocess.run(command, cwd=source.parent, env=env,
                    stdout=stream, stderr=subprocess.STDOUT, timeout=args.timeout)
            record = {'module': name, 'role': role, 'exit_code': run.returncode,
                      'seconds': round(time.monotonic()-started, 3), 'command': command,
                      'source_sha256': sha(source), 'log_sha256': sha(log),
                      'warning_count': len(re.findall(r'\bwarning:', log.read_text()))}
            if run.returncode == 0:
                record['olean_sha256'] = sha(out)
            receipt['modules'].append(record)
            save()
            print(f"{name}: exit {run.returncode}, {record['seconds']}s", flush=True)
            if run.returncode:
                print(log.read_text())
                raise RuntimeError('Compilation failed: '+name)

        for name, source, _, role in sources:
            compile_one(name, source, logs/(name+'.log'), role)
        names = [entry['name'] for name, *_ in sources for entry in declarations[name]]
        if len(set(names)) != len(names):
            raise ValueError('Duplicate named declaration in inventory')
        audit = root/'ThermalMatrixAxiomAudit.lean'
        audit.write_text('\n'.join('import '+name for name, *_ in sources)+'\n\n'+
                         '\n'.join('#print axioms '+name for name in names)+'\n')
        audit_log = root/'ThermalMatrixAxiomAudit.log'
        compile_one('ThermalMatrixAxiomAudit', audit, audit_log, 'complete declaration axiom audit')
        text = audit_log.read_text()
        audited = {name: [a.strip() for a in raw.split(',') if a.strip()]
            for name, raw in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", text)}
        for name in re.findall(r"'([^']+)' does not depend on any axioms", text):
            audited[name] = []
        forbidden = {name: ax for name, ax in audited.items() if not set(ax) <= ALLOWED_AXIOMS}
        missing, unexpected = sorted(set(names)-set(audited)), sorted(set(audited)-set(names))
        changed = [name for name, source, *_ in sources if sha(source) != initial[name]]
        receipt['axiom_audit'] = {'requested': len(names), 'audited': len(audited),
            'allowed_axioms': sorted(ALLOWED_AXIOMS), 'declarations': audited,
            'forbidden_dependencies': forbidden, 'missing': missing,
            'unexpected': unexpected, 'source_drift': changed}
        receipt['all_source_compilation_logs_empty'] = all(
            (logs/(name+'.log')).stat().st_size == 0 for name, *_ in sources)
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
