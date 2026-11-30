"""Exact pentagon bound and five-way counterexample. Python 3.10+, standard library."""
from fractions import Fraction as F
from itertools import combinations, permutations
from collections import defaultdict

LABELS = tuple(range(5))
FULL = LABELS
RANKINGS = list(permutations(LABELS))
MENUS = [s for size in range(2, 6) for s in combinations(LABELS, size)]
CELLS = [(s, i, j) for s in MENUS for i, j in permutations(s, 2)]
EVENTS = [((0, 1, 2), 0, 1), ((0, 1, 3), 0, 1),
          ((0, 1, 2, 3), 0, 1), ((0, 1, 2, 3), 0, 2)]
UPPER_ORBITS = {"01234": F(1, 10), "01324": F(1, 3), "01423": F(7, 30),
                "02314": F(4, 15), "02413": F(1, 15)}

def require(condition, message):
    if not condition:
        raise ValueError(message)

def profile(ranking, menu):
    restricted = [j for j in ranking if j in menu]
    return restricted[0], restricted[-1]

def adjacent(a, b):
    return (a - b) % 5 in (1, 4)

def orbit(r):
    return {tuple((a + sign * x) % 5 for x in order) for a in LABELS
            for sign in (-1, 1) for order in (r, r[::-1])}

def observations(measure):
    values = defaultdict(F)
    for r, mass in measure.items():
        for s in MENUS:
            a, b = profile(r, s)
            values[s, a, b] += mass
    return {k: values[k] for k in CELLS}

def main():
    groups = sorted({min(orbit(r)) for r in RANKINGS})
    require(len(groups) == 8, "Unexpected number of ranking orbits")
    upper = {}
    for rep in groups:
        group = orbit(rep)
        f = [F(sum(profile(r, s) == (a, b) for r in group), len(group))
             for s, a, b in EVENTS]
        score = F(9, 20) + f[0] - F(3, 2)*f[1] + 6*f[2] - 2*f[3]
        edge = int(adjacent(rep[0], rep[-1]))
        require(score >= edge, "Invalid upper-bound coefficient")
        label = ''.join(map(str, rep))
        mass = UPPER_ORBITS.get(label, 0)
        upper.update({r: mass/F(len(group)) for r in group})
        print(label, len(group), *[20*v for v in f], edge, score-edge, mass)

    require(len(upper) == 120 and sum(upper.values()) == 1, "Population is incomplete")
    high = observations(upper)
    low = observations({tuple((2*j)%5 for j in r): w for r,w in upper.items()})
    bad = {k: (F(1, len(s)*(len(s)-1)) if len(s)<5 else
               F(2, 25) if adjacent(a, b) else F(1, 50)) for k in CELLS
           for s,a,b in [k]}
    for k in CELLS:
        s,a,b = k
        if len(s) < 5:
            require(low[k] == high[k] == F(1,len(s)*(len(s)-1)),
                    "Incorrect proper-menu margin")
        else:
            require(high[k] == (F(7,100) if adjacent(a,b) else F(3,100)),
                    "Upper endpoint population error")
            require(low[k] == (F(3,100) if adjacent(a,b) else F(7,100)),
                    "Lower endpoint population error")
        require(bad[k] == F(5,4)*high[k] - F(1,4)*low[k],
                "Counterexample violates an affine equality")

    for s in MENUS:
        require(sum(bad[s,a,b] for a,b in permutations(s,2)) == 1, "Bad menu mass")
    bm_count = 0
    for a,b in permutations(FULL,2):
        others = sorted(set(FULL)-{a,b})
        for size in range(4):
            for removed in combinations(others,size):
                z = F(0)
                for t in range(size+1):
                    for deleted in combinations(removed,t):
                        s = tuple(i for i in FULL if i not in deleted)
                        z += (-1)**(size-t) * bad[s,a,b]
                require(z>0, "A Block–Marschak inequality failed strict positivity")
                bm_count += 1
    require(sum(bad[FULL,a,b] for a,b in permutations(FULL,2) if adjacent(a,b)) == F(4,5),
            "Incorrect pentagon total")
    print(f"Verified 120 rankings, 160 observations, {bm_count} strict BM inequalities.")
    print("Sharp interval [3/10, 7/10]. Counterexample 4/5.")

if __name__ == '__main__':
    main()
