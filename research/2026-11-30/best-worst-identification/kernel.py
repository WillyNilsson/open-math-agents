"""Construct an exact basis of all invisible signed ranking laws.

Run with Python 3.9+ for exhaustive local and reconstruction checks to size 7.
The public generator invisible_basis(n) yields (active_items, signed_ranking_law).
Linear coefficients are integers or fractions.Fraction. No external dependencies.
"""
from fractions import Fraction
from functools import lru_cache
from itertools import combinations, permutations
from math import comb, factorial


def accumulate(target, key, value):
    total = target.get(key, 0) + value
    if total:
        target[key] = total
    else:
        target.pop(key, None)


def add_scaled(target, source, scale):
    for key, value in source.items():
        accumulate(target, key, value * scale)


def cycles(image):
    """Represent a permutation by minimum-first cycles, decreasing by minimum."""
    remaining = set(range(len(image)))
    factors = []
    while remaining:
        current = min(remaining)
        cycle = []
        while current in remaining:
            remaining.remove(current)
            cycle.append(current)
            current = image[current]
        factors.append(tuple(cycle))
    return tuple(reversed(factors))


@lru_cache(None)
def bracket(cycle):
    """Expand the left-nested commutator of this list of distinct letters."""
    terms = {(cycle[:1]): 1}
    for last in cycle[1:]:
        terms = {**{word + (last,): v for word, v in terms.items()},
                 **{(last,) + word: -v for word, v in terms.items()}}
    return terms


def expand(factors):
    words = {(): 1}
    for cycle in factors:
        words = {a + b: x * y for a, x in words.items() for b, y in bracket(cycle).items()}
    return words


def delete(law, item):
    result = {}
    for word, value in law.items():
        pos = word.index(item)
        accumulate(result, word[:pos] + word[pos + 1:], value)
    return result


def observed(law, menu):
    result = {}
    for word, value in law.items():
        selected = tuple(i for i in word if i in menu)
        accumulate(result, (selected[0], selected[-1]), value)
    return result


def endpoint_column(factors):
    """Closed endpoint formulas on products of nonsingleton commutators."""
    if len(factors) >= 3:
        return {}
    if len(factors) == 2:
        p, q = factors
        sign = (-1) ** (len(q) - 1)
        return {(p[i], q[j]): sign * (-1) ** (i + j) for i in range(2) for j in range(2)}
    (p,) = factors
    if len(p) == 2:
        a, b = p
        return {(a, b): 1, (b, a): -1}
    a, b, z = p[0], p[1], p[-1]
    sign = (-1) ** (len(p) - 1)
    return {(a, z): 1, (b, z): -1, (z, a): sign, (z, b): -sign}


@lru_cache(None)
def local_model(k):
    """Return bracket symbols, endpoint columns, pivot rank and free relations."""
    assert k >= 2
    symbols = [cycles(p) for p in permutations(range(k)) if all(i != j for i, j in enumerate(p))]
    columns = [endpoint_column(f) for f in symbols]
    pivots = {}
    relations = []
    for j, column in enumerate(columns):
        residual = dict(column)
        coeff = {j: 1}
        while residual:
            row = min(residual)
            v = residual[row]
            if row not in pivots:
                pivots[row] = ({r: Fraction(a, v) for r, a in residual.items()},
                               {h: Fraction(a, v) for h, a in coeff.items()})
                break
            pivot, representation = pivots[row]
            add_scaled(residual, pivot, -v)
            add_scaled(coeff, representation, -v)
        else:
            relations.append(coeff)
    return symbols, columns, len(pivots), relations


def invisible_basis(n):
    """Yield a global basis, including all relabelings to actual active subsets."""
    items = tuple(range(n))
    for k in range(2, n + 1):
        symbols, _, _, relations = local_model(k)
        for coeff in relations:
            local = {}
            for j, v in coeff.items():
                add_scaled(local, expand(symbols[j]), v)
            for active in combinations(items, k):
                prefix = tuple(i for i in items if i not in active)
                yield active, {prefix + tuple(active[i] for i in word): v for word, v in local.items()}


def split(law, items):
    """Split a law into prefixed primitive components by exact deletion/projection."""
    def visit(v, remaining, kept, prefix):
        if not v:
            return
        if not remaining:
            yield kept, prefix, v
            return
        i, tail = remaining[0], remaining[1:]
        child = delete(v, i)
        rest = dict(v)
        for w, t in child.items():
            accumulate(rest, (i,) + w, -t)
        yield from visit(rest, tail, kept + (i,), prefix)
        yield from visit(child, tail, kept, prefix + (i,))
    return visit(law, tuple(items), (), ())


def audit(k):
    items = tuple(range(k))
    all_words = list(permutations(items))
    # Independently audit all k! basis leading terms and every full-support deletion.
    leading = set()
    for word in all_words:
        f = cycles(word)
        expanded = expand(f)
        first = tuple(x for p in f for x in p)
        assert min(expanded) == first and expanded[first] == 1
        leading.add(first)
        if all(len(p) > 1 for p in f):
            assert all(not delete(expanded, i) for i in items)
            assert observed(expanded, items) == endpoint_column(f)
    assert len(leading) == factorial(k)

    symbols, columns, rank, relations = local_model(k)
    for coeff in relations:
        result = {}
        for j, v in coeff.items():
            add_scaled(result, columns[j], v)
        assert not result and coeff[max(coeff)] == 1
    assert len(relations) + rank == len(symbols)
    assert rank == (1 if k == 2 else 2 if k == 3 else k * (k - 2))

    # Check that every global basis vector can actually be expanded. Audit one
    # deterministically chosen signed mixture on every menu independently.
    sample, count = {}, 0
    for count, (_, law) in enumerate(invisible_basis(k), start=1):
        assert law
        if count % 19 == 1:
            add_scaled(sample, law, (count % 7) + 1)
    assert sum(sample.values()) == 0
    for size in range(2, k + 1):
        for menu in combinations(items, size):
            assert not observed(sample, menu)
    obs_rank = 1 + sum(comb(k, j) * local_model(j)[2] for j in range(2, k + 1))
    assert count == factorial(k) - obs_rank

    # Exercise the constructive direct-sum expansion on a dense integer law.
    original = {w: (j * j + j + 3) % 29 - 14 for j, w in enumerate(all_words)}
    original = {w: t for w, t in original.items() if t}
    restored = {}
    for active, prefix, local in split(original, items):
        assert all(not delete(local, i) for i in active)
        for w, t in local.items():
            accumulate(restored, prefix + w, t)
    assert original == restored
    print(f"{k:>1}  {len(symbols):>5}  {rank:>5}  {len(relations):>7}  {obs_rank:>6}  {count:>6}")


if __name__ == "__main__":
    print("n    !n    r_n   localK  obsRank  globalK")
    for size in range(2, 8):
        audit(size)
    print("All exact deletion, endpoint, elimination, generation, and reconstruction checks passed.")
