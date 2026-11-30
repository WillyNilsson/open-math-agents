"""Export shuffled, anonymous numeric inputs. Keep the answer key for filenames outside the solver."""
import argparse
import json
import random
from pathlib import Path


def sanitize(src, out, key, seed):
    files = sorted(src.glob("ms_*.dat"))
    if not files:
        raise ValueError("no instance files")
    random.Random(seed).shuffle(files)
    out.mkdir(parents=True, exist_ok=True)
    if any(out.iterdir()):
        raise ValueError("expected an empty output directory")
    mapping = {}
    for counter, path in enumerate(files):
        with path.open() as stream:
            rows = (line.split() for line in stream if line.strip() and not line.lstrip().startswith("#"))
            m, n = map(int, next(rows))
            matrix = [list(map(int, next(rows))) for _ in range(m)]
        if any(len(row) != n + 1 for row in matrix):
            raise ValueError(path)
        tag = f"matrix{counter:03d}"
        data = [f"{m} {n}", *(" ".join(map(str, row)) for row in matrix)]
        (out / tag).write_text("\n".join(data) + "\n")
        mapping[tag] = path.name
    key.write_text(json.dumps(mapping, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("inputs", "anonymous", "key"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--seed", type=int, default=20261130)
    args = parser.parse_args()
    sanitize(args.inputs, args.anonymous, args.key, args.seed)
