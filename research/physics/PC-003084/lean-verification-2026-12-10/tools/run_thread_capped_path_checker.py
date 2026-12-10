#!/usr/bin/env python3
"""Run unchanged PC-003084 check.py with path and resource-only adaptations.

Usage: script ORIGINAL_CHECKER ACTUAL_RUNTIME PRIVATE_PROJECT SUBMISSION LOG_DIR

The source checker remains untouched. Its runtime and project path variables
are rebased; the two copied Lake configuration files receive only a literal
runtime-prefix replacement. A run delegate preserves the exact comparator
commands and timeout values, adds a one-thread resource cap, and records the
complete outputs. Lake's sandbox delegate forwards every sandbox argument to
the unchanged supplied opb-bwrap, inserting only LEAN_NUM_THREADS=1 after
Lake's --clearenv. No target, axiom, comparison, kernel replay or scoring change
is made. This is a local adapted execution, never official acceptance.
"""

from datetime import datetime, timezone
import hashlib
import importlib.util
import json
from pathlib import Path
import sys

checker_path, runtime, project, submission, log_dir = [Path(p).resolve() for p in sys.argv[1:]]
log_dir.mkdir(parents=True, exist_ok=True)
project.mkdir(parents=True, exist_ok=True)
delegate_template = Path(__file__).with_name("thread_capped_bwrap.py").resolve()
delegate = log_dir / "thread_capped_bwrap.py"
delegate_lines = delegate_template.read_text().splitlines()
delegate_lines = ["ORIGINAL = " + repr(str(runtime / "bin/opb-bwrap"))
                  if line.startswith("ORIGINAL = ") else line for line in delegate_lines]
delegate.write_text("\n".join(delegate_lines) + "\n")
delegate.chmod(0o755)
source_project = checker_path.parent / "lean"

def sha256(data):
    return hashlib.sha256(data).hexdigest()

files = {}
for name in ["lakefile.toml", "lake-manifest.json", "lean-toolchain", "Challenge.lean"]:
    original = (source_project / name).read_bytes()
    data = original
    count = 0
    if name in ["lakefile.toml", "lake-manifest.json"]:
        count = data.count(b"/opt/lean-env")
        data = data.replace(b"/opt/lean-env", str(runtime).encode())
    (project / name).write_bytes(data)
    files[name] = {"original_sha256": sha256(original), "adapted_sha256": sha256(data),
                   "runtime_prefix_replacements": count}

original_checker = checker_path.read_bytes()
spec = importlib.util.spec_from_file_location("pc3084_unchanged_checker", checker_path)
checker = importlib.util.module_from_spec(spec)
spec.loader.exec_module(checker)
assert checker.THEOREMS == {"PC003084.thermalChaosBound": 1,
                            "PC003084.thermalChaosCounterexample": 1}
assert checker.PERMITTED_AXIOMS == ["propext", "Quot.sound", "Classical.choice"]
assert checker.MILESTONES == [(2, "L4"), (1, "L3")]
checker.LEAN_ENV = str(runtime)
checker.TOOLCHAIN_BIN = str(runtime / "elan/toolchains/leanprover--lean4---v4.35.0/bin")
checker.PROJECT = str(project)
original_run = checker.run
invocations = []

def capped_recorded_run(command, cwd, environment, timeout):
    environment = dict(environment)
    environment["LEAN_NUM_THREADS"] = "1"
    environment["COMPARATOR_BWRAP"] = str(delegate)
    index = len(invocations) + 1
    cfg_arg = next((arg for arg in command if arg.startswith("--config=")), None)
    config = json.loads(Path(cfg_arg.split("=", 1)[1]).read_text()) if cfg_arg else None
    if config is not None:
        assert config["permitted_axioms"] == checker.PERMITTED_AXIOMS
        assert set(config["theorem_names"]).issubset(checker.THEOREMS)
        assert config["challenge_module"] == "Challenge"
        assert config["solution_module"] == "Solution"
    print(json.dumps({"event": "comparator_start", "index": index, "command": command,
                      "config": config, "timeout_seconds": timeout}), flush=True)
    code, output, seconds = original_run(command, cwd, environment, timeout)
    log_name = f"comparator_{index}.txt"
    (log_dir / log_name).write_text(output)
    invocation = {"index": index, "command": command, "config": config,
                  "timeout_seconds": timeout, "returncode": code, "seconds": seconds,
                  "output_file": log_name, "output_sha256": sha256(output.encode())}
    invocations.append(invocation)
    (log_dir / "comparator_invocations.json").write_text(json.dumps(invocations, indent=2) + "\n")
    print(json.dumps({"event": "comparator_finished", **invocation}), flush=True)
    return code, output, seconds

checker.run = capped_recorded_run
receipt = {
    "execution_kind": "LOCAL PATH-REBASED AND THREAD-CAPPED CHECKER; NOT OFFICIAL ACCEPTANCE",
    "started_at_utc": datetime.now(timezone.utc).isoformat(),
    "unchanged_checker_sha256": sha256(original_checker),
    "input_sha256": sha256((submission / "Solution.lean").read_bytes()),
    "source_project_files": files,
    "targets": checker.THEOREMS,
    "permitted_axioms": checker.PERMITTED_AXIOMS,
    "milestones": checker.MILESTONES,
    "runtime": str(runtime),
    "unchanged_official_sandbox_entrypoint": str(runtime / "bin/opb-bwrap"),
    "unchanged_official_sandbox_sha256": sha256((runtime / "bin/opb-bwrap").read_bytes()),
    "resource_delegate_sha256": sha256(delegate.read_bytes()),
    "resource_adjustment": "LEAN_NUM_THREADS=1; sandbox options and child command otherwise unchanged",
    "timeout_first": checker.TIMEOUT_FIRST,
    "timeout_each": checker.TIMEOUT_EACH,
}
(log_dir / "execution_receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
print(json.dumps(receipt, indent=2), flush=True)
sys.argv = [str(checker_path), str(submission)]
status = checker.main()
assert checker_path.read_bytes() == original_checker
raise SystemExit(status)
