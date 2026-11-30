"""Independent exact optimality verifier for equal-marginal scheduling certificates.

Usage: python verify_independent.py qbench_100_sparse.json proof7.json [proof9.json ...]
Only the Python standard library is needed. The input supplies the public planted
schedule. The lower bound is checked using only the actual traffic matrix.
"""
from collections import Counter
from pathlib import Path
import argparse
import json


def require(ok, message):
    if not ok:
        raise ValueError(message)


def verify_upper(instance):
    n, scale = instance["n"], instance["scale"]
    weights, orders = instance["weights"], instance["permutations"]
    require(len(orders) == n * len(weights), "permutation data length")
    require(sum(weights) == scale, "total weight")
    result = [0] * (n*n)
    for i, weight in enumerate(weights):
        perm = orders[i*n:(i+1)*n]
        require(type(weight) is int and weight > 0, "nonpositive or noninteger upper-bound weight")
        require(sorted(perm) == list(range(1, n+1)), "invalid permutation")
        for row, col in enumerate(perm):
            result[row*n+col-1] += weight
    require(result == instance["scaled_doubly_stochastic_matrix"], "matrix reconstruction")
    return len(weights)


def line(instance, index):
    n = instance["n"]
    require(type(index) is int and 0 <= index < 2*n, "invalid line index")
    m = instance["scaled_doubly_stochastic_matrix"]
    cells = m[index*n:(index+1)*n] if index < n else m[index-n::n]
    return Counter(value for value in cells if value)


def minimum_charges(values, charges, limit):
    """Minimum cost of each nonempty subtotal, considering subsets costing < limit."""
    # Sorting the charges allows early termination as soon as the budget is exceeded.
    items = sorted(zip(charges, values))
    best = {}
    def collect(start, subtotal, cost):
        for j in range(start, len(items)):
            charge, value = items[j]
            new_cost = cost + charge
            if new_cost >= limit:
                break
            key = subtotal + value
            previous = best.get(key)
            if previous is None or new_cost < previous:
                best[key] = new_cost
            collect(j + 1, key, new_cost)
    collect(0, 0, 0)
    return best


def verify(instance, proof):
    upper = verify_upper(instance)
    left, right = (line(instance, i) for i in proof["axes"])
    common = left & right
    size = sum(left.values()) + sum(right.values())
    a, b = proof["unmatchedA"], proof["unmatchedB"]
    require(Counter(a) == left - common and Counter(b) == right - common, "residual line multisets")
    charges = proof["cost"]
    scale = proof["scale"]
    require(len(charges) == len(a)+len(b) and a and b, "charge dimensions")
    require(all(type(c) is int and c >= 0 for c in charges) and type(scale) is int and scale > 0,
            "invalid integer costs or denominator")
    ca, cb = charges[:len(a)], charges[len(a):]
    min_a = minimum_charges(a, ca, scale - min(cb))
    min_b = minimum_charges(b, cb, scale - min(ca))
    for subtotal in min_a.keys() & min_b.keys():
        require(min_a[subtotal] + min_b[subtotal] >= scale,
                f"undercharged balanced block at subtotal {subtotal}")
    component_bound = sum(common.values()) + sum(charges)//scale
    lower = size - component_bound
    require(lower == upper, f"bounds do not meet ({lower}, {upper})")
    print(f'{instance["id"]}: {size} positive cells, at most {component_bound} components; '
          f'{lower} terms necessary, {upper} terms verified exactly. '
          f'Residual charge {sum(charges)}/{scale}.')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("instances", type=Path)
    parser.add_argument("certificates", type=Path, nargs="+")
    args = parser.parse_args()
    instances = json.loads(args.instances.read_text())
    for file in args.certificates:
        cert = json.loads(file.read_text())
        verify(instances[str(cert["k"])], cert)
