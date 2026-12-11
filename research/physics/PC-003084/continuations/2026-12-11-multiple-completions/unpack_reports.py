#!/usr/bin/env python3
"""Restore the published diagnostic JSON files and verify their exact hashes."""
from pathlib import Path
import gzip
import hashlib
import json

root = Path(__file__).resolve().parent
for item in json.loads((root / 'compressed_reports.json').read_text()):
    raw = gzip.decompress((root / item['compressed']).read_bytes())
    if len(raw) != item['bytes'] or hashlib.sha256(raw).hexdigest() != item['sha256']:
        raise SystemExit('Compressed report failed verification: ' + item['original'])
    destination = root / item['original']
    if destination.exists() and destination.read_bytes() != raw:
        raise SystemExit('Refusing to overwrite a different local report: ' + item['original'])
    destination.write_bytes(raw)
    print(item['original'] + ': exact published bytes restored')
