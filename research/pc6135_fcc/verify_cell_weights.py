#!/usr/bin/env python3
"""Independent exact enumeration of the weighted 13-particle FCC cell."""
from fractions import Fraction as F
from itertools import product, combinations
import json

def norm(v):
    return sum(x*x for x in v)

def sub(u, v):
    return tuple(x-y for x, y in zip(u, v))

roots = [v for v in product(range(-1, 2), repeat=3) if norm(v) == 2]
assert len(roots) == 12
beta = {1:F(1,8), 2:F(1,4), 3:F(1,2), 4:F(1)}
coefficients = {1:F(1,2), 2:F(1,2), 3:F(3), 4:F(2)}
pair_counts = {k:sum(norm(sub(u,v)) == 2*k for u,v in combinations(roots,2))
               for k in range(1,5)}
assert list(pair_counts.values()) == [24,12,24,6]

for v in roots:
    for k in range(1,5):
        neighbors = [u for u in roots if norm(sub(v,u)) == 2*k]
        force = tuple(beta[k]*sum(v[i]-u[i] for u in neighbors)
                      + (F(1,4)*v[i] if k == 1 else 0) for i in range(3))
        assert force == tuple(coefficients[k]*x for x in v)

displacements = [v for v in product(range(-2,3), repeat=3)
                 if sum(v)%2 == 0 and norm(v) in (2,4,6,8)]
common_counts = {1:4,2:4,3:2,4:1}
shell_counts = {}
for k in range(1,5):
    shell = [v for v in displacements if norm(v) == 2*k]
    shell_counts[k] = len(shell)
    for p in shell:
        common = sum(norm(sub(w,p)) == 2 for w in roots)
        assert common == common_counts[k]
        coverage = common*beta[k] + (F(1,2) if k == 1 else 0)
        assert coverage == 1
assert list(shell_counts.values()) == [12,6,24,12]
assert [12*F(1,4)+pair_counts[1]*beta[1],
        pair_counts[2]*beta[2],pair_counts[3]*beta[3],pair_counts[4]*beta[4]] == [6,3,12,6]
assert tuple(sum(v[i] for v in roots) for i in range(3)) == (0,0,0)

print(json.dumps({
    'status':'all exact weighted-cell certificates passed',
    'coordinate_normalization':'integer D3 roots divided by sqrt(2)',
    'spoke_weight':'1/4',
    'rim_weights':{str(k):str(v) for k,v in beta.items()},
    'unordered_rim_pair_counts':pair_counts,
    'fcc_shell_counts':shell_counts,
    'common_unit_neighbor_counts':common_counts,
    'weighted_force_coefficients':{str(k):str(v) for k,v in coefficients.items()},
    'bulk_energy_coefficients':[6,3,12,6],
    'pressure_coefficients_in_h':[6,6,36,24],
    'scope':'finite cell and incidence identities; no open-class crystallization theorem'
},indent=2))
