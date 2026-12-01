#!/usr/bin/env python3
"""Explicit 6-draw/3-intersection covering families and four-block obstructions.

Pure Python. All points are labelled 1 through v. See THEOREM.md for the
universal mathematical proof; finite verification is in verify_family.py.
"""
from collections import Counter


def four_capacity(k):
    return (5 * k + 1) // 2


def five_capacity(k):
    return 8 * k // 3


def _partition(sizes):
    result, start = [], 1
    for size in sizes:
        result.append(set(range(start, start + size)))
        start += size
    return result


def _restrict_and_pad(blocks, v, k):
    universe = set(range(1, v + 1))
    result = []
    for block in blocks:
        b = block & universe
        b.update(sorted(universe - b)[:k - len(b)])
        assert len(b) == k
        result.append(b)
    return result


def construct(v, k):
    """Return an optimal family in each of the ranges established here."""
    if k < 3 or v < max(k, 6):
        raise ValueError('Require k >= 3 and v >= max(k, 6).')
    if v <= k + 3:
        return [set(range(1, k + 1))]
    if v <= 2 * k + 1:
        return [set(range(1, k + 1)), set(range(v - k + 1, v + 1))]
    if v <= four_capacity(k):
        q, odd = divmod(k, 2)
        isolated, ab, ac, bc, private_c = _partition([k, q + odd, q, q, odd])
        blocks = [isolated, ab | ac, ab | bc, ac | bc | private_c]
        assert len(set.union(*blocks)) == four_capacity(k)
        return _restrict_and_pad(blocks, v, k)
    if v <= five_capacity(k):
        q, r = divmod(k, 3)
        abc_sizes = [q + (i < r) for i in range(3)]
        de_size = k - max(abc_sizes)
        isolated, a, b, c, d, e = _partition(
            [k, *abc_sizes, de_size // 2, de_size - de_size // 2])
        blocks = [isolated, c | d | e, b | d | e, a | d | e, a | b | c]
        assert len(set.union(*blocks)) == five_capacity(k)
        return _restrict_and_pad(blocks, v, k)
    raise ValueError('Parameters are outside the proved construction range.')


def uncovered_four(v, k, blocks):
    """Construct an uncovered six-set for ANY four blocks above the threshold.

    The result includes a concrete obstruction for the ORIGINAL input, even
    when restriction, padding and normalization were needed. No SAT solver
    and no exhaustive six-subset enumeration are used.
    """
    if k < 3 or v <= four_capacity(k):
        raise ValueError('Require k >= 3 and v > floor((5*k+1)/2).')
    original = [set(b) for b in blocks]
    universe = set(range(1, v + 1))
    if len(original) != 4 or any(len(b) != k or not b <= universe for b in original):
        raise ValueError('Require four k-subsets of 1..v; repeated blocks are allowed.')
    v0 = four_capacity(k) + 1
    points = set(range(1, v0 + 1))
    current = _restrict_and_pad(original, v0, k)
    reduced = [b.copy() for b in current]
    history = []
    while True:
        degree = Counter(x for b in current for x in b)
        unused = points - degree.keys()
        if not unused:
            break
        y = min(unused)
        x = min(x for x, d in degree.items() if d >= 2)
        i = next(i for i, b in enumerate(current) if x in b)
        current[i].remove(x)
        current[i].add(y)
        history.append((i, x, y))
    private = [sorted(x for x in b if degree[x] == 1) for b in current]
    rich = [i for i in range(4) if len(private[i]) >= 2]
    p = sum(map(len, private))
    assert p >= 2 * v0 - 4 * k
    if len(rich) >= 2:
        i, j = rich[:2]
        outside = sorted(points - current[i] - current[j])
        draw = set(private[i][:2] + private[j][:2] + outside[:2])
        branch = 'two-rich-blocks'
    else:
        assert len(rich) == 1 and k + 2 <= p <= k + 3
        i = rich[0]
        others = [j for j in range(4) if j != i]
        if p == k + 3:
            assert len(private[i]) == k
            assert all(len(private[j]) == 1 for j in others)
            shared = min(x for x in points if degree[x] == 2)
            draw = set(private[i][:2] + [private[j][0] for j in others] + [shared])
            branch = 'k-plus-three-private'
        else:
            assert k % 2 == 0 and all(d <= 2 for d in degree.values())
            if len(private[i]) == k - 1:
                assert all(len(private[j]) == 1 for j in others)
                shared = min(x for x in points - current[i] if degree[x] == 2)
                draw = set(private[i][:2] + [private[j][0] for j in others] + [shared])
                branch = 'k-minus-one-rich-private'
            else:
                assert len(private[i]) == k
                a, b = [j for j in others if len(private[j]) == 1]
                c = next(j for j in others if not private[j])
                ac = min(current[a] & current[c])
                bc = min(current[b] & current[c])
                draw = set(private[i][:2] + [private[a][0], private[b][0], ac, bc])
                branch = 'isolated-k-and-private-110'
    assert len(draw) == 6 and all(len(draw & b) <= 2 for b in current)
    for i, x, y in reversed(history):
        if x in draw and y not in draw:
            draw.remove(x)
            draw.add(y)
        current[i].remove(y)
        current[i].add(x)
        assert len(draw) == 6 and all(len(draw & b) <= 2 for b in current)
    assert current == reduced
    assert all(len(draw & b) <= 2 for b in original)
    return {'six_set': sorted(draw), 'intersections': [len(draw & b) for b in original],
            'branch': branch, 'normalization_swaps': len(history),
            'restricted_points': v - v0}


def write_design(path, v, k, blocks):
    from pathlib import Path
    lines = [f'v: {v}', f'k: {k}', 't: 3', 'm: 6']
    lines += [' '.join(map(str, sorted(b))) for b in blocks]
    Path(path).write_text('\n'.join(lines) + '\n')
