#!/usr/bin/env python3
"""Parse the pinned Danielsen-Parker codes10.mag graph data, without eval."""
import hashlib
from pathlib import Path
import re
import sys

EXPECTED = 'a2497e501aca71b19f470018ee46f5af15f54f1237d3be12f61f9de905441d64'


def main(source, destination):
    raw = Path(source).read_bytes()
    if hashlib.sha256(raw).hexdigest() != EXPECTED:
        raise ValueError('Input differs from the pinned codes10.mag data')
    matrices = re.findall(r'G(\d+) := Matrix\(F, 10, 10,\[([^\]]+)\]\);', raw.decode())
    if len(matrices) != 3990:
        raise ValueError('Expected exactly 3990 graph matrices')
    output = ['10']
    for expected_index, (index, text) in enumerate(matrices, 1):
        if int(index) != expected_index:
            raise ValueError('Unexpected representative ordering')
        entries = text.split(',')
        if len(entries) != 100:
            raise ValueError('Expected a 10 by 10 matrix')
        adjacency = []
        for i in range(10):
            mask = 0
            for j in range(10):
                value = entries[10*i+j].strip()
                if i == j:
                    if value != 'w':
                        raise ValueError('Diagonal must be w')
                else:
                    if value not in ('0', '1'):
                        raise ValueError('Off-diagonal must be binary')
                    mask |= int(value) << j
            adjacency.append(mask)
        if any(((adjacency[i] >> j) & 1) != ((adjacency[j] >> i) & 1)
               for i in range(10) for j in range(10)):
            raise ValueError('Graph is not symmetric')
        output.append(' '.join(map(str, adjacency)))
    Path(destination).write_text('\n'.join(output)+'\n')


if __name__ == '__main__':
    if len(sys.argv) != 3:
        raise SystemExit('Usage: python parse_graph_database.py codes10.mag graphs10.txt')
    main(*sys.argv[1:])
