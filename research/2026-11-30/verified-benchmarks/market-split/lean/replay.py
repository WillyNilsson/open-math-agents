"""Check all supplied allocations against their original QOBLIB matrices in the Lean kernel."""
import argparse
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from pathlib import Path
import re
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent


def parse_matrix(path):
    with path.open(encoding="utf-8") as source:
        lines = [line.partition("#")[0].replace(",", " ").split() for line in source]
    numbers = [list(map(int, line)) for line in lines if line]
    if not numbers or len(numbers[0]) != 2:
        raise ValueError(f"invalid header in {path.name}")
    m, n = numbers[0]
    rows = numbers[1:]
    if min(m, n) < 1 or len(rows) != m:
        raise ValueError(f"incorrect row count in {path.name}")
    if any(len(row) != n + 1 or min(row) < 0 for row in rows):
        raise ValueError(f"incorrect row data in {path.name}")
    return m, n, rows


def instance_source(name, m, n, rows, bits):
    label = name.removesuffix(".dat")
    literal_rows = ",\n  ".join(
        f"([{', '.join(map(str, row[:-1]))}], {row[-1]})" for row in rows
    )
    choices = ", ".join("true" if b == "1" else "false" for b in bits)
    # Each row requires width, half-total, and selected-total equalities. Their
    # proof terms are kernel reflexivity on the original natural-number data.
    row_proof = "True.intro"
    for _ in rows:
        row_proof = f"⟨rfl, rfl, rfl, {row_proof}⟩"
    return (
        f"\nnamespace {label}\n"
        f"def rows : List Row := [\n  {literal_rows}\n]\n"
        f"def allocation : List Bool := [{choices}]\n"
        f"theorem feasible : Feasible {m} {n} rows :=\n"
        f"  ⟨allocation, rfl, rfl, {row_proof}⟩\n"
        f"#print axioms feasible\nend {label}\n"
    )


def unique_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate certificate name {key!r}")
        result[key] = value
    return result


def replay(inputs, certificates, work, jobs, lean):
    allocations = json.loads(certificates.read_text(), object_pairs_hook=unique_keys)
    paths = sorted(inputs.glob("ms_*.dat"))
    if not isinstance(allocations, dict) or not paths or set(allocations) != {p.name for p in paths}:
        raise ValueError("the certificate names must match the complete input directory")
    prelude = (HERE / "MarketSplit.lean").read_text()
    source_groups = defaultdict(list)
    for path in paths:
        if not re.fullmatch(r"ms_\d+_\d+_\d+\.dat", path.name):
            raise ValueError(f"invalid QOBLIB input filename {path.name!r}")
        m, n, rows = parse_matrix(path)
        bits = allocations[path.name]
        if not isinstance(bits, str) or len(bits) != n or set(bits) - {"0", "1"}:
            raise ValueError(f"invalid binary allocation for {path.name}")
        source_groups[m].append((path.stem, instance_source(path.name, m, n, rows, bits)))

    work.mkdir(parents=True, exist_ok=True)
    def check_group(item):
        m, members = item
        filename = f"Group{m:02d}.lean"
        path = work / filename
        source = (prelude + "\nset_option maxRecDepth 10000\nnamespace MarketSplit\n" +
                  "".join(content for _, content in members) + "\nend MarketSplit\n")
        path.write_text(source, encoding="utf-8")
        result = subprocess.run([lean, str(path)], capture_output=True, text=True)
        actual = result.stdout.strip().splitlines()
        expected = [f"'MarketSplit.{name}.feasible' does not depend on any axioms"
                    for name, _ in members]
        if result.returncode or result.stderr.strip() or sorted(actual) != sorted(expected):
            raise RuntimeError(f"{filename} failed\n{result.stdout[-2500:]}\n{result.stderr[-2500:]}")
        return f"{filename}: {len(members)} feasibility theorems, {m * len(members)} equations, no axioms; source sha256 {sha256(path.read_bytes()).hexdigest()}"

    print(subprocess.check_output([lean, "--version"], text=True).strip(), flush=True)
    print(f"Allocations SHA-256: {sha256(certificates.read_bytes()).hexdigest()}", flush=True)
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        for message in pool.map(check_group, sorted(source_groups.items())):
            print(message, flush=True)
    total = sum(m * len(members) for m, members in source_groups.items())
    print(f"PASS: {len(paths)} explicit existence theorems; {total} exact row equations.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("inputs", type=Path, help="directory with the original ms_*.dat files")
    parser.add_argument("certificates", type=Path, help="allocations.json")
    parser.add_argument("--emit", type=Path, help="keep the generated standalone Lean sources here")
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--lean", default="lean", help="path to the Lean executable")
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error("--jobs must be positive")
    if args.emit:
        replay(args.inputs, args.certificates, args.emit, args.jobs, args.lean)
    else:
        with tempfile.TemporaryDirectory() as temp:
            replay(args.inputs, args.certificates, Path(temp), args.jobs, args.lean)

if __name__ == "__main__":
    main()
