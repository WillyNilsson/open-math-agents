"""Exact score bounds for finite best–worst experiments. Standard-library Python."""
from itertools import combinations, permutations, product
from math import factorial


def _validate(n, weights):
    if n < 2:
        raise ValueError("use at least two alternatives")
    clean = {}
    for menu, scores in weights.items():
        if not isinstance(menu, frozenset) or len(menu) < 2 or not menu <= set(range(n)):
            raise ValueError("menus must be frozensets of at least two alternatives from range(n)")
        for (best, worst), score in scores.items():
            if best not in menu or worst not in menu or best == worst or not isinstance(score, int):
                raise ValueError("invalid best/worst response or nonintegral score")
        if scores:
            clean[menu] = scores
    return clean


def _parts(n):
    items = tuple(range(n))
    first_size = (n + 2) // 3
    second_size = (n + 1) // 3
    for first in combinations(items, first_size):
        rest = tuple(i for i in items if i not in first)
        for second in combinations(rest, second_size):
            yield first, second, tuple(i for i in rest if i not in second)


def _tables(parts, weights):
    orders = [list(permutations(part)) for part in parts]
    edges = [(0, 1), (1, 2), (2, 0)]
    scores = [
        [[0] * len(orders[j]) for _ in orders[i]] for i, j in edges
    ]
    for menu, pay in weights.items():
        occupied = [i for i, part in enumerate(parts) if menu.intersection(part)]
        first, last = occupied[0], occupied[-1]
        # Pay a one-block menu on its outgoing edge; the other index is a dummy.
        edge = first if first == last else {(0, 1): 0, (1, 2): 1, (0, 2): 2}[first, last]
        i, j = edges[edge]
        bests = [next(x for x in order if x in menu) for order in orders[first]]
        worsts = [next(x for x in reversed(order) if x in menu) for order in orders[last]]
        for u, row in enumerate(scores[edge]):
            for v in range(len(row)):
                best = bests[u if i == first else v]
                worst = worsts[u if i == last else v]
                row[v] += pay.get((best, worst), 0)
    return scores


def score_partition_function(n, weights):
    """Return (Z, base, offset) with Z=sum_over_rankings base**(score+offset).

    Exact integer arithmetic is intended for modest weights. Sparse input omits
    menus or outcomes with score zero. A menu's offset is applied ONCE for each
    ranking; including zero in its minimum can safely overestimate that offset.
    """
    weights = _validate(n, weights)
    shifts = {m: -min(0, min(s.values())) for m, s in weights.items()}
    offset = sum(shifts.values())
    shifted = {
        menu: {(a, b): scores.get((a, b), 0) + shifts[menu]
               for a, b in permutations(menu, 2)}
        for menu, scores in weights.items()
    }
    base = factorial(n) + 1
    total = 0
    for parts in _parts(n):
        values = _tables(parts, shifted)
        ab, bc, ca = [
            [[base ** score for score in row] for row in table]
            for table in values
        ]
        # trace((AB)(BC)(CA)), without instantiating complete rankings.
        ca_columns = list(zip(*ca))
        bc_ca = [[sum(b * c for b, c in zip(row, col))
                  for col in ca_columns] for row in bc]
        total += sum(ab[a][b] * bc_ca[b][a]
                     for a, b in product(range(len(ab)), range(len(bc))))
    return total, base, offset


def exact_bound(n, weights):
    total, base, offset = score_partition_function(n, weights)
    degree = 0
    while total >= base:
        total //= base
        degree += 1
    return degree - offset


def direct_histogram(n, weights):
    """Independent exhaustively enumerated control for small instances."""
    hist = {}
    for order in permutations(range(n)):
        score = 0
        for menu, scores in weights.items():
            visible = [item for item in order if item in menu]
            score += scores.get((visible[0], visible[-1]), 0)
        hist[score] = hist.get(score, 0) + 1
    return hist
