#!/usr/bin/env python3
"""Rebuild the unchanged published prerequisite snapshot into a separate directory.

Source paths, hashes, and the published declaration inventory are retained
in prereq_manifest.json, extracted from the published verification receipts.
The 26 allowlisted sources are read-only; outputs go to this new package's build
folder. Supply all compiler, Mathlib, and repository paths explicitly.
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


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    root = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repository-root', type=Path, required=True)
    parser.add_argument('--lean-binary', type=Path, required=True)
    parser.add_argument('--mathlib-root', type=Path, required=True)
    parser.add_argument('--build-root', type=Path, default=root/'build')
    parser.add_argument('--timeout', type=int, default=300)
    args = parser.parse_args()
    repo = args.repository_root.resolve()
    mathlib = args.mathlib_root.resolve()
    lean = args.lean_binary.resolve()
    manifest_path = root/'prereq_manifest.json'
    manifest = json.loads(manifest_path.read_text())
    modules = {m['name']:m for m in manifest['modules']}
    output, logs = args.build_root.resolve()/'lib/lean', root/'logs'
    output.mkdir(parents=True, exist_ok=True)
    logs.mkdir(parents=True, exist_ok=True)
    receipt = {'scope':'Unchanged published public prerequisite proofs rebuilt locally',
               'passed':False, 'threads':1, 'manifest_sha256':sha(manifest_path),
               'runner_sha256':sha(Path(__file__)), 'modules':[]}
    receipt_path = root/'prerequisite_verification.json'

    def save():
        receipt_path.write_text(json.dumps(receipt,indent=2)+'\n')

    try:
        for name,m in modules.items():
            if sha(repo/m['source']) != m['source_sha256']:
                raise RuntimeError('Published source drift: '+name)
        active, done, order = set(), set(), []

        def visit(name):
            if name in done:
                return
            if name in active:
                raise RuntimeError('Local import cycle: '+name)
            active.add(name)
            for line in (repo/modules[name]['source']).read_text().splitlines():
                if line.startswith('import '):
                    for dep in line.split()[1:]:
                        if dep in modules:
                            visit(dep)
                        elif not dep.startswith(('Mathlib', 'Lean', 'Std', 'Init')):
                            raise RuntimeError('Unknown dependency: '+dep)
            active.remove(name);done.add(name);order.append(name)

        visit('StaticQuadraticDynamics')
        for name in modules:
            visit(name)
        receipt['compilation_order'] = order
        env = os.environ.copy()
        env['LEAN_NUM_THREADS'] = '1'
        libs = [output, mathlib/'.lake/build/lib/lean']
        libs += sorted((mathlib/'.lake/packages').glob('*/.lake/build/lib/lean'))
        env['LEAN_PATH'] = os.pathsep.join(map(str,libs))
        receipt['lean_version'] = subprocess.check_output([str(lean),'--version'],text=True).strip()
        receipt['mathlib_commit'] = subprocess.check_output(
            ['git','-C',str(mathlib),'rev-parse','HEAD'],text=True).strip()
        if 'eb6cafb7290e8bd5f2937522d8d804f58f02bafc' not in receipt['lean_version']:
            raise RuntimeError('Expected Lean 4.35.0 at the pinned compiler commit')
        if receipt['mathlib_commit'] != '56a005855ea17e0b0958f73ec801ae140b0a1679':
            raise RuntimeError('Expected the pinned Mathlib commit')
        receipt['lean_path'] = list(map(str,libs))
        for name in order + ['PrerequisiteAxiomAudit']:
            (output/(name+'.olean')).unlink(missing_ok=True)

        def compile_one(name, source):
            out, log = output/(name+'.olean'), logs/(name+'.log')
            started = time.monotonic()
            with log.open('w') as stream:
                run = subprocess.run([str(lean),'-j1','-o',str(out),str(source)],
                    cwd=source.parent,env=env,stdout=stream,stderr=subprocess.STDOUT,timeout=args.timeout)
            rec = {'module':name,'exit_code':run.returncode,'seconds':round(time.monotonic()-started,3),
                   'source_sha256':sha(source),'log_sha256':sha(log),
                   'command':[str(lean),'-j1','-o',str(out),str(source)],
                   'warning_count':len(re.findall(r'\bwarning:',log.read_text()))}
            if run.returncode == 0:
                rec['olean_sha256'] = sha(out)
            receipt['modules'].append(rec);save()
            print(f"{name}: exit {run.returncode}, {rec['seconds']}s",flush=True)
            if run.returncode:
                print(log.read_text(),flush=True)
                raise RuntimeError('Compilation failed: '+name)
            return log

        for name in order:
            compile_one(name,repo/modules[name]['source'])
        names = [d['name'] for m in modules.values() for d in m['declarations']]
        audit = root/'PrerequisiteAxiomAudit.lean'
        audit.write_text('\n'.join('import '+name for name in order)+'\n\n'+
                         '\n'.join('#print axioms '+name for name in names)+'\n')
        log = compile_one('PrerequisiteAxiomAudit',audit)
        text = log.read_text()
        audited = {name:[a.strip() for a in raw.split(',') if a.strip()]
            for name,raw in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]",text)}
        for name in re.findall(r"'([^']+)' does not depend on any axioms",text):
            audited[name] = []
        allowed = {'propext','Classical.choice','Quot.sound'}
        forbidden = {name:ax for name,ax in audited.items() if not set(ax)<=allowed}
        missing, extra = sorted(set(names)-set(audited)), sorted(set(audited)-set(names))
        drift = [name for name,m in modules.items() if sha(repo/m['source'])!=m['source_sha256']]
        receipt['axiom_audit'] = {'requested':len(names),'audited':len(audited),
            'allowed_axioms':sorted(allowed),'declarations':audited,
            'forbidden_dependencies':forbidden,'missing':missing,'unexpected':extra,'source_drift':drift}
        receipt['passed'] = not (forbidden or missing or extra or drift)
        print(f"Prerequisite audit {len(audited)}/{len(names)}; passed={receipt['passed']}",flush=True)
    except Exception as exc:
        receipt['error'] = f'{type(exc).__name__}: {exc}'
        print(receipt['error'],flush=True)
    finally:
        save()
    return 0 if receipt['passed'] else 1


if __name__ == '__main__':
    raise SystemExit(main())
