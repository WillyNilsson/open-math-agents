"""Verify the published table, its Lean encoding and the 19-element obstruction."""
import itertools
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def unpack_rows(filename, name, rows):
    source = (ROOT / filename).read_text(encoding="utf-8")
    body = source.split(f"private def {name} : Nat → Nat\n", 1)[1].split("  | _ =>", 1)[0]
    entries = [(int(i), int(v)) for i, v in re.findall(r"\| (\d+) => (\d+)", body)]
    if [i for i, _ in entries] != list(range(rows)):
        raise ValueError(f"Missing or misordered rows in {name}")
    return [value for _, value in entries]


def check_witness():
    rows = unpack_rows("E12820Witness.lean", "packedRow", 26)
    table = json.loads((ROOT / "magma26.json").read_text(encoding="utf-8"))
    decoded = [[(row >> (5 * col)) % 32 for col in range(26)] for row in rows]
    if decoded != table or any(not 0 <= a < 26 for row in table for a in row):
        raise ValueError("The JSON table and Lean encoding disagree or contain invalid entries")
    for x, y, z in itertools.product(range(26), repeat=3):
        t = table[z][z]
        t = table[x][t]
        t = table[x][t]
        if table[y][table[t][y]] != x:
            raise ValueError(f"E12820 fails at {(x, y, z)}")
    print("The 676 entries match the Lean witness. E12820 holds on all 17,576 triples.")


def check_obstruction():
    weights = unpack_rows("E19Potential.lean", "weightRow", 19)
    potentials = unpack_rows("E19Potential.lean", "potentialRow", 19)

    def weight(x, y):
        return (weights[x] >> (4 * y)) % 16

    def potential(x, y, z):
        return (potentials[x] >> (4 * (19 * y + z))) % 16

    def successor(x):
        return 0 if x == 0 else 1 + ((x - 1) // 6) * 6 + x % 6

    for x, y, z in itertools.product(range(19), repeat=3):
        allowed = ((x != y or z == 0) and (x != 0 or z == y) and
                   (y != 0 or z == successor(x)) and
                   (y != successor(x) or successor(z) == x))
        residual = potential(y, z, successor(x)) - potential(x, y, z) - weight(x, y)
        if allowed and residual % 9:
            raise ValueError(f"The obstruction fails at {(x, y, z)}")
    if sum(weight(x, y) for x, y in itertools.product(range(19), repeat=2)) % 9 != 6:
        raise ValueError("The pair weights have the wrong total")
    print("Checked all 6,859 triples for the order-19 obstruction. Total weight is 6 modulo 9.")


if __name__ == "__main__":
    check_witness()
    check_obstruction()
