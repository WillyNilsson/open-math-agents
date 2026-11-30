"""Replay the stock SAIR evaluator with the pipeline's own unmodified proof policy."""
import argparse
import json
from pathlib import Path
import sys

root = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("judge_checkout", type=Path)
parser.add_argument("problem_ids", nargs="*", help="defaults to all seven records")
parser.add_argument("--receipts", type=Path, default=None, help="directory for local judge outputs")
args = parser.parse_args()
sys.path.insert(0, str(args.judge_checkout.resolve()))
from judge.verify import verify_answer
from pipeline.proxy import _to_judge_problem

records = [json.loads(line) for line in (root / "problems.jsonl").read_text().splitlines()]
known_ids = {row['id'] for row in records}
if not set(args.problem_ids).issubset(known_ids):
    parser.error("unrecognized problem ID")
if args.receipts:
    args.receipts.mkdir(parents=True, exist_ok=True)
failed = False
for row in records:
    pid = row["id"]
    if args.problem_ids and pid not in args.problem_ids:
        continue
    code = (root / "certificates" / f"{pid}.lean").read_text()
    result = verify_answer(_to_judge_problem(row), json.dumps({"verdict": "false", "code": code}))
    if args.receipts:
        (args.receipts / f"{pid}.json").write_text(json.dumps(result, indent=2) + "\n")
    print(pid, result["status"], result["message"], flush=True)
    failed |= result["status"] != "accepted"
sys.exit(int(failed))
