"""Restore the original filenames after a blind run has finished."""
import json
import sys
from pathlib import Path

key_file, result_file, destination = map(Path, sys.argv[1:])
key = json.loads(key_file.read_text())
output = {}
for line in result_file.read_text().splitlines():
    item = json.loads(line)
    if item["bits"] is None:
        raise ValueError(f"No allocation recovered for {item['inputs']}")
    for tag in item["inputs"]:
        if key[tag] in output:
            raise ValueError("duplicated output")
        output[key[tag]] = item["bits"]
if set(output) != set(key.values()):
    raise ValueError("one or more missing results")
destination.write_text(json.dumps(output, indent=2, sort_keys=True) + "\n")
