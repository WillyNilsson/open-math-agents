"""Rebuild nine proof modules against pinned Mathlib dependencies in an empty directory."""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
MODULES = ("Algebra12820", "Coords12820", "Uniform12820", "OrbitCount",
           "Assemble12820", "E19Potential", "Exception12820", "E12820Witness", "Least12820")
THEOREMS = ("minimum12820", "minimum33419", "lowerBound")


def output(args, cwd):
    return subprocess.check_output(args, cwd=cwd, text=True).strip()


def read_manifest(project):
    return json.loads((project / "lake-manifest.json").read_text(encoding="utf-8"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dependencies-from", type=Path, default=ROOT,
                        help="Use another Lake project with the same pinned dependency revisions")
    parser.add_argument("--lake", default="lake", help="Lake executable (default: lake on PATH)")
    args = parser.parse_args()
    project = args.dependencies_from.resolve()
    own = read_manifest(ROOT)
    existing = read_manifest(project)
    packages = {p["name"]: p["rev"] for p in existing["packages"]}
    for p in own["packages"]:
        if packages.get(p["name"]) != p["rev"]:
            raise RuntimeError(f"Dependency mismatch for {p['name']}; expected {p['rev']}")
    def lake_env(variable):
        return output([args.lake, "env", "printenv", variable], project)

    lean = lake_env("LEAN")
    version = output([lean, "--version"], ROOT)
    if not re.search(r"\bversion 4\.33\.1\b", version):
        raise RuntimeError(f"Expected Lean 4.33.1; found {version}")
    deps_root = (project / existing["packagesDir"]).resolve()
    dep_paths = []
    for part in lake_env("LEAN_PATH").split(os.pathsep):
        if not part:
            continue
        path = (project / part).resolve()
        if deps_root in path.parents:
            dep_paths.append(str(path))
    if not dep_paths:
        raise RuntimeError("Missing Mathlib dependency paths. Run 'lake exe cache get' first.")
    if set(path.stem for path in ROOT.glob("*.lean")) != set(MODULES):
        raise RuntimeError("The release must contain exactly the nine named Lean modules")
    print(version, flush=True)
    print("Mathlib", packages["mathlib"], flush=True)
    subprocess.run([sys.executable, str(ROOT / "check_tables.py")], cwd=ROOT, check=True)
    with tempfile.TemporaryDirectory(prefix="minimum12820-") as tmp:
        env = dict(os.environ, LEAN_PATH=os.pathsep.join([tmp, *dep_paths]))
        for name in MODULES:
            print(f"Checking {name}.lean", flush=True)
            proc = subprocess.run([lean, "-o", str(Path(tmp) / f"{name}.olean"), f"{name}.lean"],
                                  cwd=ROOT, env=env, text=True, stdout=subprocess.PIPE,
                                  stderr=subprocess.STDOUT)
            print(proc.stdout, end="", flush=True)
            proc.check_returncode()
            if name == "Least12820":
                for theorem in THEOREMS:
                    match = re.search(rf"'Minimum12820\.{theorem}' depends on axioms: \[([^\]]*)\]",
                                      proc.stdout)
                    if not match or set(match.group(1).split(", ")) != {"propext", "Classical.choice", "Quot.sound"}:
                        raise RuntimeError(f"Unexpected axiom report for {theorem}")
    print("All nine modules rebuilt. Both minima and the general lower bound passed.", flush=True)


if __name__ == "__main__":
    main()
