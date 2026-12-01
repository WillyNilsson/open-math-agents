"""Matched-design positive control for the substitution search, plus a rerun.

Conditional control: null identities and homophone equivalences inferred during
the real investigation are supplied as cipher-design assumptions. Neither the
real letter values nor the synthetic plaintext is passed to the annealer.
This verifies the numerical search stage, not those inferred assumptions.
"""
import pathlib, json, re, collections, hashlib
import numpy as np
import solve
ROOT=pathlib.Path(__file__).parent
NULLS={'N','O','S'}
MERGE={'M':'A','Z':'A','AD':'H','P':'I','R':'C','AA':'W'}
ALPHABET='abcdefghilmnopqrstu'

def canonical(tokens):return [MERGE.get(s,s) for s in tokens if s not in NULLS]

def attack(tokens,seed,model):
    xs=canonical(tokens);symbols=sorted(set(xs));index={s:i for i,s in enumerate(symbols)}
    arr=np.array([index[s] for s in xs],dtype=np.int64)
    score,k=solve.anneal(arr,model.lp,4,150,15000,seed)
    key={s:chr(int(k[i])+97) for s,i in index.items()}
    return {'score':float(score),'per_character_score':float(score/max(1,len(arr)-3)),'key':key,'plaintext':''.join(key[s] for s in xs),'seed':seed,'restarts':150,'steps_per_restart':15000}

def main():
    solve.ALLOWED=np.array([ord(c)-97 for c in ALPHABET],dtype=np.int64)
    rows=[]
    for line in (ROOT/'transcription-revised.txt').read_text().splitlines():
        if line and line[0].isdigit():rows.append(re.sub(r'\[[^]]*\]','',line)[3:].split())
    real=sum(rows,[])
    provisional=json.loads((ROOT/'key-provisional.json').read_text())['key']
    realplain=''.join(provisional[s] for s in real)
    # Explicitly synthetic Italian, adapted from the visible clear closing of
    # neighboring document733; the added ending is invented for this control.
    controlprose=('Le robe nostre costi et che le impegnin et trouuin denari et cosi anchora '
      'acceptino lei el partito uene adoperrete facendoli intendere le spese nostre passate '
      'et presenti et quello habiamo perso et in quanti bisogni ci trouiamo come douete '
      'esser assai ben informato et pero ci farete sapere presto quello che sia possibile ottenere')
    plain=solve.norm_early(controlprose)[:len(realplain)]
    assert len(plain)==len(realplain) and set(plain)<=set(ALPHABET)
    # Homophone family sizes, symbols and null positions exactly match the
    # proposed real cipher. Choices within each family cycle independently.
    by=collections.defaultdict(list)
    for s in sorted(set(real)):
        if s not in NULLS:by[provisional[s]].append(s)
    counters=collections.Counter();synthetic=[];j=0
    for token in real:
        if token in NULLS:synthetic.append(token)
        else:
            letter=plain[j];group=by[letter];synthetic.append(group[counters[letter]%len(group)]);counters[letter]+=1;j+=1
    model=solve.get_model(4)
    result=attack(synthetic,117,model)
    result['accuracy']=sum(a==b for a,b in zip(result['plaintext'],plain))/len(plain)
    result['expected_plaintext']=plain
    result['active_cipher_tokens']=len(synthetic)
    result['null_count']=sum(s in NULLS for s in synthetic)
    result['plaintext_characters']=len(plain)
    result['design_assumptions']={'nulls':sorted(NULLS),'homophone_aliases':MERGE,'alphabet':ALPHABET}
    result['scope']='Positive control of search given inferred null and equivalence hypotheses; not validation of these hypotheses.'
    (ROOT/'control-ciphertext.txt').write_text(' '.join(synthetic)+'\n')
    (ROOT/'control-result.json').write_text(json.dumps(result,indent=2)+'\n')
    print('CONTROL',result['accuracy'],result['per_character_score'],len(synthetic),len(plain),flush=True)
    print(result['plaintext'],flush=True)
    # Repeat recovery on first nine lines only, after image-based corrections.
    # This rerun is post-discovery and therefore not an independent blind break.
    trained=attack(sum(rows[:9],[]),118,model)
    trained['expected_plaintext']=''.join(provisional[s] for s in sum(rows[:9],[]))
    trained['accuracy']=sum(a==b for a,b in zip(trained['plaintext'],trained['expected_plaintext']))/len(trained['expected_plaintext'])
    heldout=[]
    for line in rows[9:]:heldout.append(''.join(trained['key'].get(MERGE.get(s,s),'?') for s in line if s not in NULLS))
    trained['post_discovery_holdout_output']=heldout
    (ROOT/'rerun-after-image-corrections.json').write_text(json.dumps(trained,indent=2)+'\n')
    print('REAL RERUN',trained['accuracy'],trained['per_character_score'],flush=True)
    print(trained['plaintext'],flush=True)
    print('LAST THREE',heldout,flush=True)

if __name__=='__main__':main()
