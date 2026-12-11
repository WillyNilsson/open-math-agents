#!/usr/bin/env python3
"""Compile the collective-density extension and audit all its named theorems.

First run PC3084Extension/verify_all.py to rebuild the frozen public prerequisites.
Then run this script with --lean-binary and --dependency-root pointing to the
same compatible Lean/mathlib installation. All paths are configurable; no
official task package or network access is required.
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


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    project = Path(__file__).resolve().parent
    base = project.parents[1]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean-binary', default=shutil.which('lean') or 'lean')
    parser.add_argument('--dependency-root', type=Path, required=True)
    parser.add_argument('--extension-root', type=Path, default=base / 'PC3084Extension')
    parser.add_argument('--support-root', type=Path, default=base / 'PC3084Lean')
    parser.add_argument('--trace-root', type=Path, default=project.parent / 'thermal_identity')
    parser.add_argument('--public-build', type=Path)
    args = parser.parse_args()
    extension, support, trace = (p.resolve() for p in
        (args.extension_root, args.support_root, args.trace_root))
    public_build = (args.public_build or extension / 'all_verification_build/lib/lean').resolve()
    build = project / 'build/lib/lean'
    logs = project / 'logs'
    build.mkdir(parents=True, exist_ok=True)
    logs.mkdir(exist_ok=True)
    receipt_path = project / 'collective_density_verification.json'
    receipt = {'scope': 'Actual finite Fock-space density responses for arbitrary density matrices',
               'bound': 16, 'coarse_bound_also_verified': 64,
               'official_task_package_included': False, 'passed': False,
               'threads': 1, 'runner_sha256': sha256(Path(__file__)), 'modules': []}

    def save():
        receipt_path.write_text(json.dumps(receipt, indent=2) + '\n')

    try:
        prerequisite_path = extension / 'all_verification_receipt.json'
        prerequisite = json.loads(prerequisite_path.read_text())
        if not prerequisite.get('passed'):
            raise RuntimeError('The prerequisite public verification receipt did not pass')
        frozen_hashes = {}
        for name, info in prerequisite['source_snapshot'].items():
            root = support if info['scope'] == 'baseline' else extension
            source = root / (name + '.lean')
            actual = sha256(source)
            if actual != info['source_sha256']:
                raise RuntimeError('Frozen prerequisite source changed: ' + name)
            if not (public_build / (name + '.olean')).is_file():
                raise RuntimeError('Missing prerequisite olean; rerun verify_all.py: ' + name)
            frozen_hashes[name] = actual
        receipt['frozen_public_source_sha256'] = frozen_hashes
        receipt['prerequisite_receipt_sha256'] = sha256(prerequisite_path)
        receipt['mathlib_commit'] = prerequisite.get('mathlib_commit')
        spec = importlib.util.spec_from_file_location('public_verification', extension / 'verify_all.py')
        inventory = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(inventory)
        sources = [('TraceBound', trace / 'TraceBound.lean')] + [
            (name, project / (name + '.lean'))
            for name in ('DensityCAR', 'DensityDynamics', 'CollectiveDensity',
                         'QuadratureStrengthening')]
        snapshot = {name: sha256(source) for name, source in sources}
        declarations = {name: inventory.declaration_inventory(source)[0]
                        for name, source in sources}
        receipt['declaration_inventory'] = declarations
        dependencies = sorted(args.dependency_root.resolve().glob('*/.lake/build/lib/lean'))
        if not dependencies:
            raise RuntimeError('No cached Lean dependencies found')
        env = os.environ.copy()
        env['LEAN_NUM_THREADS'] = '1'
        env['LEAN_PATH'] = os.pathsep.join(map(str, [build, public_build, *dependencies]))
        receipt['lean_version'] = subprocess.check_output(
            [args.lean_binary, '--version'], env=env, text=True).strip()
        save()

        def compile_one(name, source, log):
            started = time.monotonic()
            out = build / (name + '.olean')
            with log.open('w') as stream:
                run = subprocess.run([args.lean_binary, '-j1', '-o', str(out), str(source)],
                                     cwd=source.parent, env=env, stdout=stream,
                                     stderr=subprocess.STDOUT, timeout=300)
            record = {'module': name, 'exit_code': run.returncode,
                      'seconds': round(time.monotonic() - started, 3),
                      'source_sha256': sha256(source), 'log_sha256': sha256(log)}
            if run.returncode == 0:
                record['olean_sha256'] = sha256(out)
            receipt['modules'].append(record)
            save()
            print(f"{name}: exit {run.returncode}, {record['seconds']}s", flush=True)
            if run.returncode:
                print(log.read_text())
                raise RuntimeError('Compilation failed: ' + name)

        for name, source in sources:
            compile_one(name, source, logs / (name + '.log'))
        names = [entry['name'] for name, _ in sources for entry in declarations[name]]
        audit = project / 'CollectiveAxiomAudit.lean'
        audit.write_text('\n'.join('import ' + name for name, _ in sources) + '\n\n' +
                         '\n'.join('#print axioms ' + name for name in names) + '\n')
        audit_log = project / 'CollectiveAxiomAudit.log'
        compile_one('CollectiveAxiomAudit', audit, audit_log)
        text = audit_log.read_text()
        audited = {name: [a.strip() for a in raw.split(',') if a.strip()]
                   for name, raw in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", text)}
        for name in re.findall(r"'([^']+)' does not depend on any axioms", text):
            audited[name] = []
        allowed = {'propext', 'Classical.choice', 'Quot.sound'}
        forbidden = {name: ax for name, ax in audited.items() if not set(ax) <= allowed}
        missing, unexpected = sorted(set(names) - set(audited)), sorted(set(audited) - set(names))
        changed = [name for name, source in sources if sha256(source) != snapshot[name]]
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
