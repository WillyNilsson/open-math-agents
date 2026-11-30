"""Rebuild both exact certificates, verify each reported schedule, run QOBLIB's checker."""
import argparse
from collections import Counter
from fractions import Fraction
from hashlib import sha256
from itertools import permutations
import json
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
SMALL = [2,11,0,47,191,19,32,65,135,0,159,79,0,4,9,71,129,35,0,16,0,0,151,65,35]
FRACTIONAL = [(3,1),(10,3),(26,7),(40,15),(73,31),(78,63),(110,127),(114,255)]
INTEGRAL = [(3,2),(27,2),(34,3),(40,6),(72,5),(73,12),(78,30),(110,62),(114,129)]

def schedules_ok(data, terms, denominator):
    n = data['n']
    perms = list(permutations(range(n)))
    assert denominator>0 and all(w>0 for _,w in terms)
    assert len({idx for idx,_ in terms})==len(terms)
    assert sum(w for _,w in terms)==data['scale']*denominator
    actual = [0]*(n*n)
    for idx,w in terms:
        for r,c in enumerate(perms[idx]):
            actual[n*r+c] += w
    assert actual==[v*denominator for v in data['scaled_doubly_stochastic_matrix']]

def witness(data, terms, denominator):
    schedules_ok(data,terms,denominator)
    perms=list(permutations(range(1,data['n']+1)))
    return dict(id=data['id'],scaled_doubly_stochastic_matrix=data['scaled_doubly_stochastic_matrix'],
                weights=[int(Fraction(w,denominator)) if w%denominator==0 else w/denominator for _,w in terms],
                permutations=[c for idx,_ in terms for c in perms[idx]])

def native(checker, folder, label, instances, solutions):
    source, answer = (folder/(label+s+'.json') for s in ['-instance','-solution'])
    source.write_text(json.dumps(instances))
    answer.write_text(json.dumps(solutions))
    output=run([checker,'--tolerance','0',source,answer],check=True,capture_output=True,text=True).stdout
    assert f'VALID: All {len(solutions)} instances verified successfully' in output
    print(label,output.strip().splitlines()[-1])

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('checker',type=Path,help='compiled original check_birkhoff binary')
    parser.add_argument('--instances',type=Path,default=ROOT/'qbench_04_dense.json')
    opts=parser.parse_args()
    data=json.loads(opts.instances.read_text())
    assert sha256(opts.instances.read_bytes()).hexdigest()==(ROOT/'instances.sha256').read_text().split()[0]
    with TemporaryDirectory() as work:
        folder=Path(work)
        for name in ['enumerate','unique']:
            run(['c++','-O3','-std=c++17',ROOT/(name+'.cpp'),'-o',folder/name],check=True)
        enumeration_input=[]
        for j in range(1,11):
            t=data[str(j)]
            matrix=t['scaled_doubly_stochastic_matrix']
            enumeration_input.append(' '.join(map(str,[t['scale']]+[matrix[4*r+c] for r in range(3) for c in range(3)])))
        lines=run([folder/'enumerate'],input='\n'.join(enumeration_input),check=True,capture_output=True,text=True).stdout.splitlines()
        assert lines.pop(0)=='bases 689232'
        census={};chosen={};seen=set()
        for line in lines:
            tag,*numbers=line.split()
            if tag=='instance':
                j,length,feasible,total=map(int,numbers)
                hist=Counter()
                census[str(j)]=dict(length=length,feasible_bases=feasible,shortest=total,denominators=hist)
                continue
            assert tag=='schedule'
            den,*pairs=map(int,numbers)
            terms=list(zip(pairs[::2],pairs[1::2],strict=True))
            assert len(terms)==length and (j,tuple(terms),den) not in seen
            seen.add((j,tuple(terms),den))
            schedules_ok(data[str(j)],terms,den)
            hist[str(den)]+=1
            if den==1 and str(j) not in chosen:chosen[str(j)]=witness(data[str(j)],terms,den)
        assert census==json.loads((ROOT/'census.json').read_text())
        assert all(sum(v['denominators'].values())==v['shortest'] for v in census.values())
        print('All',len(seen),'distinct shortest schedules reconstruct their full matrices exactly.')
        native(opts.checker.resolve(),folder,'official-dense-four',data,chosen)
        lines=run([folder/'unique'],capture_output=True,text=True,check=True).stdout.splitlines()
        assert lines==['Spanning support: 3 10 26 40 73 78 110 114','Allowed permutations: 34',
                       'Independent eight-element supports: 15876984','Spanning supports: 1']
        print('\n'.join(lines))
        D=dict(id='precision-example',n=5,scale=251,scaled_doubly_stochastic_matrix=SMALL)
        # Baseline fields required by the upstream instance format. Use the nine-term schedule.
        D.update({k:v for k,v in witness(D,INTEGRAL,1).items() if k in ['weights','permutations']})
        for label,terms,den in [('half-unit',FRACTIONAL,2),('whole-unit',INTEGRAL,1)]:
            native(opts.checker.resolve(),folder,label,{'1':D},{'1':witness(D,terms,den)})

if __name__=='__main__': main()
