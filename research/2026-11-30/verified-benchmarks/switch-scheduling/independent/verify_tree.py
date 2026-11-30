"""Independently check a balanced-component proof tree, with exact arithmetic.

Call with the compiled short_blocks.cpp executable, the benchmark data, and
the certificate. Short-block masks are reconstructed directly from the traffic matrix.
"""
import argparse
from collections import Counter
from functools import lru_cache
import json
import subprocess
from pathlib import Path
from verify_independent import line, require, verify_upper


def residual_max(values):
    """Compute the maximum number of balanced parts of this small remainder."""
    mid = len(values)//2
    def masks(vals):
        result=[(0,0)]
        for i,v in enumerate(vals):
            result += [(s+v,m|(1<<i)) for s,m in result]
        return result
    second={}
    for s,m in masks(values[mid:]):
        second.setdefault(s,[]).append(m<<mid)
    balanced=set()
    for s,m in masks(values[:mid]):
        balanced.update(m|h for h in second.get(-s,[]))
    balanced.discard(0)
    containing=[[] for _ in values]
    for m in balanced:
        containing[(m&-m).bit_length()-1].append(m)
    @lru_cache(None)
    def score(rest):
        if not rest: return 0
        i=(rest&-rest).bit_length()-1
        return max(1+score(rest^m) for m in containing[i] if m&rest==m)
    return score((1<<len(values))-1)


def audit_tree(executable, instance, cert):
    upper=verify_upper(instance)
    left,right=(line(instance,i) for i in cert['axes'])
    common=left&right
    a,b=cert['unmatchedA'],cert['unmatchedB']
    require(Counter(a)==left-common and Counter(b)==right-common,'residual matrix lines')
    n=len(a)+len(b); h=cert['t']+1
    commands=f"{len(a)} {len(b)} {h-1}\n"+' '.join(map(str,a+b))+'\n'
    proc=subprocess.run([executable],input=commands,text=True,capture_output=True,check=True)
    blocks=set()
    for raw in proc.stdout.splitlines():
        x,y=map(int,raw.split())
        blocks.add(x|(y<<len(a)))
    vertices=sum(left.values())+sum(right.values())
    target=vertices-(upper-1)-sum(common.values())
    nodes=Counter()
    def verify(node,avail,used,allowed):
        if 'split' in node:
            chosen=int(node['split'],16)
            require(chosen in allowed and (avail&chosen)==chosen,'invalid proof split')
            nodes['splits']+=1
            verify(node['in'],avail^chosen,used+1,[m for m in allowed if chosen&m==0])
            verify(node['out'],avail,used,[m for m in allowed if m!=chosen])
            return
        if 'residual' in node:
            values=[v for i,v in enumerate(a+[-z for z in b]) if avail>>i&1]
            upper_components=residual_max(values)
            require(upper_components<target-used,'residual admits too many parts')
            nodes['exact leaves']+=1
            return
        charges,scale=node['y'],node['scale']
        require(len(charges)==n and all(type(c) is int and c>=0 for c in charges),'invalid charges')
        require(type(scale) is int and scale>0,'invalid denominator')
        require(avail.bit_count()*scale + sum(c for i,c in enumerate(charges) if avail>>i&1)
                < (target-used)*h*scale,'insufficient lower bound')
        for mask in allowed:
            need=(h-mask.bit_count())*scale
            while need>0 and mask:
                bit=mask&-mask
                need-=charges[bit.bit_length()-1]
                mask^=bit
            require(need<=0,'undercharged allowed block')
        nodes['dual leaves']+=1
    verify(cert['tree'],(1<<n)-1,0,list(blocks))
    print(f"{instance['id']}: {vertices} positive cells, at most {vertices-upper} components. "
          f"{upper} terms necessary and sufficient. {len(blocks)} small balanced blocks, {dict(nodes)}.")


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('enumerator',type=Path)
    p.add_argument('instances',type=Path)
    p.add_argument('certificate',type=Path)
    args=p.parse_args()
    c=json.loads(args.certificate.read_text())
    audit_tree(str(args.enumerator.resolve()),json.loads(args.instances.read_text())[str(c['k'])],c)
