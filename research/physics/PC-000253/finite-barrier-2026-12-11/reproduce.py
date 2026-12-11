#!/usr/bin/env python3
"""Reconstruct public tetrahedral geometry and verify the exact barrier 4.

No restricted challenge code or data is imported. The qubit-to-cell map below
is independently read from Daguerre--Kim, arXiv:2410.07327v3, Table V. Its
induced 18 geometric faces match that paper's Table IV. All output is exact.
"""

from __future__ import annotations

from collections import Counter
import hashlib
import itertools
import json
from pathlib import Path

from finite_barrier import Model, solve, syndrome_weight, verify


ROOT = Path(__file__).resolve().parent

# Entry j gives the subset of cells containing paper qubit j+1. Cell c_i is
# represented by bit i-1. This is a geometric coordinate change, not code
# copied from a task package.
PAPER_LABEL_TO_CELLS = (1, 5, 4, 6, 2, 3, 7, 9, 13, 12, 14, 10, 11, 15, 8)


def public_geometry() -> tuple[Model, tuple[int, ...]]:
    assert sorted(PAPER_LABEL_TO_CELLS) == list(range(1, 16))
    faces = []
    for i, j in itertools.combinations(range(4), 2):
        for a, b in ((1, 1), (1, 0), (0, 1)):
            faces.append(sum(1 << q for q, membership in enumerate(PAPER_LABEL_TO_CELLS)
                             if (membership >> i) & 1 == a
                             and (membership >> j) & 1 == b))
    cells = tuple(sum(1 << q for q, membership in enumerate(PAPER_LABEL_TO_CELLS)
                      if (membership >> i) & 1) for i in range(4))
    assert len(set(faces)) == 18
    assert all(face.bit_count() == 4 for face in faces)
    assert all(cell.bit_count() == 8 for cell in cells)
    return Model(15, tuple(faces), tuple(faces), (1 << 15) - 1), cells


def endpoint(word: int, cells: tuple[int, ...]) -> bool:
    return word.bit_count() % 2 == 1 and all((word & c).bit_count() % 2 == 0 for c in cells)


def parity_by_division(word: int, support: int) -> int:
    """Independent parity implementation, avoiding bit_count and bitwise AND."""
    value = 0
    while support or word:
        value += (word % 2) * (support % 2)
        word //= 2
        support //= 2
    return value % 2


def check_small_certificate(model: Model, cells: tuple[int, ...], certificate: dict) -> dict:
    flips, cut = certificate["flips"], set(certificate["cut"])
    assert 0 in cut and len(cut) == len(certificate["cut"])
    assert all(not endpoint(word, cells) for word in cut)
    state, path = 0, [0]
    for site in flips:
        assert 1 <= site <= model.n
        state ^= 1 << (site - 1)
        path.append(state)
    assert endpoint(state, cells)
    height = lambda word: sum(parity_by_division(word, face) for face in model.checks)
    upper = max(map(height, path))
    boundary = {word ^ (1 << q) for word in cut for q in range(model.n)} - cut
    lower = min(map(height, boundary))
    assert lower == upper == 4
    table = []
    for word in sorted(cut):
        row = []
        for site in range(1, model.n + 1):
            neighbor = word ^ (1 << (site - 1))
            row.append(None if neighbor in cut else height(neighbor))
        table.append({"mask": word, "outside_cut_neighbor_syndromes": row})
    return {
        "valid": True,
        "exact_barrier_syndrome_count": 4,
        "path_masks": path,
        "path_syndrome_counts": list(map(height, path)),
        "endpoint_weight": state.bit_count(),
        "endpoint_cell_parities": [parity_by_division(state, c) for c in cells],
        "cut": sorted(cut),
        "cut_directed_edges_checked": len(cut) * model.n,
        "distinct_boundary_vertices": len(boundary),
        "boundary_syndrome_histogram": dict(sorted(Counter(map(height, boundary)).items())),
        "boundary_table": table,
        "method": "independent exact path-and-cut certificate; integer division parity",
    }


def main() -> None:
    model, cells = public_geometry()
    certificate = json.loads((ROOT / "certificate.json").read_text())
    direct = check_small_certificate(model, cells, certificate)
    optimized = solve(model)
    minimax = verify(model, optimized)
    assert optimized["barrier_syndrome_count"] == direct["exact_barrier_syndrome_count"]
    # Check that the independent coset-based model and the direct cell/parity
    # definition agree on every error mask, not just the chosen endpoint.
    from finite_barrier import span_witnesses
    gauge = span_witnesses(model.gauge)
    coset = {word ^ model.logical for word in gauge}
    direct_targets = {word for word in range(1 << model.n) if endpoint(word, cells)}
    assert coset == direct_targets
    direct["dressed_endpoint_count"] = len(direct_targets)
    direct["full_endpoint_coset_comparison"] = "all 32768 masks agree"
    direct["independent_minimax_verifier"] = minimax
    direct["source_sha256"] = {
        name: hashlib.sha256((ROOT / name).read_bytes()).hexdigest()
        for name in ("finite_barrier.py", "reproduce.py", "certificate.json")
    }
    direct["model_sha256"] = model.digest()
    (ROOT / "independent_verification.json").write_text(json.dumps(direct, indent=2) + "\n")
    (ROOT / "independent_minimax_certificate.json").write_text(json.dumps(optimized, indent=2) + "\n")
    print(json.dumps({key: direct[key] for key in (
        "valid", "exact_barrier_syndrome_count", "path_masks", "path_syndrome_counts",
        "cut_directed_edges_checked", "distinct_boundary_vertices",
        "boundary_syndrome_histogram", "dressed_endpoint_count")}, indent=2))


if __name__ == "__main__":
    main()
