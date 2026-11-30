"""Enumerate partial noncrossing Wick pairings; compare every polynomial coefficient."""
from math import comb


def check(order=80):
    polynomials = [[1]]
    for size in range(1, 2 * order + 1):
        poly = [0] + polynomials[-1].copy()
        for mate in range(2, size + 1, 2):
            inside, after = polynomials[mate - 2], polynomials[size - mate]
            for i in range((mate - 2) % 2, len(inside), 2):
                for j in range((size - mate) % 2, len(after), 2):
                    poly[i + j] += inside[i] * after[j]
        polynomials.append(poly)
    for k in range(order + 1):
        for j in range(k + 1):
            assert (k + 1) * polynomials[2 * k][2 * j] == comb(k + 1, j) * comb(2 * k, k - j)
    print(f"All {(order + 1) * (order + 2) // 2} coefficients matched through k = {order}.")


if __name__ == "__main__":
    check()
