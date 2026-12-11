#!/usr/bin/env python3
"""Restore the published certificate exactly, using Python's standard library."""
import argparse,hashlib,json,lzma
from pathlib import Path

HERE=Path(__file__).resolve().parent

def checked(data,expected,label):
    actual=hashlib.sha256(data).hexdigest()
    if actual!=expected:raise ValueError(f'{label}: SHA-256 mismatch: {actual}')
    return data

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--output',type=Path,default=HERE/'submission')
    args=ap.parse_args()
    root=HERE/'certificate'
    manifest=json.loads((root/'integrity.json').read_text())
    pieces=[]
    for item in manifest['parts']:
        data=(root/item['file']).read_bytes()
        if len(data)!=item['bytes']:raise ValueError('Part size mismatch')
        pieces.append(checked(data,item['sha256'],item['file']))
    compressed=checked(b''.join(pieces),manifest['compressed_sha256'],'compressed stream')
    vector=checked(lzma.decompress(compressed),manifest['vectors_sha256'],'vectors.u32le')
    if len(vector)!=manifest['vectors_bytes']:raise ValueError('Vector size mismatch')
    certificate=checked((root/'certificate.json').read_bytes(),manifest['certificate_sha256'],'certificate.json')
    args.output.mkdir(parents=True,exist_ok=True)
    for name,data in [('vectors.u32le',vector),('certificate.json',certificate)]:
        target=args.output/name
        if target.exists() and target.read_bytes()!=data:
            raise FileExistsError(f'Refusing to overwrite different bytes: {target}')
        target.write_bytes(data)
    print(json.dumps({'prepared':True,'vectors_bytes':len(vector),
        'vectors_sha256':manifest['vectors_sha256'],'certificate_sha256':manifest['certificate_sha256']}))

if __name__=='__main__':main()
