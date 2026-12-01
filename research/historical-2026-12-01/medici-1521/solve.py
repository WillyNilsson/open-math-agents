"""Exploratory symbol substitution search. Training uses lines 01-09 only.
Language engine is upstream cyphersolver lang/lm.py. Corpus: primary Machiavelli editions.
No plaintext crib, catalogue-derived key, or held-out line enters recovery.
"""
import sys, re, json, glob, pathlib, unicodedata
import numpy as np
from numba import njit
ROOT=pathlib.Path(__file__).parent
ALLOWED=np.array([ord(c)-97 for c in 'abcdefghilmnopqrstuxz'])
MERGES={'T':'B','Z':'M','AA':'W','P':'I','Y':'I','R':'C','X':'M'}

def norm_early(text):
    text=unicodedata.normalize('NFKD',text.lower())
    text=''.join(c for c in text if not unicodedata.combining(c))
    text=text.replace('j','i').replace('v','u')
    return re.sub('[^a-z]','',text)

class CachedModel:
    """Minimal reader for the saved four-gram probability table; original code."""
    def __init__(self,table,order):self.lp,self.order=table,order
    def per_char(self,text):
        x=np.fromiter((ord(c)-97 for c in text if 'a'<=c<='z'),dtype=np.int64)
        size=len(x)-self.order+1
        if size<=0:return 0.
        z=np.zeros(size,dtype=np.int64)
        for j in range(self.order):z=z*26+x[j:j+size]
        return float(self.lp[z].sum()/size)

@njit
def score(key, ct, lp, order):
    n=len(ct); score=0.
    for i in range(n-order+1):
        z=0
        for j in range(order):z=z*26+key[ct[i+j]]
        score+=lp[z]
    return score

@njit
def anneal(ct,lp,order,restarts,steps,seed):
    np.random.seed(seed)
    allowed=ALLOWED
    n=int(ct.max())+1
    best=-1e30; bk=np.zeros(n,dtype=np.int64)
    for restart in range(restarts):
        k=np.random.permutation(allowed)
        if restart%5 and best>-1e29:
            k=bk.copy()
            for _ in range(5):
                a=np.random.randint(n);b=np.random.randint(n)
                z=k[a];k[a]=k[b];k[b]=z
        s=score(k,ct,lp,order)
        for step in range(steps):
            a=np.random.randint(n);b=np.random.randint(n)
            ka=k[a];kb=k[b]
            k[a]=kb;k[b]=ka
            t=3.0*(1.-(step%5000)/5000.)+.1
            s2=score(k,ct,lp,order)
            if s2>s or np.random.random()<np.exp((s2-s)/t):s=s2
            else:k[a]=ka;k[b]=kb
            if s>best:best=s;bk=k.copy()
    return best,bk

def get_model(order):
    cache=ROOT/f'model-machiavelli-{order}'
    if cache.with_suffix('.npy').exists():
        return CachedModel(np.load(str(cache)+'.npy'),order)
    # Building the table uses the upstream shared engine. The distributable
    # replay bundle includes the table, not copied upstream code or book text.
    from lang import lm
    paths=sorted(glob.glob(str(ROOT.parent/'machiavelli-1510/tmp/pdfs/*.txt')))
    if not paths:raise RuntimeError('No corpus')
    text='\n'.join(pathlib.Path(f).read_text() for f in paths)
    clean=lm.norm(text,'early',False)
    print('BUILD',len(clean),flush=True)
    model=lm.DenseLM.build(clean,order,'abcdefghijklmnopqrstuvwxyz',{'corpora':paths,'norm':'early','spaces':False})
    model.save(str(cache));return model

if __name__=='__main__':
    order=int(sys.argv[1]) if len(sys.argv)>1 else 4
    seed=int(sys.argv[2]) if len(sys.argv)>2 else 1
    lines=[]
    for l in (ROOT/'transcription-initial.txt').read_text().splitlines():
        if l and l[0].isdigit() and int(l[:2])<=9:lines.append(re.sub(r'\[[^]]*\]','',l)[3:].split())
    lines=[[MERGES.get(c,c) for c in l] for l in lines]
    tokens=sum(lines,[]);symbols=sorted(set(tokens));idx={c:i for i,c in enumerate(symbols)}
    ct=np.array([idx[c] for c in tokens]);model=get_model(order)
    best,key=anneal(ct,model.lp,order,100,15000,seed)
    mapping={s:chr(int(key[i])+97) for s,i in idx.items()}
    print('SCORE',best,best/(len(ct)-order+1))
    print(json.dumps(mapping,indent=2))
    for l in lines:print(''.join(mapping[c] for c in l))
    (ROOT/f'candidate-{order}-{seed}.json').write_text(json.dumps({'score':best,'training_lines':'01-09','key':mapping},indent=2)+'\n')
