"""Exhaustive 9-supporting-line route search; turns must be lattice centres.

Every <=9-segment covering path needs exactly9 distinct supporting lines.
Boundary counting forces a boundary line in a minimum cover of T_n for n>3.
Thus a minimum cover consists of6 successive peeled boundary lines and3
lines covering the remaining six points of T_3. The6 peeled lines are
determined by their three family counts, of which there are28 possibilities.
"""
import itertools, json, math, sys, time
from collections import defaultdict
from pathlib import Path

N=9
P=[(x,r-x) for r in range(N) for x in range(r+1)]
PI={p:i for i,p in enumerate(P)}
FULL=(1<<len(P))-1

def canonical(p,q):
    a=q[1]-p[1]; b=p[0]-q[0]; c=a*p[0]+b*p[1]
    g=math.gcd(a,b)
    a//=g; b//=g; c//=g
    if a<0 or (a==0 and b<0): a=-a; b=-b; c=-c
    return a,b,c

LINES=sorted({canonical(p,q) for p,q in itertools.combinations(P,2)})
LI={l:i for i,l in enumerate(LINES)}
MASK=[sum(1<<i for i,(x,y) in enumerate(P) if a*x+b*y==c) for a,b,c in LINES]
ON=[[i for i in range(len(P)) if m>>i&1] for m in MASK]
PARAM=[[P[i][0] if LINES[l][1] else P[i][1] for i in range(len(P))] for l in range(len(LINES))]

def pid_intersection(l,k):
    m=MASK[l]&MASK[k]
    return m.bit_length()-1 if m and m&(m-1)==0 else -1

INTER=[[pid_intersection(i,j) if i!=j else -1 for j in range(len(LINES))] for i in range(len(LINES))]
SEG={}
for l,pts in enumerate(ON):
    for p,q in itertools.combinations(pts,2):
        lo,hi=sorted((PARAM[l][p],PARAM[l][q]))
        m=sum(1<<i for i in pts if lo<=PARAM[l][i]<=hi)
        SEG[l,p,q]=SEG[l,q,p]=m

def covers():
    seen=set()
    for a in range(7):
      for b in range(7-a):
        c=6-a-b
        outer=[LI[(1,0,x)] for x in range(a)] + [LI[(0,1,y)] for y in range(b)] + [LI[(1,1,s)] for s in range(N-c,N)]
        residual=FULL
        for l in outer: residual&=~MASK[l]
        assert residual.bit_count()==6
        candidates=[l for l,m in enumerate(MASK) if m&residual]
        bymask=defaultdict(list)
        for l in candidates: bymask[MASK[l]&residual].append(l)
        maskkeys=sorted(bymask)
        for m1,m2,m3 in itertools.combinations(maskkeys,3):
            if m1|m2|m3!=residual: continue
            for l1,l2,l3 in itertools.product(bymask[m1],bymask[m2],bymask[m3]):
                candidate=tuple(sorted(outer+[l1,l2,l3]))
                if len(set(candidate))!=9: continue
                if candidate not in seen:
                    seen.add(candidate)
                    yield candidate

nodes=0
def search_cover(C,hamiltonian=False):
    global nodes
    essential=[]
    for l in C:
        other=0
        for k in C:
            if k!=l: other|=MASK[k]
        mandatory=MASK[l]&~other
        assert mandatory
        vals=[PARAM[l][i] for i in ON[l] if mandatory>>i&1]
        essential.append((min(vals),max(vals)))
    def covers_essential(j,p,q):
        l=C[j]
        lo,hi=sorted((PARAM[l][p],PARAM[l][q]))
        a,b=essential[j]
        return lo<=a and b<=hi
    # Work backward from apex. 'endpoint' is the end of current line j.
    def dfs(j,remaining,endpoint,covered,vertices,route):
        global nodes
        nodes+=1
        l=C[j]
        if not remaining:
            for start in ON[l]:
                if sum(P[start])!=8 or start==endpoint: continue
                if not covers_essential(j,start,endpoint): continue
                seg=SEG[l,start,endpoint]
                if hamiltonian and seg&covered != 1<<endpoint: continue
                if seg|covered==FULL:
                    return list(reversed(vertices+[start])),list(reversed(route))
            return None
        for k in range(9):
            if not (remaining>>k&1): continue
            junction=INTER[l][C[k]]
            if junction<0 or junction==endpoint: continue
            if not covers_essential(j,junction,endpoint): continue
            seg=SEG[l,junction,endpoint]
            if hamiltonian and seg&covered != 1<<endpoint: continue
            ans=dfs(k,remaining^(1<<k),junction,covered|seg,vertices+[junction],route+[C[k]])
            if ans: return ans
        return None
    for j,l in enumerate(C):
        if MASK[l]&1:
            ans=dfs(j,511^(1<<j),0,1,[0],[l])
            if ans: return ans
    return None

if __name__=='__main__':
    print('points',len(P),'lines',len(LINES),flush=True)
    count=0; found=0; began=time.monotonic()
    hamiltonian='--hamiltonian' in sys.argv
    for C in covers():
        count+=1
        ans=search_cover(C,hamiltonian)
        if ans:
            vertices,route=ans
            result={'hamiltonian':hamiltonian,'turns':8,'vertices':[P[i] for i in vertices],
                    'lines':[LINES[i] for i in route], 'cover_index':count,'nodes':nodes,
                    'seconds':time.monotonic()-began}
            print('FOUND',json.dumps(result),flush=True)
            Path('arbitrary-angle'+('-hamiltonian' if hamiltonian else '')+'-8-turns.json').write_text(json.dumps(result,indent=2))
            found+=1
            if '--all' not in sys.argv: break
        if count%1000==0: print('progress',count,nodes,time.monotonic()-began,flush=True)
    print('RESULT',json.dumps({'covers_examined':count,'found':found,'nodes':nodes,'seconds':time.monotonic()-began}),flush=True)
