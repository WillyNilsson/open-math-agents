"""Standard-library-only checks of transcription, fixed-key output and counts.

These are mechanical consistency checks, not independent historical proof.
"""
import json, pathlib, re, collections
ROOT=pathlib.Path(__file__).parent
EXPECTED_WORDS = """Nicolo Martelli per lettere sue intercepte non e partito di costi
Meteteli qualche compagnia presso come se fussi suo amico per hauerlo in le mani
adoperando messere Augustino messer Hieronimo quando fussi possibile che l
signore Ascanio inducto da don Giouanni lo facessi pigliare""".split()

def main():
    key=json.loads((ROOT/'key-provisional.json').read_text())['key']
    rows=[]
    for line in (ROOT/'transcription-revised.txt').read_text().splitlines():
        if line and line[0].isdigit():
            visible=line[3:].replace('[','').replace(']','').split()
            active=re.sub(r'\[[^]]*\]','',line[3:]).split()
            rows.append((line[:2],visible,active))
    assert len(rows)==12
    assert sum(len(v) for _,v,_ in rows)==264
    tokens=[s for _,_,active in rows for s in active]
    assert len(tokens)==259 and len(set(tokens))==28
    assert set(tokens)<=set(key)
    nulls=sum(key[s]=='' for s in tokens)
    assert nulls==21
    decoded=[' '.join((number,''.join(key[s] for s in active))) for number,_,active in rows]
    recorded=(ROOT/'decryption.txt').read_text().splitlines()
    assert decoded==recorded, 'Recorded raw output differs from fixed key'
    plain=''.join(key[s] for s in tokens)
    segmented=''.join(EXPECTED_WORDS).lower()
    assert plain==segmented, 'Word segmentation changes encoded letters'
    assert len(plain)==238 and len(EXPECTED_WORDS)==44
    assert len({key[s] for s in tokens if key[s]})==19
    assert tokens.count('AD')==1
    assert len(rows[7][1])-len(rows[7][2])==4
    assert rows[-1][1][-1]=='AC'
    report={'mechanical_consistency':'pass','visible_positions_including_deletion_and_AC':264,
            'active_body_signs':259,'proposed_letter_values':238,'nulls':21,
            'distinct_active_signs':28,'plaintext_alphabet_size':19,'cipher_words':44,
            'marked_uncertain_word':'pe[?r]','unresolved_boundary_sign':'AC',
            'crossed_out_signs':4,'training_lines':'01-09',
            'training_plaintext_letters':sum(len(key[s]) for _,_,a in rows[:9] for s in a),
            'last_three_plaintext_letters':sum(len(key[s]) for _,_,a in rows[9:] for s in a),
            'classification':'near-complete candidate decipherment; external review pending'}
    print(json.dumps(report,indent=2))
    (ROOT/'verification-result.json').write_text(json.dumps(report,indent=2)+'\n')

if __name__=='__main__':main()
