"""Generate propositions from JJParser's syntax trees and compare in the Lean kernel."""
import argparse
import subprocess
from pathlib import Path


def inspect(reader, source):
    lines = subprocess.check_output([str(reader), str(source)], text=True).splitlines()
    rows = [line.split('\t', 1) for line in lines]
    params = [v for kind, v in rows if kind == 'type']
    defs = [v for kind, v in rows if kind == 'definition']
    goal, = [v for kind, v in rows if kind == 'goal']
    return params, defs, goal


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('reader', type=Path)
    parser.add_argument('algebra', type=Path)
    parser.add_argument('other', type=Path)
    args = parser.parse_args()
    reader = args.reader.resolve()
    out = ['import Exact', 'import Certificates', 'set_option autoImplicit false', '']
    for directory in (args.algebra, args.other):
        for path in sorted(directory.glob('*.p')):
            params, defs, goal = inspect(reader, path)
            name = path.stem.replace('^', '_')
            identifiers = [p[1:].split()[0] for p in params]
            if 'Individual' in ' '.join([*params, *defs, goal]):
                params.insert(0, '(Individual : Type)')
                identifiers.insert(0, 'Individual')
            telescope = ' '.join(params)
            statement = ' → '.join(defs + [goal])
            if name.startswith('ALG'):
                supplied = [s for s in ['a','cZ','cP','cL','cR','t'] if s in identifiers]
                assert set(identifiers) == set(supplied) and not defs
                original = f"TPS.{name} {' '.join(supplied)}"
                out.append(f'example {telescope} : {original} ↔ {statement} := by')
                out.append(f'  simp only [TPS.{name}, and_assoc]')
            else:
                out.append(f'example {telescope} : {statement} := by')
                out.append(f"  simpa only [and_assoc, or_assoc] using (@{name} {' '.join(identifiers)})")
    print('\n'.join(out))


if __name__ == '__main__':
    main()
