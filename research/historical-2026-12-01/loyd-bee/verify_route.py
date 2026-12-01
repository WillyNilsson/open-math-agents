"""Standard-library verifier of the explicit nine-turn construction."""
import json
from pathlib import Path

ENDPOINTS=[(0,8),(0,1),(6,1),(2,5),(2,3),(3,3),(4,2),(1,2),(1,7),(8,0),(0,0)]
DIRECTIONS={(1,0),(0,1),(-1,1),(-1,0),(0,-1),(1,-1)}
BOARD={(x,y) for x in range(9) for y in range(9-x)}

def expand(endpoints):
    result=[endpoints[0]]
    for (x,y),(xx,yy) in zip(endpoints,endpoints[1:]):
        dx,dy=xx-x,yy-y
        length=max(abs(dx),abs(dy))
        assert length and dx%length==dy%length==0
        step=(dx//length,dy//length)
        assert step in DIRECTIONS
        result.extend((x+k*step[0],y+k*step[1]) for k in range(1,length+1))
    return result

path=expand(ENDPOINTS)
assert len(path)==45
assert set(path)==BOARD
assert len(set(path))==len(path)
assert sum(path[0])==8
assert path[-1]==(0,0)
steps=[(xx-x,yy-y) for (x,y),(xx,yy) in zip(path,path[1:])]
assert all(d in DIRECTIONS for d in steps)
turns=sum(a!=b for a,b in zip(steps,steps[1:]))
assert turns==9

stored=Path(__file__).with_name('hamiltonian-9-best.json')
if stored.exists():
    assert path==[tuple(p) for p in json.loads(stored.read_text())['path']]
print(json.dumps({'centres':len(path),'distinct_centres':len(set(path)),
                  'adjacent_steps':len(steps),'turns':turns,'start':path[0],
                  'finish':path[-1],'status':'PASS'}))
