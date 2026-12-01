"""Deterministic decoding of the revised sign transcription.

No spelling correction, gap filling, normalisation or punctuation is performed.
Nulls are shown in the audit TSV as <NULL>. Crossed-out signs and final AC remain
recorded in a separate excluded-events file, never silently lost.
"""
import json, pathlib, re, hashlib
ROOT=pathlib.Path(__file__).parent

def main():
    raw=(ROOT/'transcription-revised.txt').read_text()
    key=json.loads((ROOT/'key-provisional.json').read_text())['key']
    lines=[];audit=['line\tposition\tsign\tvalue\tstatus'];excluded=[]
    for l in raw.splitlines():
        if not l or not l[0].isdigit():continue
        line=l[:2];body=l[3:]
        for deletion in re.findall(r'\[([^]]*)\]',body):
            kind='boundary ambiguity' if deletion=='AC' else 'crossed out'
            excluded.append({'line':line,'kind':kind,'signs':deletion.split(),'values':[key[x] for x in deletion.split()]})
        tokens=re.sub(r'\[[^]]*\]','',body).split()
        values=[]
        for pos,s in enumerate(tokens,1):
            v=key[s];values.append(v)
            status='one-occurrence contextual r' if s=='AD' else ('null' if v=='' else 'letter')
            audit.append(f'{line}\t{pos}\t{s}\t{v or "<NULL>"}\t{status}')
        lines.append(f'{line} '+''.join(values))
    (ROOT/'decryption.txt').write_text('\n'.join(lines)+'\n')
    (ROOT/'decryption-tokens.tsv').write_text('\n'.join(audit)+'\n')
    (ROOT/'excluded-events.json').write_text(json.dumps(excluded,indent=2)+'\n')
    print('\n'.join(lines))
    print('Audit tokens:',len(audit)-1)
    print('Excluded events:',json.dumps(excluded))

if __name__=='__main__':main()
