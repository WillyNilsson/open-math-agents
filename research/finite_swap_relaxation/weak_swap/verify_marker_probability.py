"""Independent exact enumeration of the causal-window pivotal cylinder.

This verifies the actual event at small cutoffs, including a nonempty
facilitator and an empty source. It is a computational sanity check, not
part of the Lean proof or an assertion about unenumerated cutoffs.
"""
from __future__ import annotations

from fractions import Fraction
from math import comb
from pathlib import Path
import json


def deleted_mask(mask: int, cutoff: int) -> int:
    for distance in range(1, cutoff + 1):
        mask &= ~(mask << distance)
    return mask


def probability_record(cutoff: int) -> dict:
    radius = cutoff * (cutoff + 1) // 2
    remaining = 2 * radius - 1
    required = cutoff.bit_length()
    coefficients = [0] * (remaining + 1)
    witness = None
    left_bits = (1 << (radius - 1)) - 1
    for tail in range(1 << remaining):
        configuration = ((tail & left_bits)
                         | ((tail >> (radius - 1)) << (radius + 1))
                         | (1 << (radius - 1)))
        occupied = tail.bit_count()
        pivotal = deleted_mask(configuration, cutoff) != deleted_mask(
            configuration | (1 << radius), cutoff)
        if pivotal:
            assert occupied >= required
            coefficients[occupied] += 1
            if witness is None or occupied < len(witness) - 1:
                witness = [i - radius for i in range(2 * radius + 1)
                           if configuration & (1 << i)]
    samples = []
    for density in [Fraction(0), Fraction(1, 10), Fraction(1, 4), Fraction(1, 2), Fraction(1)]:
        vacancy = 1 - density
        conditional = sum(Fraction(count) * density ** k * vacancy ** (remaining - k)
                          for k, count in enumerate(coefficients))
        probability = density * vacancy * conditional
        bound = vacancy * comb(remaining, required) * density ** (required + 1)
        assert probability <= bound
        samples.append({"c": str(density), "exact_probability": str(probability),
                        "proved_bound": str(bound)})
    return {
        "cutoff": cutoff,
        "radius": radius,
        "remaining_sites": remaining,
        "minimum_required_tail_occupancy": required,
        "checked_tail_configurations": 1 << remaining,
        "pivotal_occupancy_coefficients": coefficients,
        "nonempty_minimal_seed_witness": witness,
        "exact_probability_samples": samples,
    }


def main() -> None:
    records = [probability_record(cutoff) for cutoff in range(1, 5)]
    destination = Path(__file__).with_name("small_cutoff_probability_results.json")
    destination.write_text(json.dumps({
        "meaning": "P_s(c)=c(1-c) sum_k a_k c^k(1-c)^(N-k)",
        "records": records,
    }, indent=2) + "\n")
    print(json.dumps({
        "cutoffs": [record["cutoff"] for record in records],
        "configurations_checked": sum(record["checked_tail_configurations"] for record in records),
        "minimal_source_witnesses": [record["nonempty_minimal_seed_witness"] for record in records],
        "output": str(destination),
    }, indent=2))


if __name__ == "__main__":
    main()
