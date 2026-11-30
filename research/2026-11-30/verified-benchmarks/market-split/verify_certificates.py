"""Check QOBLIB Market Split allocations by exact integer sums.

Usage: python verify_certificates.py INSTANCE_DIRECTORY ALLOCATIONS.json [--require-all]
The JSON object maps original .dat filenames to strings of 0 and 1.
"""
import argparse
import json
import sys
from pathlib import Path


def check_one(path, bits):
    if not isinstance(bits, str) or not bits or set(bits) - {"0", "1"}:
        raise ValueError(f"{path.name}: expected a nonempty binary string")
    with path.open(encoding="utf-8") as source:
        # The numerical instance consists of the header followed by the matrix.
        lines = (line.partition("#")[0].strip() for line in source)
        lines = (line.replace(",", " ").split() for line in lines if line)
        header = next(lines, [])
        if len(header) != 2:
            raise ValueError(f"{path.name}: invalid matrix header")
        rows, columns = map(int, header)
        if min(rows, columns) < 1 or len(bits) != columns:
            raise ValueError(f"{path.name}: invalid dimensions or allocation length")
        chosen = [index for index, bit in enumerate(bits) if bit == "1"]
        for row_number in range(1, rows + 1):
            row = [int(token) for token in next(lines, [])]
            if len(row) != columns + 1:
                raise ValueError(f"{path.name}: wrong width for constraint {row_number}")
            if any(value < 0 for value in row) or sum(row[:-1]) // 2 != row[-1]:
                raise ValueError(f"{path.name}: invalid market demand in constraint {row_number}")
            assigned = sum(row[index] for index in chosen)
            if assigned != row[-1]:
                raise ValueError(
                    f"{path.name}: constraint {row_number} gives {assigned}, expected {row[-1]}"
                )
        if next(lines, None) is not None:
            raise ValueError(f"{path.name}: extra numerical rows")
    return rows


def distinct_keys(items):
    result = {}
    for key, value in items:
        if key in result:
            raise ValueError(f"duplicate allocation for {key!r}")
        result[key] = value
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("instances", type=Path)
    parser.add_argument("allocations", type=Path)
    parser.add_argument("--require-all", action="store_true",
                        help="require one certificate for every ms_*.dat input in the directory")
    args = parser.parse_args()
    allocations = json.loads(args.allocations.read_text(), object_pairs_hook=distinct_keys)
    if not isinstance(allocations, dict) or not allocations:
        raise ValueError("expected a nonempty object mapping filenames to allocations")
    files = {p.name: p for p in args.instances.glob("ms_*.dat") if p.is_file()}
    if not files:
        raise ValueError("no instance files found")
    if set(allocations) - files.keys():
        raise ValueError("allocation refers to a filename outside the input set")
    if args.require_all and set(allocations) != files.keys():
        raise ValueError("one or more instance files lack a certificate")
    equations = sum(check_one(files[name], bits) for name, bits in allocations.items())
    print(f"PASS: {len(allocations)} allocations satisfy all {equations} integer equalities.")


if __name__ == "__main__":
    try:
        main()
    except (TypeError, ValueError, OSError) as error:
        sys.exit(str(error))
