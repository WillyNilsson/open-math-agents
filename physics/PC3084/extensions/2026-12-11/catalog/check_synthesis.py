"""Finite numerical check of the explicit parity-preserving pulse construction.

This checks algebra and routing at N=3,4; it is not a Lean certificate or a
verification of a limiting CUE spacing law. The phase tables are deterministic
illustrative inputs. Only numpy is required.
"""

from __future__ import annotations

import itertools
import json
from pathlib import Path

import numpy as np


class PulseConstruction:
    def __init__(self, n: int):
        self.n = n
        self.identity = np.eye(2**n, dtype=complex)
        self.unitary = self.identity.copy()
        self.count = 0
        self.duration = 0.0
        self.max_norm = 0.0
        self.max_parity_commutator = 0.0
        self.parity = self.pauli("Z", tuple(range(n)))

    def pauli(self, kind: str, sites: tuple[int, ...]):
        local = {
            "I": np.eye(2, dtype=complex),
            "X": np.array([[0, 1], [1, 0]], dtype=complex),
            "Z": np.diag([1, -1]).astype(complex),
        }
        out = np.ones((1, 1), dtype=complex)
        for j in range(self.n):
            out = np.kron(out, local[kind if j in sites else "I"])
        return out

    def append(self, hamiltonian, duration: float, pulse_unitary):
        self.max_norm = max(self.max_norm, float(np.linalg.norm(hamiltonian, 2)))
        self.max_parity_commutator = max(
            self.max_parity_commutator,
            float(np.linalg.norm(hamiltonian @ self.parity - self.parity @ hamiltonian, 2)),
        )
        self.unitary = pulse_unitary @ self.unitary
        self.count += 1
        self.duration += duration

    def swap(self, j: int):
        assert 0 <= j < self.n - 1
        swap = np.zeros_like(self.identity)
        for column in range(2**self.n):
            bits = list(f"{column:0{self.n}b}")
            bits[j], bits[j + 1] = bits[j + 1], bits[j]
            row = int("".join(bits), 2)
            swap[row, column] = 1
        self.append((self.identity - swap) / 2, np.pi, swap)

    def rotation(self, kind: str, sites: tuple[int, ...], angle: float):
        """Append exp(i angle P) with physical generator norm at most one."""
        if abs(angle) < 1e-14:
            return
        if len(sites) == 2:
            i, j = sorted(sites)
            for k in range(j - 1, i, -1):
                self.swap(k)
            operator = self.pauli(kind, (i, i + 1))
            self.append(
                -np.sign(angle) * operator,
                abs(angle),
                np.cos(angle) * self.identity + 1j * np.sin(angle) * operator,
            )
            for k in range(i + 1, j):
                self.swap(k)
        else:
            assert len(sites) <= 1
            operator = self.pauli(kind, sites)
            self.append(
                -np.sign(angle) * operator,
                abs(angle),
                np.cos(angle) * self.identity + 1j * np.sin(angle) * operator,
            )

    def logical_hadamard(self, j: int):
        self.rotation("Z", (j,), -np.pi / 4)
        self.rotation("X", (j, self.n - 1), -np.pi / 4)
        self.rotation("Z", (j,), -np.pi / 4)
        self.rotation("I", (), np.pi / 2)

    def logical_cz(self, j: int, k: int):
        self.rotation("I", (), np.pi / 4)
        self.rotation("Z", (j,), -np.pi / 4)
        self.rotation("Z", (k,), -np.pi / 4)
        self.rotation("Z", (j, k), np.pi / 4)

    def logical_cnot(self, control: int, target: int):
        self.logical_hadamard(target)
        self.logical_cz(control, target)
        self.logical_hadamard(target)

    def string_rotation(self, subset: tuple[int, ...], angle: float):
        if not subset:
            self.rotation("I", (), angle)
            return
        target = subset[-1]
        for control in subset[:-1]:
            self.logical_cnot(control, target)
        self.rotation("Z", (target,), angle)
        for control in reversed(subset[:-1]):
            self.logical_cnot(control, target)

    def symmetry_identity_loops(self):
        for j in range(self.n):
            self.rotation("Z", (j,), 1 / 7)
            self.rotation("Z", (j,), -1 / 7)
        for j in range(self.n - 1):
            self.rotation("X", (j, j + 1), 1 / 7)
            self.rotation("X", (j, j + 1), -1 / 7)


def check(n: int):
    logical_n = n - 1
    dimension = 2**logical_n
    # Positive arbitrary gap table. No CUE claim is made for this finite demo.
    gaps = 1 + 0.31 * np.cos(2 * np.pi * (np.arange(dimension) + 0.17) / dimension)
    gaps *= dimension / gaps.sum()
    phases = 2 * np.pi / dimension * np.concatenate(([0.0], np.cumsum(gaps[:-1])))
    strings = list(itertools.product([0, 1], repeat=logical_n))
    construction = PulseConstruction(n)
    for mask in itertools.product([0, 1], repeat=logical_n):
        subset = tuple(j for j, bit in enumerate(mask) if bit)
        coefficient = sum(
            theta * (-1) ** sum(bits[j] for j in subset)
            for bits, theta in zip(strings, phases)
        ) / dimension
        construction.string_rotation(subset, coefficient)
    construction.symmetry_identity_loops()
    even_indices = [
        int("".join(map(str, bits + (sum(bits) % 2,))), 2)
        for bits in strings
    ]
    actual = construction.unitary[np.ix_(even_indices, even_indices)]
    expected = np.diag(np.exp(1j * phases))
    observable = construction.pauli("Z", (0,))[np.ix_(even_indices, even_indices)]
    thermal = float(np.trace(observable).real / dimension)
    residual = float(np.linalg.norm(actual - expected, 2))
    record = {
        "qubits": n,
        "even_sector_dimension": dimension,
        "pulse_count": construction.count,
        "period": construction.duration,
        "max_pulse_generator_norm": construction.max_norm,
        "max_instantaneous_parity_commutator_norm": construction.max_parity_commutator,
        "even_sector_target_unitary_operator_norm_error": residual,
        "normalized_gap_mean": float(np.mean(gaps)),
        "minimum_normalized_gap": float(np.min(gaps)),
        "local_observable_sector_trace": thermal,
        "minimum_eigenstate_deviation": float(np.min(np.abs(np.diag(observable) - thermal))),
        "violating_fraction_epsilon_half": float(np.mean(np.abs(np.diag(observable) - thermal) > 0.5)),
    }
    assert residual < 1e-10
    assert construction.max_norm < 1 + 1e-12
    assert construction.max_parity_commutator < 1e-12
    assert record["violating_fraction_epsilon_half"] == 1
    return record


if __name__ == "__main__":
    result = {
        "status": "finite floating-point algebra/routing validation only",
        "not_verified": ["infinite-volume CUE law", "Lean formalization", "PC-4440 checker"],
        "results": [check(3), check(4)],
    }
    text = json.dumps(result, indent=2) + "\n"
    Path(__file__).with_name("synthesis_validation.json").write_text(text, encoding="utf-8")
    print(text, end="")
