#!/usr/bin/env python3
"""Reproduce the finite-swap model checks and retain explicit provenance.

This verifies the documented calculations. It does not certify novelty,
formalize the analytic proofs, or settle a Physics Commons landmark.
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
import time

ROOT = Path(__file__).resolve().parent
CHECKS = [
    ('glass_fast_limit/verify_fast_swap.py', []),
    ('glass_uniform/verify_uniform_gap.py', []),
    ('glass_numerics/verify_empty_interval_witness.py', []),
    ('glass_corrector/verify_uniform_corrector.py', []),
    ('glass_numerics/explore_finite_swaps.py', ['--large']),
    ('joint_limit/verify_joint_crossover.py', []),
    ('weak_swap/verify_cluster_start_witness.py', []),
    ('weak_swap/verify_finite_cluster_start.py', []),
    ('weak_swap/verify_cutoff_two_bulk.py', []),
    ('weak_swap/explore_short_gap_pruning.py', []),
    ('weak_swap/verify_finite_cutoff_two.py', []),
    ('weak_swap/verify_cutoff_four_bulk.py', []),
    ('weak_swap/verify_finite_cutoff_four.py', []),
    ('weak_swap/verify_all_algebraic_bulk.py', []),
    ('weak_swap/verify_finite_all_algebraic.py', []),
    ('weak_swap/verify_growing_cutoff.py', []),
    ('weak_swap/verify_factorial_crossover.py', []),
    ('weak_swap/verify_intrinsic_comparison.py', []),
    ('weak_swap/verify_marker_probability.py', []),
]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    output = ROOT / 'verification'
    output.mkdir(exist_ok=True)
    env = os.environ.copy()
    env.update(OPENBLAS_NUM_THREADS='1', OMP_NUM_THREADS='1',
               MKL_NUM_THREADS='1', PYTHONHASHSEED='0')
    # Keep isolated interpreter startup, then add only the trusted local
    # script directory, which the sparse verifier needs for its sibling import.
    bootstrap = (
        'import pathlib,runpy,sys; '
        'p=pathlib.Path(sys.argv[1]).resolve(); '
        'sys.path.insert(0,str(p.parent)); '
        'sys.argv=sys.argv[1:]; '
        'runpy.run_path(str(p),run_name="__main__")'
    )
    rows = []
    for relative, arguments in CHECKS:
        script = ROOT / relative
        if not script.is_file():
            raise SystemExit(f'Missing required check: {relative}')
        started = time.monotonic()
        try:
            result = subprocess.run(
                [sys.executable, '-I', '-c', bootstrap, str(script), *arguments],
                cwd=script.parent, env=env, capture_output=True, text=True,
                timeout=300,
            )
            code, stdout, stderr = result.returncode, result.stdout, result.stderr
        except subprocess.TimeoutExpired as exc:
            code = 124
            stdout = exc.stdout or ''
            stderr = exc.stderr or ''
            if isinstance(stdout, bytes):
                stdout = stdout.decode(errors='replace')
            if isinstance(stderr, bytes):
                stderr = stderr.decode(errors='replace')
            stderr += '\nTimed out after 300 seconds.\n'
        transcript = stdout + ('\nSTDERR:\n' + stderr if stderr else '')
        log = output / (script.parent.name + '_' + script.stem + '.txt')
        log.write_text(transcript)
        rows.append({
            'script': relative, 'arguments': arguments,
            'source_sha256': sha(script), 'exit_code': code,
            'elapsed_seconds': time.monotonic() - started,
            'log': str(log.relative_to(ROOT)), 'log_sha256': sha(log),
        })
        print(('PASS' if code == 0 else 'FAIL') + ' ' + relative, flush=True)
        if code:
            print(transcript, flush=True)
    result_files = {
        str(p.relative_to(ROOT)): sha(p)
        for folder in ('glass_fast_limit', 'glass_uniform',
                       'glass_numerics', 'glass_corrector', 'joint_limit', 'weak_swap')
        for p in (ROOT / folder).glob('*.json')
    }
    receipt = {
        'commit': os.getenv('GITHUB_SHA', 'local'),
        'run_id': os.getenv('GITHUB_RUN_ID'),
        'status': 'passed' if all(r['exit_code'] == 0 for r in rows) else 'failed',
        'generated_at_utc': datetime.now(timezone.utc).isoformat(),
        'python': sys.version, 'platform': platform.platform(),
        'dependencies': {
            name: importlib.metadata.version(name)
            for name in ('numpy', 'scipy', 'sympy', 'mpmath')
        },
        'checks': rows, 'result_sha256': result_files,
        'scope': ('Nineteen reproducibility programs for explicit stochastic-model '
                  'theorems, including exact algebra and separate floating '
                  'diagnostics. No physical glass landmark completion.'),
        'formal_proof_assistant': ('Separate Lean build and exhaustive axiom audit '
                                  'verifies the finite averaged-count and reservoir '
                                  'generator-flow correlation formulas, the actual '
                                  'full-East geometric count IAT bounds, rate monotonicity and convexity, '
                                  'fixed-size fast-swap limit and C/epsilon error, dilute limit and '
                                  'exact density supremum, deterministic protected-marker seed barrier, actual pivotal cylinder probability, density derivative and covariance/influence identities, and their supporting '
                                  'bridges; see lean/README.md. The '
                                  'full East-plus-swap crossover, factorial counting, renewal/witness-energy estimates and uniform asymptotic '
                                  'theorems remain written proofs.'),
    }
    (output / 'verification_summary.json').write_text(
        json.dumps(receipt, indent=2) + '\n'
    )
    if receipt['status'] != 'passed':
        raise SystemExit(1)
    print('All nineteen checks passed. See verification/verification_summary.json.')


if __name__ == '__main__':
    main()
