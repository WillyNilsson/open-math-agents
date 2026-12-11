#!/usr/bin/env python3
"""Deterministic integer-only certificate construction for the open cube.

Every iterate is positive uint32. Matrix products, rescaling (uint128), and
outward Collatz--Wielandt enclosures use exact integer arithmetic. The diagonal
is stored as exact small integers in a double array for the shared C ABI.
No numerical eigenvalue or floating-point convergence decision is used here.
"""
import os
os.environ.setdefault('OMP_NUM_THREADS','3')
import argparse,ctypes,hashlib,json,subprocess,time
from pathlib import Path
import numpy as np

HERE=Path(__file__).resolve().parent
N=1<<22
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--output',type=Path,default=HERE/'integer_submission')
    ap.add_argument('--iterations',type=int,default=400)
    args=ap.parse_args()
    if args.iterations<1:ap.error('iterations must be positive')
    args.output.mkdir(parents=True,exist_ok=True)
    libpath=HERE/'sector_operator.so'
    subprocess.run(['g++','-O3','-fopenmp','-fPIC','-shared',str(HERE/'sector_operator.cpp'),'-o',str(libpath)],check=True)
    lib=ctypes.CDLL(str(libpath))
    def ptr(t):return np.ctypeslib.ndpointer(dtype=t,ndim=1,flags='C_CONTIGUOUS')
    d,u,w=ptr(np.float64),ptr(np.uint32),ptr(np.uint64)
    lib.cube_diagonal.argtypes=[ctypes.c_uint,d]
    lib.cube_flips.argtypes=[u]
    lib.cube_apply_integer.argtypes=[d,u,u,w]
    lib.cube_normalize_integer.argtypes=[w,u]
    lib.cube_integer_bounds.argtypes=[w,u,w]
    flips=np.empty(36,dtype=np.uint32);lib.cube_flips(flips)
    result={'method':'deterministic exact-integer positive iteration','iterations':args.iterations,
            'states_per_sector':N,'sector_order':[0,1],'scale':1000000,'sectors':[]}
    with (args.output/'vectors.u32le').open('wb') as stream:
        for sector in (0,1):
            start=time.monotonic();diagonal=np.empty(N);lib.cube_diagonal(sector,diagonal)
            assert (diagonal==np.floor(diagonal)).all() and diagonal.min()>=0 and diagonal.max()<=72
            v=np.full(N,(1<<32)-1,dtype=np.uint32);im=np.empty(N,dtype=np.uint64)
            bounds=np.empty(2,dtype=np.uint64)
            history=[]
            for step in range(1,args.iterations+1):
                lib.cube_apply_integer(diagonal,flips,v,im)
                lib.cube_normalize_integer(im,v)
                if step%25==0 or step==args.iterations:
                    lib.cube_apply_integer(diagonal,flips,v,im)
                    lib.cube_integer_bounds(im,v,bounds)
                    record={'sector':sector,'iteration':step,'perron_lower':int(bounds[0]),
                            'perron_upper':int(bounds[1]),'seconds':round(time.monotonic()-start,3)}
                    history.append(record);print(json.dumps(record),flush=True)
            stream.write(v.astype('<u4',copy=False).tobytes())
            result['sectors'].append({'sector':sector,'lower':int(bounds[0]),'upper':int(bounds[1]),
                'minimum_component':int(v.min()),'maximum_component':int(v.max()),'history':history})
    a,b=result['sectors']
    result['barrier_lower']=max(0,a['lower']-b['upper'])
    result['barrier_upper']=min(4000000,a['upper']-b['lower'])
    (args.output/'certificate.json').write_text('{"method":"sector_vectors","path":[0,1,3,7]}\n')
    result['vectors_sha256']=sha(args.output/'vectors.u32le')
    result['certificate_sha256']=sha(args.output/'certificate.json')
    result['source_sha256']=sha(HERE/'sector_operator.cpp')
    result['builder_sha256']=sha(HERE/'build_certificate.py')
    (args.output/'construction_receipt.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k!='sectors'}),flush=True)

if __name__=='__main__':main()
