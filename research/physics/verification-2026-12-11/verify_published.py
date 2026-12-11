#!/usr/bin/env python3
"""Rebuild the public physics proof packages and collect portable verification evidence."""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time

FORMAL = Path('research/physics/PC-003084/continuations/2026-12-11-formal-completions')
FINITE = Path('research/physics/PC-000253/finite-barrier-2026-12-11/lean')
CONTINUATION = Path('research/physics/2026-12-11-rank-local-entropy')
EXTENSIONS = Path('research/physics/2026-12-11-thermal-distance-robustness')
MOMENTS = Path('research/physics/2026-12-11-moment-affinity-degree')
RANGES = Path('research/physics/2026-12-11-exact-affinity-range')
MATHLIB_COMMIT = '56a005855ea17e0b0958f73ec801ae140b0a1679'


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repository-root', type=Path, required=True)
    parser.add_argument('--runtime-root', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--check-manifest-only', action='store_true')
    args = parser.parse_args()
    repo, runtime, output = (p.resolve() for p in
                             (args.repository_root, args.runtime_root, args.output))
    package = Path(__file__).resolve().parent
    manifest = json.loads((package/'source_manifest.json').read_text())
    bad = [entry['path'] for entry in manifest['files']
           if not (repo/entry['path']).is_file()
           or sha(repo/entry['path']) != entry['sha256']]
    if bad:
        raise SystemExit('Frozen source mismatch: ' + ', '.join(bad))
    print(f"Verified {len(manifest['files'])} frozen proof/runner files", flush=True)
    if args.check_manifest_only:
        return 0
    output.mkdir(parents=True, exist_ok=True)
    lean = runtime/'lean-4.35.0-linux/bin/lean'
    mathlib = runtime/'packages/mathlib'
    version = subprocess.check_output([lean, '--version'], text=True).strip()
    revision = subprocess.check_output(['git', '-C', mathlib, 'rev-parse', 'HEAD'], text=True).strip()
    if 'version 4.35.0' not in version or revision != MATHLIB_COMMIT:
        raise SystemExit('The exact pinned Lean/Mathlib toolchain is required')
    common = ['--lean-binary', str(lean), '--mathlib-root', str(mathlib)]
    stages = [
        ('prerequisites', FORMAL/'reproduction/rebuild_prerequisites.py',
         ['--repository-root', str(repo), *common],
         FORMAL/'reproduction/prerequisite_verification.json'),
        ('response', FORMAL/'rank_formal/verify_stability.py',
         [*common, '--prerequisite-build', str(repo/FORMAL/'reproduction/build/lib/lean')],
         FORMAL/'rank_formal/stability_verification.json'),
        ('thermal', FORMAL/'thermal_matrix/verify_thermal_matrix.py',
         common, FORMAL/'thermal_matrix/thermal_matrix_verification.json'),
        ('finite_barrier', FINITE/'verify_pc253.py',
         ['--lean-binary', str(lean), '--dependency-root', str(runtime/'packages')],
         FINITE/'pc253_verification.json'),
        ('arbitrary_rank', CONTINUATION/'sharp_rank/verify_sharp_rank.py',
         [*common, '--prerequisite-build', str(repo/FORMAL/'reproduction/build/lib/lean')],
         CONTINUATION/'sharp_rank/rank_verification.json'),
        ('local_driven_witness', CONTINUATION/'local_witness/verify_local_witness.py',
         [*common, '--include', str(repo/FORMAL/'reproduction/build/lib/lean'),
          '--include', str(repo/FORMAL/'rank_formal/build/lib/lean'),
          '--include', str(repo/CONTINUATION/'sharp_rank/build/lib/lean')],
         CONTINUATION/'local_witness/local_verification.json'),
        ('spectral_entropy', CONTINUATION/'entropy_bridge/verify_entropy.py',
         common, CONTINUATION/'entropy_bridge/entropy_verification.json'),
        ('static_local_witness', CONTINUATION/'static_formal/verify_static_witness.py',
         [*common, '--include', str(repo/FORMAL/'reproduction/build/lib/lean'),
          '--include', str(repo/FORMAL/'rank_formal/build/lib/lean'),
          '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/CONTINUATION/'sharp_rank/build/lib/lean'),
          '--include', str(repo/CONTINUATION/'local_witness/build/lib/lean')],
         CONTINUATION/'static_formal/static_verification.json'),
        ('thermal_bandwidth_envelope', EXTENSIONS/'thermal_envelope/verify_thermal_envelope.py',
         [*common, '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean')],
         EXTENSIONS/'thermal_envelope/envelope_verification.json'),
        ('perturbed_gibbs_dynamics', EXTENSIONS/'perturbation/verify_perturbed.py',
         [*common, '--include', str(repo/FORMAL/'reproduction/build/lib/lean'),
          '--include', str(repo/FORMAL/'rank_formal/build/lib/lean'),
          '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/CONTINUATION/'sharp_rank/build/lib/lean'),
          '--include', str(repo/CONTINUATION/'local_witness/build/lib/lean'),
          '--include', str(repo/CONTINUATION/'static_formal/build/lib/lean')],
         EXTENSIONS/'perturbation/perturbed_verification.json'),
        ('exact_observable_distances', EXTENSIONS/'exact_distance/verify_distance.py',
         [*common, '--include', str(repo/FORMAL/'reproduction/build/lib/lean'),
          '--include', str(repo/FORMAL/'rank_formal/build/lib/lean'),
          '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/CONTINUATION/'sharp_rank/build/lib/lean'),
          '--include', str(repo/CONTINUATION/'local_witness/build/lib/lean'),
          '--include', str(repo/CONTINUATION/'static_formal/build/lib/lean'),
          '--include', str(repo/EXTENSIONS/'perturbation/build/lib/lean')],
         EXTENSIONS/'exact_distance/distance_verification.json'),
        ('fourth_moment_kernel', MOMENTS/'fourth_kernel/verify_fourth_kernel.py',
         [*common, '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean')],
         MOMENTS/'fourth_kernel/kernel_verification.json'),
        ('fourth_moment_matrix', MOMENTS/'fourth_moment/verify_fourth_moment.py',
         [*common, '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/EXTENSIONS/'thermal_envelope/build/lib/lean'),
          '--include', str(repo/MOMENTS/'fourth_kernel/verified/lib/lean')],
         MOMENTS/'fourth_moment/fourth_moment_verification.json'),
        ('faithful_state_affinity', MOMENTS/'faithful_states/verify_faithful.py',
         [*common, '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/EXTENSIONS/'thermal_envelope/build/lib/lean'),
          '--include', str(repo/MOMENTS/'fourth_kernel/verified/lib/lean'),
          '--include', str(repo/MOMENTS/'fourth_moment/build/lib/lean')],
         MOMENTS/'faithful_states/faithful_verification.json'),
        ('clifford_tail_distance', MOMENTS/'clifford_tail/verify_clifford_tail.py',
         [*common, '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/EXTENSIONS/'exact_distance/build/lib/lean')],
         MOMENTS/'clifford_tail/clifford_tail_verification.json'),
        ('scalar_affinity_range', RANGES/'scalar_range/verify_scalar_range.py',
         [*common, '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/MOMENTS/'fourth_kernel/verified/lib/lean')],
         RANGES/'scalar_range/scalar_range_verification.json'),
        ('faithful_atomic_realization', RANGES/'faithful_realization/verify_realization.py',
         [*common, '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/EXTENSIONS/'thermal_envelope/build/lib/lean'),
          '--include', str(repo/MOMENTS/'fourth_kernel/verified/lib/lean'),
          '--include', str(repo/MOMENTS/'fourth_moment/build/lib/lean'),
          '--include', str(repo/MOMENTS/'faithful_states/build/lib/lean')],
         RANGES/'faithful_realization/realization_verification.json'),
        ('faithful_exact_range', RANGES/'faithful_range/verify_range.py',
         [*common, '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/EXTENSIONS/'thermal_envelope/build/lib/lean'),
          '--include', str(repo/MOMENTS/'fourth_kernel/verified/lib/lean'),
          '--include', str(repo/MOMENTS/'fourth_moment/build/lib/lean'),
          '--include', str(repo/MOMENTS/'faithful_states/build/lib/lean'),
          '--include', str(repo/RANGES/'scalar_range/verified/lib/lean'),
          '--include', str(repo/RANGES/'faithful_realization/build/lib/lean')],
         RANGES/'faithful_range/range_verification.json'),
        ('centered_spectral_affinity', RANGES/'centered_affinity/verify_centered.py',
         [*common, '--include', str(repo/FORMAL/'reproduction/build/lib/lean'),
          '--include', str(repo/FORMAL/'thermal_matrix/build/lib/lean'),
          '--include', str(repo/MOMENTS/'faithful_states/build/lib/lean')],
         RANGES/'centered_affinity/centered_verification.json'),
        ('scalar_chernoff_endpoint', RANGES/'chernoff_scalar/verify_chernoff.py',
         common, RANGES/'chernoff_scalar/chernoff_verification.json'),
    ]
    summary = {'lean_version': version, 'mathlib_commit': revision,
               'source_manifest_sha256': sha(package/'source_manifest.json'),
               'source_file_count': len(manifest['files']),
               'repository_commit': subprocess.check_output(
                   ['git', '-C', repo, 'rev-parse', 'HEAD'], text=True).strip(),
               'stages': [], 'passed': False}
    env = os.environ.copy()
    env['LEAN_NUM_THREADS'] = '1'
    env['PATH'] = str(lean.parent) + os.pathsep + env['PATH']
    try:
        for name, runner, options, receipt in stages:
            started = time.monotonic()
            # All project artifacts in a component are freshly generated.
            build = (repo/runner).parent/'build'
            if build.exists():
                shutil.rmtree(build)
            command = [sys.executable, str(repo/runner), *options]
            with (output/(name+'.log')).open('w') as stream:
                process = subprocess.Popen(command, cwd=repo, env=env,
                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
                assert process.stdout is not None
                for line in process.stdout:
                    stream.write(line)
                    stream.flush()
                    print(line, end='', flush=True)
                code = process.wait()
            evidence = output/name
            evidence.mkdir(exist_ok=True)
            component = (repo/runner).parent
            for path in component.rglob('*'):
                if path.is_file() and 'build' not in path.relative_to(component).parts \
                        and path.suffix in {'.json', '.log'}:
                    target = evidence/path.relative_to(component)
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(path, target)
            record = json.loads((repo/receipt).read_text()) if (repo/receipt).is_file() else {}
            passed = code == 0 and record.get('passed') is True
            summary['stages'].append({'name': name, 'exit_code': code,
                'passed': passed, 'seconds': round(time.monotonic()-started, 3),
                'receipt': str(receipt),
                'receipt_sha256': sha(repo/receipt) if (repo/receipt).is_file() else None})
            if not passed:
                raise RuntimeError('Verification stage failed: '+name)
        drift = [entry['path'] for entry in manifest['files']
                 if sha(repo/entry['path']) != entry['sha256']]
        summary['source_drift'] = drift
        summary['passed'] = not drift
    except Exception as exc:
        summary['error'] = f'{type(exc).__name__}: {exc}'
    finally:
        (output/'verification_summary.json').write_text(json.dumps(summary, indent=2)+'\n')
    print(json.dumps(summary, indent=2))
    return 0 if summary['passed'] else 1


if __name__ == '__main__':
    raise SystemExit(main())
