"""The seven trades in the elementary five-item facet proof. No external packages."""
from collections import Counter
from itertools import combinations, permutations, product


def score(order):
    return (int("acb" in order) + int("dca" in order)
            - int("dacb" in order or "dcab" in order))


def four_blocks(blocks, prefix="", suffix=""):
    for ix in permutations(range(4)):
        inversions = sum(a > b for a, b in combinations(ix, 2))
        yield prefix + "".join(blocks[i] for i in ix) + suffix, (-1)**inversions


def moving_item(item, left, right):
    for last, reverse_left, reverse_right in product(range(2), repeat=3):
        rest = (left[::-1] if reverse_left else left) + (right[::-1] if reverse_right else right)
        yield (rest+item if last else item+rest), (-1)**(last+reverse_left+reverse_right)


def check_trade(trade, expected, universe):
    trade = list(trade)
    assert {word for word, sign in trade if score(word)} == set(expected)
    assert sum(sign for word, sign in trade if score(word)) == 0
    for size in range(2, len(universe)+1):
        for menu in combinations(universe, size):
            balance = Counter()
            for word, sign in trade:
                visible = [x for x in word if x in menu]
                balance[visible[0], visible[-1]] += sign
            assert all(value == 0 for value in balance.values())


def verify(n):
    if n == 4:
        trades = [(("acbd", "bdca"), four_blocks(("a", "b", "c", "d")))]
    else:
        trades = [
            (("acbde", "acbed"), four_blocks(("b", "c", "d", "e"), prefix="a")),
            (("acbde", "bdcae"), four_blocks(("a", "b", "c", "d"), suffix="e")),
            (("acbde", "deacb"), four_blocks(("a", "b", "c", "de"))),
            (("acbde", "eacbd"), moving_item("e", "ac", "bd")),
            (("acbed", "bedca"), four_blocks(("a", "be", "c", "d"))),
            (("acbed", "dcaeb"), moving_item("d", "ac", "be")),
            (("bdcae", "ebdca"), moving_item("e", "bd", "ac")),
        ]
    items = "abcde"[:n]
    seen = {trades[0][0][0]}
    for (x,y), trade in trades:
        check_trade(trade, (x,y), items)
        assert x in seen and y not in seen
        seen.add(y)
    positive = set()
    for order in permutations(items):
        word = "".join(order)
        assert score(word) in (0,1)
        if score(word):
            positive.add(word)
    assert seen == positive
    print(f"{n} items: {len(positive)} positive rankings connected by {len(trades)} "
          f"trades. Every menu and ordered response balanced.")


if __name__ == "__main__":
    verify(4)
    verify(5)
