#!/usr/bin/env python3
"""Exact minimax certificates for binary Pauli-error walks.

This program is independent research code. It does not import any Physics
Commons task package. A model is supplied as JSON, or generated from the public
four-cube tetrahedral geometry with --tetrahedron.

All arithmetic in the solver and certificate verifier is integer arithmetic.
The verifier checks a path and a separating sublevel cut; it does not rerun or
trust the minimax optimization.
"""

from __future__ import annotations

import argparse
from collections import deque
from dataclasses import dataclass
import hashlib
import heapq
import itertools
import json
from pathlib import Path
import time


@dataclass(frozen=True)
class Model:
    n: int
    checks: tuple[int, ...]
    gauge: tuple[int, ...]
    logical: int

    @classmethod
    def read(cls, raw: dict) -> "Model":
        model = cls(int(raw["n"]), tuple(raw["checks"]),
                    tuple(raw["gauge"]), int(raw["logical"]))
        if not 1 <= model.n <= 24:
            raise ValueError("Explicit enumeration requires 1 <= n <= 24")
        for value in model.checks + model.gauge + (model.logical,):
            if not isinstance(value, int) or not 0 <= value < 1 << model.n:
                raise ValueError("Every binary support must be an n-bit integer")
        return model

    def as_dict(self) -> dict:
        return {"n": self.n, "checks": list(self.checks),
                "gauge": list(self.gauge), "logical": self.logical}

    def digest(self) -> str:
        canonical = json.dumps(self.as_dict(), sort_keys=True,
                               separators=(",", ":")).encode()
        return hashlib.sha256(canonical).hexdigest()


def tetrahedron() -> Model:
    """The 18 geometric faces, not a row basis of the face space.

    Qubits have labels 1,...,15, the nonempty subsets of four colors. Cell c
    consists of the eight labels containing c. For two colors, the common
    face has both bits one. Each cell has the two remaining boundary faces
    with bit patterns (1,0) and (0,1). All such faces have four vertices.

    This is derived from the public geometric description in the qLDPC
    TetrahedralCode documentation, not from a registered task interface.
    """
    faces = []
    for i, j in itertools.combinations(range(4), 2):
        for a, b in ((1, 1), (1, 0), (0, 1)):
            faces.append(sum(1 << (label - 1) for label in range(1, 16)
                             if (label >> i) & 1 == a
                             and (label >> j) & 1 == b))
    return Model(15, tuple(faces), tuple(faces), (1 << 15) - 1)


def syndrome_weight(word: int, checks: tuple[int, ...]) -> int:
    return sum((word & check).bit_count() & 1 for check in checks)


def span_witnesses(generators: tuple[int, ...]) -> dict[int, int]:
    """Map each span element to a bit mask of its original generators."""
    witnesses = {0: 0}
    for j, generator in enumerate(generators):
        for word, mask in tuple(witnesses.items()):
            if word ^ generator not in witnesses:
                witnesses[word ^ generator] = mask ^ (1 << j)
    return witnesses


def solve(model: Model) -> dict:
    started = time.monotonic()
    size = 1 << model.n
    energies = [syndrome_weight(word, model.checks) for word in range(size)]
    gauge_words = span_witnesses(model.gauge)
    targets = {model.logical ^ word for word in gauge_words}
    if 0 in targets:
        raise ValueError("Logical representative lies in the dressing span")

    infinity = len(model.checks) + 1
    cost = [infinity] * size
    predecessor = [-1] * size
    cost[0] = energies[0]
    queue = [(cost[0], 0)]
    endpoint = None
    while queue:
        bound, word = heapq.heappop(queue)
        if bound != cost[word]:
            continue
        if word in targets:
            endpoint = word
            break
        for j in range(model.n):
            neighbor = word ^ (1 << j)
            candidate = max(bound, energies[neighbor])
            if candidate < cost[neighbor]:
                cost[neighbor] = candidate
                predecessor[neighbor] = word
                heapq.heappush(queue, (candidate, neighbor))
    if endpoint is None:
        raise AssertionError("A hypercube is connected")
    barrier = cost[endpoint]
    path = []
    word = endpoint
    while word != -1:
        path.append(word)
        word = predecessor[word]
    path.reverse()

    # Full component below the optimum; its edge closure is independently
    # checked by verify(), so the completeness of this BFS need not be trusted.
    cut = {0}
    frontier = deque([0])
    while frontier:
        word = frontier.popleft()
        for j in range(model.n):
            neighbor = word ^ (1 << j)
            if energies[neighbor] < barrier and neighbor not in cut:
                cut.add(neighbor)
                frontier.append(neighbor)

    result = {
        "format": "binary-minimax-cut-v1",
        "model_sha256": model.digest(),
        "barrier_syndrome_count": barrier,
        "path": path,
        "path_qubits_zero_based": [(a ^ b).bit_length() - 1
                                  for a, b in zip(path, path[1:])],
        "path_syndrome_counts": [energies[word] for word in path],
        "endpoint_dressing_mask": gauge_words[endpoint ^ model.logical],
        "strict_sublevel_cut": sorted(cut),
        "statistics": {"qubits": model.n, "face_terms": len(model.checks),
                       "gauge_rank": len(gauge_words).bit_length() - 1,
                       "dressed_endpoint_count": len(targets),
                       "enumerated_states": size,
                       "solver_seconds": time.monotonic() - started},
    }
    verify(model, result)
    return result


