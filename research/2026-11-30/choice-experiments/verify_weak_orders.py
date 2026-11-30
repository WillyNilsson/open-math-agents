"""Independent finite tests of the tied-best-set restricted graph. Python 3."""
from math import comb, factorial, prod


def ordered_partitions(n):
    tiers = [()]
    for i in range(n):
        atom = 1 << i
        larger = []
        for p in tiers:
            for j in range(len(p)):
                larger.append(p[:j] + (p[j] | atom,) + p[j + 1:])
            for j in range(len(p) + 1):
                larger.append(p[:j] + (atom,) + p[j:])
        tiers = larger
    return tiers


def predicted_edge(p, q):
    """Return prefix and three disjoint changed groups, or None for no edge."""
    above = 0
    while p and q and p[0] == q[0]:
        above |= p[0]
        p, q = p[1:], q[1:]
    if not p or not q:
        return None
    u, t = p[0], q[0]
    if t & ~u and (len(p) < 2 or p[1] != t & ~u):
        return None
    if u & ~t and (len(q) < 2 or q[1] != u & ~t):
        return None
    if p[1 + bool(t & ~u):] != q[1 + bool(u & ~t):]:
        return None
    return above, (u & ~t, u & t, t & ~u)


def predicted_count(n):
    # Coefficients of B(z) = 1/(2-exp(z)), obtained by selecting the first tier.
    ordered_counts = [1]
    for size in range(1, n + 1):
        ordered_counts.append(sum(comb(size, k) * ordered_counts[size-k]
                                  for k in range(1, size+1)))
    directed = 0
    for k in range(1, n+1):
        for prefix_n in range(n-k+1):
            suffix_n = n - k - prefix_n
            arrangements = ordered_counts[prefix_n] * ordered_counts[suffix_n]
            directed += (comb(n, k) * comb(n-k, prefix_n)
                         * (3**k - 3) * arrangements)
    return directed // 2


def check(n):
    rankings = ordered_partitions(n)
    menus = [s for s in range(1, 1 << n) if s.bit_count() > 1]
    tables = [tuple(next(tier & s for tier in order if tier & s) for s in menus)
              for order in rankings]
    matching = [{} for s in menus]
    representatives = {}
    for i, (order, row) in enumerate(zip(rankings, tables)):
        representatives.setdefault(tuple(t.bit_count() for t in order), i)
        bit = 1 << i
        for by_answer, top in zip(matching, row):
            by_answer[top] = by_answer.get(top, 0) | bit
    edge_count = 0
    for sizes, i in representatives.items():
        multiplicity = factorial(n) // prod(factorial(k) for k in sizes)
        for j, q in enumerate(rankings):
            if i == j:
                continue
            mask = (1 << len(rankings)) - 1
            for by_answer, a, b in zip(matching, tables[i], tables[j]):
                mask &= by_answer[a] | by_answer[b]
            data = predicted_edge(rankings[i], q)
            assert (mask.bit_count() == 2) == (data is not None)
            if data:
                above, groups = data
                labels = {s for s, a, b in zip(menus, tables[i], tables[j]) if a != b}
                expected = {s for s in menus if not s & above
                            and sum(bool(s & g) for g in groups) >= 2}
                assert labels == expected
                edge_count += multiplicity
    assert edge_count % 2 == 0 and edge_count // 2 == predicted_count(n)
    print(f"Tied-best-set reports, n={n}: {len(rankings)} weak orders, "
          f"{edge_count // 2} restricted edges; all interval and label checks passed.")


if __name__ == "__main__":
    for size in range(2, 7):
        check(size)
