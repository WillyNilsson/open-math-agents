#!/usr/bin/env python3
"""Exhaustively check a lotto design; Python standard library only."""
from itertools import combinations
from collections import Counter
from math import comb
from pathlib import Path
import json
import sys


def read_design(path):
    parameters = {}
    blocks = []
    for line in Path(path).read_text().splitlines():
        if not line.strip() or line.lstrip().startswith('#'):
            continue
        if ':' in line:
            name, value = line.split(':', 1)
            parameters[name.strip()] = int(value)
        else:
            blocks.append(tuple(map(int, line.split())))
    if set(parameters) != {'v', 'k', 't', 'm'}:
        raise ValueError('Expected exactly v, k, t, m headers.')
    v, k, t, m = (parameters[x] for x in ('v', 'k', 't', 'm'))
    if not (1 <= t <= min(k, m) <= max(k, m) <= v):
        raise ValueError('Invalid parameters.')
    for block in blocks:
        if len(block) != k or len(set(block)) != k:
            raise ValueError('A block must contain k distinct points.')
        if not all(1 <= point <= v for point in block):
            raise ValueError('Point out of range.')
    if len(set(map(frozenset, blocks))) != len(blocks):
        raise ValueError('Repeated blocks.')
    if not blocks:
        raise ValueError('No blocks.')
    return parameters, blocks


def check(path):
    parameters, blocks = read_design(path)
    v, t, m = (parameters[x] for x in ('v', 't', 'm'))
    masks = [sum(1 << (x-1) for x in block) for block in blocks]
    histogram = Counter()
    for draw in combinations(range(v), m):
        mask = sum(1 << point for point in draw)
        score = max((mask & block).bit_count() for block in masks)
        if score < t:
            raise ValueError(f'Uncovered draw: {[x+1 for x in draw]}')
        histogram[score] += 1
    assert sum(histogram.values()) == comb(v, m)
    return dict(parameters=parameters, blocks=len(blocks),
                draws_checked=comb(v, m), uncovered=0,
                maximum_intersection_histogram=dict(sorted(histogram.items())))


if __name__ == '__main__':
    path = sys.argv[1] if len(sys.argv) > 1 else Path(__file__).with_name('25.9.3.6.txt')
    print(json.dumps(check(path), indent=2))
