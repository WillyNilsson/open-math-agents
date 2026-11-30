"""Run QOBLIB's original Rust checker on each allocation, using the original input files."""
import argparse
import json
import subprocess
import tempfile
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("checker", type=Path)
parser.add_argument("instances", type=Path)
parser.add_argument("allocations", type=Path)
args = parser.parse_args()
allocations = json.loads(args.allocations.read_text())
with tempfile.TemporaryDirectory() as work:
    sol = Path(work) / "allocation.sol"
    for name, bits in sorted(allocations.items()):
        sol.write_text(" ".join(bits) + "\n")
        p = subprocess.run([str(args.checker.resolve()), str(args.instances/name), str(sol)],
                           text=True, capture_output=True, check=True)
        if "VALID: Solution successfully verified" not in p.stdout:
            raise ValueError(f"checker did not confirm {name}: {p.stdout}")
        print(name, "VALID")
print(f"PASS: {len(allocations)} original files accepted.")
