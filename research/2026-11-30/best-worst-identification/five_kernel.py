"""A rank certificate for every observational equivalence on five alternatives."""
from itertools import combinations, permutations
from sympy import Matrix, ZZ
from sympy.polys.matrices import DomainMatrix


def permutation_sign(order):
    inversions = sum(x > y for x, y in combinations(order, 2))
    return (-1) ** inversions


def rank(rows):
    return DomainMatrix.from_list(rows, ZZ).rank()


def verify():
    items = tuple(range(5))
    orders = list(permutations(items))
    index = {order: i for i, order in enumerate(orders)}
    menus = [s for n in range(2, 6) for s in combinations(items, n)]
    matrix = []
    for menu in menus:
        restrictions = [tuple(x for x in order if x in menu) for order in orders]
        for best, worst in permutations(menu, 2):
            matrix.append([int(r[0] == best and r[-1] == worst) for r in restrictions])
    cubes = []
    lifted = []
    for e in items:
        rest = tuple(x for x in items if x != e)
        at_front, at_back = [0]*120, [0]*120
        for p in permutations(rest):
            at_front[index[(e, *p)]] = at_back[index[(*p, e)]] = permutation_sign(p)
        lifted.extend((at_front, at_back))
        for pair in combinations(rest, 2):
            other = tuple(x for x in rest if x not in pair)
            trade = [0]*120
            for x, ab in enumerate((pair, pair[::-1])):
                for y, cd in enumerate((other, other[::-1])):
                    trade[index[(e, *ab, *cd)]] = (-1)**(x+y)
                    trade[index[(*ab, *cd, e)]] = -(-1)**(x+y)
            cubes.append(trade)
    trades = cubes + lifted
    for trade in trades:
        assert all(sum(a*b for a,b in zip(trade, row)) == 0 for row in matrix)
    ranks = rank(matrix), rank(cubes), rank(lifted), rank(trades)
    assert ranks == (86, 29, 9, 34) and ranks[0] + ranks[-1] == len(orders)
    # A determinant-one minor proves that this 34-element subfamily spans
    # the full integer kernel, as well as the real kernel.
    basis = Matrix(cubes[1:] + lifted[::2])
    ranking_coordinates = (0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 12, 13, 15, 16, 18, 19, 21,
                           24, 30, 31, 32, 33, 34, 36, 37, 40, 42, 43, 48, 60, 64, 66, 72, 96)
    assert basis[:, ranking_coordinates].det(method="domain-ge") == 1
    print("120 rankings, 160 best–worst events, observation rank 86.")
    print("30 cube trades have rank 29; 10 lifted parity trades have rank 9.")
    print("All 40 trades are invisible and their union spans the full rank-34 kernel.")
    print("29 cubes and the 5 front lifts have a 34-by-34 minor of determinant +1.")
    print("They give a basis of the complete integer kernel as well as the real kernel.")


if __name__ == "__main__":
    verify()