def verify(model: Model, certificate: dict) -> dict:
    """Check a finite mathematical certificate, independently of solve().

    Upper bound: one-bit path to the dressed logical coset, all heights <= B.
    Lower bound: a set containing 0, disjoint from that coset, closed under
    one-bit edges whose destination has height < B. Any path to the coset
    has a first edge leaving this set, whose height is therefore >= B.
    """
    if certificate["model_sha256"] != model.digest():
        raise ValueError("Certificate belongs to a different model")
    bound = certificate["barrier_syndrome_count"]
    if not isinstance(bound, int) or bound < 1:
        raise ValueError("This certificate format requires positive barrier")
    path = certificate["path"]
    cut = set(certificate["strict_sublevel_cut"])
    limit = 1 << model.n
    assert path and path[0] == 0
    assert all(isinstance(word, int) and 0 <= word < limit for word in path)
    assert all(isinstance(word, int) and 0 <= word < limit for word in cut)
    assert all((a ^ b).bit_count() == 1 for a, b in zip(path, path[1:]))
    assert all(syndrome_weight(word, model.checks) <= bound for word in path)

    # Check the submitted witness, rather than search for a span expression.
    dressing_mask = certificate["endpoint_dressing_mask"]
    assert isinstance(dressing_mask, int) and 0 <= dressing_mask < 1 << len(model.gauge)
    dressed = model.logical
    for j, generator in enumerate(model.gauge):
        if dressing_mask >> j & 1:
            dressed ^= generator
    assert path[-1] == dressed

    # A separate row elimination tests nonmembership for the lower cut.
    # This is distinct from the solver's full enumeration of span words.
    basis = {}
    for generator in model.gauge:
        word = generator
        while word:
            pivot = word.bit_length() - 1
            if pivot not in basis:
                basis[pivot] = word
                break
            word ^= basis[pivot]

    def in_gauge_span(word: int) -> bool:
        while word:
            pivot = word.bit_length() - 1
            if pivot not in basis:
                return False
            word ^= basis[pivot]
        return True

    assert 0 in cut
    assert all(not in_gauge_span(word ^ model.logical) for word in cut)
    checked_edges = 0
    for word in cut:
        for j in range(model.n):
            neighbor = word ^ (1 << j)
            if neighbor not in cut:
                assert syndrome_weight(neighbor, model.checks) >= bound
            checked_edges += 1
    return {"valid": True, "exact_barrier_syndrome_count": bound,
            "lower_cut_vertices": len(cut), "lower_cut_directed_edges_checked": checked_edges,
            "upper_path_moves": len(path) - 1, "arithmetic": "exact integers"}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--model", type=Path)
    source.add_argument("--tetrahedron", action="store_true")
    parser.add_argument("--certificate", type=Path, help="Verify an existing certificate")
    parser.add_argument("--output", type=Path, help="Write certificate or verification receipt")
    args = parser.parse_args()
    model = Model.read(json.loads(args.model.read_text())) if args.model else tetrahedron()
    if args.certificate:
        result = verify(model, json.loads(args.certificate.read_text()))
    else:
        result = solve(model)
    text = json.dumps(result, indent=2, sort_keys=True) + "\n"
    if args.output:
        args.output.write_text(text)
    print(text, end="")


if __name__ == "__main__":
    main()
