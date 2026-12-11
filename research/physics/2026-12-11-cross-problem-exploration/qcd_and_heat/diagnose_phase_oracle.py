#!/usr/bin/env python3
"""Deterministic diagnostics for PHASE_ORACLE.md; no external dependencies."""
from decimal import Decimal, localcontext
from fractions import Fraction
from math import comb, lcm
from pathlib import Path
import json


if not __debug__:
    raise RuntimeError("Run without -O: assertions are part of this verification")

def dec(x):
    return Decimal(x.numerator) / Decimal(x.denominator)


def binomial_tv(u, v, n):
    p, q = (1 + u) / 2, (1 + v) / 2
    den = lcm(p.denominator, q.denominator)
    a, b = p.numerator * (den // p.denominator), q.numerator * (den // q.denominator)
    total = sum(comb(n, k) * abs(a**k * (den-a)**(n-k) - b**k * (den-b)**(n-k))
                for k in range(n + 1))
    return Fraction(total, 2 * den**n)


def main():
    rows = []
    with localcontext() as ctx:
        ctx.prec = 100
        for u, v in [(Fraction(1, 2), Fraction(1, 4)),
                     (Fraction(1, 8), Fraction(1, 16)),
                     (Fraction(1, 16), Fraction(1, 64))]:
            ud, vd = dec(u), dec(v)
            affinity = (((1+ud)*(1+vd)).sqrt() + ((1-ud)*(1-vd)).sqrt())/2
            lower = (Decimal(9)/8).ln() / (-2 * affinity.ln())
            n = int(lower)
            tv = binomial_tv(u, v, n)
            assert tv < Fraction(1, 3), (u, v, n, tv)
            rows.append({"u": str(u), "v": str(v), "affinity": str(affinity),
                         "necessary_n_decimal": str(lower), "tested_n": n,
                         "exact_tv_below_one_third": True, "tv_decimal": str(dec(tv))})
    factorized = []
    for sites in [1, 2, 8, 64]:
        signed = sum(comb(sites, k) * 4**k * (-1)**(sites-k) for k in range(sites+1))
        absolute = sum(comb(sites, k) * 4**k for k in range(sites+1))
        assert signed == 3**sites and absolute == 5**sites
        assert Fraction(signed, absolute) == Fraction(3, 5)**sites
        factorized.append({"sites": sites, "identities_exact": True})
    result = {"status": "pass", "scope": "diagnostic, not QCD-realizability proof",
              "binomial_rational_checks": rows, "factorized_signed_sum_checks": factorized,
              "proof_status": "written theorem; no Lean certificate"}
    output = Path(__file__).with_name("phase_oracle_diagnostic.json")
    output.write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps({"status": result["status"], "output": output.name,
                      "exact_binomial_cases": len(rows), "exact_factorized_cases": len(factorized)}))


if __name__ == "__main__":
    main()
