"""Replay exact lower certificates against an original QOBLIB instance JSON.

Usage: python verify.py INSTANCES.json PATH/TO/lower_bound.json --blocks ./short_blocks
Requires Python 3.10+ and the compiled short_blocks.cpp helper.
"""
import argparse
from collections import Counter, defaultdict
from functools import lru_cache
import json
from pathlib import Path
import subprocess


def require(condition, message):
    if not condition:
        raise ValueError(message)


def groups(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


def line(matrix, n, axis):
    require(0 <= axis < 2*n, "line index outside matrix")
    return matrix[axis*n:(axis+1)*n] if axis < n else matrix[axis-n::n]



def residual_components(values):
    """Compute the exact maximum number of nonempty zero-sum blocks on <=32 values."""
    require(len(values) <= 32 and sum(values) == 0, "invalid residual")
    middle = len(values) // 2

    def subset_sums(vals):
        pairs = [(0, 0)]
        for i, value in enumerate(vals):
            pairs += [(total + value, mask | (1 << i)) for total, mask in pairs]
        return pairs

    right = defaultdict(list)
    for total, mask in subset_sums(values[middle:]):
        right[-total].append(mask << middle)
    by_first = defaultdict(list)
    for total, mask in subset_sums(values[:middle]):
        for suffix in right.get(total, ()):
            block = mask | suffix
            if block:
                by_first[block & -block].append(block)

    @lru_cache(None)
    def maximum(remaining):
        if not remaining:
            return 0
        # The block containing the least surviving occurrence is uniquely selected.
        return 1 + max(maximum(remaining ^ b) for b in by_first[remaining & -remaining]
                       if b & remaining == b)

    return maximum((1 << len(values)) - 1)


def verify(data, cert, binary):
    key = str(cert["k"])
    instance = data[key]
    n = instance['n']
    require((instance['id'], n) == (f'B100_100_{key}', 100), "wrong instance")
    a, b = [Counter(x for x in line(instance['scaled_doubly_stochastic_matrix'], n, i) if x)
            for i in cert['axes']]
    left = cert['unmatchedA']
    right = cert['unmatchedB']
    common = sum((a & b).values())
    require(a - b == Counter(left) and b - a == Counter(right), "incorrect uncanceled entries")
    require(all(isinstance(v, int) and 0 < v <= 10000000 for v in left+right), "invalid entries")
    size = len(left) + len(right)
    d = sum(a.values()) + sum(b.values())
    goal = d - 99 - common
    t = cert['t']
    h = t + 1
    block_input = f'{len(left)} {len(right)} {t}\n' + ' '.join(map(str, left+right)) + '\n'
    result = subprocess.run([binary], input=block_input, text=True, capture_output=True, check=True)
    blocks = []
    for entry in result.stdout.splitlines():
        x, y = map(int, entry.split())
        require(x > 0 and y > 0 and x.bit_length() <= len(left) and y.bit_length() <= len(right), "invalid subset")
        blocks.append(x | (y << len(left)))
    require(len(blocks) == len(set(blocks)), "duplicate block")
    block_positions = {block: tuple(groups(block)) for block in blocks}
    leaves = 0

    def cover(node, eligible, remaining, used):
        nonlocal leaves
        if 'split' in node:
            block = int(node['split'], 16)
            require(block in eligible and (block & remaining) == block, "invalid split")
            cover(node['in'], [b for b in eligible if not b & block], remaining ^ block, used + 1)
            cover(node['out'], [b for b in eligible if b != block], remaining, used)
            return
        leaves += 1
        if 'residual' in node:
            signed = left + [-v for v in right]
            value = residual_components([signed[i] for i in groups(remaining)])
            require(value == node['residual'] and value + used < goal, "insufficient residual bound")
            return
        prices = node['y']
        den = node['scale']
        require(type(den) is int and den > 0 and len(prices) == size, "invalid dual dimensions")
        require(all(type(y) is int and y >= 0 for y in prices), "invalid dual price")
        for block in eligible:
            cost = sum(prices[i] for i in block_positions[block])
            require(cost >= (h - block.bit_count()) * den, "undercharged block")
        total = remaining.bit_count() * den + sum(prices[i] for i in groups(remaining))
        require(total < (goal - used) * h * den, "insufficient bound")

    if 'tree' in cert:
        cover(cert['tree'], blocks, (1 << size) - 1, 0)
    else:
        # Direct dual prices are complete charges, including the baseline.
        y, scale = cert['cost'], cert['scale']
        require(type(scale) is int and scale > 0 and len(y) == size, "invalid direct dual")
        require(all(type(c) is int and c*h >= scale for c in y), "undercharged long block")
        for positions in block_positions.values():
            require(sum(y[i] for i in positions) >= scale, "undercharged short block")
        require(sum(y) < goal * scale, "insufficient total charge")
        leaves = 1
    return f"{instance['id']}: {len(blocks)} short balanced blocks, {leaves} certificate leaves; exact lower bound 100."


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('instance', type=Path)
    parser.add_argument('certificate', type=Path)
    parser.add_argument('--blocks', type=Path, required=True)
    args = parser.parse_args()
    print(verify(json.loads(args.instance.read_text()), json.loads(args.certificate.read_text()),
                 args.blocks.resolve()))
