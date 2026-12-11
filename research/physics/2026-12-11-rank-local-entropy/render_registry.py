#!/usr/bin/env python3
"""Validate registry source hashes and render a readable status table (stdlib only)."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path
import re


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repository-root', type=Path, required=True)
    args = parser.parse_args()
    root = Path(__file__).resolve().parent
    repo = args.repository_root.resolve()
    registry = json.loads((root/'THEOREM_REGISTRY.json').read_text())
    packages = {p['id']: p for p in registry['packages']}
    if len(packages) != len(registry['packages']):
        raise ValueError('Duplicate package ID')
    checked, private = 0, 0
    for package in packages.values():
        directory = repo/package['repository_directory']
        for source in package['sources']:
            if source.get('publicly_redistributed') is False:
                private += 1
                continue
            path = directory/source['path']
            if not path.is_file() or sha(path) != source['sha256']:
                raise ValueError('Registered source hash mismatch: '+str(path))
            checked += 1
    identifiers = set()
    references = 0
    rows = []
    for result in registry['results']:
        if result['id'] in identifiers:
            raise ValueError('Duplicate result ID')
        identifiers.add(result['id'])
        package = packages[result['package']]
        for declaration in result['lean_declarations']:
            declaration_package = packages[declaration['package']]
            source = next(s for s in declaration_package['sources']
                          if s['path'] == declaration['module'])
            if source.get('publicly_redistributed') is False:
                continue
            text = (repo/declaration_package['repository_directory']/source['path']).read_text()
            short_name = declaration['name'].rsplit('.', 1)[-1]
            if not re.search(r'\b(?:theorem|lemma|def)\s+'+re.escape(short_name)+r'(?=\s|[:({])', text):
                raise ValueError('Named theorem reference missing: '+declaration['name'])
            references += 1
        external = result['external_verification']
        verification = package['verification']
        if external['status'] == 'commons_checker_accepted':
            status = f"[Commons checker: {external['level']} / {external['milestone']}]({external['evidence_url']})"
            if external.get('venue_decision') == 'accepted_with_status_Checker-accepted':
                status += f"; [venue accepted as Checker-accepted]({external['decision_url']})"
            elif external.get('venue_decision') == 'accepted_with_status_Audited':
                status += f"; [venue accepted as Audited]({external['decision_url']}); expert evaluation announced"
            elif external.get('venue_decision') == 'pending':
                status += '; literature/reproduction check completed; maintainer decision pending'
            else:
                status += '; subsequent venue review status not recorded'
        else:
            status = verification['local']['status'].replace('_', ' ')
        hosted = verification['hosted']
        if hosted['status'] == 'passed':
            status += f"; [hosted rebuild passed]({hosted['url']})"
        path = Path(package['repository_directory'])
        relative = Path(__import__('os').path.relpath(repo/path, root)).as_posix()
        if package.get('publication_commit'):
            relative = 'https://github.com/WillyNilsson/open-math-agents/tree/' + package['publication_commit'] + '/' + path.as_posix()
        title = f"[{result['title']}]({relative}/README.md)"
        if package['id'] == 'static_even_family':
            title = f"[{result['title']}]({relative}/STATIC_CHAIN_THEOREM.md)"
        if package['id'] == 'observable_geometry':
            title = f"[{result['title']}]({relative}/EXPLORATORY_NEXT.md)"
        statement = result['statement'].replace('|', '\\|')
        rows.append(f"| {title} | {statement} | {status} |")
    output = [
        '# Theorem and submission registry', '',
        'Status recorded '+registry['observed_on']+'. This table is generated from '
        '`THEOREM_REGISTRY.json`, which records exact assumptions, theorem names, '
        'source hashes, evidence links and unresolved broader questions.', '',
        '| Result | Stated scope | Verification |',
        '|---|---|---|', *rows, '',
        'A Commons checker pass is distinct from independent scientific recheck, '
        'literature assessment and expert review. Written proofs, exact computational '
        'certificates and Lean proofs retain separate status fields. The private '
        'registered PC-3084 assembly is identified by its published digest and the '
        'venue verdict; it is not redistributed here.', '',
        f'Registry validation checked {checked} public source hashes and {references} '
        f'public named declaration references. {private} private assembly digest is '
        'recorded without attempting to read or publish that file.', '',
        'Reproduce this table with:', '',
        '```bash', 'python3 research/physics/2026-12-11-rank-local-entropy/render_registry.py \\',
        '  --repository-root "$PWD"', '```', ''
    ]
    (root/'THEOREM_REGISTRY.md').write_text('\n'.join(output))
    print(json.dumps({'public_source_hashes_checked': checked,
                      'public_declaration_references_checked': references,
                      'private_assemblies_not_read': private,
                      'result_families': len(rows), 'passed': True}))


if __name__ == '__main__':
    main()
