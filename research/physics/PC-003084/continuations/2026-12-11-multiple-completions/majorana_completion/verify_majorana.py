#!/usr/bin/env python3
"""Compile and audit the concrete Majorana dynamics and operator completion.

Run the earlier public and collective-density verification runners first.
All installation and source paths are supplied or resolved relative to this
project; no gated task definitions or network access are used.
"""
from __future__ import annotations
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    root = Path(__file__).resolve().parent
    base = root.parents[1]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean-binary', default=shutil.which('lean') or 'lean')
    parser.add_argument('--dependency-root', type=Path, required=True)
    parser.add_argument('--extension-root', type=Path, default=base / 'PC3084Extension')
    parser.add_argument('--support-root', type=Path, default=base / 'PC3084Lean')
    parser.add_argument('--collective-root', type=Path, default=root.parent / 'collective_density')
    parser.add_argument('--trace-root', type=Path, default=root.parent / 'thermal_identity')
    args = parser.parse_args()
    ext, support, collective, trace = map(Path.resolve,
        (args.extension_root, args.support_root, args.collective_root, args.trace_root))
    output, logs = root / 'build/lib/lean', root / 'logs'
    output.mkdir(parents=True, exist_ok=True)
    logs.mkdir(exist_ok=True)
    receipt = {'scope': 'Concrete Majorana/Fock static quadratic dynamics, finite products, and arbitrary-state responses',
               'bilinear_bound': 16, 'finite_degree_bound': '4*k^2',
               'hamiltonian_evolution_bridge': True, 'time_dependent_ODE_bridge': False,
               'hamiltonian': 'H=(i/4) sum_ab M_ab gamma_a gamma_b, real M with transpose(M)=-M',
               'dynamics': 'Actual finite-matrix exponentials exp(i*t*H) A exp(-i*t*H)',
               'state': 'Any positive semidefinite full-Fock density matrix with trace=1',
               'regularization': 'Canonical positive CFC.sqrt(rho)',
               'audit_scope': 'Every named source theorem, lemma, definition, and abbreviation in the four new modules',
               'official_task_package_included': False, 'threads': 1,
               'runner_sha256': sha(Path(__file__)), 'passed': False, 'modules': []}
    receipt_path = root / 'majorana_verification.json'

    def save():
        receipt_path.write_text(json.dumps(receipt, indent=2) + '\n')

    try:
        public_path = ext / 'all_verification_receipt.json'
        earlier_path = collective / 'collective_density_verification.json'
        public, earlier = json.loads(public_path.read_text()), json.loads(earlier_path.read_text())
        if not (public.get('passed') and earlier.get('passed')):
            raise RuntimeError('A prerequisite audit did not pass')
        public_build, collective_build = ext / 'all_verification_build/lib/lean', collective / 'build/lib/lean'
        public_modules = {item['module']: item for item in public['modules']}
        for name, info in public['source_snapshot'].items():
            source = (support if info['scope'] == 'baseline' else ext) / (name + '.lean')
            if sha(source) != info['source_sha256']:
                raise RuntimeError('Frozen public source drift: ' + name)
            if sha(public_build / (name + '.olean')) != public_modules[name]['olean_sha256']:
                raise RuntimeError('Frozen public output drift: ' + name)
        for info in earlier['modules']:
            name = info['module']
            source = (trace if name == 'TraceBound' else collective) / (name + '.lean')
            if sha(source) != info['source_sha256']:
                raise RuntimeError('Collective-density source drift: ' + name)
            if sha(collective_build / (name + '.olean')) != info['olean_sha256']:
                raise RuntimeError('Collective-density output drift: ' + name)
        receipt['prerequisite_receipt_sha256'] = {
            'public': sha(public_path), 'collective_density': sha(earlier_path)}
        receipt['mathlib_commit'] = public.get('mathlib_commit')
        spec = importlib.util.spec_from_file_location('public_inventory', ext / 'verify_all.py')
        inventory = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(inventory)
        modules = ['MajoranaAlgebra', 'FiniteDegreeBound', 'OrthogonalSource', 'StaticQuadraticDynamics']
        initial = {name: sha(root / (name + '.lean')) for name in modules}
        def all_declarations(source):
            """Use the prior reviewed proof scanner and also audit every named definition.

            These files each have one explicit namespace, which is checked here.
            Refuse an incomplete inventory if that source convention changes.
            """
            declarations, _ = inventory.declaration_inventory(source)
            code = inventory.lean_code(source.read_text())
            namespaces = re.findall(r'^\s*namespace\s+(\S+)\s*$', code, re.MULTILINE)
            if namespaces != ['PC3084.MajoranaCompletion']:
                raise RuntimeError('Definition inventory requires review: ' + source.name)
            extra = []
            for line_number, raw in enumerate(code.splitlines(), 1):
                match = re.match(r'^\s*(?:(?:noncomputable|protected)\s+)*(def|abbrev)\s+([^\s(:{\[]+)', raw)
                if match:
                    extra.append({'name': namespaces[0] + '.' + match[2],
                                  'kind': match[1], 'line': line_number})
            tokens = re.findall(r'(?<![\w.])(?:def|abbrev)(?![\w])', code)
            if len(tokens) != len(extra):
                raise RuntimeError('Incomplete definition inventory: ' + source.name)
            return sorted(declarations + extra, key=lambda item: item['line'])

        declarations = {name: all_declarations(root / (name + '.lean')) for name in modules}
        receipt['declaration_inventory'] = declarations
        env = os.environ.copy()
        env['LEAN_NUM_THREADS'] = '1'
        dependencies = sorted(args.dependency_root.resolve().glob('*/.lake/build/lib/lean'))
        if not dependencies:
            raise RuntimeError('No cached Lean package libraries found')
        env['LEAN_PATH'] = os.pathsep.join(map(str, [output, collective_build, public_build, *dependencies]))
        receipt['lean_version'] = subprocess.check_output(
            [args.lean_binary, '--version'], env=env, text=True).strip()

        def compile_one(name, source, log):
            started = time.monotonic()
            out = output / (name + '.olean')
            with log.open('w') as stream:
                run = subprocess.run([args.lean_binary, '-j1', '-o', str(out), str(source)],
                    cwd=source.parent, env=env, stdout=stream, stderr=subprocess.STDOUT, timeout=300)
            record = {'module': name, 'exit_code': run.returncode,
                      'seconds': round(time.monotonic() - started, 3),
                      'source_sha256': sha(source), 'log_sha256': sha(log)}
            if run.returncode == 0:
                record['olean_sha256'] = sha(out)
            receipt['modules'].append(record)
            save()
            print(f"{name}: exit {run.returncode}, {record['seconds']}s", flush=True)
            if run.returncode:
                print(log.read_text())
                raise RuntimeError('Compilation failed: ' + name)

        for name in modules:
            compile_one(name, root / (name + '.lean'), logs / (name + '.log'))
        names = [entry['name'] for name in modules for entry in declarations[name]]
        audit = root / 'MajoranaAxiomAudit.lean'
        audit.write_text('\n'.join('import ' + name for name in modules) + '\n\n' +
                         '\n'.join('#print axioms ' + name for name in names) + '\n')
        audit_log = root / 'MajoranaAxiomAudit.log'
        compile_one('MajoranaAxiomAudit', audit, audit_log)
        text = audit_log.read_text()
        audited = {name: [a.strip() for a in raw.split(',') if a.strip()]
            for name, raw in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", text)}
        for name in re.findall(r"'([^']+)' does not depend on any axioms", text):
            audited[name] = []
        allowed = {'propext', 'Classical.choice', 'Quot.sound'}
        forbidden = {name: ax for name, ax in audited.items() if not set(ax) <= allowed}
        missing, unexpected = sorted(set(names) - set(audited)), sorted(set(audited) - set(names))
        changed = [name for name in modules if sha(root / (name + '.lean')) != initial[name]]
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
