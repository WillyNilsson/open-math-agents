#!/usr/bin/env python3
"""Bounded exact local screen of candidate protected-anchor observables.

This is exploratory evidence, not a correlation-time or crossover theorem.
It checks which local birth patterns can change the recursively pruned
anchor set. It does not bound the resulting gap-weighted Dirichlet energy.
"""
from itertools import combinations
from pathlib import Path
import json


def anchors(bits, cutoff):
    # Bit zero is the permanently retained fictitious boundary anchor.
    value = bits | 1
    for gap in range(1,cutoff+1):
        value &= ~(value << gap)
    return value


def positions(bits):
    output=[]
    while bits:
        bit=bits & -bits
        output.append(bit.bit_length()-1)
        bits ^= bit
    return output


def main():
    results=[]
    for cutoff in range(1,8):
        radius=cutoff*(cutoff+1)//2
        birth=radius+3
        candidates=[i for i in range(birth-radius,birth+radius+1)
                    if i not in (birth-1,birth)]
        levels=[]
        for existing in range(1,5):
            checked=changed=0
            first=None
            for others in combinations(candidates,existing-1):
                bits=1 | (1 << (birth-1))
                for i in others:bits |= 1 << i
                before=anchors(bits,cutoff)
                after=anchors(bits | (1 << birth),cutoff)
                checked += 1
                if before != after:
                    changed += 1
                    if first is None:
                        first={'existing_excitation_offsets':
                                   sorted([i-birth for i in (*others,birth-1)]),
                               'removed_anchor_offsets':[i-birth for i in positions(before & ~after)],
                               'added_anchor_offsets':[i-birth for i in positions(after & ~before)]}
            levels.append({'existing_local_ones':existing,'patterns_checked':checked,
                           'anchor_changes':changed,'first_change':first})
            if changed:break
        results.append({'cutoff':cutoff,'local_radius':radius,
                        'minimum_existing_ones_found':levels[-1]['existing_local_ones']
                            if levels[-1]['anchor_changes'] else None,
                        'levels':levels})
    assert [row['minimum_existing_ones_found'] for row in results] == [2,3,3,4,4,4,4]
    assert sum(level['patterns_checked'] for row in results for level in row['levels']) == 44633
    report={'status':'bounded exact local screen completed','cutoffs':results,
            'scope':'Anchor-set changes only. No uniform gap-distance energy, covariance, or relaxation theorem is established by this screen.'}
    path=Path(__file__).with_name('short_gap_pruning_exploration.json')
    path.write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))


if __name__=='__main__':main()
