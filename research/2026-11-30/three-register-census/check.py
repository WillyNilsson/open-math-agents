"""Reproduce the full five-increment, three-register census classification."""
import argparse
import base64
from concurrent.futures import ThreadPoolExecutor
import csv
import gzip
import hashlib
import json
from pathlib import Path
import re
import subprocess

from makeproof import compile_fm, write_proof

CENSUS = 'b3e1cc8f70b14eae78781a830303f41aba4720d7ebbe8e5417936feba466deae'
COMPILER = '8a062bbb1c694749f368c6275e278926a842ae2d99b3fc4f2285c16586df8c5d'
HERE = Path(__file__).resolve().parent

def belongs(pgm):
    return len(pgm)==9 and sum(op[1]=='+' for op in pgm)==5 and len({op[0] for op in pgm})==3

def checked_input(path,expected):
    if hashlib.sha256(path.read_bytes()).hexdigest()!=expected:
        raise ValueError(f'Input hash mismatch for {path}')

def verify_encoding(source, program, compiler):
    machine, rest=source.split('def fm :',1)[1].split('| _ => none',1)
    clauses=re.findall(r'\| ⟨([^⟩]+)⟩ => some ⟨([^⟩]+)⟩',machine)
    vectors=compile_fm(program, compiler)
    if len(clauses)!=len(vectors): raise ValueError('Wrong transition count')
    for vector,(left,right) in zip(vectors,clauses,strict=True):
        for signed,terms in [(-1,left),(1,right)]:
            parsed=[x.strip() for x in terms.split(',')]
            expected=[chr(97+i)+('+'+str(signed*v) if signed*v>0 else '') for i,v in enumerate(vector)]
            if parsed!=expected: raise ValueError(f'Transition mismatch: {parsed}')
    start='def c₀ : Q := ⟨'+', '.join(['1']+['0']*(len(vectors[0])-1))+'⟩'
    if start not in source or 'theorem nonhalt : ¬halts fm c₀' not in rest:
        raise ValueError('Wrong starting configuration or theorem')

def run():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('census',type=Path)
    p.add_argument('compiler',type=Path)
    p.add_argument('output',type=Path)
    p.add_argument('--jobs',type=int,default=2)
    a=p.parse_args()
    checked_input(a.census,CENSUS)
    checked_input(a.compiler,COMPILER)
    programs=[line.split('_') for line in a.census.read_text().splitlines()]
    shorter=[pgm for pgm in programs if len(pgm)<9]
    if len(programs)!=18768 or len(shorter)!=6 or any(
        len(pgm)!=8 or sum(op[1]=='+' for op in pgm)!=3 for pgm in shorter
    ):
        raise ValueError('Unexpected census or shorter survivor classification')
    rows={i:pgm for i,pgm in enumerate(programs,1) if belongs(pgm)}
    with (HERE/'results.tsv').open() as f:
        manifest=list(csv.DictReader(f,delimiter='\t'))
    if len(manifest)!=882 or list(rows)!=[int(s['row']) for s in manifest]:
        raise ValueError('The manifest does not exactly cover the source census selection')
    packed=(HERE/'nonhalting.b64').read_bytes()
    nonhalts=json.loads(gzip.decompress(base64.b64decode(packed)))
    if {str(x['row']) for x in manifest if x['outcome']=='nonhalting'}!=set(nonhalts):
        raise ValueError('Incorrect set of nonhalting certificates')
    a.output.mkdir(parents=True,exist_ok=True)
    def verify(case):
        i=int(case['row']);pgm=rows[i]
        if case['program']!='_'.join(pgm): raise ValueError(f'Program mismatch at row {i}')
        if case['outcome']=='nonhalting':
            source=nonhalts[str(i)]
            verify_encoding(source,pgm,a.compiler)
            name='nonhalt';axioms='propext, Classical.choice, Quot.sound'
        else:
            source,(_,_,steps)=write_proof(i,pgm,a.compiler)
            if str(steps)!=case['exact_steps']:raise ValueError(f'Runtime mismatch at row {i}')
            name='exact_halting_time';axioms='propext, Quot.sound'
        if hashlib.sha256(source.encode()).hexdigest()!=case['source_sha256']:
            raise ValueError(f'Proof source mismatch at row {i}')
        out=a.output/f'Row{i}.lean';out.write_text(source)
        r=subprocess.run(['lean',str(out.resolve())],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        out.with_suffix('.log').write_text(r.stdout)
        if r.returncode or r.stdout.strip()!=f"'MBB9Row{i}.{name}' depends on axioms: [{axioms}]":
            raise ValueError(f'Proof failed at row {i}: {r.stdout[:500]}')
        return f'{i}\t{case["outcome"]}\t{case["exact_steps"]}\tPASS'
    with ThreadPoolExecutor(max_workers=a.jobs) as pool:
        for result in pool.map(verify,manifest):print(result,flush=True)
if __name__=='__main__':run()
