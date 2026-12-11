#!/usr/bin/env python3
"""Reproduce the six model-specific checks, retaining output and provenance.

A passing run verifies the documented calculations. It does not certify
novelty, formalize the analytic proofs, or settle a Physics Commons landmark.
"""
from datetime import datetime, timezone
from pathlib import Path
import hashlib
import importlib.metadata
import json
import os
import platform
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
CHECKS = [
    'strong_cp/verify_sharp_cutoff.py',
    'yang_mills/verify_matrix_gap_envelope.py',
    'measurement/verify_local_sources.py',
    'measurement/verify_full_dynamics.py',
    'vacuum/verify_radion_completion.py',
    'glass/verify_fast_swap.py',
]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    output = ROOT/'verification'
    output.mkdir(exist_ok=True)
    env = os.environ.copy()
    env.update(OPENBLAS_NUM_THREADS='1', OMP_NUM_THREADS='1', MKL_NUM_THREADS='1', PYTHONHASHSEED='0')
    rows = []
    for relative in CHECKS:
        script = ROOT/relative
        if not script.is_file():
            raise SystemExit(f'Missing required check: {relative}')
        result = subprocess.run([sys.executable, '-I', str(script)], cwd=script.parent,
                                env=env, capture_output=True, text=True, timeout=300)
        transcript = result.stdout + ('\nSTDERR:\n'+result.stderr if result.stderr else '')
        log = output/(script.parent.name+'_'+script.stem+'.txt')
        log.write_text(transcript)
        rows.append({'script':relative, 'source_sha256':sha(script), 'exit_code':result.returncode,
                     'log':str(log.relative_to(ROOT)), 'log_sha256':sha(log)})
        print(('PASS' if result.returncode==0 else 'FAIL')+' '+relative, flush=True)
        if result.returncode:
            print(transcript, flush=True)
    result_files = {str(p.relative_to(ROOT)):sha(p) for p in ROOT.glob('*/*results.json')}
    receipt = {
        'status':'passed' if all(r['exit_code']==0 for r in rows) else 'failed',
        'generated_at_utc':datetime.now(timezone.utc).isoformat(),
        'python':sys.version, 'platform':platform.platform(),
        'dependencies':{name:importlib.metadata.version(name) for name in ('numpy','scipy','sympy','mpmath')},
        'checks':rows, 'result_sha256':result_files,
        'scope':'Six reproducibility checks of stated model results; zero landmark completions certified.',
        'formal_proof_assistant':'Not used for this continuation; unrelated FCC Lean checks are separate.',
    }
    (output/'verification_summary.json').write_text(json.dumps(receipt,indent=2)+'\n')
    if receipt['status'] != 'passed':
        raise SystemExit(1)
    print('All six model-specific checks passed. See verification/verification_summary.json.')


if __name__ == '__main__':
    main()
