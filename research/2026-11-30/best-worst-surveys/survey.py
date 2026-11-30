"""Write the full ten-item example as CSV with exact rational probabilities."""
import argparse
import csv
from fractions import Fraction
from itertools import combinations, permutations
import sys


def probability(menu, best, worst, noise):
    """Groups are (0,1), (2,3), ... . Even/odd item labels encode the local bit."""
    first, last = min(menu)//2, max(menu)//2
    uniform = Fraction(1, len(menu)*(len(menu)-1))
    model = Fraction(0)
    if best//2 == first and worst//2 == last:
        if first == last:
            model = Fraction(1, 2)
        else:
            first_pair = (best ^ 1) in menu
            last_pair = (worst ^ 1) in menu
            if first_pair and last_pair:
                # The worst label is the complement of the last group's preferred bit.
                model = Fraction(1, 3) if (best % 2 == worst % 2) else Fraction(1, 6)
            elif first_pair or last_pair:
                model = Fraction(1, 2)
            else:
                model = Fraction(1)
    return (1-noise)*model + noise*uniform


def export(noise, stream):
    writer = csv.writer(stream)
    writer.writerow(["menu", "best", "worst", "probability"])
    for size in range(2, 11):
        for menu in combinations(range(10), size):
            menu_label = " ".join(map(str, menu))
            for best, worst in permutations(menu, 2):
                writer.writerow([menu_label, best, worst, str(probability(menu, best, worst, noise))])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--noise", type=Fraction, default=Fraction(0),
                        help="fraction of uniform random rankings, such as 1/10")
    args = parser.parse_args()
    if not 0 <= args.noise <= 1:
        parser.error("noise must be between zero and one")
    export(args.noise, sys.stdout)
