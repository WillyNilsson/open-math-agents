#!/usr/bin/env python3
"""Independent exact coverage checks and obstruction implementation checks.

Coverage is verified from the ACTUAL supplied blocks, grouping points only
after reading their memberships. Every possible six-subset type is checked
and counted with its exact binomial multiplicity. Random obstruction tests
exercise code; the universal obstruction statement is proved in THEOREM.md.
"""
from collections import Counter
from math import comb
from pathlib import Path
import json
import random
from family import construct, four_capacity, five_capacity, uncovered_four, write_design


def check_covering(v, k, blocks):
    blocks = [set(b) for b in blocks]
    points = set(range(1, v + 1))
    assert all(len(b) == k and b <= points for b in blocks)
    assert len({frozenset(b) for b in blocks}) == len(blocks)
    types = Counter(sum((x in b) << i for i, b in enumerate(blocks)) for x in points)
    types = sorted(types.items())
    histogram = Counter()
    type_selections = 0

    def visit(i, left, hits, multiplicity):
        nonlocal type_selections
        if i == len(types):
            if left:
                return
            type_selections += 1
            largest = max(hits)
            assert largest >= 3, ('Uncovered type selection', v, k, hits)
            histogram[largest] += multiplicity
            return
        mask, population = types[i]
        for take in range(min(left, population) + 1):
            visit(i + 1, left - take,
                  [h + take * ((mask >> b) & 1) for b, h in enumerate(hits)],
                  multiplicity * comb(population, take))

    visit(0, 6, [0] * len(blocks), 1)
    assert sum(histogram.values()) == comb(v, 6)
    return {'v': v, 'k': k, 'blocks': len(blocks), 'six_subsets': comb(v, 6),
            'membership_types': len(types), 'six_type_selections': type_selections,
            'maximum_intersection_histogram': dict(sorted(histogram.items()))}


def main():
    root = Path(__file__).parent
    cases = json.loads((root / 'table-comparison.json').read_text())
    witness_dir = root / 'witnesses'
    witness_dir.mkdir(exist_ok=True)
    witnesses = []
    for row in cases:
        v, k = row['v'], row['k']
        blocks = construct(v, k)
        assert len(blocks) == 5
        result = check_covering(v, k, blocks)
        result['file'] = f'{v}.{k}.3.6.txt'
        write_design(witness_dir / result['file'], v, k, blocks)
        witnesses.append(result)

    construction_checks = []
    for k in [*range(3, 101), 257, 1000]:
        candidates = sorted({max(k, 6), k + 3, k + 4, 2*k + 1, 2*k + 2,
                             four_capacity(k), four_capacity(k) + 1, five_capacity(k)})
        for v in candidates:
            if max(k, 6) <= v <= five_capacity(k):
                construction_checks.append(check_covering(v, k, construct(v, k)))

    targeted = [
        (9, 3, [[1,2,3], [4,7,8], [5,7,9], [6,8,9]]),
        (11, 4, [[1,2,3,4], [5,8,9,11], [6,8,10,11], [7,9,10,11]]),
        (11, 4, [[1,2,3,7], [4,7,8,9], [5,8,10,11], [6,9,10,11]]),
        (11, 4, [[1,2,3,4], [5,7,8,9], [6,7,10,11], [8,9,10,11]]),
        (24, 9, [list(range(1,10))] * 4),
        (100, 4, [[51,52,53,54]] * 4),
    ]
    obstruction_examples = []
    for v, k, blocks in targeted:
        result = uncovered_four(v, k, blocks)
        result.update(v=v, k=k)
        obstruction_examples.append(result)
    branches = {row['branch'] for row in obstruction_examples}
    assert branches == {'two-rich-blocks', 'k-plus-three-private',
                        'k-minus-one-rich-private', 'isolated-k-and-private-110'}

    rng = random.Random(2026120104)
    for _ in range(3000):
        k = rng.randint(3, 50)
        v = rng.randint(four_capacity(k) + 1, 4*k + 10)
        support = rng.randint(k, v)
        blocks = [rng.sample(range(1, support + 1), k) for _ in range(4)]
        result = uncovered_four(v, k, blocks)
        draw = set(result['six_set'])
        assert len(draw) == 6 and draw <= set(range(1, v+1))
        assert all(len(draw & set(b)) <= 2 for b in blocks)

    report = {
        'witnesses': witnesses,
        'sum_witness_six_subsets': sum(r['six_subsets'] for r in witnesses),
        'boundary_constructions_checked': len(construction_checks),
        'k_values_checked': [*range(3,101),257,1000],
        'largest_construction_check': max(construction_checks, key=lambda x:x['six_subsets']),
        'targeted_obstruction_examples': obstruction_examples,
        'random_obstruction_checks': 3000,
        'random_seed': 2026120104,
        'universal_theorem_basis': 'Mathematical proof in THEOREM.md; finite checks validate implementations.'}
    (root/'verification.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({k:v for k,v in report.items() if k not in ['witnesses','k_values_checked']},indent=2))


if __name__ == '__main__':
    main()
