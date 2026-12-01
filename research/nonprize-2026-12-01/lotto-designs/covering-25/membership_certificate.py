#!/usr/bin/env python3
"""Encode a complete small-block covering problem and optionally emit a DRUP proof.

All ordered block families are represented by point-membership multiplicities.
Requires python-sat==1.9.dev25. No symmetry restriction is imposed.
"""
import argparse
import hashlib
import json
from pathlib import Path
import time

from pysat.card import CardEnc, EncType
from pysat.formula import CNF, IDPool


def forbidden_multisets(blocks, match, draw):
    types = 1 << blocks
    counts = [0] * types
    bits = [[i for i in range(blocks) if s >> i & 1] for s in range(types)]

    def visit(s, left, capacity):
        if left == 0:
            yield [(j, c) for j, c in enumerate(counts) if c]
            return
        if s == types:
            return
        maximum = min(left, min((capacity[i] for i in bits[s]), default=left))
        for count in range(maximum + 1):
            counts[s] = count
            updated = capacity.copy()
            for i in bits[s]:
                updated[i] -= count
            yield from visit(s + 1, left - count, updated)
        counts[s] = 0

    yield from visit(0, draw, [match - 1] * blocks)


def make_formula(v, k, match, draw, blocks):
    pool, formula, unary = IDPool(), CNF(), {}
    for mask in range(1 << blocks):
        limit = min(v, draw - 1) if mask == 0 else k
        for count in range(1, limit + 1):
            unary[mask, count] = pool.id((mask, count))
            if count > 1:
                formula.append([-unary[mask, count], unary[mask, count - 1]])

    def equals(literals, target):
        formula.extend(CardEnc.equals(literals, bound=target, vpool=pool,
                                     encoding=EncType.seqcounter).clauses)

    equals(list(unary.values()), v)
    for block in range(blocks):
        equals([variable for (mask, count), variable in unary.items()
                if mask >> block & 1], k)
    forbidden_count = 0
    for multiset in forbidden_multisets(blocks, match, draw):
        forbidden_count += 1
        if any(term not in unary for term in multiset):
            continue
        formula.append([-unary[term] for term in multiset])
    return formula, forbidden_count


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--v', type=int, default=25)
    p.add_argument('--k', type=int, default=9)
    p.add_argument('--match', type=int, default=3)
    p.add_argument('--draw', type=int, default=6)
    p.add_argument('--blocks', type=int, default=5)
    p.add_argument('--solve', action='store_true')
    p.add_argument('--output', type=Path, default=Path(__file__).parent)
    args = p.parse_args()
    if not (1 <= args.match <= min(args.draw, args.k) <= max(args.draw, args.k) <= args.v
            and 1 <= args.blocks <= 8):
        p.error('Invalid parameters.')
    args.output.mkdir(parents=True, exist_ok=True)
    start = time.monotonic()
    formula, count = make_formula(args.v, args.k, args.match, args.draw, args.blocks)
    stem = f'{args.v}-{args.k}-{args.match}-{args.draw}-{args.blocks}'
    cnf_path = args.output / f'{stem}.cnf'
    formula.to_file(str(cnf_path))
    result = dict(v=args.v, k=args.k, match=args.match, draw=args.draw, blocks=args.blocks,
                  variables=formula.nv, clauses=len(formula.clauses),
                  forbidden_multisets=count,
                  cnf_sha256=hashlib.sha256(cnf_path.read_bytes()).hexdigest())
    print(json.dumps(result), flush=True)
    if args.solve:
        from pysat.solvers import Glucose3
        with Glucose3(bootstrap_with=formula.clauses, with_proof=True) as solver:
            result['satisfiable'] = solver.solve()
            if result['satisfiable']:
                raise RuntimeError('A covering exists; no lower-bound certificate produced.')
            proof = solver.get_proof()
        proof_path = args.output / f'{stem}.drup'
        proof_path.write_text('\n'.join(proof) + '\n')
        result['proof_lines'] = len(proof)
        result['proof_sha256'] = hashlib.sha256(proof_path.read_bytes()).hexdigest()
    result['seconds'] = round(time.monotonic() - start, 3)
    (args.output / f'{stem}.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps(result), flush=True)


if __name__ == '__main__':
    main()
