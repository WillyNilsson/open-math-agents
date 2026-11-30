"""Emit standalone Lean countermodels in the TSTP comment convention for infinite models."""
import argparse
from pathlib import Path

ROOT = Path(__file__).resolve().parent
NAMES = (288, 289, 291, 293, 297)


def standalone(n):
    goal = f'ALG{n}_5'
    exact = (ROOT / 'Exact.lean').read_text()
    pos = exact.index('def ' + goal + ' ')
    definition = exact[pos:].split('\n\n', 1)[0]
    if n == 297:
        namespace = 'TPS.RootParameter'
        body = (ROOT / 'RootParameter.lean').read_text().split('import Exact\n', 1)[1]
        body = body.split('#print axioms', 1)[0]
    else:
        namespace = 'TPS.Tree'
        parts = (ROOT / 'Countermodels.lean').read_text().split('import Exact\n', 1)[1]
        helpers = parts.split('theorem counter288', 1)[0]
        theorem = parts[parts.index(f'theorem counter{n}'):].split('\n\n', 1)[0]
        body = helpers + theorem + '\n\nend Tree\nend TPS\n'
    return ('namespace TPS\n' + definition + '\nend TPS\n' + body
            + f'\n#print axioms {namespace}.counter{n}\n')


def record(n):
    name = f'ALG{n}^5'
    header = [
        f'% Problem  : {name}, TPTP v10.0.0',
        '% System   : OpenAI ChatGPT (GPT-6 Astra Pro)',
        '% Output   : Infinite model represented by a standalone Lean development.',
        '% Checking : Extract the commented source between the SZS markers and run Lean 4.33.1.',
        '% Source   : Original TPS problem, contributed by Chad E. Brown (2009), CC BY-SA 3.0.',
        '%            AI-generated certificate and translation, CC BY-SA 3.0.',
        f'% SZS status CounterSatisfiable for {name}',
        f'% SZS output start Model for {name}',
    ]
    tail = [f'% SZS output end Model for {name}']
    return '\n'.join(header + ['% ' + line for line in standalone(n).splitlines()] + tail) + '\n'


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    models = ROOT / 'models'
    if not args.check:
        models.mkdir(exist_ok=True)
    for n in NAMES:
        path = models / f'ALG{n}^5.s'
        expected = record(n)
        if args.check:
            if path.read_text() != expected:
                raise SystemExit(f'Standalone certificate mismatch in {path.name}')
        else:
            path.write_text(expected)
