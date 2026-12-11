"""Fetch only the immutable public inputs listed in input_manifest.json.

Every upstream byte string and prepared local file must match its SHA256.
--verify-only performs an offline local input audit and never fetches.
The exact zero-orbit verifier does not need these external inputs.
"""
import argparse,hashlib,json
from pathlib import Path
from urllib.request import Request,urlopen

def sha(data):return hashlib.sha256(data).hexdigest()

def main():
    if not __debug__:raise RuntimeError('Run with assertions enabled; Python -O is not accepted.')
    ap=argparse.ArgumentParser();ap.add_argument('--manifest',type=Path,default=Path(__file__).with_name('input_manifest.json'))
    ap.add_argument('--directory',type=Path,default=Path(__file__).resolve().parent);ap.add_argument('--verify-only',action='store_true');args=ap.parse_args()
    manifest=json.loads(args.manifest.read_text());args.directory.mkdir(parents=True,exist_ok=True)
    rows=[]
    for entry in manifest['inputs']:
        name=entry['local_filename']
        if Path(name).name!=name:raise ValueError('Input filenames must be plain basenames.')
        dest=args.directory/name
        if dest.exists() and sha(dest.read_bytes())==entry['local_sha256']:
            rows.append({'file':name,'status':'verified_local'});continue
        if args.verify_only:raise RuntimeError('Missing or changed input: '+name)
        url='https://raw.githubusercontent.com/'+entry['repository']+'/'+entry['commit']+'/'+entry['path']
        if url!=entry['raw_url'] or len(entry['commit'])!=40:raise ValueError('Manifest URL or commit is inconsistent.')
        with urlopen(Request(url,headers={'User-Agent':'Physics-Commons-reproducible-input-fetch'}),timeout=30) as response:data=response.read()
        if sha(data)!=entry['upstream_sha256']:raise RuntimeError('Upstream SHA256 mismatch: '+name)
        blob=hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()
        if blob!=entry['git_blob_sha']:raise RuntimeError('Git blob mismatch: '+name)
        for edit in entry['transforms']:
            old,new=edit['from'].encode(),edit['to'].encode()
            if data.count(old)!=1:raise RuntimeError('Expected import rewrite occurs other than once: '+name)
            data=data.replace(old,new)
        if sha(data)!=entry['local_sha256']:raise RuntimeError('Prepared input SHA256 mismatch: '+name)
        dest.write_bytes(data);rows.append({'file':name,'status':'fetched_and_verified'})
    print(json.dumps({'status':'inputs_verified','count':len(rows),'files':rows},indent=2))

if __name__=='__main__':main()
