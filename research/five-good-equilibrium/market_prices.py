"""Construct and independently verify exact prices for any two buyers and five goods.

Usage: python market_prices.py --first 7 12 3 9 11 --second 5 2 13 3 21 --budgets 7 4
Values and budgets may be integers, decimals, or fractions. Uses the standard library.
"""
from argparse import ArgumentParser
from fractions import Fraction
from math import lcm
from pathlib import Path


def total(values, subset):
    return sum(value for i, value in enumerate(values) if subset & (1 << i))


def refined(values):
    denominator = lcm(*(v.denominator for v in values))
    return [32 * int(v * denominator) + (1 << i) for i, v in enumerate(values)]


def price_rays():
    numbers = iter(map(int, Path(__file__).with_name("geometry.txt").read_text().split()))
    chambers = next(numbers)
    for _ in range(chambers * 5):
        next(numbers)
    return {k: [tuple(next(numbers) for _ in range(5)) for _ in range(next(numbers))]
            for k in range(1, 5)}


def certify(values, budgets, allocation, prices):
    if not all(x >= 0 for x in prices):
        return False
    for v, budget, own in zip(values, budgets, (allocation, 31 ^ allocation)):
        best_value = total(v, own)
        if total(prices, own) > budget:
            return False
        for bundle in range(32):
            if total(v, bundle) > best_value and total(prices, bundle) <= budget:
                return False
    return True


def mix(left, right, amount):
    return tuple((1 - amount) * a + amount * b for a, b in zip(left, right))


def interpolate(weak, strict, target, allocation, total_wealth):
    anchor_cut = total(strict, allocation)
    if anchor_cut == target:
        return [p * total_wealth for p in strict]
    for endpoint_cut, endpoint in weak:
        if min(anchor_cut, endpoint_cut) < target < max(anchor_cut, endpoint_cut):
            # The anchor has positive weight, so every preference exclusion is strict.
            x = (target - anchor_cut) / (endpoint_cut - anchor_cut)
            return [p * total_wealth for p in mix(strict, endpoint, x)]
    return None


def find_equilibrium(values, budgets):
    if len(budgets) != 2 or len(values) != 2 or any(len(row) != 5 for row in values):
        raise ValueError("expected two budgets and two five-item valuation vectors")
    budgets = [Fraction(amount) for amount in budgets]
    values = [[Fraction(amount) for amount in row] for row in values]
    if min(budgets) <= 0 or any(x < 0 for v in values for x in v):
        raise ValueError("budgets must be positive and valuations nonnegative")
    wealth = sum(budgets)
    target = budgets[0] / wealth
    if target < Fraction(1, 6) or target > Fraction(5, 6):
        allocation = 0 if target < Fraction(1, 6) else 31
        prices = [max(budgets) / 5] * 5
        assert certify(values, budgets, allocation, prices)
        return allocation, prices
    # Equal budgets and genuine indifferences can require prices supported only at a tie.
    # A Pareto-efficient envy-free allocation has a direct convex-combination price.
    if 2 * target == 1:
        for allocation in range(32):
            if any(2 * total(v, a) < sum(v) for v, a in zip(values, (allocation, 31 ^ allocation))):
                continue
            weakly_better = [a for a in range(32)
                             if total(values[0], a) >= total(values[0], allocation)
                             and total(values[1], a) <= total(values[1], allocation)]
            efficient = max(weakly_better, key=lambda a: (total(values[0], a), -total(values[1], a)))
            if any(sum(v) == 0 for v in values):
                efficient = 0 if sum(values[0]) == 0 else 31
                prices = [budgets[0] / 5] * 5
            else:
                q, r = [[x / sum(v) for x in v] for v in values]
                u, v = total(q, efficient), total(r, efficient)
                coeff = Fraction(0) if u == v else (target - u)/(v - u)
                prices = [p * wealth for p in mix(q, r, coeff)]
            assert certify(values, budgets, efficient, prices)
            return efficient, prices
        return None
    weights = [refined(v) for v in values]
    utilities = [[total(v, a) for a in range(32)] for v in weights]
    anchor = tuple(Fraction(v, sum(weights[0])) for v in weights[0])
    rays = price_rays()
    for allocation in range(1, 31):
        greater = [t for t in range(32) if utilities[0][t] > utilities[0][allocation]]
        less = [t for t in range(32) if utilities[1][t] < utilities[1][allocation]]
        if set(greater).intersection(less):
            continue
        inside = [j for j in range(5) if allocation & (1 << j)]
        order = inside + [j for j in range(5) if j not in inside]
        weak = []
        for row in rays[len(inside)]:
            ray = [0] * 5
            for j, value in zip(order, row):
                ray[j] = value
            cut = total(ray, allocation)
            if any(total(ray, t) < cut for t in greater) or any(total(ray, t) > cut for t in less):
                continue
            divisor = sum(ray)
            weak.append((Fraction(cut, divisor), tuple(Fraction(p, divisor) for p in ray)))
        prices = interpolate(weak, anchor, target, allocation, wealth)
        if prices is not None:
            assert certify(values, budgets, allocation, prices)
            return allocation, prices
    raise RuntimeError("no certifying prices found for unequal budgets")


if __name__ == "__main__":
    args = ArgumentParser(description=__doc__)
    args.add_argument("--first", nargs=5, type=Fraction, required=True)
    args.add_argument("--second", nargs=5, type=Fraction, required=True)
    args.add_argument("--budgets", nargs=2, type=Fraction, required=True)
    options = args.parse_args()
    answer = find_equilibrium([options.first, options.second], options.budgets)
    if answer is None:
        print("No competitive equilibrium. Every division fails envy-freeness at the equal budgets.")
    else:
        allocation, prices = answer
        print("First buyer receives:", [j+1 for j in range(5) if allocation & (1 << j)])
        print("Second buyer receives:", [j+1 for j in range(5) if not allocation & (1 << j)])
        print("Item prices:", ", ".join(map(str, prices)))
        print("Verified against all 32 bundles for each buyer.")
