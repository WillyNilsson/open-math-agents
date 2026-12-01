"""Independent fixed-key and editorial-consistency audit for document 734.

Written independently by bee_solver. Does not import or execute decode.py,
solve.py or the original verification routines. It does not certify image
transcription, the historical key or the one-occurrence AD assignment.
"""
from collections import Counter
import csv, hashlib, json, re, unicodedata
from pathlib import Path

ROOT=Path(__file__).resolve().parent
def parse_transcription(name):
    result=[]
    for line in (ROOT/name).read_text().splitlines():
        if not line or line.startswith('#'):continue
        number,body=line.split(maxsplit=1)
        inside=False; physical=0
        for token in re.findall(r'\[|\]|[A-Z]+',body):
            if token=='[':
                assert not inside
                inside=True
            elif token==']':
                assert inside
                inside=False
            else:
                physical+=1
                result.append({'line':number,'physical_position':physical,
                               'sign':token,'excluded':inside})
        assert not inside
    return result

keydata=json.loads((ROOT/'key-provisional.json').read_text())
key=keydata['key']
rows=list(csv.DictReader((ROOT/'KEY.tsv').open(),delimiter='\t'))
assert len(rows)==len(key)==30
for r in rows:
    assert ('' if r['value']=='<NULL>' else r['value'])==key[r['sign_id']]

initial=parse_transcription('transcription-initial.txt')
revised=parse_transcription('transcription-revised.txt')
assert len(initial)==len(revised)==264
edits=[]
for old,new in zip(initial,revised):
    assert old['line']==new['line']
    assert old['physical_position']==new['physical_position']
    assert old['excluded']==new['excluded']
    if old['sign']!=new['sign']:
        edits.append({'line':new['line'],'physical_position':new['physical_position'],
                      'before':old['sign'],'after':new['sign']})
assert edits==[
    {'line':'02','physical_position':6,'before':'L','after':'AD'},
    {'line':'03','physical_position':10,'before':'Y','after':'I'},
    {'line':'06','physical_position':6,'before':'F','after':'N'},
    {'line':'08','physical_position':22,'before':'B','after':'T'}]

active=[x for x in revised if not x['excluded']]
excluded=[x for x in revised if x['excluded']]
assert len(active)==259
counts=Counter(x['sign'] for x in active)
nullcounts=Counter(x['sign'] for x in active if key[x['sign']]=='')
assert nullcounts=={'N':11,'O':5,'S':5}
assert len(counts)==28
for r in rows:assert int(r['active_occurrences'])==counts[r['sign_id']]

raw_lines=[]
for line in sorted({x['line'] for x in active}):
    raw_lines.append(line+' '+''.join(key[x['sign']] for x in active if x['line']==line))
raw_output='\n'.join(raw_lines)+'\n'
assert raw_output==(ROOT/'decryption.txt').read_text()
raw=''.join(l.split(' ',1)[1] for l in raw_lines)
assert len(raw)==238 and len(set(raw))==19
assert counts['AD']==1 and key['AD']=='r'
assert key['AB']==key['AC']=='?'

audit=list(csv.DictReader((ROOT/'decryption-tokens.tsv').open(),delimiter='\t'))
assert len(audit)==len(active)
activepositions=Counter()
for expected,observed in zip(active,audit):
    line=expected['line'];sign=expected['sign'];value=key[sign]
    activepositions[line]+=1
    assert observed['line']==line and int(observed['position'])==activepositions[line]
    assert observed['sign']==sign and observed['value']==(value or '<NULL>')
    assert observed['status']==('one-occurrence contextual r' if sign=='AD' else 'null' if value=='' else 'letter')

events=json.loads((ROOT/'excluded-events.json').read_text())
assert events==[
    {'line':'08','kind':'crossed out','signs':['AB','U','L','U'],'values':['?','u','g','u']},
    {'line':'12','kind':'boundary ambiguity','signs':['AC'],'values':['?']}]
assert [(x['line'],x['physical_position'],x['sign']) for x in excluded]==[
    ('08',18,'AB'),('08',19,'U'),('08',20,'L'),('08',21,'U'),('12',12,'AC')]

reading=(ROOT/'READING.md').read_text()
body=reading.split('## Diplomatic reading of the ciphered body',1)[1].split('## English translation',1)[0]
quote=' '.join(l[2:] for l in body.splitlines() if l.startswith('> '))
assert quote.count('[?r]')==1 and quote.count('⟨AC⟩')==1
quote_without_boundary=quote.replace('⟨AC⟩','').strip()
assert len(quote_without_boundary.split())==44
normalised=unicodedata.normalize('NFD',quote_without_boundary).lower()
letters=''.join(c for c in normalised if 'a'<=c<='z')
assert letters==raw

files=['transcription-initial.txt','transcription-revised.txt','key-provisional.json',
       'KEY.tsv','decryption.txt','decryption-tokens.tsv','excluded-events.json','READING.md']
result={
    'status':'PASS conditional on proposed key, including AD=r and null assignments',
    'document':'ASF MAP137 document734 only',
    'visible_transcribed_positions':len(revised),'active_positions':len(active),
    'proposed_plaintext_letters':len(raw),'nulls':sum(nullcounts.values()),
    'null_counts':dict(nullcounts),'active_distinct_signs':len(counts),
    'distinct_plaintext_letters':len(set(raw)),
    'crossed_out_positions':4,'unclassified_boundary_positions':1,
    'editorial_body_whitespace_words':44,'editorial_marked_letter_words':1,
    'transcription_edits':edits,'independently_reproduced_raw_lines':raw_lines,
    'sha256':{name:hashlib.sha256((ROOT/name).read_bytes()).hexdigest() for name in files}}
(ROOT/'independent-decode-verification.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
