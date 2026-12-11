#!/usr/bin/env python3
"""Rebuild the public prerequisite proofs and the new Majorana completion."""
from pathlib import Path
import argparse
import subprocess
import sys


def main():
    root = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean-binary', required=True)
    parser.add_argument('--dependency-root', type=Path, required=True)
    parser.add_argument('--proof-root', type=Path,
                        default=root.parent.parent / 'lean-verification-2026-12-10')
    parser.add_argument('--previous-root', type=Path,
                        default=root.parent / '2026-12-11-general-response')
    parser.add_argument('--plan', action='store_true')
    args = parser.parse_args()
    proof, previous = args.proof_root.resolve(), args.previous_root.resolve()
    extension, support = proof / 'PC3084Extension', proof / 'PC3084Lean'
    collective, trace = previous / 'collective_density', previous / 'thermal_identity'
    common = ['--lean-binary', args.lean_binary,
              '--dependency-root', str(args.dependency_root.resolve())]
    sources = ['--extension-root', str(extension), '--support-root', str(support)]
    commands = [
        [sys.executable, str(extension / 'verify_all.py'), *common,
         '--support-root', str(support)],
        [sys.executable, str(collective / 'verify_collective_density.py'), *common,
         *sources, '--trace-root', str(trace)],
        [sys.executable, str(root / 'majorana_completion/verify_majorana.py'), *common,
         *sources, '--collective-root', str(collective), '--trace-root', str(trace)],
    ]
    for command in commands:
        if not Path(command[1]).is_file():
            raise SystemExit('Missing public prerequisite: ' + command[1])
        print('Command:', repr(command), flush=True)
        if not args.plan:
            subprocess.run(command, check=True)
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
